# genshin-agents — Design

Private repo bundling an ESG-free agent harness, Engine + Genshin personas, avatar pool + motion factory, agent factory, and custom OpenBot apps with automatic post-check updates.

## Layout
- `core/` — AGENTS.md lead + BMAD master manuals, rules/, guardrails/ hooks, generic skills/.
- `agents/` — `engine/`, `genshin/` personas, `roster.json` (role tags -> persona -> default avatar IDs).
- `avatars/pool/` — existing Genshin still PNGs + motion clips (private/internal art only).
- `tools/` — `avatar-factory` (motion-icon-studio + InkHop), `agent-factory` (CLI + task matching), submodules `openboard`, `motion-icon-studio`, `openbot-custom`, optional `question-cards`.
- `domain-packs/` — `blank/` default, `esg-example/` template only (no GCT data).
- `scripts/` — `install.sh`, `update.sh`, `smoke-check.sh`.
- `.github/workflows/` — `receive-app-update.yml` (repository_dispatch -> bump pin -> smoke check -> auto commit), `sync-pool.yml`.

## Install flow
1. Prereqs: OpenBot server running, git, python3; optional macOS for Question Cards / InkHop GUI steps.
2. User clones private `genshin-agents` (or downloads release archive) with `--recurse-submodules`.
3. Runs `./scripts/install.sh --target <openbot-dir> [--with-question-cards] [--domain blank]`.
   - Backs up existing AGENTS.md / rules into `<openbot-dir>/backups/<timestamp>/`.
   - Copies `core/` manuals/rules/skills into agent workspaces; installs `agents/` roster + avatars.
   - Creates Engine + Genshin agent profiles via OpenBot local API/CLI, sets still + motion avatars.
   - Installs submodule apps into `Shared/tools` and applies `openbot-custom` patches (skipped if version mismatch, with warning).
   - Never touches API keys or existing user secrets; writes `.env.example` only.
4. Verifies via `scripts/smoke-check.sh`.

## Update flow
- App repo merge to main -> GitHub Action sends `repository_dispatch` to `genshin-agents`.
- `receive-app-update.yml` checks out submodule ref, runs `smoke-check.sh` in CI container, commits pin bump only on pass.
- User runs `./scripts/update.sh`: fetches latest green tag/HEAD, updates submodules, re-applies manuals/apps with backup, rolls back to previous pin on smoke-check failure.

## Personas + character motion scripts
- `agents/genshin/<name>/` holds `AGENTS.md` (persona), `avatar.png`, `motion.webp`/clip, and `motion-spec.json` (character personality: energy, gestures, pacing, attack style, idle behaviour).
- `tools/motion-script-factory/` is the single universal generator: input = `motion-spec.json` + task context; output = a per-agent `motion-script.json` (unique behaviour script per spawned agent, no two agents moving identically).
- `scripts/update.sh` re-syncs updated `motion/` files and regenerates scripts when specs change; running agents keep their current script unless `--refresh-motion` is passed.
