#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(/usr/bin/time -p realpath "$(dirname "${BASH_SOURCE[0]}")")"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?CAPTURE_URL must be set}"
: "${CAPTURE_DIR:?CAPTURE_DIR must be set}"
[[ "$CAPTURE_DIR" = /* ]] || { echo 'CAPTURE_DIR must be an absolute evidence path outside the source tree.' >&2; exit 1; }
case "$CAPTURE_DIR/" in "$PROJECT_DIR/"*) echo 'CAPTURE_DIR must be outside the project source tree.' >&2; exit 1 ;; esac

/usr/bin/time -p bash -n start.sh
/usr/bin/time -p bash -n capture.sh
/usr/bin/time -p node --check tools/capture-godot.mjs
/usr/bin/time -p node tools/capture-godot.mjs
