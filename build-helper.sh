#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
SOURCE="$SCRIPT_DIR/src/wifi-disconnect.m"
OUTPUT="${1:-$SCRIPT_DIR/.build/wifi-disconnect}"
BUILD_DIR="${OUTPUT:h}"
typeset -a ARCH_FLAGS
ARCH_FLAGS=()

if [[ -n "${MACDRIFT_ARCHS:-}" ]]; then
  for arch in ${(z)MACDRIFT_ARCHS}; do
    case "$arch" in
      arm64|x86_64)
        ARCH_FLAGS+=(-arch "$arch")
        ;;
      *)
        print -u2 -- "Error: unsupported architecture: $arch"
        exit 1
        ;;
    esac
  done
fi

[[ -f "$SOURCE" ]] || {
  print -u2 -- "Error: helper source not found: $SOURCE"
  exit 1
}

if [[ -x "/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang" ]]; then
  CLANG="/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang"
  SDK="/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"
else
  CLANG="$(/usr/bin/xcrun --find clang)"
  SDK="$(/usr/bin/xcrun --sdk macosx --show-sdk-path)"
fi

[[ -x "$CLANG" ]] || {
  print -u2 -- "Error: clang not found. Run: xcode-select --install"
  exit 1
}

[[ -d "$SDK" ]] || {
  print -u2 -- "Error: macOS SDK not found. Run: xcode-select --install"
  exit 1
}

/bin/mkdir -p "$BUILD_DIR"

"$CLANG" \
  "${ARCH_FLAGS[@]}" \
  -fobjc-arc \
  -Wall \
  -Wextra \
  -Werror \
  -isysroot "$SDK" \
  -framework Foundation \
  -framework CoreWLAN \
  "$SOURCE" \
  -o "$OUTPUT"

/usr/bin/codesign --force --sign - "$OUTPUT" >/dev/null
print -- "Built: $OUTPUT"
