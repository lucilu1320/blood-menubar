#!/bin/sh
# Builds a Blood program into a Mac app that lives in the menu bar.
# usage: [ICON=icon.png] sh app.sh ENTRY "App Name" com.example.id [version]
set -eu
[ $# -ge 3 ] && [ -n "$2" ] || { sed -n '3s/# //p' "$0" >&2; exit 2; }
[ -z "${ICON:-}" ] || [ -f "$ICON" ] || { echo "no icon at $ICON" >&2; exit 1; }
# Signed in a temporary folder, because macOS tags files in Documents in a way codesign refuses.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
app="$work/$2.app"
mkdir -p "$app/Contents/MacOS"
blood build "$1" -o "$app/Contents/MacOS/$2" >/dev/null
plist="$app/Contents/Info.plist"
plutil -create xml1 "$plist"
set_key() { plutil -insert "$1" "-$2" "$3" "$plist"; }
set_key CFBundleName string "$2"
set_key CFBundleExecutable string "$2"
set_key CFBundleIdentifier string "$3"
set_key CFBundlePackageType string APPL
set_key CFBundleShortVersionString string "${4:-1.0.0}"
set_key LSMinimumSystemVersion string 15.0
set_key LSUIElement bool true # no Dock icon
if [ -n "${ICON:-}" ]; then
  set="$work/icon.iconset"
  mkdir "$set" "$app/Contents/Resources"
  for s in 16 32 128 256 512; do
    sips -z $s $s "$ICON" --out "$set/icon_${s}x$s.png" >/dev/null
    sips -z $((s * 2)) $((s * 2)) "$ICON" --out "$set/icon_${s}x$s@2x.png" >/dev/null
  done
  iconutil -c icns "$set" -o "$app/Contents/Resources/icon.icns"
  set_key CFBundleIconFile string icon
fi
# Apple only notarizes apps with the hardened runtime and a secure timestamp.
codesign --force ${SIGN_AS:+--options runtime --timestamp} --sign "${SIGN_AS:--}" "$app" 2>/dev/null || { echo "could not sign $2.app" >&2; exit 1; }
rm -rf "$2.app"
mv "$app" "$2.app"
echo "built $2.app"
