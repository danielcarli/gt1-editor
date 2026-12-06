#!/bin/sh
# Builds the .deb and .rpm from an already built binary. Used by CI.
#
#   packaging/linux/package.sh BINARY VERSION OUTDIR
#
# Needs: linuxdeploy + linuxdeploy-plugin-qt on PATH, QMAKE pointing at the
# Qt the binary was built with, and nfpm. Qt is bundled under /opt/gt1-editor,
# so the packages work whatever Qt the distribution ships.
set -eu

BINARY=$1
VERSION=$2
OUT=$3
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# 1. AppDir with the binary, its Qt libraries, plugins and QML modules.
export QML_SOURCES_PATHS="$ROOT/src/qml"
# offscreen: lets CI start the installed app without a display.
export EXTRA_PLATFORM_PLUGINS="libqwayland-egl.so;libqwayland-generic.so;libqoffscreen.so"
export NO_STRIP=1
linuxdeploy --appdir "$WORK/AppDir" \
    --executable "$BINARY" \
    --desktop-file "$ROOT/pkgbuild/gt1-editor.desktop" \
    --icon-file "$ROOT/pkgbuild/gt1-editor.svg" \
    --plugin qt

# 2. The tree that goes into the packages.
STAGE="$WORK/stage"
mkdir -p "$STAGE/opt/gt1-editor"
cp -a "$WORK/AppDir/usr/." "$STAGE/opt/gt1-editor/"
rm -rf "$STAGE/opt/gt1-editor/share"
install -Dm644 "$ROOT/pkgbuild/gt1-editor.desktop" "$STAGE/usr/share/applications/gt1-editor.desktop"
install -Dm644 "$ROOT/pkgbuild/gt1-editor.svg" "$STAGE/usr/share/icons/hicolor/scalable/apps/gt1-editor.svg"
install -Dm644 "$ROOT/LICENSE" "$STAGE/usr/share/doc/gt1-editor/LICENSE"
install -Dm644 "$ROOT/NOTICE.md" "$STAGE/usr/share/doc/gt1-editor/NOTICE.md"
install -Dm644 "$ROOT/third_party/rtmidi/LICENSE" "$STAGE/usr/share/doc/gt1-editor/RtMidi-LICENSE"

# 3. .deb and .rpm.
mkdir -p "$OUT"
# nfpm does not expand variables in file paths: fill them in first.
sed -e "s|\${STAGE}|$STAGE|g" -e "s|\${VERSION}|$VERSION|g" "$ROOT/packaging/linux/nfpm.yaml" > "$WORK/nfpm.yaml"
for format in deb rpm; do
    nfpm package --config "$WORK/nfpm.yaml" --packager "$format" --target "$WORK/pkg.$format"
done
# Fixed names, so README links to the latest release never change.
mv "$WORK/pkg.deb" "$OUT/gt1-editor-linux-amd64.deb"
mv "$WORK/pkg.rpm" "$OUT/gt1-editor-linux-x86_64.rpm"
ls -l "$OUT"
