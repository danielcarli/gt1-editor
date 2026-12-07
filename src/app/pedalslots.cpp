// SPDX-License-Identifier: GPL-3.0-or-later
#include "pedalslots.h"

#include <algorithm>

#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QRegularExpression>
#include <QSaveFile>
#include <QStandardPaths>

#include "app/patchmodel.h"
#include "core/gt1device.h"
#include "core/gt1patch.h"
#include "core/gt1protocol.h"
#include "core/rolandsysex.h"

PedalSlots::PedalSlots(Gt1Device *device, PatchModel *patch, QObject *parent)
    : QObject(parent), m_device(device), m_patch(patch) {
    connect(m_device, &Gt1Device::userNamesChanged, this, &PedalSlots::slotsChanged);
    connect(m_device, &Gt1Device::changed, this, &PedalSlots::slotsChanged);
    connect(this, &PedalSlots::written, this, &PedalSlots::onWritten, Qt::QueuedConnection);
}

QString PedalSlots::label(int index) const {
    return QStringLiteral("U%1").arg(index + 1, 2, 10, QChar('0'));
}

QVariantList PedalSlots::userSlots() const {
    QVariantList list;
    const QStringList names = m_device->userNames();
    for (int i = 0; i < names.size(); ++i)
        list.append(QVariantMap{{"index", i}, {"label", label(i)}, {"name", names.at(i)}});
    return list;
}

// Every name read, so the list the owner picks from is complete.
bool PedalSlots::available() const {
    return m_device->isConnected() && m_device->userNamesComplete();
}

QString PedalSlots::backupFolder() const {
    if (!m_backupFolder.isEmpty())
        return m_backupFolder;
    return QStandardPaths::writableLocation(QStandardPaths::AppDataLocation) + QStringLiteral("/backups");
}

QString PedalSlots::backupFolderShown() const {
    const QString folder = QDir::toNativeSeparators(backupFolder());
    const QString home = QDir::toNativeSeparators(QDir::homePath());
    return folder.startsWith(home + QDir::separator()) ? QStringLiteral("~") + folder.mid(home.size()) : folder;
}

void PedalSlots::setStatus(const QString &status, bool busy, bool failed) {
    m_status = status;
    m_busy = busy;
    m_failed = failed;
    emit statusChanged();
}

void PedalSlots::refresh() {
    m_device->readUserNames();
}

void PedalSlots::open(int index) {
    if (m_busy || !available() || index < 0 || index >= gt1::UserPatchCount)
        return;
    setStatus(tr("Reading %1…").arg(label(index)), true);
    m_device->readPatch(gt1::userPatch(index), false, [this, index](bool ok, const QByteArray &memory) {
        const auto patch = ok ? gt1::Patch::fromMemory(memory) : std::nullopt;
        if (!patch) {
            setStatus(tr("Could not read %1").arg(label(index)), false, true);
            return;
        }
        m_patch->loadPatch(*patch);
        emit opened(index);
        // The pedal plays the same patch the editor shows.
        setStatus(tr("Switching the GT-1 to %1…").arg(label(index)), true);
        m_device->selectUserPatch(index, [this, index](bool ok, const QString &error) {
            if (ok)
                setStatus(tr("Opened %1; the GT-1 is playing it").arg(label(index)), false);
            else
                setStatus(tr("Opened %1 in the editor, but the GT-1 did not switch: %2").arg(label(index), error), false, true);
        });
    });
}

void PedalSlots::openCurrent() {
    if (m_busy || !m_device->isConnected())
        return;
    setStatus(tr("Reading the patch on the GT-1…"), true);
    m_device->readPatch(gt1::TempPatch, false, [this](bool ok, const QByteArray &memory) {
        const auto patch = ok ? gt1::Patch::fromMemory(memory) : std::nullopt;
        if (!patch) {
            setStatus(tr("Could not read the patch on the GT-1"), false, true);
            return;
        }
        m_patch->loadPatch(*patch);
        setStatus(tr("Loaded \"%1\" from the GT-1").arg(patch->name()), false);
    });
}

