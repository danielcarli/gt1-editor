// SPDX-License-Identifier: GPL-3.0-or-later
#include "userpresets.h"

#include <algorithm>

#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRandomGenerator>
#include <QSaveFile>
#include <QStandardPaths>

#include "app/patchmodel.h"
#include "core/gt1blocks.h"
#include "core/gt1params.h"

namespace {

QString now() {
    return QDateTime::currentDateTimeUtc().toString(Qt::ISODateWithMs);
}

QString cleanNotes(const QString &notes) {
    return notes.trimmed().left(UserPresets::MaxNotes);
}

// The blocks switched on, in chain order, like a suggested preset's chain:
// [{block, type, params: {id: display text}, summary: "Gain 35 · Bass 50…"}].
// The summary keeps the block's parameter order. Blocks that are always on
// (foot volume, accel FX) are left out, as in the suggestions.
QVariantList chainOf(const gt1::Patch &patch) {
    QVariantList chain;
    for (const QString &id : patch.visibleOrder()) {
        const gt1::BlockDef *def = gt1::BlockTable::instance().find(id);
        if (!def || def->onKey.isEmpty() || !patch.isOn(id))
            continue;
        const QString type = def->typeKey.isEmpty() ? QString() : patch.typeName(id);
        QVariantMap params;
        QStringList summary;
        for (const auto &ref : def->paramsFor(type))
            if (const gt1::Param *p = gt1::ParamTable::instance().find(ref.key)) {
                const QString text = p->format(patch.raw(ref.key));
                params.insert(ref.id, text);
                summary << ref.label + QLatin1Char(' ') + text;
            }
        chain.append(QVariantMap{{"block", id}, {"type", type}, {"params", params},
                                 {"summary", summary.join(QStringLiteral(" · "))}});
    }
    return chain;
}

} // namespace

UserPresets::UserPresets(PatchModel *patch, const QString &file, QObject *parent)
    : QObject(parent), m_patch(patch), m_file(file) {
    load();
    rebuild();
}

QString UserPresets::defaultFile() {
    return QStandardPaths::writableLocation(QStandardPaths::AppDataLocation) + QStringLiteral("/user-presets.json");
}

int UserPresets::indexOf(const QString &id) const {
    if (!isUserId(id))
        return -1;
    for (int i = 0; i < m_entries.size(); ++i)
        if (m_entries.at(i).toObject().value("id").toString() == id)
            return i;
    return -1;
}

QString UserPresets::newId() const {
    QString id;
    do
        id = QStringLiteral("user:%1").arg(QRandomGenerator::global()->generate(), 8, 16, QChar('0'));
    while (indexOf(id) >= 0);
    return id;
}

QString UserPresets::add(const gt1::Patch &patch, const QString &title, const QString &notes) {
    const QString id = append(patch, title, notes);
    commit();
    return id;
}

QString UserPresets::append(const gt1::Patch &patch, const QString &title, const QString &notes, const QString &saved) {
    const QString id = newId();
    const QString when = saved.isEmpty() ? now() : saved;
    const QString name = title.simplified().left(MaxTitle);
    m_entries.append(QJsonObject{
        {"id", id},
        {"title", name.isEmpty() ? patch.name().trimmed() : name},
        {"notes", cleanNotes(notes)},
        {"patchName", patch.name()},
        {"created", when},
        {"updated", when},
        {"tsl", patch.toTslParams()},
    });
    return id;
}

void UserPresets::setError(const QString &error) {
    if (m_error == error)
        return;
    m_error = error;
    emit errorChanged();
}

QStringList UserPresets::importFile(const QUrl &url) {
    QFile file(url.toLocalFile());
    if (!file.open(QIODevice::ReadOnly)) {
        setError(tr("Could not open %1").arg(url.fileName()));
        return {};
    }
    QString error;
    const auto patches = gt1::Patch::fromTslFile(file.readAll(), &error);
    if (patches.isEmpty()) {
        setError(tr("Not a GT-1 preset file (%1)").arg(error));
        return {};
    }
    const QString notes = tr("Imported from %1").arg(url.fileName());
    const QString fallback = QFileInfo(url.fileName()).completeBaseName();
    // One date for the whole file, so the list keeps the file's order.
    const QString when = now();
    QStringList ids;
    for (const gt1::Patch &patch : patches)
        ids << append(patch, patch.name().trimmed().isEmpty() ? fallback : QString(), notes, when);
    commit();
    setError({});
    return ids;
}

