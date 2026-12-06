#pragma once

#include <QTimer>
#include <functional>

#include "core/midiport.h"

// In-memory MIDI port that answers through a handler, so the protocol can be
// tested without the pedal. Replies arrive asynchronously, like the real ones.
class FakeMidiBackend : public MidiBackend {
public:
    using Responder = std::function<QList<QByteArray>(const QByteArray &)>;
    explicit FakeMidiBackend(Responder responder) : m_responder(std::move(responder)) {}

    QList<MidiPortInfo> ports{{"GT-1:GT-1 MIDI 1 24:0", 1, 1}};
    QList<QByteArray> sent;

    QList<MidiPortInfo> listPorts() override { return ports; }

    std::unique_ptr<MidiConnection> open(const MidiPortInfo &port) override {
        auto connection = std::make_unique<Connection>(this, port);
        m_open = connection.get();
        return connection;
    }

    // A message the unit sends on its own (a Program Change, for example).
    void push(const QByteArray &message) {
        if (m_open)
            QTimer::singleShot(1, m_open, [c = m_open, message] { emit c->messageReceived(message); });
    }

private:
    class Connection : public MidiConnection {
    public:
        Connection(FakeMidiBackend *backend, MidiPortInfo port) : m_backend(backend), m_port(std::move(port)) {}
        ~Connection() override {
            if (m_backend->m_open == this)
                m_backend->m_open = nullptr;
        }
        MidiPortInfo port() const override { return m_port; }
        void send(const QByteArray &message) override {
            m_backend->sent.append(message);
            for (const QByteArray &reply : m_backend->m_responder(message))
                QTimer::singleShot(1, this, [this, reply] { emit messageReceived(reply); });
        }

    private:
        FakeMidiBackend *m_backend;
        MidiPortInfo m_port;
    };

    Responder m_responder;
    Connection *m_open = nullptr;
};
