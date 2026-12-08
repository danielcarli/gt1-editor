// SPDX-License-Identifier: GPL-3.0-or-later
#include "library.h"

#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>

static QJsonArray readArray(const QString &path, const char *field) {
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return {};
    return QJsonDocument::fromJson(file.readAll()).object().value(field).toArray();
}

Library::Library(QObject *parent)
    : QObject(parent),
      m_gear(readArray(QStringLiteral(":/data/gear.json"), "entries")),
      m_presets(readArray(QStringLiteral(":/data/presets.json"), "presets")) {
    rebuild();
}

void Library::setLanguage(const QString &language) {
    if (language == m_language)
        return;
    m_language = language;
    rebuild();
    emit changed();
}

// The entry's "text" object holds one object per language; pick the closest.
QVariantMap Library::localized(const QJsonObject &entry) const {
    QVariantMap out = entry.toVariantMap();
    const QJsonObject texts = entry.value("text").toObject();
    QJsonObject text = texts.value(m_language).toObject();
    if (text.isEmpty()) {
        const QString base = m_language.section('-', 0, 0);
        for (auto it = texts.begin(); it != texts.end() && text.isEmpty(); ++it)
            if (it.key().section('-', 0, 0) == base)
                text = it.value().toObject();
    }
    if (text.isEmpty())
        text = texts.value("en").toObject();
    out.remove("text");
    for (auto it = text.begin(); it != text.end(); ++it)
        out.insert(it.key(), it.value().toString());
    return out;
}

void Library::rebuild() {
    m_gearList.clear();
    for (const auto &v : m_gear)
        m_gearList.append(localized(v.toObject()));
    m_presetList.clear();
    for (const auto &v : m_presets)
        m_presetList.append(localized(v.toObject()));
}

QVariantMap Library::gearFor(const QString &blockId, const QString &typeName) const {
    const QString block = (blockId == "fx1" || blockId == "fx2") ? QStringLiteral("fx") : blockId;
    for (const auto &v : m_gear) {
        const QJsonObject o = v.toObject();
        if (o.value("block").toString() == block && o.value("type").toString().compare(typeName, Qt::CaseInsensitive) == 0)
            return localized(o);
    }
    return {};
}

QVariantMap Library::gearForBlock(const QString &blockId) const {
    for (const auto &v : m_gear) {
        const QJsonObject o = v.toObject();
        if (o.value("block").toString() == blockId)
            return localized(o);
    }
    return {};
}
