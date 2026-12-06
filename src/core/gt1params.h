// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

// GT-1 patch parameters, loaded from :/data/params.json (scripts/gen-params.py,
// built from docs/protocol/research/gt1-map-draft.md). Values are kept raw, as
// stored in the patch; display text comes from format().
//
// UNVERIFIED: apart from the patch name and the chain, no address here has been
// tested on the unit yet. Nothing in this file talks to the pedal.

#include <QHash>
#include <QList>
#include <QMap>
#include <QString>
#include <QStringList>

namespace gt1 {

struct Segment {
    int rawLo = 0, rawHi = 0;
    double dispLo = 0, dispHi = 0;
    int decimals = 0;
    QString unit;
};

struct Param {
    QString key;     // TSL key, e.g. "preamp_a_gain"
    quint32 address; // 0x60000052 for 60 00 00 52
    int size = 1;    // 2: hi/lo pair, value = hi * 128 + lo
    int min = 0, max = 127;
    QList<Segment> segments;
    QMap<int, QString> names; // enum values and special values (note lengths…)
    bool ascii = false;
    QString label;
    QString confidence;

    bool isEnum() const { return segments.isEmpty() && !names.isEmpty(); }
    QString unit() const { return segments.isEmpty() ? QString() : segments.first().unit; }
    // Display text without the unit: "40", "-12", "2.5", "Tubescreamer".
    QString format(int raw) const;
    // Raw value for a display number (clamped), or for a name (case-insensitive).
    int rawForDisplay(double display) const;
    int rawForName(const QString &name, int fallback) const;
    QStringList options() const; // enum names in raw order
    int defaultRaw() const;
};

class ParamTable {
public:
    static const ParamTable &instance();

    const Param *find(const QString &key) const;
    const QList<Param> &all() const { return m_params; }
    bool isEmpty() const { return m_params.isEmpty(); }

    // Loads a params.json file; replaces the current contents.
    bool load(const QString &path);

private:
    QList<Param> m_params;
    QHash<QString, qsizetype> m_index;
};

} // namespace gt1
