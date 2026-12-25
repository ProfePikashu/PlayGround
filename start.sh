#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(/usr/bin/time -p realpath "$(dirname "${BASH_SOURCE[0]}")")"
cd "$PROJECT_DIR"
: "${OPENCODE_WEB_DIR:?OPENCODE_WEB_DIR must point to worker metadata storage}"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT > 0 && PORT < 65536 )) || { echo 'PORT must be an integer from 1 to 65535.' >&2; exit 1; }
export PORT

# This project has no package manifest or external Node dependencies to install.
# The Godot build imports resources, runs interaction checks, and exports the
# static Web app. Rebuild only when the source fingerprint is absent or stale.
OUTPUT="$PROJECT_DIR/whiskerwood_godot/build/web"
STAMP="$OUTPUT/source.sha256"
SOURCE_HASH="$(/usr/bin/time -p node tools/source-fingerprint.mjs)"
CURRENT_HASH=''
if [[ -s "$STAMP" ]]; then CURRENT_HASH="$(/usr/bin/time -p cat "$STAMP")"; fi
if [[ "$CURRENT_HASH" != "$SOURCE_HASH" ]]; then
  /usr/bin/time -p bash build.sh
fi

# Publish a validated, absolute in-project static directory in worker metadata.
/usr/bin/time -p mkdir -p "$OPENCODE_WEB_DIR"
/usr/bin/time -p node --input-type=module - "$PROJECT_DIR" "$OUTPUT" "$OPENCODE_WEB_DIR/deployment-output.json" <<'NODE'
import { realpathSync, renameSync, writeFileSync } from 'node:fs';
import { isAbsolute, relative, sep } from 'node:path';
const [project, requestedDirectory, manifest] = process.argv.slice(2);
const directory = realpathSync(requestedDirectory);
const rel = relative(project, directory);
if (!isAbsolute(project) || !isAbsolute(directory) || rel === '..' || rel.startsWith(`..${sep}`) || rel === '') {
  throw new Error('Built static directory must be an absolute directory inside the project.');
}
const temporary = `${manifest}.tmp-${process.pid}`;
writeFileSync(temporary, JSON.stringify({ project, directory }));
renameSync(temporary, manifest);
NODE

exec /usr/bin/time -p node tools/preview.mjs
