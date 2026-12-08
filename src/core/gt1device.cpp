#include "gt1device.h"

#include <stdexcept>

#include "gt1protocol.h"

using namespace roland;

Gt1Device::Gt1Device(MidiBackend *backend, QObject *parent) : Gt1Device(backend, Timing{}, parent) {}

Gt1Device::Gt1Device(MidiBackend *backend, Timing timing, QObject *parent)
    : QObject(parent), m_backend(backend), m_timing(timing) {
    m_scanTimer.setInterval(m_timing.scanMs);
    connect(&m_scanTimer, &QTimer::timeout, this, &Gt1Device::scan);
    m_pollTimer.setInterval(m_timing.pollMs);
    connect(&m_pollTimer, &QTimer::timeout, this, [this] { readPatchName(true); });
    m_timeoutTimer.setSingleShot(true);
    m_timeoutTimer.setInterval(m_timing.timeoutMs);
    connect(&m_timeoutTimer, &QTimer::timeout, this, [this] { finishCurrent(false); });
    m_gapTimer.setSingleShot(true);
    m_gapTimer.setInterval(m_timing.gapMs);
    connect(&m_gapTimer, &QTimer::timeout, this, &Gt1Device::pump);
}

Gt1Device::~Gt1Device() = default;

QString Gt1Device::patchAddress() const { return toHex(gt1::TempPatchName); }
QString Gt1Device::modelId() const { return toHex(gt1::ModelId); }

void Gt1Device::start() {
    scan();
    m_scanTimer.start();
}

void Gt1Device::setState(const QString &state) {
    m_state = state;
    emit changed();
}

void Gt1Device::scan() {
    const auto ports = m_backend->listPorts();
    std::optional<MidiPortInfo> found;
    for (const auto &p : ports)
        if (p.name.contains(gt1::PortNameHint)) {
            found = p;
            break;
        }
    if (m_connection) {
        if (found && found->name == m_connection->port().name)
            return;
        disconnectPort();
    }
    if (found && !m_connecting)
        connectTo(*found);
    else if (!found && m_state != QLatin1String("searching")) {
        m_patchName.clear();
        m_deviceId.clear();
        m_family.clear();
        m_firmware.clear();
        m_error.clear();
        setState(QStringLiteral("searching"));
    }
}

void Gt1Device::connectTo(const MidiPortInfo &port) {
    m_connecting = true;
    m_error.clear();
    setState(QStringLiteral("connecting"));
    try {
        m_connection = m_backend->open(port);
    } catch (const std::exception &e) {
        m_connecting = false;
        fail(QString::fromUtf8(e.what()));
        return;
    }
    connect(m_connection.get(), &MidiConnection::messageReceived, this, &Gt1Device::onMessage);
    connect(m_connection.get(), &MidiConnection::errorOccurred, this, &Gt1Device::fail);

    // Give the input a moment before the first request so no reply is missed.
    const int generation = ++m_generation;
    QTimer::singleShot(m_timing.settleMs, this, [this, generation] {
        if (generation != m_generation || !m_connection)
            return;
        auto reply = std::make_shared<QByteArray>();
        enqueue({identityRequest(),
                 [reply](const QByteArray &m) {
                     if (!parseIdentityReply(m))
                         return false;
                     *reply = m;
                     return true;
                 },
                 [this, reply, generation](bool ok) {
                     if (generation != m_generation)
                         return;
                     m_connecting = false;
                     if (!ok) {
                         fail(tr("The GT-1 did not answer"));
                         return;
                     }
                     const auto id = parseIdentityReply(*reply);
                     m_deviceId = toHex(QByteArray(1, char(id->deviceId)));
                     m_family = toHex(id->family);
                     m_firmware = toHex(id->version);
                     setState(QStringLiteral("connected"));
                     readPatchName(false);
                     readUserNames();
                     m_pollTimer.start();
                 },
                 false});
    });
}

