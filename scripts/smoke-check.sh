#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
python3 - "$ROOT" <<'PY'
import json, sys
from pathlib import Path
root = Path(sys.argv[1])
roster = json.loads((root / "agents/roster.json").read_text())
assert len(roster) >= 1, "empty roster"
for e in roster:
    assert (root / e["persona"]).exists(), f"missing persona {e['id']}"
    assert (root / e["motion_spec"]).exists(), f"missing motion spec {e['id']}"
print(f"smoke-check OK: {len(roster)} roster agents verified")
PY
