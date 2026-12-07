#include "rtmidibackend.h"

#include <QMetaObject>
#include <QPointer>
#include <QRegularExpression>
#include <stdexcept>

#include "RtMidi.h"

namespace {

QString nameOf(const std::string &name) {
    return QString::fromStdString(name).trimmed();
}

} // namespace

// The listings add numbers to the names, and they differ between the input
// and the output of the same device, so ports are paired by name without them:
// ALSA appends client:port ("GT-1:GT-1 MIDI 1 24:0"), Windows (WinMM) appends
// the port's index ("GT-1 0" in, "GT-1 1" out, after the GS Wavetable Synth).
QString RtMidiBackend::pairKey(const QString &name) {
    static const QRegularExpression alsa(QStringLiteral("\\s+\\d+:\\d+$"));
    static const QRegularExpression index(QStringLiteral("\\s+\\d+$"));
    return QString(name).remove(alsa).remove(index);
}

namespace {

class RtMidiConnection : public MidiConnection {
public:
    RtMidiConnection(const MidiPortInfo &port) : m_port(port) {
        m_in = std::make_unique<RtMidiIn>(RtMidi::UNSPECIFIED, "gt1-editor");
        m_out = std::make_unique<RtMidiOut>(RtMidi::UNSPECIFIED, "gt1-editor");
        m_in->setErrorCallback(&RtMidiConnection::onError, this);
        m_out->setErrorCallback(&RtMidiConnection::onError, this);
        // SysEx is the whole point: do not ignore it (timing and active sensing stay ignored).
        m_in->ignoreTypes(false, true, true);
        m_in->setBufferSize(4096, 8);
        m_in->setCallback(&RtMidiConnection::onMessage, this);
        m_in->openPort(unsigned(port.inIndex), "gt1-editor in");
        m_out->openPort(unsigned(port.outIndex), "gt1-editor out");
        if (!m_in->isPortOpen() || !m_out->isPortOpen())
            throw std::runtime_error("Could not open the MIDI port");
    }

    ~RtMidiConnection() override {
        m_in->cancelCallback();
        m_in->closePort();
        m_out->closePort();
    }

    MidiPortInfo port() const override { return m_port; }

    void send(const QByteArray &message) override {
        m_out->sendMessage(reinterpret_cast<const unsigned char *>(message.constData()), size_t(message.size()));
    }

private:
    // RtMidi calls back on its own thread; hand the bytes to this object's thread.
    static void onMessage(double, std::vector<unsigned char> *bytes, void *self) {
        auto *conn = static_cast<RtMidiConnection *>(self);
        const QByteArray message(reinterpret_cast<const char *>(bytes->data()), qsizetype(bytes->size()));
        QPointer<RtMidiConnection> guard(conn);
        QMetaObject::invokeMethod(conn, [guard, message] {
            if (guard)
                emit guard->messageReceived(message);
        }, Qt::QueuedConnection);
    }

    static void onError(RtMidiError::Type type, const std::string &text, void *self) {
        if (type == RtMidiError::WARNING || type == RtMidiError::DEBUG_WARNING)
            return;
        auto *conn = static_cast<RtMidiConnection *>(self);
        const QString error = QString::fromStdString(text);
        QPointer<RtMidiConnection> guard(conn);
        QMetaObject::invokeMethod(conn, [guard, error] {
            if (guard)
                emit guard->errorOccurred(error);
        }, Qt::QueuedConnection);
    }

    MidiPortInfo m_port;
    std::unique_ptr<RtMidiIn> m_in;
    std::unique_ptr<RtMidiOut> m_out;
};

} // namespace

RtMidiBackend::RtMidiBackend() {
    try {
        m_probeIn = std::make_unique<RtMidiIn>(RtMidi::UNSPECIFIED, "gt1-editor probe");
        m_probeOut = std::make_unique<RtMidiOut>(RtMidi::UNSPECIFIED, "gt1-editor probe");
    } catch (const RtMidiError &) {
        // No MIDI subsystem: listPorts() returns nothing and the window says so.
    }
}

RtMidiBackend::~RtMidiBackend() = default;

QList<MidiPortInfo> RtMidiBackend::listPorts() {
    QList<MidiPortInfo> ports;
    if (!m_probeIn || !m_probeOut)
        return ports;
    try {
        const unsigned outs = m_probeOut->getPortCount();
        QList<QString> outNames;
        for (unsigned i = 0; i < outs; ++i)
            outNames.append(nameOf(m_probeOut->getPortName(i)));
        const unsigned ins = m_probeIn->getPortCount();
        for (unsigned i = 0; i < ins; ++i) {
            const QString name = nameOf(m_probeIn->getPortName(i));
            for (int o = 0; o < outNames.size(); ++o)
                if (pairKey(outNames[o]) == pairKey(name)) {
                    ports.append({name, int(i), o});
                    break;
                }
        }
    } catch (const RtMidiError &) {
        ports.clear();
    }
    return ports;
}

std::unique_ptr<MidiConnection> RtMidiBackend::open(const MidiPortInfo &port) {
    try {
        return std::make_unique<RtMidiConnection>(port);
    } catch (const RtMidiError &e) {
        throw std::runtime_error(e.getMessage());
    }
}
