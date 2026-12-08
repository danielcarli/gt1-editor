// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <QJsonArray>
#include <QObject>
#include <QVariantList>

// Read-only content for QML, in the current language: the gear encyclopedia
// (what each amp and effect type is, src/data/gear.json) and the suggested
// presets (src/data/presets.json). Text falls back to English.
class Library : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString language READ language WRITE setLanguage NOTIFY changed)
    Q_PROPERTY(QVariantList gear READ gear NOTIFY changed)
    Q_PROPERTY(QVariantList presets READ presets NOTIFY changed)

public:
    explicit Library(QObject *parent = nullptr);

    QString language() const { return m_language; }
    void setLanguage(const QString &language);
    // Converted once per language: QML reads these lists element by element,
    // and each read used to convert the whole list again.
    QVariantList gear() const { return m_gearList; }
    QVariantList presets() const { return m_presetList; }

    // Encyclopedia entry for a block type; FX1/FX2 share "fx". Empty when unknown.
    Q_INVOKABLE QVariantMap gearFor(const QString &blockId, const QString &typeName) const;
    // Entry of a typeless block or of the speaker cabinet ("sp_type").
    Q_INVOKABLE QVariantMap gearForBlock(const QString &blockId) const;

signals:
    void changed();

private:
    QVariantMap localized(const QJsonObject &entry) const;
    void rebuild();

    QString m_language = QStringLiteral("en");
    QJsonArray m_gear;
    QJsonArray m_presets;
    QVariantList m_gearList, m_presetList;
};
