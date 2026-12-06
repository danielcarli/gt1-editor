#include "midilogmodel.h"

#include "midisummary.h"
#include "rolandsysex.h"

int MidiLogModel::rowCount(const QModelIndex &parent) const {
    return parent.isValid() ? 0 : int(m_visible.size());
}

QVariant MidiLogModel::data(const QModelIndex &index, int role) const {
    if (!index.isValid() || index.row() >= m_visible.size())
        return {};
    const Entry &e = m_visible[index.row()];
    switch (role) {
    case TimeRole: return e.at.toString(QStringLiteral("HH:mm:ss.zzz"));
    case OutgoingRole: return e.outgoing;
    case SummaryRole: return e.summary;
    case HexRole: return e.hex;
    case BackgroundRole: return e.background;
    default: return {};
    }
}

QHash<int, QByteArray> MidiLogModel::roleNames() const {
    return {{TimeRole, "time"}, {OutgoingRole, "outgoing"}, {SummaryRole, "summary"}, {HexRole, "hex"}, {BackgroundRole, "background"}};
}

void MidiLogModel::add(bool outgoing, const QByteArray &message, bool background) {
    Entry e{QDateTime::currentDateTime(), outgoing, summarizeMidi(message), roland::toHex(message), background};
    m_all.append(e);
    if (m_all.size() > Limit)
        m_all.removeFirst();
    if (!background || m_showBackground) {
        if (m_visible.size() >= Limit) {
            beginRemoveRows({}, 0, 0);
            m_visible.removeFirst();
            endRemoveRows();
        }
        beginInsertRows({}, int(m_visible.size()), int(m_visible.size()));
        m_visible.append(e);
        endInsertRows();
        emit countChanged();
    }
}

void MidiLogModel::clear() {
    beginResetModel();
    m_all.clear();
    m_visible.clear();
    endResetModel();
    emit countChanged();
}

void MidiLogModel::setShowBackground(bool show) {
    if (show == m_showBackground)
        return;
    m_showBackground = show;
    rebuild();
    emit showBackgroundChanged();
}

void MidiLogModel::rebuild() {
    beginResetModel();
    m_visible.clear();
    for (const Entry &e : m_all)
        if (!e.background || m_showBackground)
            m_visible.append(e);
    endResetModel();
    emit countChanged();
}