void Gt1Device::disconnectPort() {
    ++m_generation;
    m_writing = false;
    m_selecting = false;
    m_pollPending = false;
    m_numberPending = false;
    m_numberTries = 0;
    m_editorUsers = 0;
    m_selectPending = false;
    m_patchNumber = -1;
    m_pollTimer.stop();
    m_timeoutTimer.stop();
    m_gapTimer.stop();
    m_queue.clear();
    m_current.reset();
    m_connecting = false;
    m_connection.reset();
    m_userNamesRead = 0;
    if (!m_userNames.isEmpty()) {
        m_userNames.clear();
        emit userNamesChanged();
    }
}

void Gt1Device::fail(const QString &error) {
    disconnectPort();
    m_error = error;
    setState(QStringLiteral("error"));
    // The next scan retries.
}

void Gt1Device::reconnect() {
    disconnectPort();
    m_error.clear();
    setState(QStringLiteral("searching"));
    scan();
}

void Gt1Device::refreshPatch() {
    readPatchName(false);
}

void Gt1Device::readPatchName(bool background) {
    if (!m_connection || m_state != QLatin1String("connected"))
        return;
    // A poll waits for the request in progress only, not for long work such as
    // the 99 names read at start, so a switch on the unit shows up within a
    // second. Skipped while another poll is still waiting (they never pile
    // up) and while writing or switching, which use the edit buffer.
    if (background) {
        if (m_pollPending || m_writing || m_selecting)
            return;
        m_pollPending = true;
    }
    readData(gt1::TempPatchName, gt1::PatchNameSize, background, [this, background](bool ok, const QByteArray &data) {
        if (background)
            m_pollPending = false;
        if (!ok)
            return;
        const QString name = ascii(data).trimmed();
        const bool renamed = name != m_patchName;
        if (renamed) {
            m_patchName = name;
            emit changed();
        }
        // The name poll can notice a switch before its announcement (Program
        // Change, patch number) is handled: that is one switch, reported once.
        const bool announced = m_selectPending;
        m_selectPending = false;
        const bool sameSwitch = announced && !renamed && m_pollReported.isValid()
                                && m_pollReported.elapsed() < qMax(2 * m_timing.pollMs, 500);
        const bool selected = (announced && !sameSwitch) || (background && renamed);
        if (background && renamed && !announced)
            m_pollReported.start();
        else if (announced)
            m_pollReported.invalidate();
        if (selected || renamed)
            m_numberTries = 0;
        // Also when an earlier read got no answer, a few times.
        if ((selected || renamed || (m_patchNumber < 0 && m_numberTries < 3)) && !m_writing && !m_selecting)
            readPatchNumber();
        if (selected && !m_writing && !m_selecting)
            emit patchSelected();
    });
}

void Gt1Device::readData(const Address &address, int size, bool background,
                         std::function<void(bool, const QByteArray &)> done) {
    const int start = addressToInt(address);
    auto buffer = std::make_shared<QByteArray>(size, '\0');
    auto received = std::make_shared<int>(0);
    enqueue({encodeRQ1(gt1::target(), address, size),
             [=](const QByteArray &m) {
                 const auto r = parse(m, gt1::ModelId);
                 if (!r || r->command != CmdDT1 || !r->checksumOk)
                     return false;
                 const int offset = addressToInt(r->address) - start;
                 if (offset < 0 || offset >= size)
                     return false;
                 for (int i = 0; i < r->payload.size() && offset + i < size; ++i)
                     (*buffer)[offset + i] = r->payload[i];
                 *received += int(r->payload.size());
                 return *received >= size;
             },
             [=](bool ok) { done(ok, *buffer); },
             background});
}

void Gt1Device::readPatch(const Address &base, bool background,
                          std::function<void(bool, const QByteArray &)> done) {
    readPatchPart(base, background, 0, std::make_shared<QByteArray>(gt1::PatchSize, '\0'), m_generation,
                  std::move(done));
}

