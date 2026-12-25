#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(/usr/bin/time -p realpath "$(dirname "${BASH_SOURCE[0]}")")"
cd "$PROJECT_DIR"
: "${OPENCODE_WEB_DIR:?OPENCODE_WEB_DIR must point to worker metadata storage}"
PORT="${PORT:-3000}"
export PORT

# The Godot build imports project resources, runs interaction checks, and exports
# the static Web app. Rebuild only when the source fingerprint is absent or stale.
OUTPUT="$PROJECT_DIR/whiskerwood_godot/build/web"
STAMP="$OUTPUT/source.sha256"
SOURCE_HASH="$(/usr/bin/time -p node tools/source-fingerprint.mjs)"
if [[ ! -s "$STAMP" ]] || [[ "$(/usr/bin/time -p cat "$STAMP")" != "$SOURCE_HASH" ]]; then
  /usr/bin/time -p bash build.sh
fi

# Publish the worker manifest before starting the foreground preview server.
/usr/bin/time -p mkdir -p "$OPENCODE_WEB_DIR"
/usr/bin/time -p node --input-type=module - "$PROJECT_DIR" "$OUTPUT" "$OPENCODE_WEB_DIR/deployment-output.json" <<'NODE'
import { renameSync, writeFileSync } from 'node:fs';
const [project, directory, manifest] = process.argv.slice(2);
const temporary = `${manifest}.tmp-${process.pid}`;
writeFileSync(temporary, JSON.stringify({ project, directory }));
renameSync(temporary, manifest);
NODE

exec /usr/bin/time -p node tools/preview.mjs
