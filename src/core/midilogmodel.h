#pragma once

#include <QAbstractListModel>
#include <QByteArray>
#include <QDateTime>

// MIDI traffic for the monitor: the newest entries, capped.
class MidiLogModel : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(bool showBackground READ showBackground WRITE setShowBackground NOTIFY showBackgroundChanged)
    Q_PROPERTY(int count READ rowCount NOTIFY countChanged)

public:
    enum Role { TimeRole = Qt::UserRole + 1, OutgoingRole, SummaryRole, HexRole, BackgroundRole };

    struct Entry {
        QDateTime at;
        bool outgoing = false;
        QString summary;
        QString hex;
        bool background = false;
    };

    explicit MidiLogModel(QObject *parent = nullptr) : QAbstractListModel(parent) {}

    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    void add(bool outgoing, const QByteArray &message, bool background);
    Q_INVOKABLE void clear();

    bool showBackground() const { return m_showBackground; }
    void setShowBackground(bool show);

signals:
    void showBackgroundChanged();
    void countChanged();

private:
    void rebuild();

    static constexpr int Limit = 1000;
    QList<Entry> m_all;
    QList<Entry> m_visible;
    bool m_showBackground = false;
};
