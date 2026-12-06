// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <QObject>
#include <QUrl>
#include <QVariantList>
#include <functional>

class Gt1Device;
class PatchModel;

// The user patches on the GT-1 (U01-U99), for QML: their names, opening one in
// the editor, and storing the edited patch into one.
//
// Storing always backs up the slot first (.tsl to open in the editor, plus the
// raw memory) and only runs after the owner confirmed in the UI. Preset
// patches (P01-P99) are never written.
class PedalSlots : public QObject {
    Q_OBJECT
    // [{index, label: "U01", name}]
    Q_PROPERTY(QVariantList userSlots READ userSlots NOTIFY slotsChanged)
    Q_PROPERTY(bool available READ available NOTIFY slotsChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY statusChanged)
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)
    Q_PROPERTY(bool failed READ failed NOTIFY statusChanged)
    Q_PROPERTY(QString lastBackup READ lastBackup NOTIFY statusChanged)
    Q_PROPERTY(QString backupFolder READ backupFolder CONSTANT)
    Q_PROPERTY(QUrl backupFolderUrl READ backupFolderUrl CONSTANT)
    // Parameters the GT-1 did not take as sent in the last write (readable names).
    Q_PROPERTY(QStringList adjusted READ adjusted NOTIFY statusChanged)

public:
    PedalSlots(Gt1Device *device, PatchModel *patch, QObject *parent = nullptr);

    QVariantList userSlots() const;
    bool available() const;
    bool busy() const { return m_busy; }
    QString status() const { return m_status; }
    bool failed() const { return m_failed; }
    QString lastBackup() const { return m_lastBackup; }
    QString backupFolder() const;
    QUrl backupFolderUrl() const { return QUrl::fromLocalFile(backupFolder()); }
    QStringList adjusted() const { return m_adjusted; }

    Q_INVOKABLE QString label(int index) const;
    Q_INVOKABLE void open(int index);
    Q_INVOKABLE void write(int index);
    // A backup file (.bin, or the .tsl next to it): {ok, index, label, name, file, error}.
    Q_INVOKABLE QVariantMap inspectBackup(const QUrl &url) const;
    // Writes a backup back into the slot it came from, every byte as saved.
    // The slot is backed up again first.
    Q_INVOKABLE void restore(const QUrl &url);
    Q_INVOKABLE void refresh();

    // Where the backups go; tests point it at a temporary folder.
    void setBackupFolder(const QString &folder) { m_backupFolder = folder; }

signals:
    void slotsChanged();
    void statusChanged();
    // After a write: ok or not, with the slot it went to.
    void written(int index, bool ok);
    void opened(int index);

private:
    void setStatus(const QString &status, bool busy, bool failed = false);
    QString saveBackup(int index, const QByteArray &memory, QString *error);
    // Backs the slot up, then writes memoryFor(current slot bytes) into it.
    void store(int index, std::function<QByteArray(const QByteArray &current)> memoryFor);

    Gt1Device *m_device;
    PatchModel *m_patch;
    QString m_backupFolder;
    QString m_status, m_lastBackup;
    QStringList m_adjusted;
    bool m_busy = false;
    bool m_failed = false;
};
