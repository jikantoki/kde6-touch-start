#!/usr/bin/env bash
# kde6-touch-start の .deb を ./dist/kde6-touch-start.deb に作成する
set -euo pipefail

cd "$(dirname "$0")"

PKG=kde6-touch-start
PLASMOID_ID=xyz.enoki.kde6touchstart
VERSION="$(tr -d '[:space:]' < VERSION)"
OUT_DIR="dist"
OUT="$OUT_DIR/$PKG.deb"

# 作業ディレクトリは権限を正しく扱えるよう /tmp 側に作る
BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT
ROOT="$BUILD/root"
DEST="$ROOT/usr/share/plasma/plasmoids/$PLASMOID_ID"

install -d "$ROOT/DEBIAN" "$DEST" "$ROOT/usr/share/doc/$PKG"

cp -r package/. "$DEST/"
install -m 0644 README.md "$ROOT/usr/share/doc/$PKG/README.md"
install -m 0644 LICENSE   "$ROOT/usr/share/doc/$PKG/copyright"

# metadata.json のバージョンを VERSION にそろえる
python3 - "$DEST/metadata.json" "$VERSION" <<'PY'
import json, sys
path, version = sys.argv[1], sys.argv[2]
with open(path, encoding="utf-8") as f:
    meta = json.load(f)
meta["KPlugin"]["Version"] = version
with open(path, "w", encoding="utf-8") as f:
    json.dump(meta, f, ensure_ascii=False, indent=4)
    f.write("\n")
PY

# 改行コードが CRLF になっていた場合に備えて LF にそろえ、権限も整える
find "$ROOT/usr" -type f \( -name '*.qml' -o -name '*.js' -o -name '*.xml' -o -name '*.json' -o -name '*.md' \) \
     -exec sed -i 's/\r$//' {} +
find "$ROOT/usr" -type d -exec chmod 0755 {} +
find "$ROOT/usr" -type f -exec chmod 0644 {} +

INSTALLED_SIZE="$(du -sk "$ROOT/usr" | cut -f1)"

cat > "$ROOT/DEBIAN/control" <<EOF
Package: $PKG
Version: $VERSION
Section: kde
Priority: optional
Architecture: all
Installed-Size: $INSTALLED_SIZE
Depends: plasma-desktop (>= 4:6.6), plasma-workspace
Maintainer: Enoki Denki <https://enoki.xyz>
Homepage: https://enoki.xyz
Description: KDE6 Touch Start - touch-friendly fullscreen application launcher
 A copy of KDE Plasma's Application Dashboard (kicker) that can be scrolled
 with a touchscreen. Swiping the app grid scrolls it instead of dragging
 the icon, tapping launches the app, and long-pressing opens the context menu.
EOF

mkdir -p "$OUT_DIR"
dpkg-deb --root-owner-group --build "$ROOT" "$BUILD/$PKG.deb" >/dev/null
cp -f "$BUILD/$PKG.deb" "$OUT"

echo "作成しました: $OUT (version $VERSION)"