// Two files per backup: the .tsl opens in the editor (and in BOSS TONE STUDIO);
// the .bin keeps every byte of the slot, including ones the editor does not know.
QString PedalSlots::saveBackup(int index, const QByteArray &memory, QString *error) {
    const auto patch = gt1::Patch::fromMemory(memory);
    if (!patch) {
        *error = tr("Could not read %1").arg(label(index));
        return {};
    }
    QDir dir(backupFolder());
    if (!dir.mkpath(QStringLiteral("."))) {
        *error = tr("Could not create %1").arg(dir.path());
        return {};
    }
    QString safe = patch->name();
    safe.replace(QRegularExpression(QStringLiteral("[^A-Za-z0-9._-]+")), QStringLiteral("_"));
    const QString base = dir.filePath(QStringLiteral("%1-%2-%3")
                                          .arg(QDateTime::currentDateTime().toString(QStringLiteral("yyyyMMdd-HHmmss")),
                                               label(index), safe));
    const auto save = [](const QString &path, const QByteArray &data) {
        QSaveFile file(path);
        return file.open(QIODevice::WriteOnly) && file.write(data) == data.size() && file.commit();
    };
    if (!save(base + QStringLiteral(".tsl"), gt1::Patch::toTslFile({*patch}, label(index)))
        || !save(base + QStringLiteral(".bin"), memory)) {
        *error = tr("Could not save the backup in %1").arg(dir.path());
        return {};
    }
    return base + QStringLiteral(".tsl");
}

void PedalSlots::write(int index) {
    if (m_batchTotal > 0)
        return;
    store(index, [this](const QByteArray &current) {
        // Unknown bytes keep what the slot had.
        return m_patch->patch().toMemory(current);
    });
}

static QString binFor(const QUrl &url) {
    QString path = url.isLocalFile() ? url.toLocalFile() : url.toString();
    if (path.endsWith(QStringLiteral(".tsl")))
        path.chop(4), path += QStringLiteral(".bin");
    return path;
}

QVariantMap PedalSlots::inspectBackup(const QUrl &url) const {
    const QString path = binFor(url);
    const QString file = QFileInfo(path).fileName();
    const auto match = QRegularExpression(QStringLiteral("-U(\\d\\d)-")).match(file);
    QFile f(path);
    if (!match.hasMatch() || !f.open(QIODevice::ReadOnly))
        return {{"ok", false}, {"error", tr("Not a backup made by this editor: %1").arg(file)}};
    const QByteArray memory = f.readAll();
    const int index = match.captured(1).toInt() - 1;
    if (memory.size() != gt1::PatchSize || index < 0 || index >= gt1::UserPatchCount)
        return {{"ok", false}, {"error", tr("Not a backup made by this editor: %1").arg(file)}};
    return {{"ok", true}, {"index", index}, {"label", label(index)},
            {"name", roland::ascii(memory.left(gt1::PatchNameSize)).trimmed()}, {"file", file}};
}

void PedalSlots::restore(const QUrl &url) {
    if (m_batchTotal > 0)
        return;
    const QVariantMap info = inspectBackup(url);
    if (!info.value("ok").toBool()) {
        setStatus(info.value("error").toString(), false, true);
        emit written(-1, false);
        return;
    }
    QFile f(binFor(url));
    if (!f.open(QIODevice::ReadOnly))
        return;
    const QByteArray saved = f.readAll();
    store(info.value("index").toInt(), [saved](const QByteArray &) { return saved; });
}

