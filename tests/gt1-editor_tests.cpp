#include <QDir>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSignalSpy>
#include <QTemporaryDir>
#include <QtTest>

#include "app/patchmodel.h"
#include "app/pedalslots.h"
#include "app/setlist.h"
#include "app/theme.h"
#include "app/translator.h"
#include "app/updater.h"
#include "app/userpresets.h"
#include "core/gt1blocks.h"
#include "core/gt1device.h"
#include "core/gt1params.h"
#include "core/gt1patch.h"
#include "core/gt1protocol.h"
#include "core/midisummary.h"
#include "platform/rtmidibackend.h"
#include "core/rolandsysex.h"
#include "fakemidi.h"

using namespace roland;

// Real captures: docs/protocol/captures/2026-12-06-fase0.md
static const QByteArray IdentityReplyBytes = QByteArray::fromHex("F07E000602413003000000000000F7");
static const QByteArray NameReply = QByteArray::fromHex("F04100000000301260000000545745454420434C45414E202020202004F7");

// A simulated GT-1 with patch memory: edit buffer plus 99 user patches. Answers
// RQ1 like the unit (DT1 of up to 241 bytes, nothing at 10 00-10 0F), takes
// DT1 into the edit buffer, and stores it on patch_write in editor mode only.
struct FakeGt1 {
    QByteArray temp;
    QList<QByteArray> user;
    bool editorMode = false;
    bool ignoreWrites = false;
    int current = 0;               // patch playing (00 01 00 00), 0 = U01
    int numberOffset = 0;          // > 0: numbers patches like S1 (off by one)
    QSet<int> refused; // edit buffer offsets the unit keeps as they were
    QList<QByteArray> dt1; // every DT1 received

    explicit FakeGt1(const QByteArray &patch) : temp(patch) {
        for (int i = 0; i < gt1::UserPatchCount; ++i) {
            QByteArray p = patch;
            const QByteArray name = QString("SLOT %1").arg(i + 1).toLatin1().leftJustified(16, ' ');
            p.replace(0, 16, name);
            user << p;
        }
    }
    QByteArray *area(const Address &a) {
        if (a[0] == 0x60 && a[1] == 0)
            return &temp;
        if (a[0] == 0x10 && a[1] < gt1::UserPatchCount)
            return &user[a[1]];
        return nullptr;
    }
    QList<QByteArray> operator()(const QByteArray &m) {
        if (m == identityRequest())
            return {IdentityReplyBytes};
        const auto msg = parse(m, gt1::ModelId);
        if (!msg)
            return {};
        if (msg->command == CmdDT1) {
            dt1 << m;
            if (msg->address == gt1::EditorMode)
                editorMode = msg->payload.at(0) == 1;
            else if (msg->address == gt1::CurrentPatchNumber && editorMode) {
                // Switching patch: the slot goes into the edit buffer, and the
                // unit echoes the number (S2 protocol.md).
                current = msg->payload.at(0) * 128 + msg->payload.at(1) + numberOffset;
                if (current >= 0 && current < gt1::UserPatchCount)
                    temp = user[current];
                QByteArray n(2, 0);
                n[0] = char(current >> 7);
                n[1] = char(current & 0x7f);
                return {encodeDT1(gt1::target(), gt1::CurrentPatchNumber, n)};
            }
            else if (msg->address == gt1::PatchWrite && editorMode && !ignoreWrites)
                user[msg->payload.at(0) * 128 + msg->payload.at(1)] = temp;
            else if (QByteArray *mem = area(msg->address)) {
                const int offset = msg->address[2] * 128 + msg->address[3];
                for (int i = 0; i < msg->payload.size(); ++i)
                    if (mem != &temp || !refused.contains(offset + i))
                        (*mem)[offset + i] = msg->payload[i];
            }
            return {};
        }
        if (msg->address == gt1::CurrentPatchNumber) {
            QByteArray n(2, 0);
            n[0] = char(current >> 7);
            n[1] = char(current & 0x7f);
            return {encodeDT1(gt1::target(), gt1::CurrentPatchNumber, n)};
        }
        QByteArray *mem = area(msg->address);
        if (!mem)
            return {};
        Address size{};
        std::copy(msg->payload.begin(), msg->payload.end(), size.begin());
        int from = msg->address[2] * 128 + msg->address[3];
        int to = std::min(from + addressToInt(size), int(gt1::PatchSize));
        if (from < 0x810 && to > 0x800)
            from = std::max(from, from >= 0x800 ? 0x810 : from);
        QList<QByteArray> replies;
        for (int at = from; at < to; at += 241) {
            const int n = std::min(241, to - at);
            const Address addr{msg->address[0], msg->address[1], quint8(at / 128), quint8(at % 128)};
            replies << encodeDT1(gt1::target(), addr, mem->mid(at, n));
        }
        return replies;
    }
};

class Gt1EditorTests : public QObject {
    Q_OBJECT

private:
    static FakeMidiBackend::Responder pedal() {
        return [](const QByteArray &m) -> QList<QByteArray> {
            if (m == identityRequest())
                return {IdentityReplyBytes};
            if (m == QByteArray::fromHex("F041000000003011600000000000001010F7"))
                return {NameReply};
            return {};
        };
    }
    static Gt1Device::Timing fast() { return {50, 40, 200, 5, 1, 10}; }
    static QByteArray u01() {
        QFile file(QFINDTESTDATA("data/u01-70s-us-hard-rock.bin"));
        return file.open(QIODevice::ReadOnly) ? file.readAll() : QByteArray();
    }
    // True when every DT1 sent is editor mode or (if allowed) the patch number:
    // nothing that changes a patch or the memory.
    static bool onlyEditorMode(const QList<QByteArray> &dt1, bool selectAllowed = false) {
        for (const QByteArray &m : dt1) {
            const auto msg = parse(m, gt1::ModelId);
            if (!msg || !(msg->address == gt1::EditorMode || (selectAllowed && msg->address == gt1::CurrentPatchNumber)))
                return false;
        }
        return true;
    }
    static void write(const QString &path, const QByteArray &contents) {
        QFile file(path);
        QVERIFY(file.open(QIODevice::WriteOnly));
        file.write(contents);
    }

private slots:
    // ── Roland SysEx ──────────────────────────────────────────
    void checksum() {
        QCOMPARE(int(roland::checksum(QByteArray::fromHex("6000000000000010"))), 0x10);
        QCOMPARE(int(roland::checksum(QByteArray(4, '\0'))), 0);
    }

    void encodesTheRq1TheGt1Answered() {
        QCOMPARE(toHex(encodeRQ1(gt1::target(), {0x60, 0, 0, 0}, 16)), QString("F0 41 00 00 00 00 30 11 60 00 00 00 00 00 00 10 10 F7"));
        QCOMPARE(toHex(encodeRQ1(gt1::target(), {0x10, 0, 0, 0}, 16)), QString("F0 41 00 00 00 00 30 11 10 00 00 00 00 00 00 10 60 F7"));
    }

    void parsesACapturedDt1() {
        const auto m = parse(NameReply, gt1::ModelId);
        QVERIFY(m.has_value());
        QCOMPARE(int(m->command), int(CmdDT1));
        QCOMPARE(toHex(m->address), QString("60 00 00 00"));
        QCOMPARE(ascii(m->payload).trimmed(), QString("TWEED CLEAN"));
        QVERIFY(m->checksumOk);
    }

