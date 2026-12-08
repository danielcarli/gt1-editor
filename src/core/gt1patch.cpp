// SPDX-License-Identifier: GPL-3.0-or-later
#include "gt1patch.h"

#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QRegularExpression>
#include <QSet>
#include <algorithm>
#include <cmath>

#include "gt1blocks.h"
#include "gt1params.h"

namespace gt1 {

// Chain read from the unit on 2026-12-06 (docs/protocol/gt1-address-map.md):
// COMP, S/R, EQ, CHORUS, ACCEL, NS2, DIVIDER, PEDAL FX, OD/DS, PREAMP A, NS,
// FX1, DELAY, FX2, FV, REVERB, CH B, PREAMP B, MIXER, USB.
static constexpr Patch::Chain DefaultChain{0, 1, 4, 8, 10, 14, 17, 11, 15, 2, 13, 5, 7, 6, 12, 9, 18, 3, 19, 16};

// Every parameter at its table default and the default chain. Only a fallback:
// the unit refuses some of these values (2026-12-06, docs/PROGRESSO.md).
Patch Patch::blank() {
    Patch p;
    p.m_chain = DefaultChain;
    for (const auto &param : ParamTable::instance().all())
        p.m_raw.insert(param.key, param.defaultRaw());
    p.setName("NEW PATCH");
    return p;
}

// A real patch read from the unit (U01 "70s US HARD ROCK", factory content,
// docs/protocol/captures/2026-12-06-patch-memory.md), so every value is one
// the GT-1 accepts. initial() turns it into a plain clean sound.
static std::optional<Patch> basePatch() {
    QFile file(QStringLiteral(":/data/base-patch.bin"));
    if (!file.open(QIODevice::ReadOnly))
        return std::nullopt;
    return Patch::fromMemory(file.readAll());
}

// Built once: the editor asks for it per parameter (default values), and
// building it walks every block and parameter.
Patch Patch::initial() {
    static const Patch built = [] {
        const std::optional<Patch> base = basePatch();
        Patch p = base ? *base : blank();
        p.m_chain = DefaultChain;
        for (const auto &b : BlockTable::instance().blocks())
            if (!b.onKey.isEmpty())
                p.setRaw(b.onKey, 0);

        // A usable clean sound to start from.
        const auto set = [&p](const char *key, double display) {
            if (const Param *param = ParamTable::instance().find(key))
                p.setRaw(key, param->rawForDisplay(display));
        };
        p.setOn("preamp", true);
        p.setOn("ns", true);
        p.setTypeName("preamp", "Clean Twin");
        set("preamp_a_gain", 30);
        set("preamp_a_bass", 50);
        set("preamp_a_middle", 50);
        set("preamp_a_treble", 55);
        set("preamp_a_presence", 40);
        set("preamp_a_level", 50);
        p.setRaw("preamp_a_sp_type", 1); // ORIGINAL
        set("ns1_threshold", 25);
        set("ns1_release", 30);
        set("delay_delay_time", 350);
        set("delay_f_back", 25);
        set("delay_effect_level", 30);
        set("reverb_time", 1.8);
        set("reverb_effect_level", 25);
        p.setName("NEW PATCH");
        return p;
    }();
    return built;
}

QString Patch::toDisplayAscii(const QString &text) {
    // Letters with no decomposition into base letter + accent.
    static const QHash<QChar, QString> special{
        {QChar(0x00DF), "ss"}, {QChar(0x00C6), "AE"}, {QChar(0x00E6), "ae"}, {QChar(0x0152), "OE"},
        {QChar(0x0153), "oe"}, {QChar(0x00D8), "O"}, {QChar(0x00F8), "o"}, {QChar(0x0141), "L"},
        {QChar(0x0142), "l"}, {QChar(0x0110), "D"}, {QChar(0x0111), "d"}, {QChar(0x00D0), "D"},
        {QChar(0x00F0), "d"}, {QChar(0x00DE), "Th"}, {QChar(0x00FE), "th"}, {QChar(0x0131), "i"},
        {QChar(0x2018), "'"}, {QChar(0x2019), "'"}, {QChar(0x201A), "'"}, {QChar(0x00B4), "'"},
        {QChar(0x201C), "\""}, {QChar(0x201D), "\""}, {QChar(0x201E), "\""}, {QChar(0x00AB), "<<"},
        {QChar(0x00BB), ">>"}, {QChar(0x2013), "-"}, {QChar(0x2014), "-"}, {QChar(0x2212), "-"},
        {QChar(0x2026), "..."}, {QChar('~'), "-"},
    };
    QString out;
    // Compatibility decomposition: "á" -> "a" + accent, "ç" -> "c" + cedilla,
    // "Ñ" -> "N" + tilde, "ﬁ" -> "fi", non-breaking space -> space.
    const QString decomposed = text.normalized(QString::NormalizationForm_KD);
    for (const char32_t u : decomposed.toUcs4()) { // whole characters, emoji included
        if (QChar::category(u) == QChar::Mark_NonSpacing)
            continue; // the accent itself
        if (u > 0xFFFF)
            out += QChar('?');
        else if (const auto it = special.constFind(QChar(char16_t(u))); it != special.constEnd())
            out += *it;
        else
            out += (u >= 0x20 && u <= 0x7D) ? QChar(char16_t(u)) : QChar('?');
    }
    return out;
}

void Patch::setName(const QString &name) {
    m_name = toDisplayAscii(name).left(16);
    const QString padded = m_name.leftJustified(16, ' ');
    for (int i = 0; i < 16; ++i)
        m_raw.insert(QString("patch_name%1").arg(i + 1), padded.at(i).unicode());
}

int Patch::raw(const QString &key) const {
    return m_raw.value(key);
}

void Patch::setRaw(const QString &key, int raw) {
    const Param *param = ParamTable::instance().find(key);
    if (!param)
        return;
    m_raw.insert(key, std::clamp(raw, param->min, param->max));
}

bool Patch::isOn(const QString &blockId) const {
    const BlockDef *b = BlockTable::instance().find(blockId);
    if (!b)
        return false;
    return b->onKey.isEmpty() || raw(b->onKey) != 0;
}

void Patch::setOn(const QString &blockId, bool on) {
    if (const BlockDef *b = BlockTable::instance().find(blockId); b && !b->onKey.isEmpty())
        setRaw(b->onKey, on ? 1 : 0);
}

QString Patch::typeName(const QString &blockId) const {
    const BlockDef *b = BlockTable::instance().find(blockId);
    if (!b || b->typeKey.isEmpty())
        return {};
    const Param *p = ParamTable::instance().find(b->typeKey);
    return p ? p->format(raw(b->typeKey)) : QString();
}

void Patch::setTypeName(const QString &blockId, const QString &name) {
    const BlockDef *b = BlockTable::instance().find(blockId);
    if (!b || b->typeKey.isEmpty())
        return;
    if (const Param *p = ParamTable::instance().find(b->typeKey))
        setRaw(b->typeKey, p->rawForName(name, raw(b->typeKey)));
}

bool Patch::setChain(const Chain &chain) {
    Chain sorted = chain;
    std::sort(sorted.begin(), sorted.end());
    for (int i = 0; i < ChainLength; ++i)
        if (sorted[i] != i)
            return false;
    m_chain = chain;
    return true;
}

QStringList Patch::visibleOrder() const {
    QStringList order;
    for (int id : m_chain)
        if (const BlockDef *b = BlockTable::instance().byChainId(id))
            order << b->id;
    return order;
}

bool Patch::moveBlock(const QString &blockId, int toVisibleIndex) {
    const BlockDef *moved = BlockTable::instance().find(blockId);
    if (!moved)
        return false;
    QList<int> places; // chain positions that hold shown blocks
    QList<int> ids;   // their chain IDs, in order
    for (int i = 0; i < ChainLength; ++i)
        if (BlockTable::instance().byChainId(m_chain[i])) {
            places << i;
            ids << m_chain[i];
        }
    const int from = ids.indexOf(moved->chainId);
    const int to = std::clamp(toVisibleIndex, 0, int(ids.size()) - 1);
    if (from < 0 || from == to)
        return false;
    ids.move(from, to);
    for (int i = 0; i < places.size(); ++i)
        m_chain[places[i]] = ids[i];
    return true;
}

// Recipe parameter names (docs/research vocabulary) -> keys, per block.
static QString recipeKey(const QString &block, const QString &type, const QString &name) {
    static const QHash<QString, QHash<QString, QString>> fixed{
        {"comp", {{"sustain", "comp_sustain"}, {"attack", "comp_attack"}, {"tone", "comp_tone"}, {"level", "comp_level"}}},
        {"od_ds", {{"drive", "od_ds_drive"}, {"bottom", "od_ds_bottom"}, {"tone", "od_ds_tone"}, {"effect_level", "od_ds_effect_level"}, {"level", "od_ds_effect_level"}, {"direct_mix", "od_ds_direct_mix"}}},
        {"preamp", {{"gain", "preamp_a_gain"}, {"bass", "preamp_a_bass"}, {"middle", "preamp_a_middle"}, {"treble", "preamp_a_treble"}, {"presence", "preamp_a_presence"}, {"level", "preamp_a_level"}, {"sp_type", "preamp_a_sp_type"}, {"gain_sw", "preamp_a_gain_sw"}, {"bright", "preamp_a_bright"}}},
        {"ns", {{"threshold", "ns1_threshold"}, {"release", "ns1_release"}}},
        {"eq", {{"low_gain", "eq_low_gain"}, {"low_mid_gain", "eq_low_mid_gain"}, {"high_mid_gain", "eq_high_mid_gain"}, {"high_gain", "eq_high_gain"}, {"level", "eq_level"}}},
        {"delay", {{"time", "delay_delay_time"}, {"feedback", "delay_f_back"}, {"effect_level", "delay_effect_level"}, {"level", "delay_effect_level"}, {"high_cut", "delay_high_cut"}, {"direct_mix", "delay_direct_mix"}, {"mod_rate", "delay_mod_rate"}, {"mod_depth", "delay_mod_depth"}}},
        {"chorus", {{"rate", "chorus_rate"}, {"depth", "chorus_depth"}, {"effect_level", "chorus_effect_level"}, {"level", "chorus_effect_level"}, {"pre_delay", "chorus_pre_delay"}}},
        {"reverb", {{"time", "reverb_time"}, {"pre_delay", "reverb_pre_delay"}, {"effect_level", "reverb_effect_level"}, {"level", "reverb_effect_level"}, {"density", "reverb_density"}, {"direct_mix", "reverb_direct_mix"}}},
        {"pedal_fx", {{"pedal_position", "pedal_fx_wah_position"}, {"position", "pedal_fx_wah_position"}, {"effect_level", "pedal_fx_wah_effect_level"}, {"level", "pedal_fx_wah_effect_level"}, {"pitch", "pedal_fx_pedal_bend_pitch"}}},
        {"fv", {{"level", "foot_volume_level"}, {"volume", "foot_volume_level"}}},
    };
    if (block == "pedal_fx" && type == "Pedal Bend" && (name == "pedal_position" || name == "position"))
        return "pedal_fx_pedal_bend_position";
    if (const auto it = fixed.constFind(block); it != fixed.constEnd())
        return it->value(name);
    // FX1/FX2 and accel: look the name up among the type's own parameters.
    const BlockDef *b = BlockTable::instance().find(block);
    if (!b)
        return {};
    static const QHash<QString, QStringList> aliases{
        {"effect_level", {"effect_level", "e_level", "level", "ps1level", "hr1level"}},
        {"rate", {"rate", "rate_slow"}},
        {"level", {"level", "effect_level", "e_level"}},
        {"direct_mix", {"direct_mix", "direct_level", "direct"}},
        {"pitch", {"ps1pitch", "pitch"}},
    };
    const QStringList wanted = aliases.value(name, {name});
    for (const QString &w : wanted)
        for (const auto &ref : b->paramsFor(type))
            if (ref.id == w)
                return ref.key;
    return {};
}

QStringList Patch::recipeProblems(const QJsonObject &recipe) {
    QStringList problems;
    // The name as the GT-1 shows it: 16 characters, ASCII 20-7D.
    const QString name = recipe.value("patchName").toString();
    if (name.isEmpty() || name.size() > 16 || std::any_of(name.begin(), name.end(), [](QChar c) { return c.unicode() < 0x20 || c.unicode() > 0x7D; }))
        problems << "patchName=" + name;
    QSet<QString> seen;
    for (const auto &v : recipe.value("chain").toArray()) {
        const QJsonObject step = v.toObject();
        const QString block = step.value("block").toString();
        const BlockDef *def = BlockTable::instance().find(block);
        if (!def) {
            problems << block;
            continue;
        }
        if (seen.contains(block))
            problems << block + " twice"; // one type per block on the GT-1
        seen.insert(block);
        QString type = step.value("type").toString();
        if (!type.isEmpty()) {
            const Param *t = ParamTable::instance().find(def->typeKey);
            if (!t || t->rawForName(type, -1) < 0)
                problems << block + ":" + type;
        }
        const QJsonObject params = step.value("params").toObject();
        for (auto it = params.begin(); it != params.end(); ++it) {
            if (block == "chorus" && it.key() == "mode")
                continue; // the chorus mode is its type
            const QString key = recipeKey(block, type, it.key());
            const Param *param = ParamTable::instance().find(key);
            if (!param) {
                problems << block + "." + it.key();
            } else if (it.value().isString()) {
                if (param->rawForName(it.value().toString(), -1) < 0)
                    problems << block + "." + it.key() + "=" + it.value().toString();
            } else {
                // A number the unit cannot hold would be cut to the range.
                const double wanted = it.value().toDouble();
                bool ok = false;
                const double got = param->format(param->rawForDisplay(wanted)).toDouble(&ok);
                if (!ok || std::abs(got - wanted) > 0.051 * std::max(1.0, std::abs(wanted)))
                    problems << QString("%1.%2=%3 (GT-1: %4..%5)").arg(block, it.key()).arg(wanted)
                                    .arg(param->format(param->min), param->format(param->max));
            }
        }
    }
    return problems;
}

Patch Patch::fromRecipe(const QJsonObject &recipe) {
    // A preset of the owner's own: the whole patch, every parameter as saved.
    if (recipe.value("tsl").isObject()) {
        if (auto saved = fromTslParams(recipe.value("tsl").toObject())) {
            if (const QString name = recipe.value("patchName").toString(); !name.isEmpty())
                saved->setName(name);
            return *saved;
        }
    }
    Patch p = initial();
    p.setName(recipe.value("patchName").toString(recipe.value("song").toString()));
    for (const auto &b : BlockTable::instance().blocks())
        p.setOn(b.id, false);

    QStringList order;
    for (const auto &v : recipe.value("chain").toArray()) {
        const QJsonObject step = v.toObject();
        const QString block = step.value("block").toString();
        const BlockDef *def = BlockTable::instance().find(block);
        if (!def)
            continue;
        order << block;
        p.setOn(block, true);
        const QString type = step.value("type").toString();
        if (!type.isEmpty())
            p.setTypeName(block, type);
        const QJsonObject params = step.value("params").toObject();
        for (auto it = params.begin(); it != params.end(); ++it) {
            const QString key = recipeKey(block, p.typeName(block), it.key());
            const Param *param = ParamTable::instance().find(key);
            if (!param)
                continue;
            if (it.value().isString())
                p.setRaw(key, param->rawForName(it.value().toString(), p.raw(key)));
            else
                p.setRaw(key, param->rawForDisplay(it.value().toDouble()));
        }
    }
    // Recipe blocks first, in recipe order; the others keep their relative order.
    for (int i = 0; i < order.size(); ++i)
        p.moveBlock(order[i], i);
    return p;
}

QJsonObject Patch::toTslParams() const {
    QJsonObject o;
    for (const auto &param : ParamTable::instance().all()) {
        const int v = raw(param.key);
        if (param.size == 2) {
            o.insert(param.key, v);
            o.insert(param.key + "_h", v / 128);
            o.insert(param.key + "_l", v % 128);
        } else {
            o.insert(param.key, v);
        }
    }
    const QString padded = m_name.leftJustified(16, ' ');
    for (int i = 0; i < 16; ++i)
        o.insert(QString("patch_name%1").arg(i + 1), padded.at(i).unicode());
    QJsonObject chainParams;
    QJsonArray positions;
    for (int i = 0; i < ChainLength; ++i) {
        chainParams.insert(QString("position%1").arg(i + 1), m_chain[i]);
        o.insert(QString("fx_chain_position%1").arg(i + 1), m_chain[i]);
        positions.append(m_chain[i]);
    }
    chainParams.insert("positionList", positions);
    o.insert("chainParams", chainParams);
    o.insert("patchname", m_name);
    o.insert("patchCategoryName", QJsonValue::Null);
    return o;
}

std::optional<Patch> Patch::fromTslParams(const QJsonObject &o) {
    if (o.isEmpty())
        return std::nullopt;
    Patch p = initial(); // keys missing from the file keep real-unit values
    for (const auto &param : ParamTable::instance().all()) {
        if (o.contains(param.key))
            p.setRaw(param.key, o.value(param.key).toInt());
        else if (param.size == 2 && o.contains(param.key + "_h"))
            p.setRaw(param.key, o.value(param.key + "_h").toInt() * 128 + o.value(param.key + "_l").toInt());
    }
    QString name;
    for (int i = 1; i <= 16; ++i)
        if (o.contains(QString("patch_name%1").arg(i)))
            name += QChar(o.value(QString("patch_name%1").arg(i)).toInt());
    if (name.trimmed().isEmpty())
        name = o.value("patchname").toString();
    p.setName(name.trimmed());

    Chain chain{};
    const QJsonArray list = o.value("chainParams").toObject().value("positionList").toArray();
    bool ok = list.size() == ChainLength;
    for (int i = 0; ok && i < ChainLength; ++i)
        chain[i] = list.at(i).toInt();
    if (!ok) {
        ok = true;
        for (int i = 0; i < ChainLength; ++i) {
            const QString key = QString("fx_chain_position%1").arg(i + 1);
            ok = ok && o.contains(key);
            chain[i] = o.value(key).toInt();
        }
    }
    if (ok)
        p.setChain(chain);
    return p;
}

int Patch::memoryOffset(quint32 address) {
    return int((address >> 8) & 0x7f) * 128 + int(address & 0x7f);
}

// Chain: 20 bytes at 60 00 07 20 (gt1-map-draft.md §4, read from the unit).
static constexpr int ChainOffset = 7 * 128 + 0x20;

QStringList Patch::keysAt(const QList<int> &offsets) {
    QStringList keys;
    for (const auto &param : ParamTable::instance().all()) {
        const int at = memoryOffset(param.address);
        for (int o : offsets)
            if (o >= at && o < at + param.size) {
                keys << param.key;
                break;
            }
    }
    return keys;
}

QByteArray Patch::toMemory(const QByteArray &base) const {
    QByteArray memory = base.left(PatchSize).leftJustified(PatchSize, '\0');
    for (const auto &param : ParamTable::instance().all()) {
        const int offset = memoryOffset(param.address);
        const int value = raw(param.key);
        if (param.size == 2) {
            memory[offset] = char((value >> 7) & 0x7f);
            memory[offset + 1] = char(value & 0x7f);
        } else {
            memory[offset] = char(value & 0x7f);
        }
    }
    for (int i = 0; i < ChainLength; ++i)
        memory[ChainOffset + i] = char(m_chain[i]);
    return memory;
}

std::optional<Patch> Patch::fromMemory(const QByteArray &memory) {
    if (memory.size() < PatchSize)
        return std::nullopt;
    Patch p = blank();
    for (const auto &param : ParamTable::instance().all()) {
        const int offset = memoryOffset(param.address);
        const int value = param.size == 2 ? quint8(memory[offset]) * 128 + quint8(memory[offset + 1])
                                          : quint8(memory[offset]);
        p.setRaw(param.key, value);
    }
    QString name;
    for (int i = 0; i < 16; ++i)
        name += QChar(quint8(memory[i]));
    p.setName(name.trimmed());
    Chain chain{};
    for (int i = 0; i < ChainLength; ++i)
        chain[i] = quint8(memory[ChainOffset + i]);
    p.setChain(chain);
    return p;
}

QByteArray Patch::toTslFile(const QList<Patch> &patches, const QString &liveSetName) {
    QJsonArray list;
    int n = 0;
    for (const auto &patch : patches) {
        ++n;
        list.append(QJsonObject{
            {"params", patch.toTslParams()},
            {"orderNumber", n},
            {"name", patch.name()},
            {"note", ""},
            {"category", ""},
        });
    }
    const QJsonObject root{
        {"device", "GT-1"},
        {"version", "1.0.0"},
        {"liveSetData", QJsonObject{{"name", liveSetName}, {"orderNumber", 1}}},
        {"patchList", list},
    };
    return QJsonDocument(root).toJson(QJsonDocument::Indented);
}

QList<Patch> Patch::fromTslFile(const QByteArray &data, QString *error) {
    QJsonParseError parseError;
    const QJsonDocument doc = QJsonDocument::fromJson(data, &parseError);
    QList<Patch> out;
    if (!doc.isObject()) {
        if (error)
            *error = parseError.errorString();
        return out;
    }
    const QJsonObject root = doc.object();
    if (root.value("device").toString() != "GT-1") {
        if (error)
            *error = QStringLiteral("not a GT-1 file");
        return out;
    }
    for (const auto &v : root.value("patchList").toArray())
        if (auto p = fromTslParams(v.toObject().value("params").toObject()))
            out.append(*p);
    if (out.isEmpty() && error)
        *error = QStringLiteral("no patches");
    return out;
}

} // namespace gt1