void Gt1Device::readPatchPart(const Address &base, bool background, size_t part,
                              std::shared_ptr<QByteArray> memory, int generation,
                              std::function<void(bool, const QByteArray &)> done) {
    if (part == gt1::PatchReads.size()) {
        done(true, *memory);
        return;
    }
    const auto [offset, size] = gt1::PatchReads[part];
    readData(addressAdd(base, offset), size, background,
             [=, this](bool ok, const QByteArray &data) {
                 if (!ok || generation != m_generation) {
                     done(false, {});
                     return;
                 }
                 memory->replace(offset, data.size(), data);
                 readPatchPart(base, background, part + 1, memory, generation, done);
             });
}

void Gt1Device::readUserNames() {
    if (!isConnected())
        return;
    m_userNames = QStringList(gt1::UserPatchCount, QString());
    m_userNamesRead = 0;
    emit userNamesChanged();
    readUserName(0, m_generation);
}

// One at a time, so other requests can go in between, and stop at the first
// slot that does not answer.
void Gt1Device::readUserName(int index, int generation) {
    if (index >= gt1::UserPatchCount || generation != m_generation)
        return;
    readData(gt1::userPatch(index), gt1::PatchNameSize, true, [this, index, generation](bool ok, const QByteArray &data) {
        if (!ok || generation != m_generation || index >= m_userNames.size())
            return;
        m_userNames[index] = ascii(data).trimmed();
        m_userNamesRead = index + 1;
        emit userNamesChanged();
        readUserName(index + 1, generation);
    });
}

void Gt1Device::sendDT1(const Address &address, const QByteArray &data) {
    enqueue({encodeDT1(gt1::target(), address, data), nullptr, [](bool) {}, false});
}

QString Gt1Device::patchSlot() const {
    if (m_patchNumber < 0 || m_patchNumber >= 2 * gt1::UserPatchCount)
        return {};
    const bool user = m_patchNumber < gt1::UserPatchCount;
    // The letter as a QString: Qt 6.8 formats a char16_t argument as a number.
    const QString letter = user ? QStringLiteral("U") : QStringLiteral("P");
    return letter + QStringLiteral("%1").arg(m_patchNumber % gt1::UserPatchCount + 1, 2, 10, QChar('0'));
}

// Editor mode is shared: writing, switching patch and reading the patch
// number each ask for it and give it back. It goes on with the first and off
// when the last is done, so one never turns it off under another.
void Gt1Device::editorModeOn() {
    if (m_editorUsers++ == 0)
        sendDT1(gt1::EditorMode, QByteArray(1, '\x01'));
}

void Gt1Device::editorModeOff() {
    if (m_editorUsers > 0 && --m_editorUsers == 0)
        sendDT1(gt1::EditorMode, QByteArray(1, '\0'));
}

// The unit answers the patch number only in editor mode (tried on the real
// GT-1), so editor mode is on just for this read.
void Gt1Device::readPatchNumber() {
    if (!isConnected() || m_writing || m_selecting || m_numberPending)
        return;
    const int generation = m_generation;
    const int epoch = m_numberEpoch;
    m_numberPending = true;
    editorModeOn();
    readData(gt1::CurrentPatchNumber, 2, false, [this, generation, epoch](bool ok, const QByteArray &data) {
        if (generation != m_generation)
            return;
        m_numberPending = false;
        editorModeOff();
        // A switch made by the editor since this read began already set it.
        if (epoch != m_numberEpoch)
            return;
        const int number = ok && data.size() == 2 ? quint8(data[0]) * 128 + quint8(data[1]) : -1;
        if (number >= 0)
            m_numberTries = 0;
        else
            ++m_numberTries;
        if (number != m_patchNumber) {
            m_patchNumber = number;
            emit changed();
        }
    });
}

