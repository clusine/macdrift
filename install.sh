#!/bin/zsh
set -euo pipefail

REPOSITORY="${MACDRIFT_REPOSITORY:-clusine/macdrift}"
REF="${MACDRIFT_REF:-main}"
ACTION="${1:-install}"
PREFIX="/usr/local"
BINDIR="$PREFIX/bin"
LIBEXECDIR="$PREFIX/libexec/macdrift"
COMMAND_PATH="$BINDIR/macdrift"
COMMAND_LINK="../libexec/macdrift/macdrift"
APP_PATH="$HOME/Applications/MacDrift.app"
APP_CHOICE="${MACDRIFT_BUILD_APP:-ask}"
TEMP_DIR=""
SOURCE_DIR=""

die() {
  print -u2 -- "Error: $*"
  exit 1
}

cleanup() {
  case "$TEMP_DIR" in
    /private/tmp/macdrift-install.*)
      /bin/rm -rf -- "$TEMP_DIR"
      ;;
  esac
}
trap cleanup EXIT HUP INT TERM

check_command_path() {
  if [[ -L "$COMMAND_PATH" ]]; then
    existing_link="$(/usr/bin/readlink "$COMMAND_PATH")"
    [[ "$existing_link" == "$COMMAND_LINK" ]] || \
      die "$COMMAND_PATH is not managed by MacDrift."
  elif [[ -e "$COMMAND_PATH" ]]; then
    die "$COMMAND_PATH already exists and is not managed by MacDrift."
  fi
}

