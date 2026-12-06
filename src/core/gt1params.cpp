// SPDX-License-Identifier: GPL-3.0-or-later
#include "gt1params.h"

#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <algorithm>
#include <cmath>

namespace gt1 {

QString Param::format(int raw) const {
    if (ascii)
        return QString(QChar(raw));
    if (names.contains(raw))
        return names.value(raw);
    for (const auto &s : segments) {
        if (raw < s.rawLo || raw > s.rawHi)
            continue;
        const double t = s.rawHi == s.rawLo ? 0 : double(raw - s.rawLo) / (s.rawHi - s.rawLo);
        const double v = s.dispLo + t * (s.dispHi - s.dispLo);
        return QString::number(v, 'f', s.decimals);
    }
    return QString::number(raw);
}

int Param::rawForDisplay(double display) const {
    for (const auto &s : segments) {
        const double lo = std::min(s.dispLo, s.dispHi), hi = std::max(s.dispLo, s.dispHi);
        if (display < lo - 1e-9 || display > hi + 1e-9)
            continue;
        const double t = s.dispHi == s.dispLo ? 0 : (display - s.dispLo) / (s.dispHi - s.dispLo);
        return std::clamp(int(std::lround(s.rawLo + t * (s.rawHi - s.rawLo))), min, max);
    }
    if (segments.isEmpty())
        return std::clamp(int(std::lround(display)), min, max);
    // Outside every segment: clamp to the nearest end.
    const Segment &first = segments.first(), &last = segments.last();
    const bool below = (first.dispLo < first.dispHi) ? display < first.dispLo : display > first.dispLo;
    return below ? first.rawLo : last.rawHi;
}

int Param::rawForName(const QString &name, int fallback) const {
    for (auto it = names.begin(); it != names.end(); ++it)
        if (it.value().compare(name, Qt::CaseInsensitive) == 0)
            return it.key();
    return fallback;
}

QStringList Param::options() const {
    QStringList list;
    for (int raw = min; raw <= max; ++raw)
        list << format(raw);
    return list;
}

int Param::defaultRaw() const {
    if (ascii)
        return ' ';
    if (isEnum() || segments.isEmpty())
        return min;
    // Centre of a bipolar range (tone, EQ gain), else the middle of the range.
    const Segment &s = segments.first();
    if (s.dispLo < 0 && s.dispHi > 0)
        return rawForDisplay(0);
    return std::clamp((s.rawLo + s.rawHi) / 2, min, max);
}

const ParamTable &ParamTable::instance() {
    static const ParamTable table = [] {
        ParamTable t;
        t.load(QStringLiteral(":/data/params.json"));
        return t;
    }();
    return table;
}

const Param *ParamTable::find(const QString &key) const {
    const auto it = m_index.constFind(key);
    return it == m_index.constEnd() ? nullptr : &m_params.at(*it);
}

bool ParamTable::load(const QString &path) {
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return false;
    const QJsonArray list = QJsonDocument::fromJson(file.readAll()).object().value("params").toArray();
    m_params.clear();
    m_index.clear();
    for (const auto &value : list) {
        const QJsonObject o = value.toObject();
        Param p;
        p.key = o.value("key").toString();
        p.address = o.value("addr").toString().toUInt(nullptr, 16);
        p.size = o.value("size").toInt(1);
        p.min = o.value("min").toInt();
        p.max = o.value("max").toInt(127);
        p.ascii = o.value("ascii").toBool();
        p.label = o.value("label").toString();
        p.confidence = o.value("conf").toString();
        for (const auto &s : o.value("seg").toArray()) {
            const QJsonArray a = s.toArray();
            p.segments.append({a.at(0).toInt(), a.at(1).toInt(), a.at(2).toDouble(), a.at(3).toDouble(),
                               a.at(4).toInt(), a.at(5).toString()});
        }
        const QJsonObject names = o.value("names").toObject();
        for (auto it = names.begin(); it != names.end(); ++it)
            p.names.insert(it.key().toInt(), it.value().toString());
        m_index.insert(p.key, m_params.size());
        m_params.append(p);
    }
    return !m_params.isEmpty();
}

} // namespace gt1