bool PedalSlots::store(int index, std::function<QByteArray(const QByteArray &)> memoryFor) {
    if (m_busy || !available() || index < 0 || index >= gt1::UserPatchCount)
        return false;
    const QString slot = label(index);
    m_adjusted.clear();
    setStatus(tr("Backing up %1…").arg(slot), true);
    m_device->readPatch(gt1::userPatch(index), false, [this, index, slot, memoryFor](bool ok, const QByteArray &current) {
        if (!ok) {
            setStatus(tr("Could not read %1; nothing was written").arg(slot), false, true);
            emit written(index, false);
            return;
        }
        QString error;
        const QString backup = saveBackup(index, current, &error);
        if (backup.isEmpty()) {
            setStatus(error + QStringLiteral(" · ") + tr("nothing was written"), false, true);
            emit written(index, false);
            return;
        }
        m_lastBackup = backup;
        setStatus(tr("Writing %1…").arg(slot), true);
        m_device->writeUserPatch(index, memoryFor(current), [this, index, slot](const Gt1Device::WriteResult &r) {
            m_adjusted.clear();
            for (const QString &key : gt1::Patch::keysAt(r.adjusted))
                m_adjusted << QString(key).replace('_', ' ');
            if (!r.ok)
                setStatus(r.error, false, true);
            else if (m_adjusted.isEmpty())
                setStatus(tr("Saved to %1 and checked").arg(slot), false);
            else
                setStatus(tr("Saved to %1 and checked · the GT-1 adjusted %n parameters", nullptr, int(m_adjusted.size())).arg(slot), false);
            emit written(index, r.ok);
        });
    });
    return true;
}

bool PedalSlots::writeRecipes(int firstIndex, const QVariantList &recipes) {
    if (m_busy || m_batchTotal > 0 || !available() || recipes.isEmpty() || firstIndex < 0
        || firstIndex + recipes.size() > gt1::UserPatchCount)
        return false;
    m_batch.clear();
    // An empty recipe keeps that slot as it is (a custom patch in the set list).
    bool any = false;
    for (const QVariant &r : recipes) {
        m_batch.append(QJsonObject::fromVariantMap(r.toMap()));
        any = any || !m_batch.last().isEmpty();
    }
    if (!any) {
        m_batch.clear();
        return false;
    }
    m_batchFirst = firstIndex;
    m_batchTotal = int(m_batch.size());
    m_batchDone = 0;
    m_batchCancel = false;
    m_batchAdjusted.clear();
    writeNextRecipe();
    return true;
}

void PedalSlots::cancelBatch() {
    if (m_batchTotal > 0)
        m_batchCancel = true;
}

void PedalSlots::writeNextRecipe() {
    // Slots kept as they are count as done.
    while (!m_batch.isEmpty() && m_batch.first().isEmpty()) {
        m_batch.removeFirst();
        ++m_batchDone;
    }
    if (m_batch.isEmpty()) {
        finishBatch(true);
        return;
    }
    const QJsonObject recipe = m_batch.takeFirst();
    const int index = m_batchFirst + m_batchDone;
    const bool started = store(index, [recipe](const QByteArray &current) {
        // Unknown bytes keep what the slot had, as with write().
        return gt1::Patch::fromRecipe(recipe).toMemory(current);
    });
    if (!started) {
        setStatus(tr("The GT-1 is not ready; %1 was not written").arg(label(index)), false, true);
        emit written(index, false);
    }
}

void PedalSlots::finishBatch(bool success) {
    const int done = m_batchDone;
    const QString range = done ? QStringLiteral("%1–%2").arg(label(m_batchFirst), label(m_batchFirst + done - 1)) : QString();
    m_batch.clear();
    m_batchTotal = 0;
    m_adjusted = m_batchAdjusted;
    if (success)
        setStatus(tr("Set list saved to %1 and checked").arg(range), false);
    else if (!m_failed)
        setStatus(done ? tr("Stopped after %1").arg(range) : tr("Stopped; nothing was written"), false);
    else
        emit statusChanged();
    emit slotsChanged();
    emit batchFinished(success, done);
}

// Runs after store() reported, so the next slot starts on a free device.
void PedalSlots::onWritten(int index, bool ok) {
    if (m_batchTotal == 0 || index != m_batchFirst + m_batchDone)
        return;
    if (!ok) {
        finishBatch(false);
        return;
    }
    ++m_batchDone;
    for (const QString &a : m_adjusted)
        m_batchAdjusted << label(index) + QStringLiteral(" ") + a;
    if (std::all_of(m_batch.cbegin(), m_batch.cend(), [](const QJsonObject &r) { return r.isEmpty(); })) {
        m_batchDone += int(m_batch.size());
        finishBatch(true);
        return;
    }
    if (m_batchCancel) {
        finishBatch(false);
        return;
    }
    emit statusChanged();
    writeNextRecipe();
}