validate_source() {
  [[ "$REPOSITORY" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || \
    die "Invalid MACDRIFT_REPOSITORY: $REPOSITORY"
  [[ "$REF" =~ ^[A-Za-z0-9._-]+$ ]] || \
    die "Invalid MACDRIFT_REF: $REF"
}

prepare_source() {
  validate_source

  if [[ -n "$SOURCE_DIR" ]]; then
    return
  fi

  if [[ -z "$TEMP_DIR" ]]; then
    TEMP_DIR="$(/usr/bin/mktemp -d /private/tmp/macdrift-install.XXXXXX)"
  fi

  local archive="$TEMP_DIR/macdrift-source.tar.gz"
  local source_root="$TEMP_DIR/source"
  local source_url="https://github.com/$REPOSITORY/archive/refs/heads/$REF.tar.gz"
  local repository_name="${REPOSITORY#*/}"
  local -a source_dirs

  print -- "Downloading MacDrift source from $REPOSITORY ($REF)..."
  /usr/bin/curl --fail --location --silent --show-error \
    "$source_url" --output "$archive"
  /bin/mkdir -p "$source_root"
  /usr/bin/tar -xzf "$archive" -C "$source_root"

  source_dirs=("$source_root"/"$repository_name"-*(N/))
  (( ${#source_dirs} == 1 )) || die "Source archive has an unexpected layout."
  SOURCE_DIR="$source_dirs[1]"
}

should_install_app() {
  local answer

  case "$APP_CHOICE" in
    1|y|Y|yes|YES)
      return 0
      ;;
    0|n|N|no|NO)
      return 1
      ;;
    ask)
      print
      print -- "Optional one-click app:"
      print -- "  MacDrift.app is built locally from source on this Mac."
      print -- "  No prebuilt app is downloaded, and Developer ID signing or notarization is not used."
      print -- "  Apple Command Line Tools are required to build it."
      if ! { /usr/bin/tty < /dev/tty >/dev/null; } 2>/dev/null; then
        print -- "  No interactive terminal is available, so the app build was skipped."
        return 1
      fi
      if ! read "answer?Create and install the local one-click app? This requires Apple Command Line Tools. [y/N] " < /dev/tty; then
        return 1
      fi
      [[ "$answer" == y || "$answer" == Y || "$answer" == yes || "$answer" == YES ]]
      ;;
    *)
      die "MACDRIFT_BUILD_APP must be ask, yes, or no."
      ;;
  esac
}

install_local_app() {
  if ! should_install_app; then
    return
  fi

  if ! /usr/bin/xcrun --find clang >/dev/null 2>&1; then
    print -u2 -- "Apple Command Line Tools are required to build MacDrift.app."
    print -u2 -- "Run 'xcode-select --install', then run the installer again and choose the app."
    return
  fi

  prepare_source
  /usr/bin/make -C "$SOURCE_DIR" app
  /bin/mkdir -p "${APP_PATH:h}"
  /usr/bin/ditto "$SOURCE_DIR/dist/MacDrift.app" "$APP_PATH"
  /usr/bin/codesign --verify --deep --strict "$APP_PATH"

  print -- "Installed: $APP_PATH"
}

uninstall_macdrift() {
  check_command_path

  [[ -L "$COMMAND_PATH" ]] && /usr/bin/sudo /bin/rm -f -- "$COMMAND_PATH"
  /usr/bin/sudo /bin/rm -f -- \
    "$LIBEXECDIR/macdrift" \
    "$LIBEXECDIR/wifi-disconnect"
  /usr/bin/sudo /bin/rmdir "$LIBEXECDIR" 2>/dev/null || true

  if [[ -d "$APP_PATH" && \
        -x "$APP_PATH/Contents/Resources/macdrift" && \
        -x "$APP_PATH/Contents/Resources/wifi-disconnect" ]]; then
    /bin/rm -rf -- "$APP_PATH"
    print -- "Uninstalled: $APP_PATH"
  fi

  print -- "Uninstalled: $COMMAND_PATH"
}

install_macdrift() {
  validate_source

  check_command_path

  TEMP_DIR="$(/usr/bin/mktemp -d /private/tmp/macdrift-install.XXXXXX)"
  LATEST_RELEASE_PAGE="$(/usr/bin/curl \
    --fail --location --silent --show-error \
    --output /dev/null --write-out '%{url_effective}' \
    "https://github.com/$REPOSITORY/releases/latest")"
  RELEASE_TAG="${LATEST_RELEASE_PAGE##*/}"
  [[ "$RELEASE_TAG" =~ ^v[A-Za-z0-9._-]+$ ]] || \
    die "Unable to determine the latest MacDrift version."

  ARCHIVE_NAME="macdrift-$RELEASE_TAG-macos-universal.tar.gz"
  CHECKSUM_NAME="$ARCHIVE_NAME.sha256"
  ARCHIVE="$TEMP_DIR/$ARCHIVE_NAME"
  CHECKSUM="$TEMP_DIR/$CHECKSUM_NAME"
  PACKAGE_DIR="$TEMP_DIR/package"
  RELEASE_URL="https://github.com/$REPOSITORY/releases/download/$RELEASE_TAG"

  print -- "Downloading MacDrift $RELEASE_TAG..."
  /usr/bin/curl --fail --location --silent --show-error \
    "$RELEASE_URL/$ARCHIVE_NAME" \
    --output "$ARCHIVE"
  /usr/bin/curl --fail --location --silent --show-error \
    "$RELEASE_URL/$CHECKSUM_NAME" \
    --output "$CHECKSUM"

  (
    cd "$TEMP_DIR"
    /usr/bin/shasum -a 256 -c "$CHECKSUM_NAME"
  )

  /bin/mkdir -p "$PACKAGE_DIR"
  /usr/bin/tar -xzf "$ARCHIVE" -C "$PACKAGE_DIR"

  [[ -x "$PACKAGE_DIR/macdrift" ]] || die "Release is missing the macdrift command."
  [[ -x "$PACKAGE_DIR/wifi-disconnect" ]] || die "Release is missing the CoreWLAN helper."

  if [[ -x "$PACKAGE_DIR/build-app.sh" && \
        -x "$PACKAGE_DIR/build-helper.sh" && \
        -f "$PACKAGE_DIR/Makefile" && \
        -f "$PACKAGE_DIR/assets/macdrift-icon.png" && \
        -f "$PACKAGE_DIR/src/wifi-disconnect.m" ]]; then
    SOURCE_DIR="$PACKAGE_DIR"
  fi

  /usr/bin/sudo /usr/bin/install -d "$BINDIR" "$LIBEXECDIR"
  /usr/bin/sudo /usr/bin/install -m 755 \
    "$PACKAGE_DIR/macdrift" "$LIBEXECDIR/macdrift"
  /usr/bin/sudo /usr/bin/install -m 755 \
    "$PACKAGE_DIR/wifi-disconnect" "$LIBEXECDIR/wifi-disconnect"
  /usr/bin/sudo /bin/ln -sfn "$COMMAND_LINK" "$COMMAND_PATH"

  print -- "Installed: $COMMAND_PATH"
  print -- "Run: macdrift --help"
  install_local_app
}

install_from_source() {
  prepare_source
  /usr/bin/sudo /usr/bin/make -C "$SOURCE_DIR" install
  install_local_app
}

case "$ACTION" in
  install)
    install_macdrift
    ;;
  source)
    install_from_source
    ;;
  uninstall)
    uninstall_macdrift
    ;;
  *)
    die "Usage: install.sh [install|source|uninstall]"
    ;;
esac