    void rejectsOtherModels() {
        QVERIFY(!parse(QByteArray::fromHex("F041100000004F1260000000011FF7"), gt1::ModelId).has_value());
    }

    void addsAddressesWithSevenBitCarry() {
        QCOMPARE(toHex(addressAdd({0x60, 0, 0, 0x7f}, 1)), QString("60 00 01 00"));
        QCOMPARE(toHex(addressAdd({0x60, 0, 0x7f, 0x7f}, 2)), QString("60 01 00 01"));
    }

    void refusesBytesAboveSevenBits() {
        QVERIFY_THROWS_EXCEPTION(std::invalid_argument, encodeDT1(gt1::target(), {0x60, 0, 0, 0}, QByteArray(1, char(0x80))));
    }

    void parsesTheCapturedIdentityReply() {
        const auto id = parseIdentityReply(IdentityReplyBytes);
        QVERIFY(id.has_value());
        QCOMPARE(int(id->deviceId), 0);
        QCOMPARE(id->family, gt1::IdentityFamily);
    }

    void summarizesTraffic() {
        QCOMPARE(summarizeMidi(identityRequest()), QString("Identity Request"));
        QCOMPARE(summarizeMidi(NameReply), QString("DT1 60 00 00 00 · 16 B · \"TWEED CLEAN\""));
        QCOMPARE(summarizeMidi(QByteArray::fromHex("C005")), QString("Program Change 5 · ch 1"));
    }

    // ── Device ────────────────────────────────────────────────
    void connectsIdentifiesAndReadsThePatch() {
        FakeMidiBackend midi(pedal());
        Gt1Device device(&midi, fast());
        device.start();
        QTRY_COMPARE(device.patchName(), QString("TWEED CLEAN"));
        QCOMPARE(device.state(), QString("connected"));
        QCOMPARE(device.family(), QString("30 03"));
        QCOMPARE(toHex(midi.sent.at(0)), QString("F0 7E 7F 06 01 F7"));
        QCOMPARE(toHex(midi.sent.at(1)), QString("F0 41 00 00 00 00 30 11 60 00 00 00 00 00 00 10 10 F7"));
    }

    void neverSendsDt1() {
        FakeMidiBackend midi(pedal());
        Gt1Device device(&midi, fast());
        device.start();
        QTRY_COMPARE(device.state(), QString("connected"));
        QTest::qWait(150); // let a few polls go out
        // Only editor mode, switched on to read the patch number and off again
        // (also when the unit does not answer): nothing that changes a patch
        // or the memory.
        const auto dt1 = [&] {
            QList<QByteArray> list;
            for (const QByteArray &m : midi.sent)
                if (m.size() >= 8 && quint8(m[7]) == CmdDT1)
                    list << m;
            return list;
        };
        QTRY_VERIFY_WITH_TIMEOUT(dt1().isEmpty() || parse(dt1().last(), gt1::ModelId)->payload == QByteArray(1, '\0'), 3000);
        QVERIFY(onlyEditorMode(dt1()));
    }

    void showsTheSlotPlaying() {
        FakeGt1 gt1(u01());
        gt1.current = 21;
        gt1.temp = gt1.user[21];
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        device.start();
        QTRY_COMPARE_WITH_TIMEOUT(device.patchSlot(), QString("U22"), 10000);
        QCOMPARE(device.patchName(), QString("SLOT 22"));
        QTRY_VERIFY_WITH_TIMEOUT(!gt1.editorMode, 2000);

        // Switched on the unit: number and name follow.
        gt1.current = 4;
        gt1.temp = gt1.user[4];
        midi.push(QByteArray::fromHex("C004"));
        QTRY_COMPARE_WITH_TIMEOUT(device.patchSlot(), QString("U05"), 5000);
        QCOMPARE(device.patchName(), QString("SLOT 5"));
    }

    void reportsAPedalThatDoesNotAnswer() {
        FakeMidiBackend midi([](const QByteArray &) { return QList<QByteArray>{}; });
        Gt1Device device(&midi, fast());
        device.start();
        QTRY_COMPARE(device.state(), QString("error"));
        QVERIFY(!device.error().isEmpty());
    }

    void goesBackToSearchingWhenUnplugged() {
        FakeMidiBackend midi(pedal());
        Gt1Device device(&midi, fast());
        device.start();
        QTRY_COMPARE(device.state(), QString("connected"));
        midi.ports.clear();
        QTRY_COMPARE(device.state(), QString("searching"));
        QVERIFY(device.patchName().isEmpty());
    }

    void reassemblesSplitReplies() {
        FakeMidiBackend midi([](const QByteArray &m) -> QList<QByteArray> {
            if (m == identityRequest())
                return {IdentityReplyBytes};
            // Answer a 4-byte read at 60 00 00 00 in two DT1 messages.
            if (m == encodeRQ1(gt1::target(), {0x60, 0, 0, 0}, 4))
                return {encodeDT1(gt1::target(), {0x60, 0, 0, 2}, "CD"), encodeDT1(gt1::target(), {0x60, 0, 0, 0}, "AB")};
            return {};
        });
        Gt1Device device(&midi, {50, 100000, 200, 5});
        device.start();
        QTRY_COMPARE(device.state(), QString("connected"));
        QByteArray got;
        device.readData({0x60, 0, 0, 0}, 4, false, [&](bool ok, const QByteArray &data) { if (ok) got = data; });
        QTRY_COMPARE(got, QByteArray("ABCD"));
    }

    // ── Parameters and patches ────────────────────────────────
    void loadsTheParameterTables() {
        QVERIFY(gt1::ParamTable::instance().all().size() > 900);
        QCOMPARE(gt1::BlockTable::instance().blocks().size(), 13);
        const gt1::Param *gain = gt1::ParamTable::instance().find("preamp_a_gain");
        QVERIFY(gain);
        QCOMPARE(gain->address, quint32(0x60000052));
        QCOMPARE(gain->max, 120);
    }

    void formatsDisplayValues() {
        const auto &t = gt1::ParamTable::instance();
        QCOMPARE(t.find("od_ds_type")->format(13), QString("Tubescreamer"));
        QCOMPARE(t.find("od_ds_tone")->format(0), QString("-50"));
        QCOMPARE(t.find("reverb_time")->format(0), QString("0.1"));
        QCOMPARE(t.find("delay_delay_time")->format(400), QString("400"));
        QCOMPARE(t.find("delay_delay_time")->format(2007), QString("quarter note"));
        QCOMPARE(t.find("reverb_time")->rawForDisplay(2.0), 19);
        QCOMPARE(t.find("preamp_a_type")->rawForName("clean twin", -1), 9);
    }

    void movesBlocksAroundTheHiddenOnes() {
        auto p = gt1::Patch::initial();
        const auto before = p.chain();
        const QStringList order = p.visibleOrder();
        QCOMPARE(order.first(), QString("comp"));
        QVERIFY(p.moveBlock("reverb", 0));
        QCOMPARE(p.visibleOrder().first(), QString("reverb"));
        // Hidden entries (S/R 1, NS2 14, divider 17, ch B 18, preamp B 3, mixer 19, USB 16) keep their slots.
        for (int i = 0; i < gt1::Patch::ChainLength; ++i)
            if (!gt1::BlockTable::instance().byChainId(before[i]))
                QCOMPARE(p.chain()[i], before[i]);
    }

