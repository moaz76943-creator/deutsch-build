#!/bin/bash
# Restore full vocab-extra.ts (687 items) from git history + append new A1/A2 batch
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
OUT="src/lib/deutsch/content/vocab-extra.ts"
GOOD_SHA="8090aa0cf670af255d218f33408d12b9f7eb1efc"

if ! git cat-file -e "${GOOD_SHA}^{commit}" 2>/dev/null; then
  echo "Commit $GOOD_SHA not in local history; run: git fetch --depth=50 origin"
  exit 1
fi

git show "$GOOD_SHA:$OUT" > "$OUT"
echo "Restored base from $GOOD_SHA ($(grep -c "id:" "$OUT") items)"

if grep -q "v-extra-1376" "$OUT"; then
  echo "Items 1357-1376 already present"
else
  # Remove closing ]; then append new block
  # shellcheck disable=SC2016
  node -e '
const fs = require("fs");
const path = process.argv[1];
let text = fs.readFileSync(path, "utf8").replace(/\s*];\s*$/, "");
if (!text.trimEnd().endsWith(",")) text = text.trimEnd() + ",";
const extra = fs.readFileSync(process.argv[2], "utf8");
fs.writeFileSync(path, text + "\n" + extra.trim() + "\n];\n");
console.log("Appended new items");
' "$OUT" "scripts/vocab-extra-append-1357-1376.ts"
fi

node test-vocab-extra.js
