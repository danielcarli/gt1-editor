// presetcheck: validates suggested-preset recipes with the same rules the
// editor uses (gt1::Patch::recipeProblems), and lists what recipes may use.
//
//   presetcheck check FILE.json   FILE holds {"presets":[...]} or [...]
//   presetcheck vocab             blocks, types and recipe parameter names
#include "core/gt1blocks.h"
#include "core/gt1params.h"
#include "core/gt1patch.h"

#include <QCoreApplication>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSet>
#include <QTextStream>

using namespace gt1;

static QTextStream out(stdout);

// Names a recipe may give a parameter: the fixed names of the core blocks,
// plus each type's own parameter ids. Kept as a probe list; recipeProblems
// decides which ones resolve.
static const QStringList probeNames{
    "sustain", "attack", "tone", "level", "drive", "bottom", "effect_level", "direct_mix",
    "gain", "bass", "middle", "treble", "presence", "sp_type", "gain_sw", "bright",
    "threshold", "release", "low_gain", "low_mid_gain", "high_mid_gain", "high_gain",
    "time", "feedback", "high_cut", "mod_rate", "mod_depth", "rate", "depth", "pre_delay",
    "density", "pedal_position", "position", "pitch", "volume"};

static bool resolves(const QString &block, const QString &type, const QString &name, const Param **param) {
    QJsonObject step{{"block", block}, {"params", QJsonObject{{name, 0}}}};
    if (!type.isEmpty())
        step.insert("type", type);
    const QStringList problems = Patch::recipeProblems(QJsonObject{{"patchName", "X"}, {"chain", QJsonArray{step}}});
    for (const QString &p : problems)
        if (p == block + "." + name)
            return false;
    Q_UNUSED(param);
    return true;
}

static QString describe(const Param &p) {
    if (p.isEnum())
        return "one of: " + p.options().join(" | ");
    return p.format(p.min) + ".." + p.format(p.max) + (p.unit().isEmpty() ? QString() : " " + p.unit());
}

static void vocab() {
    for (const BlockDef &b : BlockTable::instance().blocks()) {
        out << "== " << b.id << " (" << b.label << ")\n";
        QStringList types{QString()};
        if (!b.typeKey.isEmpty()) {
            if (const Param *t = ParamTable::instance().find(b.typeKey)) {
                types = t->options();
                out << "  types: " << types.join(" | ") << "\n";
            }
        }
        QSet<QString> printedShape;
        for (const QString &type : types) {
            QStringList lines;
            QStringList candidates = probeNames;
            for (const auto &ref : b.paramsFor(type))
                if (!candidates.contains(ref.id))
                    candidates << ref.id;
            for (const QString &name : candidates) {
                if (!resolves(b.id, type, name, nullptr))
                    continue;
                // Find the key the editor maps to by matching the type's refs or a probe.
                QString detail;
                for (const auto &ref : b.paramsFor(type))
                    if (ref.id == name)
                        if (const Param *p = ParamTable::instance().find(ref.key))
                            detail = describe(*p);
                if (detail.isEmpty()) {
                    // Ask the checker: an impossible value reports the range.
                    QJsonObject step{{"block", b.id}, {"params", QJsonObject{{name, 1e6}}}};
                    if (!type.isEmpty())
                        step.insert("type", type);
                    for (const QString &pr : Patch::recipeProblems(QJsonObject{{"patchName", "X"}, {"chain", QJsonArray{step}}})) {
                        const int at = pr.indexOf("(GT-1: ");
                        if (at >= 0)
                            detail = pr.mid(at + 7).chopped(1);
                    }
                }
                lines << "    " + name + (detail.isEmpty() ? QString() : "  [" + detail + "]");
            }
            const QString shape = lines.join("\n");
            if (types.size() > 1 && printedShape.contains(shape))
                continue;
            printedShape.insert(shape);
            out << "  params" << (type.isEmpty() ? QString() : " for " + type) << ":\n" << shape << "\n";
        }
    }
}

static int check(const QString &path) {
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly)) {
        out << "cannot open " << path << "\n";
        return 2;
    }
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(f.readAll(), &err);
    if (err.error != QJsonParseError::NoError) {
        out << path << ": JSON error at " << err.offset << ": " << err.errorString() << "\n";
        return 2;
    }
    const QJsonArray presets = doc.isArray() ? doc.array() : doc.object().value("presets").toArray();
    int bad = 0;
    for (const auto &v : presets) {
        const QJsonObject o = v.toObject();
        const QStringList problems = Patch::recipeProblems(o);
        if (!problems.isEmpty()) {
            ++bad;
            out << o.value("id").toString() << ": " << problems.join("; ") << "\n";
        }
    }
    out << presets.size() << " presets, " << bad << " with problems\n";
    return bad ? 1 : 0;
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QStringList args = app.arguments();
    if (args.size() >= 2 && args[1] == "vocab") {
        vocab();
        return 0;
    }
    if (args.size() >= 3 && args[1] == "check")
        return check(args[2]);
    out << "usage: presetcheck check FILE.json | presetcheck vocab\n";
    return 2;
}
