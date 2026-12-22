#!/bin/bash
# Restore full vocab-extra.ts (687 items) from committed base64 gzip backup
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
B64="$ROOT/src/lib/deutsch/content/vocab-extra.full.ts.gz.b64"
OUT="$ROOT/src/lib/deutsch/content/vocab-extra.ts"
if [[ ! -f "$B64" ]]; then
  echo "Missing $B64"
  exit 1
fi
base64 -d "$B64" | gunzip > "$OUT"
echo "Restored $(grep -c "id:" "$OUT") items to $OUT"
node "$ROOT/test-vocab-extra.js"
