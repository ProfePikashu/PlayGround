#!/usr/bin/env bash
# Import, run real interaction tests, and publish a fresh static Web export.
set -euo pipefail
ROOT="$(/usr/bin/time -p realpath "$(dirname "$0")")"
cd "$ROOT"
PROJECT="$ROOT/whiskerwood_godot"
VERSION='4.8.stable'
TOOLS_DIR='/tmp/opencode/godot48'
GODOT_ARCHIVE="$TOOLS_DIR/Godot_v4.8-stable_linux.x86_64.zip"
TEMPLATE_ARCHIVE="$TOOLS_DIR/Godot_v4.8-stable_export_templates.tpz"
GODOT="$TOOLS_DIR/Godot_v4.8-stable_linux.x86_64"
TEMPLATE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/$VERSION"

fetch_if_missing() {
  local file="$1" url="$2"
  if [[ ! -s "$file" ]]; then
    /usr/bin/time -p mkdir -p "$TOOLS_DIR"
    /usr/bin/time -p curl --fail --location --retry 3 --output "$file.part" "$url"
    /usr/bin/time -p mv "$file.part" "$file"
  fi
}
install_godot() {
  fetch_if_missing "$GODOT_ARCHIVE" 'https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip'
  /usr/bin/time -p unzip -oq "$GODOT_ARCHIVE" -d "$TOOLS_DIR"
  /usr/bin/time -p chmod +x "$GODOT"
}
install_templates() {
  [[ -s "$TEMPLATE_DIR/web_release.zip" ]] && return
  fetch_if_missing "$TEMPLATE_ARCHIVE" 'https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz'
  local staging
  staging="$(/usr/bin/time -p mktemp -d "$TOOLS_DIR/templates.XXXXXX")"
  /usr/bin/time -p unzip -oq "$TEMPLATE_ARCHIVE" -d "$staging"
  /usr/bin/time -p mkdir -p "$TEMPLATE_DIR"
  if [[ -d "$staging/templates" ]]; then
    /usr/bin/time -p cp -a "$staging/templates/." "$TEMPLATE_DIR/"
  else
    /usr/bin/time -p cp -a "$staging/." "$TEMPLATE_DIR/"
  fi
  /usr/bin/time -p rm -rf -- "$staging"
  [[ -s "$TEMPLATE_DIR/web_release.zip" ]] || { echo 'Godot Web export template installation is incomplete.' >&2; exit 1; }
}

if [[ -n "${GODOT_BIN:-}" ]]; then
  GODOT="$GODOT_BIN"
elif [[ ! -x "$GODOT" ]]; then
  for candidate in "$(command -v godot4 || true)" "$(command -v godot || true)"; do
    if [[ -n "$candidate" ]] && "$candidate" --version 2>/dev/null | grep -q '^4\.'; then GODOT="$candidate"; break; fi
  done
  [[ -x "$GODOT" ]] || install_godot
fi
install_templates
printf 'Godot: '
/usr/bin/time -p "$GODOT" --version
/usr/bin/time -p mkdir -p "$PROJECT/build"
TMP="$(/usr/bin/time -p mktemp -d "$PROJECT/build/.staging.XXXXXX")"
TEST_DATA="$(/usr/bin/time -p mktemp -d)"
trap '/usr/bin/time -p rm -rf -- "$TMP" "$TEST_DATA"' EXIT
run_checked() {
  local log="$1"; shift
  if ! /usr/bin/time -p "$@" 2>&1 | tee "$log"; then echo "Command failed: $*" >&2; exit 1; fi
  if /usr/bin/time -p grep -Eq 'SCRIPT ERROR:|^ERROR:|^FAIL ' "$log"; then
    echo "Godot reported an error; export rejected." >&2; exit 1
  fi
}
run_checked "$TMP/import.log" "$GODOT" --headless --path "$PROJECT" --editor --import --quit
run_checked "$TMP/test.log" env XDG_DATA_HOME="$TEST_DATA" "$GODOT" --headless --path "$PROJECT" --script res://tests/interaction_check.gd
/usr/bin/time -p grep -q 'INTERACTION RESULT: 0 failure(s)' "$TMP/test.log"
if [[ "${1:-}" == '--test-only' ]]; then echo 'Interaction tests passed; export not requested.'; exit 0; fi
/usr/bin/time -p mkdir -p "$TMP/web"
run_checked "$TMP/export.log" "$GODOT" --headless --path "$PROJECT" --export-release Web "$TMP/web/index.html"
for f in index.html index.js index.wasm index.pck; do /usr/bin/time -p test -s "$TMP/web/$f"; done
/usr/bin/time -p node "$ROOT/tools/source-fingerprint.mjs" > "$TMP/web/source.sha256"
if [[ -e "$PROJECT/build/web" ]]; then /usr/bin/time -p mv "$PROJECT/build/web" "$TMP/previous-web"; fi
/usr/bin/time -p mv "$TMP/web" "$PROJECT/build/web"
echo 'PASS: fresh Web export in whiskerwood_godot/build/web. Start with bash start.sh.'
