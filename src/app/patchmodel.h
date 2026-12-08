// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <QObject>
#include <QUrl>
#include <QVariantList>

#include "core/gt1patch.h"

// The preset being edited, for QML. Wraps a gt1::Patch: blocks in chain order,
// types, parameters of the current type, file open/save (.tsl).
//
// Nothing here talks to the pedal; PedalSlots reads and writes user patches.
//
// QML reads values through value()/isOn() and lists `revision` in the binding
// so it re-evaluates after any change.
class PatchModel : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList blocks READ blocks NOTIFY revisionChanged)
    Q_PROPERTY(QString selected READ selected WRITE select NOTIFY selectedChanged)
    Q_PROPERTY(QString focusBlock READ focusBlock NOTIFY focusChanged)
    Q_PROPERTY(QString focusParam READ focusParam NOTIFY focusChanged)
    Q_PROPERTY(int revision READ revision NOTIFY revisionChanged)
    Q_PROPERTY(QString name READ name WRITE setName NOTIFY revisionChanged)
    Q_PROPERTY(bool dirty READ dirty NOTIFY revisionChanged)
    Q_PROPERTY(QUrl fileUrl READ fileUrl NOTIFY revisionChanged)
    // The owner's preset this patch came from or was last saved as ("user:…"),
    // empty otherwise. See UserPresets.
    Q_PROPERTY(QString userPresetId READ userPresetId NOTIFY revisionChanged)
    Q_PROPERTY(QString lastError READ lastError NOTIFY lastErrorChanged)

public:
    explicit PatchModel(QObject *parent = nullptr);

    QVariantList blocks() const;
    QString selected() const { return m_selected; }
    QString focusBlock() const { return m_focusBlock; }
    QString focusParam() const { return m_focusParam; }
    int revision() const { return m_revision; }
    QString name() const { return m_patch.name(); }
    void setName(const QString &name);
    bool dirty() const { return m_dirty; }
    QUrl fileUrl() const { return m_fileUrl; }
    QString userPresetId() const { return m_userPresetId; }
    QString lastError() const { return m_lastError; }
    const gt1::Patch &patch() const { return m_patch; }

    void select(const QString &blockId);
    // {id, title, label, visual, toggles, types[], type, params[{id, key, label, min, max, def, unit, isEnum, options[]}]}
    Q_INVOKABLE QVariantMap block(const QString &blockId) const;
    Q_INVOKABLE int value(const QString &blockId, const QString &paramId) const;
    Q_INVOKABLE void setValue(const QString &blockId, const QString &paramId, int value);
    Q_INVOKABLE void reset(const QString &blockId, const QString &paramId);
    // Display number (-20..20 dB, 0.1..10 s…) for visuals that draw with it.
    Q_INVOKABLE double display(const QString &blockId, const QString &paramId) const;
    Q_INVOKABLE QString format(const QString &blockId, const QString &paramId, int value) const;
    Q_INVOKABLE void focus(const QString &blockId, const QString &paramId);
    Q_INVOKABLE bool isOn(const QString &blockId) const { return m_patch.isOn(blockId); }
    Q_INVOKABLE void toggle(const QString &blockId);
    Q_INVOKABLE QString typeName(const QString &blockId) const { return m_patch.typeName(blockId); }
    Q_INVOKABLE void setType(const QString &blockId, const QString &typeName);
    Q_INVOKABLE void moveBlock(const QString &blockId, int toIndex);

    // A name as the GT-1 display shows it (no accents, 16 characters).
    Q_INVOKABLE QString displayName(const QString &text) const { return gt1::Patch::toDisplayAscii(text).left(16); }

    Q_INVOKABLE void newPatch();
    Q_INVOKABLE bool openFile(const QUrl &url);
    Q_INVOKABLE bool saveFile(const QUrl &url);
    // A suggested preset (see Library) or one of the owner's own (see
    // UserPresets); replaces the patch being edited.
    Q_INVOKABLE void loadRecipe(const QVariantMap &recipe);
    // The patch was just stored as the owner's preset `id`: no unsaved changes.
    void savedAsUserPreset(const QString &id);
    // The owner's preset `id` was deleted: the patch no longer comes from it.
    void userPresetRemoved(const QString &id);
    // A patch read from the pedal; replaces the patch being edited.
    void loadPatch(const gt1::Patch &patch);

signals:
    void selectedChanged();
    void focusChanged();
    void revisionChanged();
    void lastErrorChanged();

private:
    void replace(const gt1::Patch &patch, const QUrl &url, const QString &userPresetId = {});
    void focusFirst(const QString &blockId);
    void changed();
    void setError(const QString &error);
    QString keyFor(const QString &blockId, const QString &paramId) const;
    QVariantMap paramInfo(const QString &id, const QString &key, const QString &label) const;

    gt1::Patch m_patch;
    QString m_selected = QStringLiteral("preamp");
    QString m_focusBlock = QStringLiteral("preamp");
    QString m_focusParam = QStringLiteral("gain");
    QUrl m_fileUrl;
    QString m_userPresetId;
    QString m_lastError;
    bool m_dirty = false;
    int m_revision = 0;
};
