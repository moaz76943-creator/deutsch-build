#!/bin/bash
# Restore full vocab-extra.ts from git history + append A1/A2 batches through 1396
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
OUT="src/lib/deutsch/content/vocab-extra.ts"
# 667 items through v-extra-1356
GOOD_SHA="19c200529"

if ! git cat-file -e "${GOOD_SHA}^{commit}" 2>/dev/null; then
  # try longer SHA if abbreviated missing
  GOOD_SHA=$(git rev-list --all --max-count=200 2>/dev/null | while read s; do
    git cat-file -e "${s}:$OUT" 2>/dev/null && git show "$s:$OUT" 2>/dev/null | grep -q "v-extra-1356" && echo "$s" && break
  done || true)
fi

if [[ -z "${GOOD_SHA}" ]] || ! git cat-file -e "${GOOD_SHA}^{commit}" 2>/dev/null; then
  echo "Need commit with 667-item vocab; run: git fetch --depth=100 origin"
  exit 1
fi

git show "$GOOD_SHA:$OUT" > "$OUT"
echo "Restored base from $GOOD_SHA ($(grep -c "id:" "$OUT") items)"

append_if_missing() {
  local id="$1" frag="$2"
  if grep -q "$id" "$OUT"; then
    echo "Already has $id"
  else
    node -e '
const fs = require("fs");
const path = process.argv[1];
let text = fs.readFileSync(path, "utf8").replace(/\s*];\s*$/, "");
if (!text.trimEnd().endsWith(",")) text = text.trimEnd() + ",";
const extra = fs.readFileSync(process.argv[2], "utf8");
fs.writeFileSync(path, text + "\n" + extra.trim() + "\n];\n");
console.log("Appended", process.argv[2]);
' "$OUT" "$frag"
  fi
}

append_if_missing "v-extra-1376" "scripts/vocab-extra-append-1357-1376.ts"
append_if_missing "v-extra-1396" "scripts/vocab-extra-append-1377-1396.ts"

node test-vocab-extra.js
