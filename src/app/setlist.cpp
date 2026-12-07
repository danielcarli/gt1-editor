// SPDX-License-Identifier: GPL-3.0-or-later
#include "setlist.h"

#include <algorithm>

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSaveFile>
#include <QStandardPaths>

#include "core/gt1patch.h"
#include "core/gt1protocol.h"

SetList::SetList(const QString &file, QObject *parent) : QObject(parent), m_file(file) {
    load();
}

QString SetList::defaultFile() {
    return QStandardPaths::writableLocation(QStandardPaths::AppDataLocation) + QStringLiteral("/setlist.json");
}

int SetList::capacity() const {
    return gt1::UserPatchCount;
}

void SetList::setFirstSlot(int index) {
    index = std::clamp(index, 0, capacity() - 1);
    if (index == m_first)
        return;
    m_first = index;
    // What no longer fits before U99 drops off the end.
    while (count() > room())
        m_ids.removeLast();
    save();
    emit changed();
}

bool SetList::add(const QString &id) {
    if (id.isEmpty() || isCustom(id) || m_ids.contains(id))
        return false;
    // Custom slots after the last preset are the unit's other patches: a new
    // song takes the first of them, the slot right after the songs.
    int tail = int(m_ids.size());
    while (tail > 0 && isCustom(m_ids.at(tail - 1)))
        --tail;
    if (tail < count())
        m_ids[tail] = id;
    else if (count() >= room())
        return false;
    else
        m_ids.append(id);
    save();
    emit changed();
    return true;
}

void SetList::remove(const QString &id) {
    if (m_ids.removeAll(id) == 0)
        return;
    save();
    emit changed();
}

bool SetList::addCustom(const QString &name) {
    if (count() >= room())
        return false;
    m_ids.append(QStringLiteral("custom:") + name.trimmed());
    save();
    emit changed();
    return true;
}

void SetList::removeAt(int position) {
    if (position < 0 || position >= count())
        return;
    m_ids.removeAt(position);
    save();
    emit changed();
}

int SetList::presetCount() const {
    return int(std::count_if(m_ids.cbegin(), m_ids.cend(), [](const QString &id) { return !isCustom(id); }));
}

namespace {
// Names compared the way the unit shows them: plain ASCII, no case, trimmed.
QString nameKey(const QString &name) {
    return gt1::Patch::toDisplayAscii(name).left(16).trimmed().toUpper();
}
} // namespace

int SetList::readFrom(const QStringList &slotNames, const QVariantList &presets) {
    QHash<QString, QString> byName;
    for (const QVariant &v : presets) {
        const QVariantMap p = v.toMap();
        const QString key = nameKey(p.value("patchName").toString());
        if (!key.isEmpty() && !byName.contains(key))
            byName.insert(key, p.value("id").toString());
    }
    QStringList ids;
    int matched = 0;
    for (const QString &name : slotNames) {
        if (ids.size() >= capacity())
            break;
        const QString id = byName.value(nameKey(name));
        // A preset is listed once; a second slot with it stays as it is.
        if (!id.isEmpty() && !ids.contains(id)) {
            ids.append(id);
            ++matched;
        } else {
            ids.append(QStringLiteral("custom:") + name.trimmed());
        }
    }
    m_first = 0;
    m_ids = ids;
    save();
    emit changed();
    return matched;
}

void SetList::toggle(const QString &id) {
    if (contains(id))
        remove(id);
    else
        add(id);
}

void SetList::move(int from, int to) {
    if (from < 0 || from >= count() || to < 0 || to >= count() || from == to)
        return;
    m_ids.move(from, to);
    save();
    emit changed();
}

void SetList::clear() {
    if (m_ids.isEmpty())
        return;
    m_ids.clear();
    save();
    emit changed();
}

QString SetList::slotLabel(int position) const {
    return QStringLiteral("U%1").arg(m_first + position + 1, 2, 10, QChar('0'));
}

void SetList::load() {
    if (m_file.isEmpty())
        return;
    QFile f(m_file);
    if (!f.open(QIODevice::ReadOnly))
        return;
    const QJsonObject o = QJsonDocument::fromJson(f.readAll()).object();
    m_first = std::clamp(o.value("firstSlot").toInt(), 0, capacity() - 1);
    for (const auto &v : o.value("ids").toArray()) {
        const QString id = v.toString();
        if (!id.isEmpty() && (isCustom(id) || !m_ids.contains(id)) && count() < room())
            m_ids.append(id);
    }
}

void SetList::save() const {
    if (m_file.isEmpty())
        return;
    QDir().mkpath(QFileInfo(m_file).path());
    QSaveFile f(m_file);
    if (!f.open(QIODevice::WriteOnly))
        return;
    f.write(QJsonDocument(QJsonObject{{"firstSlot", m_first}, {"ids", QJsonArray::fromStringList(m_ids)}}).toJson());
    f.commit();
}