void Gt1Device::selectUserPatch(int index, std::function<void(bool, const QString &)> done) {
    if (!isConnected()) {
        done(false, tr("The GT-1 is not connected"));
        return;
    }
    if (index < 0 || index >= gt1::UserPatchCount) {
        done(false, tr("Invalid patch or slot"));
        return;
    }
    const int generation = m_generation;
    const QString slot = QStringLiteral("U%1").arg(index + 1, 2, 10, QChar('0'));
    m_selecting = true;
    ++m_numberEpoch;
    auto finish = [this, generation, done](bool ok, const QString &error) {
        if (generation == m_generation) {
            editorModeOff();
            m_selecting = false;
        }
        done(ok, error);
    };

    editorModeOn();
    QByteArray number(2, '\0');
    number[0] = char(index >> 7);
    number[1] = char(index & 0x7f);
    sendDT1(gt1::CurrentPatchNumber, number);
    readData(gt1::CurrentPatchNumber, 2, false, [=, this](bool ok, const QByteArray &data) {
        if (generation != m_generation)
            return done(false, tr("The GT-1 was disconnected"));
        const int now = ok && data.size() == 2 ? quint8(data[0]) * 128 + quint8(data[1]) : -1;
        if (now != index)
            return finish(false, tr("The GT-1 did not switch to %1").arg(slot));
        readData(gt1::TempPatchName, gt1::PatchNameSize, false, [=, this](bool ok, const QByteArray &name) {
            if (generation != m_generation)
                return done(false, tr("The GT-1 was disconnected"));
            if (!ok)
                return finish(false, tr("The GT-1 did not switch to %1").arg(slot));
            const QString playing = ascii(name).trimmed();
            if (playing != m_patchName) {
                m_patchName = playing;
                emit changed();
            }
            // The name in the slot list is the stored one: they must match.
            if (index < m_userNames.size() && !m_userNames[index].isEmpty() && m_userNames[index] != playing)
                return finish(false, tr("The GT-1 is playing \"%1\", not %2").arg(playing, slot));
            if (m_patchNumber != index) {
                m_patchNumber = index;
                emit changed();
            }
            finish(true, {});
        });
    });
}

void Gt1Device::writeUserPatch(int index, const QByteArray &memory, std::function<void(const WriteResult &)> done) {
    // The edit buffer changes while writing: that is not the user switching patch.
    m_writing = true;
    done = [this, report = std::move(done)](const WriteResult &result) {
        m_writing = false;
        report(result);
    };
    const auto fail = [done](const QString &error, QList<int> adjusted = {}) {
        done({false, error, std::move(adjusted)});
    };
    if (!isConnected()) {
        fail(tr("The GT-1 is not connected"));
        return;
    }
    if (index < 0 || index >= gt1::UserPatchCount || memory.size() != gt1::PatchSize) {
        fail(tr("Invalid patch or slot"));
        return;
    }
    const int generation = m_generation;
    const QString slot = QStringLiteral("U%1").arg(index + 1, 2, 10, QChar('0'));
    const auto lost = [=, this] {
        if (generation == m_generation)
            return false;
        fail(tr("The GT-1 was disconnected while writing"));
        return true;
    };

    // 1. The patch into the edit buffer; nothing is stored yet.
    editorModeOn();
    for (const auto &[offset, size] : gt1::PatchWrites)
        sendDT1(addressAdd(gt1::TempPatch, offset), memory.mid(offset, size));

    // 2. Read the edit buffer back: what the unit accepted. It can refuse values.
    readPatch(gt1::TempPatch, false, [=, this](bool ok, const QByteArray &accepted) {
        if (lost())
            return;
        if (!ok) {
            editorModeOff();
            fail(tr("Could not read back what the GT-1 accepted; nothing was stored"));
            return;
        }
        QList<int> adjusted;
        for (const auto &[offset, size] : gt1::PatchWrites)
            for (int i = offset; i < offset + size; ++i)
                if (accepted[i] != memory[i])
                    adjusted << i;

        // 3. Store it, give the unit time, read the slot and compare with step 2.
        sendDT1(gt1::PatchWrite, QByteArray() + char(index >> 7) + char(index & 0x7f));
        enqueue({QByteArray(), nullptr, [=, this](bool) {
            QTimer::singleShot(m_timing.writeSettleMs, this, [=, this] {
                if (lost())
                    return;
                readPatch(gt1::userPatch(index), false, [=, this](bool ok, const QByteArray &stored) {
                    if (lost())
                        return;
                    editorModeOff();
                    if (!ok) {
                        fail(tr("Could not read %1 back to check it").arg(slot), adjusted);
                        return;
                    }
                    for (const auto &[offset, size] : gt1::PatchWrites)
                        for (int i = offset; i < offset + size; ++i)
                            if (stored[i] != accepted[i] && !gt1::VolatileOffsets.contains(i)) {
                                fail(tr("%1 does not match what the GT-1 accepted").arg(slot), adjusted);
                                return;
                            }
                    if (index < m_userNames.size()) {
                        m_userNames[index] = ascii(stored.left(gt1::PatchNameSize)).trimmed();
                        emit userNamesChanged();
                    }
                    readPatchName(false);
                    done({true, {}, adjusted});
                });
            });
        }, false});
    });
}

