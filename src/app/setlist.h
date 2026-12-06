// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <QObject>
#include <QStringList>

// The owner's set list: suggested presets (by id) in the order they go into
// the GT-1's user patches. At most 99, one per user slot (U01-U99). Kept in a
// JSON file between runs; writing to the unit is PedalSlots' job.
class SetList : public QObject {
    Q_OBJECT
    Q_PROPERTY(QStringList ids READ ids NOTIFY changed)
    Q_PROPERTY(int count READ count NOTIFY changed)
    Q_PROPERTY(int capacity READ capacity CONSTANT)
    // First user slot (0 = U01) the list is written to.
    Q_PROPERTY(int firstSlot READ firstSlot WRITE setFirstSlot NOTIFY changed)
    // How many fit from firstSlot to U99.
    Q_PROPERTY(int room READ room NOTIFY changed)

public:
    // file: where the list is kept; empty keeps it in memory only.
    explicit SetList(const QString &file = QString(), QObject *parent = nullptr);

    QStringList ids() const { return m_ids; }
    int count() const { return int(m_ids.size()); }
    int capacity() const;
    int firstSlot() const { return m_first; }
    void setFirstSlot(int index);
    int room() const { return capacity() - m_first; }

    Q_INVOKABLE bool contains(const QString &id) const { return m_ids.contains(id); }
    // False when the list is full or already holds the id.
    Q_INVOKABLE bool add(const QString &id);
    Q_INVOKABLE void remove(const QString &id);
    Q_INVOKABLE void toggle(const QString &id);
    Q_INVOKABLE void move(int from, int to);
    Q_INVOKABLE void clear();
    // Slot label for a position in the list: "U01"…
    Q_INVOKABLE QString slotLabel(int position) const;

    // Default file in the app data folder.
    static QString defaultFile();

signals:
    void changed();

private:
    void load();
    void save() const;

    QString m_file;
    QStringList m_ids;
    int m_first = 0;
};
