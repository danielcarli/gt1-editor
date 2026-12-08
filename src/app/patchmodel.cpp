// SPDX-License-Identifier: GPL-3.0-or-later
#include "patchmodel.h"

#include <QFile>
#include <QJsonObject>
#include <QSaveFile>

#include "core/gt1blocks.h"
#include "core/gt1params.h"

using gt1::BlockTable;
using gt1::ParamTable;

PatchModel::PatchModel(QObject *parent) : QObject(parent), m_patch(gt1::Patch::initial()) {}

QVariantList PatchModel::blocks() const {
    QVariantList list;
    for (const QString &id : m_patch.visibleOrder())
        list.append(block(id));
    return list;
}

void PatchModel::setName(const QString &name) {
    if (name == m_patch.name())
        return;
    m_patch.setName(name);
    changed();
}

void PatchModel::changed() {
    m_dirty = true;
    ++m_revision;
    emit revisionChanged();
}

void PatchModel::setError(const QString &error) {
    m_lastError = error;
    emit lastErrorChanged();
}

void PatchModel::select(const QString &blockId) {
    if (blockId == m_selected || !BlockTable::instance().find(blockId))
        return;
    m_selected = blockId;
    emit selectedChanged();
    focusFirst(blockId);
}

// Focus the first knob of the block (named values come after it).
void PatchModel::focusFirst(const QString &blockId) {
    const auto params = block(blockId).value("params").toList();
    for (const auto &p : params)
        if (!p.toMap().value("isEnum").toBool()) {
            focus(blockId, p.toMap().value("id").toString());
            return;
        }
    if (!params.isEmpty())
        focus(blockId, params.first().toMap().value("id").toString());
}

QVariantMap PatchModel::paramInfo(const QString &id, const QString &key, const QString &label) const {
    const gt1::Param *p = ParamTable::instance().find(key);
    if (!p)
        return {};
    QVariantMap m{{"id", id}, {"key", key}, {"label", label}, {"min", p->min}, {"max", p->max},
                  {"def", gt1::Patch::initial().raw(key)}, {"unit", p->unit()}, {"isEnum", p->isEnum()}};
    if (p->isEnum())
        m.insert("options", p->options());
    return m;
}

QVariantMap PatchModel::block(const QString &blockId) const {
    const gt1::BlockDef *b = BlockTable::instance().find(blockId);
    if (!b)
        return {};
    const QString type = m_patch.typeName(blockId);
    QVariantList params;
    for (const auto &ref : b->paramsFor(type)) {
        const QVariantMap info = paramInfo(ref.id, ref.key, ref.label);
        if (!info.isEmpty())
            params.append(info);
    }
    QStringList types;
    if (const gt1::Param *t = ParamTable::instance().find(b->typeKey))
        types = t->options();
    return {{"id", b->id}, {"title", b->title}, {"label", b->label}, {"visual", b->visual},
            {"toggles", !b->onKey.isEmpty()}, {"types", types}, {"type", type}, {"params", params}};
}

QString PatchModel::keyFor(const QString &blockId, const QString &paramId) const {
    const gt1::BlockDef *b = BlockTable::instance().find(blockId);
    if (!b)
        return {};
    for (const auto &ref : b->paramsFor(m_patch.typeName(blockId)))
        if (ref.id == paramId || ref.key == paramId)
            return ref.key;
    return {};
}

int PatchModel::value(const QString &blockId, const QString &paramId) const {
    return m_patch.raw(keyFor(blockId, paramId));
}

void PatchModel::setValue(const QString &blockId, const QString &paramId, int value) {
    const QString key = keyFor(blockId, paramId);
    if (key.isEmpty())
        return;
    focus(blockId, paramId);
    const int before = m_patch.raw(key);
    m_patch.setRaw(key, value);
    if (m_patch.raw(key) != before)
        changed();
}

void PatchModel::reset(const QString &blockId, const QString &paramId) {
    const QString key = keyFor(blockId, paramId);
    if (!key.isEmpty())
        setValue(blockId, paramId, gt1::Patch::initial().raw(key));
}

double PatchModel::display(const QString &blockId, const QString &paramId) const {
    const QString key = keyFor(blockId, paramId);
    const gt1::Param *p = ParamTable::instance().find(key);
    if (!p)
        return 0;
    bool ok = false;
    const double v = p->format(m_patch.raw(key)).toDouble(&ok);
    return ok ? v : m_patch.raw(key);
}

