#pragma once

// Abstract MIDI access so the device logic can be tested without hardware.
// The RtMidi implementation lives in src/platform.

#include <QByteArray>
#include <QList>
#include <QObject>
#include <QString>
#include <memory>

struct MidiPortInfo {
    QString name;   // e.g. "GT-1:GT-1 MIDI 1 24:0" (ALSA), "GT-1" (Windows/macOS)
    int inIndex = -1;
    int outIndex = -1;
    bool operator==(const MidiPortInfo &) const = default;
};

class MidiConnection : public QObject {
    Q_OBJECT
public:
    using QObject::QObject;
    virtual MidiPortInfo port() const = 0;
    virtual void send(const QByteArray &message) = 0;

signals:
    // Always emitted on the thread the connection lives in.
    void messageReceived(const QByteArray &message);
    void errorOccurred(const QString &error);
};

class MidiBackend {
public:
    virtual ~MidiBackend() = default;
    // Ports that have both an input and an output with the same name.
    virtual QList<MidiPortInfo> listPorts() = 0;
    // Throws std::runtime_error when the port cannot be opened.
    virtual std::unique_ptr<MidiConnection> open(const MidiPortInfo &port) = 0;
};
