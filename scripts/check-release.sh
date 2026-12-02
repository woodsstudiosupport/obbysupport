#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
for script in scripts/*.sh installer/*.sh recovery/*.sh board/obsidian/graphics/*.sh; do bash -n "$script"; done
python3 - <<'PY'
import ast,json,pathlib
ast.parse(pathlib.Path("security/verify-update.py").read_text())
for p in ("installer/layout.json","security/permissions.json"):
    json.loads(pathlib.Path(p).read_text())
PY
echo "Source syntax checks completed; compilation and runtime tests still required."
