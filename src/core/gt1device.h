#pragma once

#include <QElapsedTimer>
#include <QObject>
#include <QTimer>
#include <deque>
#include <functional>
#include <optional>
#include <memory>

#include "midilogmodel.h"
#include "midiport.h"
#include "gt1protocol.h"
#include "rolandsysex.h"

// Finds the GT-1, connects, identifies it, keeps the current patch name in sync
// and reads the user patch names. The only DT1 it ever sends come from
// writeUserPatch(), which the app calls after a backup and the owner's OK.
class Gt1Device : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString state READ state NOTIFY changed)
    Q_PROPERTY(QString portName READ portName NOTIFY changed)
    Q_PROPERTY(QString patchName READ patchName NOTIFY changed)
    Q_PROPERTY(QString patchAddress READ patchAddress CONSTANT)
    // Slot playing now: "U22", "P05", or "" while unknown.
    Q_PROPERTY(QString patchSlot READ patchSlot NOTIFY changed)
    Q_PROPERTY(QString modelId READ modelId CONSTANT)
    Q_PROPERTY(QString deviceId READ deviceId NOTIFY changed)
    Q_PROPERTY(QString family READ family NOTIFY changed)
    Q_PROPERTY(QString firmware READ firmware NOTIFY changed)
    Q_PROPERTY(QString error READ error NOTIFY changed)
    Q_PROPERTY(MidiLogModel *log READ log CONSTANT)
    Q_PROPERTY(QStringList userNames READ userNames NOTIFY userNamesChanged)

public:
    struct Timing {
        int scanMs = 2000;
        int pollMs = 1000;
        int timeoutMs = 1000;
        int settleMs = 60;
        int gapMs = 50;          // after each message (gt1::MessageGapMs)
        int writeSettleMs = 1000; // after patch_write, before reading back
    };

    explicit Gt1Device(MidiBackend *backend, QObject *parent = nullptr);
    Gt1Device(MidiBackend *backend, Timing timing, QObject *parent = nullptr);
    ~Gt1Device() override;

    void start();

    QString state() const { return m_state; }
    QString portName() const { return m_connection ? m_connection->port().name : QString(); }
    QString patchName() const { return m_patchName; }
    QString patchAddress() const;
    QString modelId() const;
    QString deviceId() const { return m_deviceId; }
    QString family() const { return m_family; }
    QString firmware() const { return m_firmware; }
    QString error() const { return m_error; }
    MidiLogModel *log() { return &m_log; }
    QStringList userNames() const { return m_userNames; }
    bool userNamesComplete() const { return m_userNamesRead == gt1::UserPatchCount && !m_userNames.isEmpty(); }

    Q_INVOKABLE void reconnect();
    Q_INVOKABLE void refreshPatch();

    // RQ1 plus reassembly of one or more DT1 replies covering [address, address + size).
    void readData(const roland::Address &address, int size, bool background,
                  std::function<void(bool ok, const QByteArray &data)> done);
    // A whole patch (gt1::PatchSize bytes) from 60 00 00 00 or 10 nn 00 00.
    void readPatch(const roland::Address &base, bool background,
                   std::function<void(bool ok, const QByteArray &memory)> done);
    // Rereads the 99 user patch names (U01-U99).
    Q_INVOKABLE void readUserNames();
    struct WriteResult {
        bool ok = false;
        QString error;
        // Offsets the unit did not take as sent (it kept or changed the value).
        QList<int> adjusted;
    };
    // Sends memory to the edit buffer and reads it back to see what the unit
    // accepted, stores it in user patch index (0 = U01) with patch_write, then
    // reads the slot and compares it with what was accepted. Editor mode is on
    // only for the duration. The caller makes the backup and asks the owner.
    void writeUserPatch(int index, const QByteArray &memory, std::function<void(const WriteResult &)> done);
    // Switches the unit to user patch index (0 = U01): editor mode on, the
    // patch number written, then read back with the patch name to check the
    // unit is on that slot. Stores nothing.
    void selectUserPatch(int index, std::function<void(bool ok, const QString &error)> done);
    // 0-98 = U01-U99, 99-197 = P01-P99, -1 unknown.
    int patchNumber() const { return m_patchNumber; }
    QString patchSlot() const;
    bool isConnected() const { return m_connection && m_state == QLatin1String("connected"); }

signals:
    void changed();
    void userNamesChanged();
    // The patch on the unit was switched (a Program Change, the patch number
    // in editor mode, or a new name seen while polling). Not while writing.
    void patchSelected();

private:
    struct Request {
        QByteArray message;
        // Returns true once the request is complete.
        std::function<bool(const QByteArray &reply)> match;
        std::function<void(bool ok)> done;
        bool background = false;
    };

    void scan();
    void connectTo(const MidiPortInfo &port);
    void disconnectPort();
    void fail(const QString &error);
    void setState(const QString &state);
    void readPatchName(bool background);
    void readPatchNumber();
    void editorModeOn();
    void editorModeOff();
    void enqueue(Request request);
    void sendDT1(const roland::Address &address, const QByteArray &data);
    void readUserName(int index, int generation);
    void readPatchPart(const roland::Address &base, bool background, size_t part,
                       std::shared_ptr<QByteArray> memory, int generation,
                       std::function<void(bool ok, const QByteArray &memory)> done);
    void pump();
    void finishCurrent(bool ok);
    void onMessage(const QByteArray &message);

    MidiBackend *m_backend;
    Timing m_timing;
    std::unique_ptr<MidiConnection> m_connection;
    MidiLogModel m_log;
    QTimer m_scanTimer, m_pollTimer, m_timeoutTimer, m_gapTimer;
    std::deque<Request> m_queue;
    std::optional<Request> m_current;
    bool m_connecting = false;
    int m_generation = 0;

    QString m_state = QStringLiteral("searching");
    QString m_patchName, m_deviceId, m_family, m_firmware, m_error;
    QStringList m_userNames;
    int m_userNamesRead = 0;
    bool m_selectPending = false; // a switch was announced; the next name read reports it
    QElapsedTimer m_pollReported; // running: the name poll reported a switch not announced yet
    bool m_writing = false;       // writeUserPatch uses the edit buffer
    int m_patchNumber = -1;       // see patchNumber()
    bool m_selecting = false;     // selectUserPatch: its own switch is not the player's
    bool m_pollPending = false;   // a background name read is queued
    int m_editorUsers = 0;        // operations using editor mode now
    bool m_numberPending = false; // a patch number read is queued
    int m_numberTries = 0;        // number reads with no answer since the last change
    int m_numberEpoch = 0;        // bumped by selectUserPatch: older reads are stale
};
