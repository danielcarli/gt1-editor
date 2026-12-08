// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <QJsonArray>
#include <QObject>
#include <QStringList>
#include <QUrl>
#include <QVariantList>

#include "core/gt1patch.h"

class PatchModel;

// The owner's own presets: patches saved from the editor, with a name and
// notes, kept in a JSON file between runs. Each one holds the whole patch
// (every parameter, as toTslParams()), so loading it back gives exactly what
// was saved. Nothing here talks to the pedal.
//
// Presets come in and go out as BOSS TONE STUDIO .tsl files, the GT-1's own
// format: a file holds one patch or a whole live set.
//
// Ids are "user:<8 hex digits>". The set list takes them like the suggested
// presets' ids; a preset map is also a recipe (Patch::fromRecipe reads "tsl").
class UserPresets : public QObject {
    Q_OBJECT
    // Newest first: [{id, user: true, title, notes, patchName, created,
    // updated, chain: [{block, type, params: {id: text}, summary}], tsl}]
    Q_PROPERTY(QVariantList presets READ presets NOTIFY changed)
    Q_PROPERTY(int count READ count NOTIFY changed)
    // Why the last import or export failed; empty when it went well.
    Q_PROPERTY(QString error READ error NOTIFY errorChanged)

public:
    // file: where the presets are kept; empty keeps them in memory only.
    // patch: the editor's patch, what saveCurrent() stores (may be null).
    explicit UserPresets(PatchModel *patch, const QString &file = QString(), QObject *parent = nullptr);

    QVariantList presets() const { return m_cache; }
    int count() const { return int(m_entries.size()); }
    QString error() const { return m_error; }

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

    // Every patch of a .tsl file becomes a preset, named after the patch.
    // Returns the new ids, in the file's order; empty on failure (see error).
    Q_INVOKABLE QStringList importFile(const QUrl &url);
    // Writes one preset as a .tsl file with that patch.
    Q_INVOKABLE bool exportFile(const QString &id, const QUrl &url);
    // Writes every preset as one .tsl live set, in the order of the list.
    Q_INVOKABLE bool exportAll(const QUrl &url);

    // The same, for a given patch (tests, other callers).
    QString add(const gt1::Patch &patch, const QString &title, const QString &notes);
    bool update(const QString &id, const gt1::Patch &patch, const QString &title, const QString &notes);

    static constexpr int MaxTitle = 60;
    static constexpr int MaxNotes = 2000;

    // Default file in the app data folder.
    static QString defaultFile();

signals:
    void changed();
    void errorChanged();

private:
    int indexOf(const QString &id) const;
    QString newId() const;
    void load();
    void save() const;
    void rebuild(); // the list for QML
    void commit();  // rebuild(), save(), changed()
    QString append(const gt1::Patch &patch, const QString &title, const QString &notes,
                   const QString &when = QString()); // no commit(); when: saved at (now if empty)
    bool writeTsl(const QList<gt1::Patch> &patches, const QUrl &url);
    void setError(const QString &error);

    PatchModel *m_patch;
    QString m_file;
    QJsonArray m_entries; // as stored: {id, title, notes, patchName, created, updated, tsl}
    QVariantList m_cache;
    QString m_error;
};
