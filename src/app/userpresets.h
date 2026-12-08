// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <QJsonArray>
#include <QObject>
#include <QVariantList>

#include "core/gt1patch.h"

class PatchModel;

// The owner's own presets: patches saved from the editor, with a name and
// notes, kept in a JSON file between runs. Each one holds the whole patch
// (every parameter, as toTslParams()), so loading it back gives exactly what
// was saved. Nothing here talks to the pedal.
//
// Ids are "user:<8 hex digits>". The set list takes them like the suggested
// presets' ids; a preset map is also a recipe (Patch::fromRecipe reads "tsl").
class UserPresets : public QObject {
    Q_OBJECT
    // Newest first: [{id, user: true, title, notes, patchName, created,
    // updated, chain: [{block, type, params: {id: text}, summary}], tsl}]
    Q_PROPERTY(QVariantList presets READ presets NOTIFY changed)
    Q_PROPERTY(int count READ count NOTIFY changed)

public:
    // file: where the presets are kept; empty keeps them in memory only.
    // patch: the editor's patch, what saveCurrent() stores (may be null).
    explicit UserPresets(PatchModel *patch, const QString &file = QString(), QObject *parent = nullptr);

    QVariantList presets() const { return m_cache; }
    int count() const { return int(m_entries.size()); }

    // Stores the patch being edited as a new preset; returns its id.
    Q_INVOKABLE QString saveCurrent(const QString &title, const QString &notes);
    // Replaces a preset with the patch being edited. False if the id is unknown.
    Q_INVOKABLE bool updateFromCurrent(const QString &id, const QString &title, const QString &notes);
    // New name and notes; the patch stays as it is.
    Q_INVOKABLE bool rename(const QString &id, const QString &title, const QString &notes);
    Q_INVOKABLE bool remove(const QString &id);
    Q_INVOKABLE bool contains(const QString &id) const { return indexOf(id) >= 0; }
    Q_INVOKABLE QVariantMap find(const QString &id) const;
    Q_INVOKABLE static bool isUserId(const QString &id) { return id.startsWith(QLatin1String("user:")); }

    // The same, for a given patch (tests, other callers).
    QString add(const gt1::Patch &patch, const QString &title, const QString &notes);
    bool update(const QString &id, const gt1::Patch &patch, const QString &title, const QString &notes);

    static constexpr int MaxTitle = 60;
    static constexpr int MaxNotes = 2000;

    // Default file in the app data folder.
    static QString defaultFile();

signals:
    void changed();

private:
    int indexOf(const QString &id) const;
    QString newId() const;
    void load();
    void save() const;
    void rebuild(); // the list for QML
    void commit();  // rebuild(), save(), changed()

    PatchModel *m_patch;
    QString m_file;
    QJsonArray m_entries; // as stored: {id, title, notes, patchName, created, updated, tsl}
    QVariantList m_cache;
};
