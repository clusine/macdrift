#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
OUTPUT_DIR="$SCRIPT_DIR/dist"
APP_PATH="$OUTPUT_DIR/MacDrift.app"
ICON_SOURCE="$SCRIPT_DIR/assets/macdrift-icon.png"
TEMP_DIR=""

die() {
  print -u2 -- "Error: $*"
  exit 1
}

cleanup() {
  case "$TEMP_DIR" in
    /private/tmp/macdrift-app.*)
      /bin/rm -rf -- "$TEMP_DIR"
      ;;
  esac
}
trap cleanup EXIT HUP INT TERM

[[ -f "$ICON_SOURCE" ]] || die "App icon not found: $ICON_SOURCE"

TEMP_DIR="$(/usr/bin/mktemp -d /private/tmp/macdrift-app.XXXXXX)"
TIFF_DIR="$TEMP_DIR/tiff"
TEMP_APP="$TEMP_DIR/MacDrift.app"
/bin/mkdir -p "$TIFF_DIR"

make_icon() {
  local size="$1"
  /usr/bin/sips -z "$size" "$size" -s format tiff \
    "$ICON_SOURCE" --out "$TIFF_DIR/icon-$size.tiff" >/dev/null
}

make_icon 16
make_icon 32
make_icon 48
make_icon 128
make_icon 256
make_icon 512
make_icon 1024

/usr/bin/tiffutil -cat "$TIFF_DIR"/*.tiff \
  -out "$TEMP_DIR/MacDrift.tiff" >/dev/null 2>&1
/usr/bin/tiff2icns "$TEMP_DIR/MacDrift.tiff" "$TEMP_DIR/MacDrift.icns"

/usr/bin/osacompile \
  -o "$TEMP_APP" \
  -e 'on run' \
  -e 'try' \
  -e 'set macdriftPath to POSIX path of (path to resource "macdrift")' \
  -e 'set resultText to do shell script ((quoted form of macdriftPath) & " --random") with administrator privileges' \
  -e 'display dialog resultText with title "MacDrift" buttons {"OK"} default button "OK"' \
  -e 'on error errorText number errorNumber' \
  -e 'if errorNumber is not -128 then display alert "MacDrift failed" message errorText as critical' \
  -e 'end try' \
  -e 'end run'

INFO_PLIST="$TEMP_APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c 'Delete :CFBundleIconName' "$INFO_PLIST"
/usr/libexec/PlistBuddy -c 'Set :CFBundleIconFile MacDrift.icns' "$INFO_PLIST"
/usr/libexec/PlistBuddy -c 'Add :CFBundleIdentifier string com.clusine.macdrift' "$INFO_PLIST"

MACDRIFT_ARCHS="${MACDRIFT_ARCHS:-$(/usr/bin/uname -m)}" \
  "$SCRIPT_DIR/build-helper.sh" "$TEMP_DIR/wifi-disconnect"

/usr/bin/install -m 755 "$SCRIPT_DIR/macdrift" "$TEMP_APP/Contents/Resources/macdrift"
/usr/bin/install -m 755 "$TEMP_DIR/wifi-disconnect" "$TEMP_APP/Contents/Resources/wifi-disconnect"
/usr/bin/install -m 644 "$TEMP_DIR/MacDrift.icns" "$TEMP_APP/Contents/Resources/MacDrift.icns"
/usr/bin/codesign --force --deep --sign - "$TEMP_APP" >/dev/null

/bin/mkdir -p "$OUTPUT_DIR"
/usr/bin/ditto "$TEMP_APP" "$APP_PATH"
/usr/bin/touch "$APP_PATH"

print -- "Built: ./dist/MacDrift.app"