// One request in flight at a time, with a gap after each: the pedal does not
// like bursts. A request without match expects no reply (DT1); one without a
// message only marks a point in the queue.
void Gt1Device::enqueue(Request request) {
    m_queue.push_back(std::move(request));
    pump();
}

void Gt1Device::pump() {
    if (m_current || m_queue.empty() || !m_connection || m_gapTimer.isActive())
        return;
    m_current = std::move(m_queue.front());
    m_queue.pop_front();
    if (m_current->message.isEmpty()) {
        auto done = std::move(m_current->done);
        m_current.reset();
        done(true);
        pump();
        return;
    }
    m_log.add(true, m_current->message, m_current->background);
    m_connection->send(m_current->message);
    if (!m_current->match)
        finishCurrent(true);
    else
        m_timeoutTimer.start();
}

void Gt1Device::finishCurrent(bool ok) {
    if (!m_current)
        return;
    m_timeoutTimer.stop();
    auto done = std::move(m_current->done);
    m_current.reset();
    done(ok);
    if (m_timing.gapMs > 0)
        m_gapTimer.start();
    else
        pump();
}

void Gt1Device::onMessage(const QByteArray &message) {
    const bool matched = m_current && m_current->match(message);
    // A partial reply to the current request also belongs to it.
    const bool related = matched || (m_current && parse(message, gt1::ModelId).has_value());
    m_log.add(false, message, related && m_current && m_current->background);
    if (matched) {
        finishCurrent(true);
        return;
    }
    // A Program Change, or the patch number the unit sends in editor mode,
    // means the patch changed: read the name now.
    if (!message.isEmpty() && (quint8(message[0]) & 0xf0) == 0xc0) {
        m_selectPending = !m_writing && !m_selecting;
        readPatchName(false);
        return;
    }
    if (const auto m = parse(message, gt1::ModelId); m && m->command == CmdDT1 && m->address == gt1::CurrentPatchNumber) {
        // It is also the late answer to a number read that timed out: only a
        // number other than the one known is a switch. With none known yet,
        // keep it; the name poll notices a real switch within a second.
        const int number = m->payload.size() == 2 ? quint8(m->payload[0]) * 128 + quint8(m->payload[1]) : -1;
        if (number < 0 || number == m_patchNumber)
            return;
        const bool known = m_patchNumber >= 0;
        m_patchNumber = number;
        emit changed();
        if (!known)
            return;
        m_selectPending = !m_writing && !m_selecting;
        readPatchName(false);
    }
}
