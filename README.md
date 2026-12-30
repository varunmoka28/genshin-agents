# genshin-agents

A reusable OpenBot agent harness: Engine + Genshin agent personas, still and animated avatars, an automatic agent factory, and per-character motion-script generation via InkHop. Domain-neutral (no ESG required).

## Install
```bash
git clone https://github.com/varunmoka28/genshin-agents.git
cd genshin-agents
./scripts/install.sh --target /path/to/OpenBot
./scripts/smoke-check.sh
```

## Update
Updates to linked app repos can bump their pinned version here automatically once `smoke-check.sh` passes. Pull updates on an installed copy with:
```bash
./scripts/update.sh --target /path/to/OpenBot
```

## Agent factory
```bash
python3 tools/agent-factory/create_agent.py --task "review and test the audit" --out ./bundle
python3 tools/agent-factory/create_agent.py --name albedo-2 --role builder --out ./bundle2
```
Motion scripts are generated per agent by `tools/motion-script-factory/generate.py`. Set `INKHOP_MOTION_CMD` to delegate motion script generation to InkHop.

## Notice
Code is MIT licensed. Genshin Impact character names and artwork are fan assets; all character IP belongs to HoYoverse / miHoYo. Non-commercial fan-project use only.

## Optional: Cat Cursor (Mac)
Cat Cursor is included from our fork (`varunmoka28/cat-cursor`) with our own source, sound and animation changes, originally forked from `brocketdesign/cat-cursor` (no upstream license file — see upstream terms). Updates to our fork are pinned here.
```bash
git clone --recurse-submodules https://github.com/varunmoka28/genshin-agents.git
./scripts/install.sh --target /path/to/OpenBot --with-cat-cursor
```