QString PatchModel::format(const QString &blockId, const QString &paramId, int value) const {
    const gt1::Param *p = ParamTable::instance().find(keyFor(blockId, paramId));
    if (!p)
        return QString::number(value);
    QString text = p->format(value);
    // Bipolar values read better with a sign.
    if (!p->segments.isEmpty() && p->segments.first().dispLo < 0 && !text.startsWith('-') && text.toDouble() > 0)
        text.prepend('+');
    return text;
}

void PatchModel::focus(const QString &blockId, const QString &paramId) {
    if (blockId == m_focusBlock && paramId == m_focusParam)
        return;
    m_focusBlock = blockId;
    m_focusParam = paramId;
    emit focusChanged();
}

void PatchModel::toggle(const QString &blockId) {
    const gt1::BlockDef *b = BlockTable::instance().find(blockId);
    if (!b || b->onKey.isEmpty())
        return;
    m_patch.setOn(blockId, !m_patch.isOn(blockId));
    changed();
}

void PatchModel::setType(const QString &blockId, const QString &typeName) {
    if (m_patch.typeName(blockId) == typeName)
        return;
    m_patch.setTypeName(blockId, typeName);
    changed();
    // The parameter list changed with the type: focus its first parameter.
    if (blockId == m_focusBlock)
        focusFirst(blockId);
}

void PatchModel::moveBlock(const QString &blockId, int toIndex) {
    if (m_patch.moveBlock(blockId, toIndex))
        changed();
}

void PatchModel::replace(const gt1::Patch &patch, const QUrl &url, const QString &userPresetId) {
    m_patch = patch;
    m_fileUrl = url;
    m_userPresetId = userPresetId;
    m_dirty = false;
    ++m_revision;
    emit revisionChanged();
    m_focusBlock.clear();
    const QString first = m_selected;
    m_selected.clear();
    select(first);
}

void PatchModel::newPatch() {
    replace(gt1::Patch::initial(), {});
}

bool PatchModel::openFile(const QUrl &url) {
    QFile file(url.toLocalFile());
    if (!file.open(QIODevice::ReadOnly)) {
        setError(tr("Could not open %1").arg(url.fileName()));
        return false;
    }
    QString error;
    const auto patches = gt1::Patch::fromTslFile(file.readAll(), &error);
    if (patches.isEmpty()) {
        setError(tr("Not a GT-1 preset file (%1)").arg(error));
        return false;
    }
    replace(patches.first(), url);
    setError({});
    return true;
}

bool PatchModel::saveFile(const QUrl &url) {
    QString path = url.toLocalFile();
    if (!path.endsWith(".tsl", Qt::CaseInsensitive))
        path += ".tsl";
    QSaveFile file(path);
    if (!file.open(QIODevice::WriteOnly)) {
        setError(tr("Could not save %1").arg(url.fileName()));
        return false;
    }
    file.write(gt1::Patch::toTslFile({m_patch}, m_patch.name()));
    if (!file.commit()) {
        setError(tr("Could not save %1").arg(url.fileName()));
        return false;
    }
    m_fileUrl = QUrl::fromLocalFile(path);
    m_dirty = false;
    ++m_revision;
    emit revisionChanged();
    setError({});
    return true;
}

void PatchModel::loadRecipe(const QVariantMap &recipe) {
    const QString id = recipe.value("id").toString();
    // The owner's preset is saved as it is; a suggestion is not saved anywhere.
    if (id.startsWith(QLatin1String("user:"))) {
        replace(gt1::Patch::fromRecipe(QJsonObject::fromVariantMap(recipe)), {}, id);
        return;
    }
    replace(gt1::Patch::fromRecipe(QJsonObject::fromVariantMap(recipe)), {});
    m_dirty = true;
}

void PatchModel::savedAsUserPreset(const QString &id) {
    m_userPresetId = id;
    m_dirty = false;
    ++m_revision;
    emit revisionChanged();
}

void PatchModel::userPresetRemoved(const QString &id) {
    if (id.isEmpty() || id != m_userPresetId)
        return;
    m_userPresetId.clear();
    changed(); // saved nowhere now
}

void PatchModel::loadPatch(const gt1::Patch &patch) {
    replace(patch, {});
}