    void roundTripsTsl() {
        auto p = gt1::Patch::initial();
        p.setName("ROUND TRIP");
        p.setTypeName("od_ds", "RAT");
        p.setOn("od_ds", true);
        p.setRaw("delay_delay_time", 400);
        p.moveBlock("delay", 1);
        const auto back = gt1::Patch::fromTslFile(gt1::Patch::toTslFile({p}, "test"));
        QCOMPARE(back.size(), 1);
        const QJsonObject params = p.toTslParams();
        const QJsonObject again = back.first().toTslParams();
        for (auto it = params.begin(); it != params.end(); ++it)
            QVERIFY2(again.value(it.key()) == it.value(), qPrintable(it.key()));
        QCOMPARE(back.first().name(), p.name());
        QVERIFY(back.first().chain() == p.chain());
        QCOMPARE(params.value("delay_delay_time_h").toInt(), 3);
        QCOMPARE(params.value("delay_delay_time_l").toInt(), 16);
        QCOMPARE(params.value("patch_name1").toInt(), int('R'));
    }

    void refusesOtherFiles() {
        QString error;
        QVERIFY(gt1::Patch::fromTslFile(R"({"device":"GT-100","patchList":[]})", &error).isEmpty());
        QVERIFY(!error.isEmpty());
    }

    void buildsAPatchFromARecipe() {
        const QJsonObject recipe = QJsonDocument::fromJson(R"({ "patchName": "Purple Haze", "chain": [ {"block": "od_ds", "type": "RAT", "params": {"drive": 100, "tone": 10}}, {"block": "preamp", "type": "MS-1959 I", "params": {"gain": 70, "sp_type": "original"}}, {"block": "fx1", "type": "UNI-V", "params": {"rate": 40, "depth": 60}}, {"block": "reverb", "type": "Room", "params": {"time": 1.2, "effect_level": 20}} ]})").object();
        const auto p = gt1::Patch::fromRecipe(recipe);
        QCOMPARE(p.name(), QString("Purple Haze")); // as the recipe writes it
        QCOMPARE(p.visibleOrder().mid(0, 4), QStringList({"od_ds", "preamp", "fx1", "reverb"}));
        QVERIFY(p.isOn("fx1"));
        QVERIFY(!p.isOn("delay"));
        QCOMPARE(p.typeName("preamp"), QString("MS-1959 I"));
        QCOMPARE(p.raw("preamp_a_gain"), 70);
        QCOMPARE(p.raw("preamp_a_sp_type"), 1);
        QCOMPARE(p.raw("fx1_uni_v_rate"), 40);
        QCOMPARE(p.raw("reverb_time"), 11);
    }

    void everySuggestedPresetMaps() {
        QFile file(":/data/presets.json");
        QVERIFY(file.open(QIODevice::ReadOnly));
        const QJsonArray presets = QJsonDocument::fromJson(file.readAll()).object().value("presets").toArray();
        QVERIFY(presets.size() >= 40);
        QStringList problems;
        for (const auto &v : presets) {
            const QJsonObject o = v.toObject();
            for (const QString &p : gt1::Patch::recipeProblems(o))
                problems << o.value("id").toString() + " " + p;
        }
        QVERIFY2(problems.isEmpty(), qPrintable(problems.join("; ")));
    }

    void keepsLowerCaseInNames() {
        gt1::Patch p = gt1::Patch::initial();
        p.setName("Like a Stone 1");
        QCOMPARE(p.name(), QString("Like a Stone 1"));
        QCOMPARE(p.toMemory(u01()).left(16), QByteArray("Like a Stone 1  "));
        QCOMPARE(gt1::Patch::fromRecipe(QJsonObject{{"patchName", "Roads"}}).name(), QString("Roads"));
        // No accents on the unit: the plain letter instead.
        p.setName("Ação Ñandú");
        QCOMPARE(p.name(), QString("Acao Nandu"));
        QCOMPARE(gt1::Patch::toDisplayAscii("Sonífera Ilha ç Ç ü ß Æ ’ — ~"), QString("Sonifera Ilha c C u ss AE ' - -"));
        QCOMPARE(gt1::Patch::toDisplayAscii("日本 🎸"), QString("?? ?"));
    }

    void flagsRecipesTheGt1CannotHold() {
        const QJsonObject bad = QJsonDocument::fromJson(R"({"patchName":"WAY TOO LONG NAME HERE","chain":[{"block":"preamp","type":"Clean Twin","params":{"gain":500}},{"block":"preamp"},{"block":"delay","params":{"time":5000}}]})").object();
        const QStringList problems = gt1::Patch::recipeProblems(bad);
        QCOMPARE(problems.size(), 4);
        QVERIFY(problems.filter("gain=500").size() == 1);
        QVERIFY(problems.contains("preamp twice"));
    }

    // ── Patch model ───────────────────────────────────────────
    void clampsAndResetsValues() {
        PatchModel patch;
        patch.setValue("preamp", "gain", 999);
        QCOMPARE(patch.value("preamp", "gain"), 120);
        patch.reset("preamp", "gain");
        QCOMPARE(patch.value("preamp", "gain"), 30);
        QCOMPARE(patch.focusParam(), QString("gain"));
        QVERIFY(patch.dirty());
    }

    void togglesBlocks() {
        PatchModel patch;
        QVERIFY(patch.isOn("preamp"));
        patch.toggle("preamp");
        QVERIFY(!patch.isOn("preamp"));
    }

    void changesTypeAndParameters() {
        PatchModel patch;
        patch.setType("fx1", "PHASER");
        const auto params = patch.block("fx1").value("params").toList();
        QCOMPARE(params.first().toMap().value("key").toString(), QString("fx1_phaser_type"));
        patch.setType("fx1", "UNI-V");
        QCOMPARE(patch.block("fx1").value("params").toList().size(), 3);
    }

    // ── Pedal memory (capture of U01 "70s US HARD ROCK", 2026-12-06) ──
    void readsPatchMemory() {
        const QByteArray memory = u01();
        QCOMPARE(memory.size(), gt1::PatchSize);
        const auto p = gt1::Patch::fromMemory(memory);
        QVERIFY(p.has_value());
        QCOMPARE(p->name(), QString("70s US HARD ROCK"));
        QCOMPARE(p->typeName("preamp"), QString("Stack Crunch"));
        QCOMPARE(p->raw("preamp_a_gain"), 75);
        QCOMPARE(p->typeName("od_ds"), QString("Crunch"));
        QCOMPARE(p->typeName("reverb"), QString("Plate"));
        QCOMPARE(p->raw("delay_delay_time"), 500);
        const gt1::Patch::Chain chain{0, 1, 4, 8, 10, 14, 17, 5, 11, 15, 2, 13, 12, 6, 7, 9, 18, 3, 19, 16};
        QCOMPARE(p->chain(), chain);
    }

    void writesPatchMemoryBackUnchanged() {
        const QByteArray memory = u01();
        // Every byte the table knows is read and written back as it was.
        QCOMPARE(gt1::Patch::fromMemory(memory)->toMemory(memory), memory);
        // Changes land where they belong.
        gt1::Patch p = *gt1::Patch::fromMemory(memory);
        p.setRaw("delay_delay_time", 300);
        p.setName("NEW ONE");
        const QByteArray out = p.toMemory(memory);
        const int at = gt1::Patch::memoryOffset(gt1::ParamTable::instance().find("delay_delay_time")->address);
        QCOMPARE(quint8(out[at]) * 128 + quint8(out[at + 1]), 300);
        QCOMPARE(out.left(16), QByteArray("NEW ONE         "));
    }

