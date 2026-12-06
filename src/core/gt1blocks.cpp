// SPDX-License-Identifier: GPL-3.0-or-later
#include "gt1blocks.h"

#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>

namespace gt1 {

static QList<ParamRef> readParams(const QJsonArray &list) {
    QList<ParamRef> out;
    for (const auto &v : list) {
        const QJsonObject o = v.toObject();
        out.append({o.value("id").toString(), o.value("key").toString(), o.value("label").toString()});
    }
    return out;
}

const QList<ParamRef> &BlockDef::paramsFor(const QString &typeName) const {
    const auto it = types.constFind(typeName);
    return it != types.constEnd() ? *it : params;
}

const BlockTable &BlockTable::instance() {
    static const BlockTable table = [] {
        BlockTable t;
        t.load(QStringLiteral(":/data/blocks.json"));
        return t;
    }();
    return table;
}

const BlockDef *BlockTable::find(const QString &id) const {
    for (const auto &b : m_blocks)
        if (b.id == id)
            return &b;
    return nullptr;
}

const BlockDef *BlockTable::byChainId(int chainId) const {
    for (const auto &b : m_blocks)
        if (b.chainId == chainId)
            return &b;
    return nullptr;
}

bool BlockTable::load(const QString &path) {
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return false;
    const QJsonObject root = QJsonDocument::fromJson(file.readAll()).object();
    m_blocks.clear();
    m_chainNames.clear();
    const QJsonObject ids = root.value("chainIds").toObject();
    for (auto it = ids.begin(); it != ids.end(); ++it)
        m_chainNames.insert(it.key().toInt(), it.value().toString());
    for (const auto &v : root.value("blocks").toArray()) {
        const QJsonObject o = v.toObject();
        BlockDef b;
        b.id = o.value("id").toString();
        b.title = o.value("title").toString();
        b.label = o.value("label").toString();
        b.visual = o.value("visual").toString();
        b.chainId = o.value("chainId").toInt(-1);
        b.onKey = o.value("on").toString();
        b.typeKey = o.value("type").toString();
        b.params = readParams(o.value("params").toArray());
        const QJsonObject types = o.value("types").toObject();
        for (auto it = types.begin(); it != types.end(); ++it)
            b.types.insert(it.key(), readParams(it.value().toArray()));
        m_blocks.append(b);
    }
    return !m_blocks.isEmpty();
}

} // namespace gt1
