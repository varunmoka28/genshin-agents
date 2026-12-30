#!/usr/bin/env bash
# Populate persona files, avatar.png and motion/*.webp from a live OpenBot Shared folder.
set -euo pipefail
SHARED="${1:?pass path to OpenBot Shared folder}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
python3 - "$ROOT" "$SHARED" <<'PY'
import json, shutil, sys
from pathlib import Path
root, shared = Path(sys.argv[1]), Path(sys.argv[2])
for e in json.loads((root / "agents/roster.json").read_text()):
    cid = e["id"]
    dst = root / f"agents/genshin/{cid}"
    png = shared / "genshin-avatars" / f"{cid}.png"
    if png.exists():
        shutil.copy2(png, dst / "avatar.png")
        shutil.copy2(png, root / "avatars/pool" / f"{cid}.png")
    adir = dst / "motion"
    adir.mkdir(exist_ok=True)
    for webp in (shared / "genshin-avatars" / "animated").glob(f"{cid}-*.webp"):
        shutil.copy2(webp, adir / webp.name)
print("synced avatar PNGs and animated webp files")
PY
