// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

// One GT-1 patch held in memory: every parameter as a raw value, the name and
// the 20-slot chain. Reads and writes BOSS TONE STUDIO .tsl files (format in
// docs/protocol/research/gt1-map-draft.md, section 9).
//
// Also converts to and from the unit's patch memory (gt1::PatchSize bytes, as
// read from 60 00 00 00 or 10 nn 00 00). Nothing here talks to the pedal.

#include <QByteArray>
#include <QHash>
#include <QJsonObject>
#include <QList>
#include <QString>
#include <array>
#include <optional>

namespace gt1 {

// Bytes in one patch, 60 00 00 00 to 60 00 11 19 (see gt1protocol.h).
constexpr int PatchSize = 17 * 128 + 26;

class Patch {
public:
    static constexpr int ChainLength = 20;
    using Chain = std::array<int, ChainLength>;

    // A neutral starting patch: clean preamp on, the other blocks off. Built on
    // a patch read from the unit, so every value is one the GT-1 accepts.
    static Patch initial();

    QString name() const { return m_name; }
    // Accents are dropped ("Ação" -> "Acao", "Ñ" -> "N"); anything else the
    // unit cannot show (ASCII 20-7D) becomes "?". 16 characters at most.
    void setName(const QString &name);
    static QString toDisplayAscii(const QString &text);

    int raw(const QString &key) const;
    void setRaw(const QString &key, int raw); // clamped to the parameter range

    bool isOn(const QString &blockId) const;
    void setOn(const QString &blockId, bool on);
    QString typeName(const QString &blockId) const;
    void setTypeName(const QString &blockId, const QString &name);

    const Chain &chain() const { return m_chain; }
    bool setChain(const Chain &chain); // refused unless a permutation of 0..19
    // Blocks shown in the editor, in chain order.
    QStringList visibleOrder() const;
    // Moves a shown block to another place among the shown blocks; the hidden
    // entries (divider, channel B, mixer, USB…) keep their slots.
    bool moveBlock(const QString &blockId, int toVisibleIndex);

    // A suggested preset recipe: {"patchName", "chain": [{"block", "type", "params": {…}}]}.
    // Blocks in the recipe are switched on and ordered as listed; the rest are
    // switched off. Parameter names follow docs (display units).
    // A recipe with a "tsl" object (toTslParams(), as the owner's own presets
    // keep it) is that whole patch instead; "patchName" still renames it.
    static Patch fromRecipe(const QJsonObject &recipe);
    // What fromRecipe() would skip: unknown blocks, types and parameters.
    static QStringList recipeProblems(const QJsonObject &recipe);

    QJsonObject toTslParams() const;
    static std::optional<Patch> fromTslParams(const QJsonObject &params);

    // The patch as unit memory. Bytes the parameter table does not know (user
    // text, unmapped settings) are kept from base, normally the memory of the
    // slot being replaced.
    QByteArray toMemory(const QByteArray &base) const;
    static std::optional<Patch> fromMemory(const QByteArray &memory);
    // Offset of a parameter in patch memory (60 00 BB OO -> BB * 128 + OO).
    static int memoryOffset(quint32 address);
    // Parameters stored at any of the given offsets.
    static QStringList keysAt(const QList<int> &offsets);

    // Whole .tsl file with one or more patches.
    static QByteArray toTslFile(const QList<Patch> &patches, const QString &liveSetName);
    static QList<Patch> fromTslFile(const QByteArray &data, QString *error = nullptr);

    bool operator==(const Patch &other) const = default;

private:
    static Patch blank();
    QHash<QString, int> m_raw;
    QString m_name;
    Chain m_chain{};
};

} // namespace gt1