bool UserPresets::writeTsl(const QList<gt1::Patch> &patches, const QUrl &url) {
    QString path = url.toLocalFile();
    if (!path.endsWith(QLatin1String(".tsl"), Qt::CaseInsensitive))
        path += QLatin1String(".tsl");
    QSaveFile file(path);
    if (patches.isEmpty() || !file.open(QIODevice::WriteOnly)
        || file.write(gt1::Patch::toTslFile(patches, QFileInfo(path).completeBaseName())) < 0 || !file.commit()) {
        setError(tr("Could not save %1").arg(QFileInfo(path).fileName()));
        return false;
    }
    setError({});
    return true;
}

bool UserPresets::exportFile(const QString &id, const QUrl &url) {
    const int i = indexOf(id);
    const auto patch = i < 0 ? std::nullopt : gt1::Patch::fromTslParams(m_entries.at(i).toObject().value("tsl").toObject());
    if (!patch) {
        setError(tr("Could not save %1").arg(url.fileName()));
        return false;
    }
    return writeTsl({*patch}, url);
}

bool UserPresets::exportAll(const QUrl &url) {
    QList<gt1::Patch> patches;
    for (const QVariant &v : m_cache) // as listed: newest first
        if (const auto patch = gt1::Patch::fromTslParams(v.toMap().value("tsl").toJsonObject()))
            patches << *patch;
    return writeTsl(patches, url);
}

bool UserPresets::update(const QString &id, const gt1::Patch &patch, const QString &title, const QString &notes) {
    const int i = indexOf(id);
    if (i < 0)
        return false;
    QJsonObject o = m_entries.at(i).toObject();
    const QString name = title.simplified().left(MaxTitle);
    if (!name.isEmpty())
        o.insert("title", name);
    o.insert("notes", cleanNotes(notes));
    o.insert("patchName", patch.name());
    o.insert("updated", now());
    o.insert("tsl", patch.toTslParams());
    m_entries.replace(i, o);
    commit();
    return true;
}

QString UserPresets::saveCurrent(const QString &title, const QString &notes) {
    if (!m_patch)
        return {};
    const QString id = add(m_patch->patch(), title, notes);
    m_patch->savedAsUserPreset(id);
    return id;
}

bool UserPresets::updateFromCurrent(const QString &id, const QString &title, const QString &notes) {
    if (!m_patch || !update(id, m_patch->patch(), title, notes))
        return false;
    m_patch->savedAsUserPreset(id);
    return true;
}

bool UserPresets::rename(const QString &id, const QString &title, const QString &notes) {
    const int i = indexOf(id);
    const QString name = title.simplified().left(MaxTitle);
    if (i < 0 || name.isEmpty())
        return false;
    QJsonObject o = m_entries.at(i).toObject();
    o.insert("title", name);
    o.insert("notes", cleanNotes(notes));
    o.insert("updated", now());
    m_entries.replace(i, o);
    commit();
    return true;
}

bool UserPresets::remove(const QString &id) {
    const int i = indexOf(id);
    if (i < 0)
        return false;
    m_entries.removeAt(i);
    commit();
    if (m_patch)
        m_patch->userPresetRemoved(id);
    return true;
}

QVariantMap UserPresets::find(const QString &id) const {
    for (const QVariant &v : m_cache)
        if (v.toMap().value("id").toString() == id)
            return v.toMap();
    return {};
}

void UserPresets::commit() {
    rebuild();
    save();
    emit changed();
}

void UserPresets::rebuild() {
    QVariantList list;
    for (const auto &v : m_entries) {
        const QJsonObject o = v.toObject();
        QVariantMap m = o.toVariantMap();
        m.insert("user", true);
        // "song" lets lists made for the suggested presets show the name.
        m.insert("song", o.value("title").toString());
        const auto patch = gt1::Patch::fromTslParams(o.value("tsl").toObject());
        m.insert("chain", patch ? chainOf(*patch) : QVariantList());
        list.append(m);
    }
    // Newest first: the last saved or changed on top.
    std::stable_sort(list.begin(), list.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value("updated").toString() > b.toMap().value("updated").toString();
    });
    m_cache = list;
}

void UserPresets::load() {
    if (m_file.isEmpty())
        return;
    QFile f(m_file);
    if (!f.open(QIODevice::ReadOnly))
        return;
    for (const auto &v : QJsonDocument::fromJson(f.readAll()).object().value("presets").toArray()) {
        const QJsonObject o = v.toObject();
        const QString id = o.value("id").toString();
        if (isUserId(id) && o.value("tsl").isObject() && indexOf(id) < 0)
            m_entries.append(o);
    }
}

void UserPresets::save() const {
    if (m_file.isEmpty())
        return;
    QDir().mkpath(QFileInfo(m_file).path());
    QSaveFile f(m_file);
    if (!f.open(QIODevice::WriteOnly))
        return;
    f.write(QJsonDocument(QJsonObject{{"version", 1}, {"presets", m_entries}}).toJson());
    f.commit();
}
