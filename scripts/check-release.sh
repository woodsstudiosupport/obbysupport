#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
for script in scripts/*.sh installer/*.sh recovery/*.sh board/obsidian/graphics/*.sh board/obsidian/graphics/S95obsidian; do bash -n "$script"; done
python3 - <<'PY'
import ast,json,pathlib
ast.parse(pathlib.Path("security/verify-update.py").read_text())
for p in ("installer/layout.json","security/permissions.json"):
    json.loads(pathlib.Path(p).read_text())
PY
python3 - <<'PY'
import json,pathlib,struct
root=pathlib.Path("desktop/assets/icons")
files=list(root.rglob("*.png"))
assert files, "No original icons"
assert len({p.name for p in files}) == len(files), "Duplicate icon basenames"
manifest=json.loads(pathlib.Path("desktop/assets/legacy-icons.json").read_text())
for item in manifest["icons"]:
    p=pathlib.Path(item["source"])
    assert p.stat().st_size == item["bytes"], p
    with p.open("rb") as f:
        assert f.read(8)==bytes.fromhex("89504e470d0a1a0a"), p
assert {p.name for p in files} == {item["file"] for item in manifest["icons"]}
cmake=pathlib.Path("desktop/CMakeLists.txt").read_text()
for p in pathlib.Path("desktop").glob("*.qml"):
    assert p.name in cmake, f"Unregistered QML: {p}"
PY
echo "Source syntax checks completed; compilation and runtime tests still required."
