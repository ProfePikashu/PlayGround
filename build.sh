#!/usr/bin/env bash
# Single owner-operated build: import, real interaction tests, then publish fresh Web files.
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(pwd -P)"
PROJECT="$ROOT/whiskerwood_godot"
if [[ -n "${GODOT_BIN:-}" ]]; then GODOT="$GODOT_BIN"
elif [[ -x /tmp/opencode/godot48/bin/Godot_v4.8-stable_linux.x86_64 ]]; then GODOT=/tmp/opencode/godot48/bin/Godot_v4.8-stable_linux.x86_64
elif [[ -x /tmp/opencode/godot48/Godot_v4.8-stable_linux.x86_64 ]]; then GODOT=/tmp/opencode/godot48/Godot_v4.8-stable_linux.x86_64
elif command -v godot4 >/dev/null; then GODOT="$(command -v godot4)"
elif command -v godot >/dev/null; then GODOT="$(command -v godot)"
else echo 'Godot 4.x not found; set GODOT_BIN to the installed executable.' >&2; exit 1; fi
echo "Godot: $("$GODOT" --version)"
mkdir -p "$PROJECT/build"
TMP="$(mktemp -d "$PROJECT/build/.staging.XXXXXX")"
TEST_DATA="$(mktemp -d)"
trap 'rm -rf -- "$TMP" "$TEST_DATA"' EXIT
run_checked() {
  local log="$1"; shift
  if ! "$@" 2>&1 | tee "$log"; then echo "Command failed: $*" >&2; exit 1; fi
  if grep -Eq 'SCRIPT ERROR:|^ERROR:|^FAIL ' "$log"; then
    echo "Godot reported an error; export rejected." >&2; exit 1
  fi
}
run_checked "$TMP/import.log" "$GODOT" --headless --path "$PROJECT" --editor --import --quit
run_checked "$TMP/test.log" env XDG_DATA_HOME="$TEST_DATA" "$GODOT" --headless --path "$PROJECT" --script res://tests/interaction_check.gd
grep -q 'INTERACTION RESULT: 0 failure(s)' "$TMP/test.log"
if [[ "${1:-}" == "--test-only" ]]; then echo 'Interaction tests passed; export not requested.'; exit 0; fi
mkdir -p "$TMP/web"
run_checked "$TMP/export.log" "$GODOT" --headless --path "$PROJECT" --export-release Web "$TMP/web/index.html"
for f in index.html index.js index.wasm index.pck; do test -s "$TMP/web/$f"; done
node "$ROOT/tools/source-fingerprint.mjs" > "$TMP/web/source.sha256"
if [[ -e "$PROJECT/build/web" ]]; then mv "$PROJECT/build/web" "$TMP/previous-web"; fi
mv "$TMP/web" "$PROJECT/build/web"
echo 'PASS: fresh Web export in whiskerwood_godot/build/web. Start with bash start.sh.'
