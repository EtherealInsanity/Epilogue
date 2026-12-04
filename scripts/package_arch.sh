#!/usr/bin/env bash
set -euo pipefail

# Packages a built Flutter Linux bundle into an Arch Linux .pkg.tar.zst for `sudo pacman -U`.
BUNDLE_DIR="${1:?Usage: $0 <bundle-dir> <tag> <out-dir>}"
TAG="${2:?Usage: $0 <bundle-dir> <tag> <out-dir>}"
OUT_DIR="${3:?Usage: $0 <bundle-dir> <tag> <out-dir>}"

if [ ! -f "$BUNDLE_DIR/epilogue" ]; then
  echo "Error: '$BUNDLE_DIR/epilogue' not found." >&2
  exit 1
fi

PKGVER="${TAG#v}"
if ! [[ "$PKGVER" =~ ^[0-9] ]]; then
  PKGVER="$(grep '^version:' pubspec.yaml | head -n1 | awk '{print $2}' | cut -d'+' -f1)"
fi
# Arch pkgver cannot contain hyphens, colons, or whitespace.
PKGVER="$(printf '%s' "$PKGVER" | tr -c '[:alnum:]._+' '.' | sed 's/^\.*//;s/\.*$//')"
PKGVER="${PKGVER:-1.0.0}"

STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT

install -d "$STAGING/opt/epilogue" "$STAGING/usr/bin" "$STAGING/usr/share/applications" "$STAGING/usr/share/pixmaps"
cp -a "$BUNDLE_DIR"/. "$STAGING/opt/epilogue/"
chmod 755 "$STAGING/opt/epilogue/epilogue"
ln -s /opt/epilogue/epilogue "$STAGING/usr/bin/epilogue"

if [ -f "assets/images/orvlogo.png" ]; then
  install -m644 "assets/images/orvlogo.png" "$STAGING/usr/share/pixmaps/epilogue.png"
fi

cat > "$STAGING/usr/share/applications/epilogue.desktop" <<'EOF'
[Desktop Entry]
Name=Epilogue
Comment=Immersive EPUB & Web Novel Reader
Exec=/usr/bin/epilogue %F
Icon=epilogue
Terminal=false
Type=Application
Categories=Office;Viewer;Literature;
MimeType=application/epub+zip;
EOF
chmod 644 "$STAGING/usr/share/applications/epilogue.desktop"

INSTALLED_SIZE="$(du -sb "$STAGING" | awk '{print $1}')"
BUILD_DATE="$(date +%s)"

cat > "$STAGING/.PKGINFO" <<EOF
pkgname = epilogue
pkgbase = epilogue
pkgver = ${PKGVER}-1
pkgdesc = Immersive EPUB & Web Novel Reader for Android, Linux & Windows
url = https://github.com/EtherealInsanity/Epilogue
builddate = ${BUILD_DATE}
packager = Epilogue CI <ci@github.com>
size = ${INSTALLED_SIZE}
arch = x86_64
license = MIT
depend = gtk3
EOF

(
  cd "$STAGING"
  LANG=C bsdtar -czf .MTREE --format=mtree \
    --options='!all,use-set,type,uid,gid,mode,time,size,md5,sha256,link' \
    --null --files-from <(find . -mindepth 1 -printf '%P\0' | LC_ALL=C sort -z)
)

mkdir -p "$OUT_DIR"
OUT_PATH="$(cd "$OUT_DIR" && pwd)/Epilogue-${TAG}-linux-x86_64.pkg.tar.zst"

(
  cd "$STAGING"
  LANG=C bsdtar --no-xattrs --uid 0 --gid 0 --zstd -cf "$OUT_PATH" \
    --null --files-from <(find . -mindepth 1 -printf '%P\0' | LC_ALL=C sort -z)
)

echo "Created Arch package: $OUT_PATH"
