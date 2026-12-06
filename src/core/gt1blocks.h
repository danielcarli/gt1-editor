// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

// The editor's view of the GT-1 signal chain, loaded from :/data/blocks.json
// (scripts/gen-blocks.py): which blocks are shown, their chain IDs, on/off and
// type keys, and the parameters shown for each type.

#include <QHash>
#include <QList>
#include <QString>

namespace gt1 {

struct ParamRef {
    QString id;    // short id the visuals look up ("gain", "time", …)
    QString key;   // TSL key in ParamTable
    QString label; // as the unit shows it
};

struct BlockDef {
    QString id;      // "preamp", "od_ds", …
    QString title;   // short name on the chain tile
    QString label;   // long name
    QString visual;  // amp, stomp, tape, reverb, eq, gate, volume
    int chainId = -1;
    QString onKey;   // empty: always on (foot volume, accel FX)
    QString typeKey; // empty: no types
    QList<ParamRef> params;               // default parameter list
    QHash<QString, QList<ParamRef>> types; // per type name, when it differs

    const QList<ParamRef> &paramsFor(const QString &typeName) const;
};

class BlockTable {
public:
    static const BlockTable &instance();

    const QList<BlockDef> &blocks() const { return m_blocks; }
    const BlockDef *find(const QString &id) const;
    const BlockDef *byChainId(int chainId) const;
    // Name of any chain ID, shown or not ("divider", "usb", …).
    QString chainName(int chainId) const { return m_chainNames.value(chainId); }

    bool load(const QString &path);

private:
    QList<BlockDef> m_blocks;
    QHash<int, QString> m_chainNames;
};

} // namespace gt1