    void everyParameterIsInsideTheWrittenAreas() {
        QSet<int> written;
        for (const auto &[offset, size] : gt1::PatchWrites)
            for (int i = offset; i < offset + size; ++i)
                written.insert(i);
        QSet<int> used;
        for (const auto &param : gt1::ParamTable::instance().all())
            for (int i = 0; i < param.size; ++i) {
                const int at = gt1::Patch::memoryOffset(param.address) + i;
                QVERIFY2(written.contains(at), qPrintable(param.key));
                QVERIFY2(!used.contains(at), qPrintable(param.key + " overlaps"));
                used.insert(at);
            }
        // Never the user text areas.
        for (int i = 0x580; i < 0x810; ++i)
            QVERIFY(!written.contains(i));
    }

    void pollsWhileReadingTheNames() {
        // Reading the 99 names takes seconds on the real unit; the poll of
        // the patch playing must not wait for all of them.
        FakeGt1 gt1(u01());
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, {50, 10, 200, 5, 1, 10});
        device.start();
        QTRY_COMPARE_WITH_TIMEOUT(device.userNames().value(98), QString("SLOT 99"), 10000);
        const QByteArray poll = encodeRQ1(gt1::target(), gt1::TempPatchName, 16);
        int first = -1, last = -1, pollsBetween = 0;
        for (int i = 0; i < midi.sent.size(); ++i) {
            const auto msg = parse(midi.sent[i], gt1::ModelId);
            if (msg && msg->command == CmdRQ1 && msg->address[0] == 0x10) {
                if (first < 0)
                    first = i;
                last = i;
            }
        }
        for (int i = first; i <= last; ++i)
            if (midi.sent[i] == poll)
                ++pollsBetween;
        QVERIFY2(pollsBetween > 0, "no poll while the names were read");
    }

    void readsTheUserPatchNames() {
        FakeGt1 gt1(u01());
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        device.start();
        QTRY_COMPARE_WITH_TIMEOUT(device.userNames().value(98), QString("SLOT 99"), 20000);
        QCOMPARE(device.userNames().size(), 99);
        QCOMPARE(device.userNames().first(), QString("SLOT 1"));
        QVERIFY(onlyEditorMode(gt1.dt1));
    }

    void opensAUserPatch() {
        FakeGt1 gt1(u01());
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        PatchModel model;
        PedalSlots pedal(&device, &model);
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(pedal.available(), 20000);
        QSignalSpy opened(&pedal, &PedalSlots::opened);
        QSignalSpy selected(&device, &Gt1Device::patchSelected);
        pedal.open(4);
        QTRY_COMPARE_WITH_TIMEOUT(opened.size(), 1, 5000);
        QCOMPARE(model.name(), QString("SLOT 5"));
        QCOMPARE(model.typeName("preamp"), QString("Stack Crunch"));

        // The pedal switches to the same slot; nothing is stored.
        QTRY_VERIFY_WITH_TIMEOUT(!pedal.busy(), 5000);
        QVERIFY2(!pedal.failed(), qPrintable(pedal.status()));
        QCOMPARE(gt1.current, 4);
        QCOMPARE(device.patchName(), QString("SLOT 5"));
        QTRY_VERIFY_WITH_TIMEOUT(!gt1.editorMode, 3000);
        QCOMPARE(selected.size(), 0); // its own switch is not the player's
        QVERIFY(onlyEditorMode(gt1.dt1, true));
        QTRY_COMPARE_WITH_TIMEOUT(device.patchSlot(), QString("U05"), 3000);
    }

    void reportsASwitchToTheWrongSlot() {
        FakeGt1 gt1(u01());
        gt1.numberOffset = 1; // numbering the other source uses
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        PatchModel model;
        PedalSlots pedal(&device, &model);
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(pedal.available(), 20000);
        pedal.open(4);
        QTRY_VERIFY_WITH_TIMEOUT(pedal.failed(), 5000);
        QTRY_VERIFY_WITH_TIMEOUT(!gt1.editorMode, 3000);
    }

    void loadsThePatchTheUnitSwitchedTo() {
        FakeGt1 gt1(u01());
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        PatchModel model;
        PedalSlots pedal(&device, &model);
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(pedal.available(), 20000);
        QSignalSpy selected(&device, &Gt1Device::patchSelected);

        // The player picks U05 on the unit: it sends a Program Change.
        gt1.temp = gt1.user[4];
        midi.push(QByteArray::fromHex("C004"));
        QTRY_COMPARE_WITH_TIMEOUT(selected.size(), 1, 5000);
        QCOMPARE(device.patchName(), QString("SLOT 5"));

        pedal.openCurrent();
        QTRY_COMPARE_WITH_TIMEOUT(model.name(), QString("SLOT 5"), 5000);
        QVERIFY(!model.dirty());
        QVERIFY(onlyEditorMode(gt1.dt1));
    }

    void aSwitchThePollSawFirstIsReportedOnce() {
        FakeGt1 gt1(u01());
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(device.userNames().size() == gt1::UserPatchCount, 20000);
        QSignalSpy selected(&device, &Gt1Device::patchSelected);

        // The name poll notices the new patch before the Program Change is handled.
        gt1.temp = gt1.user[4];
        QTRY_COMPARE_WITH_TIMEOUT(selected.size(), 1, 5000);
        midi.push(QByteArray::fromHex("C004"));
        QTest::qWait(300);
        QCOMPARE(selected.size(), 1);
        QCOMPARE(device.patchName(), QString("SLOT 5"));

        // Another switch, announced first, still counts.
        gt1.temp = gt1.user[7];
        midi.push(QByteArray::fromHex("C007"));
        QTRY_COMPARE_WITH_TIMEOUT(selected.size(), 2, 5000);
        QTest::qWait(300);
        QCOMPARE(selected.size(), 2);
    }

    void aLateNumberIsNotASwitch() {
        FakeGt1 gt1(u01());
        gt1.current = 21;
        gt1.temp = gt1.user[21];
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        device.start();
        QTRY_COMPARE_WITH_TIMEOUT(device.patchSlot(), QString("U22"), 10000);
        QSignalSpy selected(&device, &Gt1Device::patchSelected);

        // The answer to a number read that timed out arrives late.
        midi.push(encodeDT1(gt1::target(), gt1::CurrentPatchNumber, QByteArray::fromHex("0015")));
        QTest::qWait(300);
        QCOMPARE(selected.size(), 0);

        // A different number, sent by the unit, is a switch.
        gt1.current = 4;
        gt1.temp = gt1.user[4];
        midi.push(encodeDT1(gt1::target(), gt1::CurrentPatchNumber, QByteArray::fromHex("0004")));
        QTRY_COMPARE_WITH_TIMEOUT(selected.size(), 1, 5000);
        QCOMPARE(device.patchName(), QString("SLOT 5"));
        QCOMPARE(device.patchSlot(), QString("U05"));
    }

    void writingIsNotASwitchOfPatch() {
        QTemporaryDir dir;
        FakeGt1 gt1(u01());
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        PatchModel model;
        model.loadRecipe(QVariantMap{{"patchName", "SATISFACTION"}, {"chain", QVariantList{QVariantMap{{"block", "od_ds"}, {"type", "RAT"}}}}});
        PedalSlots pedal(&device, &model);
        pedal.setBackupFolder(dir.path());
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(pedal.available(), 20000);
        QSignalSpy selected(&device, &Gt1Device::patchSelected);
        QSignalSpy written(&pedal, &PedalSlots::written);
        pedal.write(11);
        QTRY_COMPARE_WITH_TIMEOUT(written.size(), 1, 10000);
        QTest::qWait(300); // a few background polls after the write
        QCOMPARE(selected.size(), 0);
    }

    void writesAUserPatchWithABackup() {
        QTemporaryDir dir;
        FakeGt1 gt1(u01());
        const QByteArray before = gt1.user[11];
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        PatchModel model;
        model.loadRecipe(QVariantMap{{"patchName", "SATISFACTION"}, {"chain", QVariantList{QVariantMap{{"block", "od_ds"}, {"type", "RAT"}}}}});
        PedalSlots pedal(&device, &model);
        pedal.setBackupFolder(dir.path());
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(pedal.available(), 20000);
        QSignalSpy written(&pedal, &PedalSlots::written);
        pedal.write(11);
        QTRY_COMPARE_WITH_TIMEOUT(written.size(), 1, 10000);
        QCOMPARE(written.first().at(1).toBool(), true);
        QVERIFY2(!pedal.failed(), qPrintable(pedal.status()));

        // The slot holds the edited patch, with the slot's other bytes kept.
        const auto stored = gt1::Patch::fromMemory(gt1.user[11]);
        QCOMPARE(stored->name(), QString("SATISFACTION"));
        QCOMPARE(stored->typeName("od_ds"), QString("RAT"));
        QCOMPARE(gt1.user[11], model.patch().toMemory(before));
        QCOMPARE(device.userNames().at(11), QString("SATISFACTION"));
        for (int i = 0; i < gt1::UserPatchCount; ++i)
            if (i != 11)
                QCOMPARE(gt1::Patch::fromMemory(gt1.user[i])->name(), QString("SLOT %1").arg(i + 1));

        // Backup of what was there, in both forms.
        const QStringList files = QDir(dir.path()).entryList(QDir::Files);
        QCOMPARE(files.size(), 2);
        QFile bin(dir.filePath(files.filter(".bin").first()));
        QVERIFY(bin.open(QIODevice::ReadOnly));
        QCOMPARE(bin.readAll(), before);
        QVERIFY(files.filter(".tsl").first().contains("U12-SLOT_12"));

        // Editor mode on first and off at the end; nothing outside the patch areas.
        QCOMPARE(parse(gt1.dt1.first(), gt1::ModelId)->address, gt1::EditorMode);
        QTRY_COMPARE_WITH_TIMEOUT(parse(gt1.dt1.last(), gt1::ModelId)->payload, QByteArray(1, '\0'), 3000);
        QTRY_VERIFY_WITH_TIMEOUT(!gt1.editorMode, 3000);
        for (const QByteArray &m : gt1.dt1) {
            const auto a = parse(m, gt1::ModelId)->address;
            QVERIFY(a == gt1::EditorMode || a == gt1::PatchWrite || (a[0] == 0x60 && a[1] == 0));
        }
    }

    void listsWhatTheUnitAdjusted() {
        QTemporaryDir dir;
        FakeGt1 gt1(u01());
        const int gainSw = gt1::Patch::memoryOffset(gt1::ParamTable::instance().find("preamp_a_gain_sw")->address);
        gt1.refused.insert(gainSw);
        gt1.temp[gainSw] = 2;
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        PatchModel model;
        model.setValue("preamp", "gainSw", 0);
        PedalSlots pedal(&device, &model);
        pedal.setBackupFolder(dir.path());
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(pedal.available(), 20000);
        QSignalSpy written(&pedal, &PedalSlots::written);
        pedal.write(3);
        QTRY_COMPARE_WITH_TIMEOUT(written.size(), 1, 10000);
        QVERIFY2(written.first().at(1).toBool(), qPrintable(pedal.status()));
        QCOMPARE(pedal.adjusted(), QStringList{"preamp a gain sw"});
        QCOMPARE(int(gt1.user[3][gainSw]), 2); // stored what the unit accepted
    }

    void restoresABackup() {
        QTemporaryDir dir;
        FakeGt1 gt1(u01());
        const QByteArray original = gt1.user[0];
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        PatchModel model;
        PedalSlots pedal(&device, &model);
        pedal.setBackupFolder(dir.path());
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(pedal.available(), 20000);
        QSignalSpy written(&pedal, &PedalSlots::written);
        pedal.write(0);
        QTRY_COMPARE_WITH_TIMEOUT(written.size(), 1, 10000);
        QCOMPARE(gt1::Patch::fromMemory(gt1.user[0])->name(), QString("NEW PATCH"));

        const QUrl backup = QUrl::fromLocalFile(pedal.lastBackup());
        const QVariantMap info = pedal.inspectBackup(backup);
        QVERIFY(info.value("ok").toBool());
        QCOMPARE(info.value("label").toString(), QString("U01"));
        QCOMPARE(info.value("name").toString(), QString("SLOT 1"));
        QTest::qWait(1100); // backups are named by the second
        pedal.restore(backup);
        QTRY_COMPARE_WITH_TIMEOUT(written.size(), 2, 10000);
        QVERIFY2(written.last().at(1).toBool(), qPrintable(pedal.status()));
        QCOMPARE(gt1.user[0], original);
        QCOMPARE(QDir(dir.path()).entryList(QDir::Files).size(), 4); // the restore made its own backup
        QVERIFY(!pedal.inspectBackup(QUrl::fromLocalFile(dir.filePath("other.bin"))).value("ok").toBool());
    }

    void writesASetListInOrder() {
        QTemporaryDir dir;
        FakeGt1 gt1(u01());
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        PatchModel model;
        PedalSlots pedal(&device, &model);
        pedal.setBackupFolder(dir.path());
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(pedal.available(), 20000);
        const auto recipe = [](const QString &name, const QString &amp) {
            return QVariantMap{{"patchName", name}, {"chain", QVariantList{QVariantMap{{"block", "preamp"}, {"type", amp}}}}};
        };
        QSignalSpy finished(&pedal, &PedalSlots::batchFinished);
        QVERIFY(!pedal.writeRecipes(98, {recipe("A", "Tweed"), recipe("B", "Tweed")})); // past U99
        QVERIFY(pedal.writeRecipes(4, {recipe("FIRST", "Tweed"), recipe("SECOND", "JC-120"), recipe("THIRD", "SLDN")}));
        QVERIFY(!pedal.writeRecipes(10, {recipe("X", "Tweed")})); // one run at a time
        QTRY_COMPARE_WITH_TIMEOUT(finished.size(), 1, 20000);
        QVERIFY2(finished.first().at(0).toBool(), qPrintable(pedal.status()));
        QCOMPARE(finished.first().at(1).toInt(), 3);
        QCOMPARE(pedal.batchTotal(), 0);

        QCOMPARE(gt1::Patch::fromMemory(gt1.user[4])->name(), QString("FIRST"));
        QCOMPARE(gt1::Patch::fromMemory(gt1.user[5])->name(), QString("SECOND"));
        QCOMPARE(gt1::Patch::fromMemory(gt1.user[6])->typeName("preamp"), QString("SLDN"));
        QCOMPARE(device.userNames().at(5), QString("SECOND"));
        for (int i : {3, 7})
            QCOMPARE(gt1::Patch::fromMemory(gt1.user[i])->name(), QString("SLOT %1").arg(i + 1));
        // One backup (.tsl + .bin) per slot written.
        const QStringList files = QDir(dir.path()).entryList(QDir::Files);
        QCOMPARE(files.size(), 6);
        for (const char *slot : {"U05-SLOT_5", "U06-SLOT_6", "U07-SLOT_7"})
            QCOMPARE(files.filter(slot).size(), 2);
        QTRY_VERIFY_WITH_TIMEOUT(!gt1.editorMode, 3000);
    }

    void skipsTheCustomSlotsOfASetList() {
        QTemporaryDir dir;
        FakeGt1 gt1(u01());
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        PatchModel model;
        PedalSlots pedal(&device, &model);
        pedal.setBackupFolder(dir.path());
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(pedal.available(), 20000);
        const auto recipe = [](const QString &name) {
            return QVariantMap{{"patchName", name}, {"chain", QVariantList{QVariantMap{{"block", "preamp"}, {"type", "Tweed"}}}}};
        };
        QVERIFY(!pedal.writeRecipes(0, {QVariantMap(), QVariantMap()})); // nothing to write
        QSignalSpy finished(&pedal, &PedalSlots::batchFinished);
        // U01 custom, U02 written, U03-U04 custom, U05 written, U06 custom.
        QVERIFY(pedal.writeRecipes(0, {QVariantMap(), recipe("TWO"), QVariantMap(), QVariantMap(), recipe("FIVE"), QVariantMap()}));
        QTRY_COMPARE_WITH_TIMEOUT(finished.size(), 1, 20000);
        QVERIFY2(finished.first().at(0).toBool(), qPrintable(pedal.status()));
        QCOMPARE(finished.first().at(1).toInt(), 6);
        QCOMPARE(gt1::Patch::fromMemory(gt1.user[1])->name(), QString("TWO"));
        QCOMPARE(gt1::Patch::fromMemory(gt1.user[4])->name(), QString("FIVE"));
        for (int i : {0, 2, 3, 5})
            QCOMPARE(gt1::Patch::fromMemory(gt1.user[i])->name(), QString("SLOT %1").arg(i + 1));
        QCOMPARE(QDir(dir.path()).entryList(QDir::Files).size(), 4); // backups of the two written
    }

    void readsTheSetListFromTheUnit() {
        SetList list;
        list.add("old");
        const QVariantList presets{
            QVariantMap{{"id", "paranoid"}, {"patchName", "PARANOID"}},
            QVariantMap{{"id", "cafe"}, {"patchName", "Café Society"}},
            QVariantMap{{"id", "unused"}, {"patchName", "NOT ON IT"}},
        };
        QStringList names{"PARANOID", "MY OWN TONE", "CAFE SOCIETY", "PARANOID"};
        for (int i = 4; i < 99; ++i)
            names << QString("FACTORY %1").arg(i);
        QCOMPARE(list.readFrom(names, presets), 2);
        QCOMPARE(list.count(), 99);
        QCOMPARE(list.firstSlot(), 0);
        QCOMPARE(list.ids().at(0), QString("paranoid"));
        QCOMPARE(list.ids().at(1), QString("custom:MY OWN TONE"));
        QCOMPARE(list.ids().at(2), QString("cafe")); // accents and case as the unit shows them
        QCOMPARE(list.ids().at(3), QString("custom:PARANOID")); // a preset is listed once
        QVERIFY(SetList::isCustom(list.ids().at(1)));
        QCOMPARE(SetList::customName(list.ids().at(1)), QString("MY OWN TONE"));
        QCOMPARE(list.presetCount(), 2);
        QVERIFY(!list.contains("old"));

        // A new song takes the first custom slot after the last preset (U04),
        // so the list keeps its 99 slots.
        QVERIFY(list.add("unused"));
        QCOMPARE(list.count(), 99);
        QCOMPARE(list.ids().at(3), QString("unused"));
        QVERIFY(!list.add("custom:X"));
        list.removeAt(1);
        QCOMPARE(list.count(), 98);
        QCOMPARE(list.ids().at(1), QString("cafe"));
    }

    void stopsASetListWhenAWriteFails() {
        QTemporaryDir dir;
        FakeGt1 gt1(u01());
        gt1.ignoreWrites = true;
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        PatchModel model;
        PedalSlots pedal(&device, &model);
        pedal.setBackupFolder(dir.path());
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(pedal.available(), 20000);
        QSignalSpy finished(&pedal, &PedalSlots::batchFinished);
        QSignalSpy written(&pedal, &PedalSlots::written);
        const QVariantMap r{{"patchName", "ONE"}};
        QVERIFY(pedal.writeRecipes(0, {r, r, r}));
        QTRY_COMPARE_WITH_TIMEOUT(finished.size(), 1, 20000);
        QCOMPARE(finished.first().at(0).toBool(), false);
        QCOMPARE(finished.first().at(1).toInt(), 0);
        QCOMPARE(written.size(), 1); // nothing after the failed slot
        QVERIFY(pedal.failed());
    }

    void cancelsASetListAfterTheCurrentSlot() {
        QTemporaryDir dir;
        FakeGt1 gt1(u01());
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        PatchModel model;
        PedalSlots pedal(&device, &model);
        pedal.setBackupFolder(dir.path());
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(pedal.available(), 20000);
        QSignalSpy finished(&pedal, &PedalSlots::batchFinished);
        const QVariantMap r{{"patchName", "ONE"}};
        QVERIFY(pedal.writeRecipes(0, {r, r, r}));
        pedal.cancelBatch();
        QTRY_COMPARE_WITH_TIMEOUT(finished.size(), 1, 20000);
        QCOMPARE(finished.first().at(0).toBool(), false);
        QCOMPARE(finished.first().at(1).toInt(), 1);
        QCOMPARE(gt1::Patch::fromMemory(gt1.user[0])->name(), QString("ONE"));
        QCOMPARE(gt1::Patch::fromMemory(gt1.user[1])->name(), QString("SLOT 2"));
        QVERIFY(!pedal.failed());
    }

    void keepsASetList() {
        QTemporaryDir dir;
        const QString file = dir.filePath("setlist.json");
        {
            SetList list(file);
            QCOMPARE(list.capacity(), 99);
            QVERIFY(list.add("a"));
            QVERIFY(list.add("b"));
            QVERIFY(list.add("c"));
            QVERIFY(!list.add("b")); // once only
            list.move(2, 0);
            QCOMPARE(list.ids(), (QStringList{"c", "a", "b"}));
            list.toggle("a");
            QCOMPARE(list.ids(), (QStringList{"c", "b"}));
            QCOMPARE(list.slotLabel(1), QString("U02"));
            list.setFirstSlot(9);
            QCOMPARE(list.slotLabel(0), QString("U10"));
        }
        SetList again(file);
        QCOMPARE(again.ids(), (QStringList{"c", "b"}));
        QCOMPARE(again.firstSlot(), 9);

        // At most one per user slot, from the first slot to U99.
        SetList full;
        for (int i = 0; i < 120; ++i)
            full.add(QString::number(i));
        QCOMPARE(full.count(), 99);
        full.setFirstSlot(97);
        QCOMPARE(full.count(), 2);
        QCOMPARE(full.room(), 2);
        QVERIFY(!full.add("x"));
    }

    void keepsTheOwnersPresets() {
        QTemporaryDir dir;
        const QString file = dir.filePath("user-presets.json");
        PatchModel model;
        model.setType("preamp", "JC-120");
        model.setValue("preamp", "gain", 77);
        model.setName("MY CLEAN");
        model.moveBlock("delay", 0);
        QString id;
        {
            UserPresets presets(&model, file);
            QCOMPARE(presets.count(), 0);
            QVERIFY(!QFile::exists(file)); // nothing written until something is saved
            QVERIFY(model.dirty());
            id = presets.saveCurrent("  My   clean tone ", "For the verses");
            QVERIFY(UserPresets::isUserId(id));
            QCOMPARE(model.userPresetId(), id);
            QVERIFY(!model.dirty());
            const QVariantMap p = presets.find(id);
            QCOMPARE(p.value("title").toString(), QString("My clean tone"));
            QCOMPARE(p.value("song").toString(), QString("My clean tone"));
            QCOMPARE(p.value("notes").toString(), QString("For the verses"));
            QCOMPARE(p.value("patchName").toString(), QString("MY CLEAN"));
            QVERIFY(p.value("user").toBool());
            // The chain lists the blocks switched on, with their types and values.
            bool preamp = false;
            for (const QVariant &v : p.value("chain").toList()) {
                const QVariantMap step = v.toMap();
                if (step.value("block").toString() != "preamp")
                    continue;
                preamp = true;
                QCOMPARE(step.value("type").toString(), QString("JC-120"));
                QCOMPARE(step.value("params").toMap().value("gain").toString(), model.format("preamp", "gain", 77));
            }
            QVERIFY(preamp);
        }

        // Kept between runs; loading it back gives the patch as saved.
        UserPresets again(&model, file);
        QCOMPARE(again.count(), 1);
        const gt1::Patch saved = model.patch();
        model.newPatch();
        QVERIFY(model.userPresetId().isEmpty());
        model.loadRecipe(again.find(id));
        QCOMPARE(model.userPresetId(), id);
        QVERIFY(!model.dirty());
        const QJsonObject before = saved.toTslParams(), after = model.patch().toTslParams();
        for (auto it = before.begin(); it != before.end(); ++it)
            QVERIFY2(after.value(it.key()) == it.value(), qPrintable(it.key()));
        QVERIFY(model.patch().chain() == saved.chain());
        QCOMPARE(model.name(), QString("MY CLEAN"));

        // Update with the edited patch; an empty name keeps the old one.
        model.setValue("preamp", "gain", 20);
        QVERIFY(model.dirty());
        QVERIFY(again.updateFromCurrent(id, "", "Softer"));
        QVERIFY(!model.dirty());
        QCOMPARE(again.find(id).value("title").toString(), QString("My clean tone"));
        QCOMPARE(again.find(id).value("notes").toString(), QString("Softer"));
        PatchModel other;
        other.loadRecipe(again.find(id));
        QCOMPARE(other.value("preamp", "gain"), 20);
        QVERIFY(again.rename(id, "Verse", "x"));
        QCOMPARE(again.find(id).value("title").toString(), QString("Verse"));
        QVERIFY(!again.rename(id, "  ", "x"));
        QVERIFY(!again.updateFromCurrent("user:nothere", "a", ""));
        QVERIFY(!again.remove("satisfaction")); // a suggested preset's id

        // Newest first; removing the one being edited leaves it unsaved.
        QTest::qWait(5);
        const QString second = again.add(gt1::Patch::initial(), "Second", "");
        QCOMPARE(again.presets().first().toMap().value("id").toString(), second);
        QVERIFY(again.remove(id));
        QVERIFY(model.userPresetId().isEmpty());
        QVERIFY(model.dirty());
        QCOMPARE(UserPresets(nullptr, file).count(), 1);
    }

    void importsAndExportsTslFiles() {
        QTemporaryDir dir;
        UserPresets presets(nullptr, dir.filePath("user-presets.json"));
        QSignalSpy changed(&presets, &UserPresets::changed);
        // Every value a .tsl holds, the name and the chain.
        const auto same = [](const gt1::Patch &a, const gt1::Patch &b) {
            return a.toTslParams() == b.toTslParams() && a.chain() == b.chain() && a.name() == b.name();
        };

        // A live set with two patches, as BOSS TONE STUDIO writes it.
        gt1::Patch clean = gt1::Patch::initial();
        clean.setName("CLEAN ONE");
        clean.setTypeName("preamp", "JC-120");
        gt1::Patch lead = gt1::Patch::initial();
        lead.setName("LEAD TWO");
        lead.setOn("od_ds", true);
        lead.moveBlock("delay", 0);
        const QString liveSet = dir.filePath("gig.tsl");
        {
            QFile f(liveSet);
            QVERIFY(f.open(QIODevice::WriteOnly));
            f.write(gt1::Patch::toTslFile({clean, lead}, "GIG"));
        }
        const QStringList ids = presets.importFile(QUrl::fromLocalFile(liveSet));
        QCOMPARE(ids.size(), 2);
        QCOMPARE(presets.count(), 2);
        QCOMPARE(changed.count(), 1); // one save for the whole file
        QVERIFY(presets.error().isEmpty());
        QCOMPARE(presets.find(ids.at(0)).value("title").toString(), QString("CLEAN ONE"));
        QCOMPARE(presets.find(ids.at(1)).value("patchName").toString(), QString("LEAD TWO"));
        QVERIFY(presets.find(ids.at(0)).value("notes").toString().contains("gig.tsl"));
        // Listed in the file's order.
        QCOMPARE(presets.presets().at(0).toMap().value("id").toString(), ids.at(0));

        // One preset out: a .tsl with that patch, exactly as kept.
        const QString one = dir.filePath("lead"); // the suffix is added
        QVERIFY(presets.exportFile(ids.at(1), QUrl::fromLocalFile(one)));
        QFile out(one + ".tsl");
        QVERIFY(out.open(QIODevice::ReadOnly));
        const QByteArray written = out.readAll();
        QCOMPARE(QJsonDocument::fromJson(written).object().value("device").toString(), QString("GT-1"));
        const auto back = gt1::Patch::fromTslFile(written);
        QCOMPARE(back.size(), 1);
        QVERIFY(same(back.first(), lead));

        // All of them: one live set, in the order of the list.
        const QString all = dir.filePath("all.tsl");
        QVERIFY(presets.exportAll(QUrl::fromLocalFile(all)));
        QFile allFile(all);
        QVERIFY(allFile.open(QIODevice::ReadOnly));
        const auto both = gt1::Patch::fromTslFile(allFile.readAll());
        QCOMPARE(both.size(), 2);
        QVERIFY(same(both.at(0), clean));
        QVERIFY(both.at(1).isOn("od_ds"));
        QVERIFY(same(both.at(1), lead));

        // What is not a GT-1 file adds nothing and says why.
        const QString wrong = dir.filePath("wrong.tsl");
        {
            QFile f(wrong);
            QVERIFY(f.open(QIODevice::WriteOnly));
            f.write("{\"device\": \"GT-100\", \"patchList\": []}");
        }
        QVERIFY(presets.importFile(QUrl::fromLocalFile(wrong)).isEmpty());
        QVERIFY(!presets.error().isEmpty());
        QVERIFY(presets.importFile(QUrl::fromLocalFile(dir.filePath("missing.tsl"))).isEmpty());
        QVERIFY(!presets.exportFile("user:nothere", QUrl::fromLocalFile(dir.filePath("x.tsl"))));
        QCOMPARE(presets.count(), 2);
    }

    void startsNewPatchesFromARealPatch() {
        // Values the table only guesses come from a patch read from the unit.
        const gt1::Patch fresh = gt1::Patch::initial();
        const gt1::Patch real = *gt1::Patch::fromMemory(u01());
        for (const char *key : {"eq_low_mid_freq", "preamp_a_mic_level", "fx1_harmonist_hr1c"})
            QCOMPARE(fresh.raw(key), real.raw(key));
        QCOMPARE(fresh.typeName("preamp"), QString("Clean Twin"));
        QCOMPARE(fresh.name(), QString("NEW PATCH"));
        QVERIFY(!fresh.isOn("od_ds"));
    }

    void reportsAWriteTheUnitDidNotStore() {
        QTemporaryDir dir;
        FakeGt1 gt1(u01());
        gt1.ignoreWrites = true;
        FakeMidiBackend midi([&](const QByteArray &m) { return gt1(m); });
        Gt1Device device(&midi, fast());
        PatchModel model;
        PedalSlots pedal(&device, &model);
        pedal.setBackupFolder(dir.path());
        device.start();
        QTRY_VERIFY_WITH_TIMEOUT(pedal.available(), 20000);
        QSignalSpy written(&pedal, &PedalSlots::written);
        pedal.write(0);
        QTRY_COMPARE_WITH_TIMEOUT(written.size(), 1, 10000);
        QCOMPARE(written.first().at(1).toBool(), false);
        QVERIFY(pedal.failed());
        QTRY_VERIFY_WITH_TIMEOUT(!gt1.editorMode, 3000);
    }

    void savesAndOpensFiles() {
        QTemporaryDir dir;
        PatchModel patch;
        patch.setName("SAVED");
        patch.setValue("preamp", "gain", 77);
        const QUrl url = QUrl::fromLocalFile(dir.path() + "/saved");
        QVERIFY(patch.saveFile(url));
        QVERIFY(!patch.dirty());
        PatchModel other;
        QVERIFY(other.openFile(QUrl::fromLocalFile(dir.path() + "/saved.tsl")));
        QCOMPARE(other.name(), QString("SAVED"));
        QCOMPARE(other.value("preamp", "gain"), 77);
    }

    // ── Theme and language ────────────────────────────────────
    void themeFallsBack() {
        QTemporaryDir dir;
        Theme theme(dir.path());
        QCOMPARE(theme.accent(), QString("#EE6A33"));
    }

    void themeReadsAccent() {
        QTemporaryDir dir;
        QDir(dir.path()).mkpath("theme");
        write(dir.path() + "/theme/colors.toml", "accent = \"#112233\"\n");
        Theme theme(dir.path());
        QCOMPARE(theme.accent(), QString("#112233"));
        QCOMPARE(theme.accentForeground(), QString("white"));
    }

    void translatorFollowsTheLanguageFile() {
        QTemporaryDir dir;
        write(dir.path() + "/language", "pt-BR\n");
        write(dir.path() + "/pt.json", R"({"Save": "Guardar", "Open": "Abrir"})");
        write(dir.path() + "/pt-BR.json", R"({"Save": "Salvar"})");
        Translator translator(dir.path() + "/language", dir.path());
        QCOMPARE(translator.language(), QString("pt-BR"));
        QCOMPARE(translator.translate("Main", "Save"), QString("Salvar"));
        QCOMPARE(translator.translate("Main", "Open"), QString("Abrir"));
        QVERIFY(translator.translate("Main", "Quit").isNull());
    }

    void shippedCatalogsParse() {
        for (const QString &code : {QString("en"), QString("pt-BR"), QString("fr"), QString("de"), QString("es"), QString("it")}) {
            QFile file(QStringLiteral(SRCDIR "/../src/i18n/%1.json").arg(code));
            QVERIFY2(file.open(QIODevice::ReadOnly), qPrintable(code));
            QJsonParseError error;
            QJsonDocument::fromJson(file.readAll(), &error);
            QCOMPARE(error.error, QJsonParseError::NoError);
        }
    }

    void pairsTheInputAndOutputOfAPort() {
        // Windows numbers the input and output lists separately.
        QCOMPARE(RtMidiBackend::pairKey("GT-1 0"), RtMidiBackend::pairKey("GT-1 1"));
        QCOMPARE(RtMidiBackend::pairKey("GT-1 0"), QString("GT-1"));
        // ALSA appends client:port.
        QCOMPARE(RtMidiBackend::pairKey("GT-1:GT-1 MIDI 1 24:0"), RtMidiBackend::pairKey("GT-1:GT-1 MIDI 1 24:1"));
        // macOS adds nothing.
        QCOMPARE(RtMidiBackend::pairKey("GT-1"), QString("GT-1"));
        QVERIFY(RtMidiBackend::pairKey("GT-1 0") != RtMidiBackend::pairKey("Microsoft GS Wavetable Synth 0"));
    }

    void updaterComparesVersions() {
        QVERIFY(Updater::isNewer("v0.3.1", "0.3.0"));
        QVERIFY(Updater::isNewer("0.10.0", "0.9.9"));
        QVERIFY(Updater::isNewer("1.0", "0.99"));
        QVERIFY(!Updater::isNewer("v0.3.0", "0.3.0"));
        QVERIFY(!Updater::isNewer("0.3", "0.3.0"));
        QVERIFY(!Updater::isNewer("0.2.9", "0.3.0"));
        QVERIFY(!Updater::isNewer("", "0.3.0"));
        QVERIFY(!Updater::isNewer("nightly", "0.3.0"));
    }

    void updaterPicksTheReleaseAsset() {
        QCOMPARE(Updater::assetFor("windows"), QString("gt1-editor-windows-x64-setup.exe"));
        QCOMPARE(Updater::assetFor("deb"), QString("gt1-editor-linux-amd64.deb"));
        QCOMPARE(Updater::assetFor("rpm"), QString("gt1-editor-linux-x86_64.rpm"));
        QCOMPARE(Updater::assetFor("macos"), QString("gt1-editor-macos.dmg"));
        QVERIFY(Updater::assetFor("manual").isEmpty());
        // The names the CI publishes (packaging/ and the workflow).
        QFile wf(SRCDIR "/../.github/workflows/build.yml");
        QVERIFY(wf.open(QIODevice::ReadOnly));
        const QByteArray yml = wf.readAll();
        QFile iss(SRCDIR "/../packaging/windows/gt1-editor.iss");
        QVERIFY(iss.open(QIODevice::ReadOnly));
        QVERIFY(iss.readAll().contains("gt1-editor-windows-x64-setup"));
        QVERIFY(yml.contains("gt1-editor-macos.dmg"));
        QVERIFY(yml.contains("gt1-editor-linux-amd64.deb"));
        QVERIFY(yml.contains("gt1-editor-linux-x86_64.rpm"));
    }
};

QTEST_MAIN(Gt1EditorTests)
#include "gt1-editor_tests.moc"
