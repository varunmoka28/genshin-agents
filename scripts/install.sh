#!/usr/bin/env bash
set -euo pipefail
TARGET="" DOMAIN="blank" QUESTION_CARDS=0 CAT_CURSOR=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2;;
    --domain) DOMAIN="$2"; shift 2;;
    --with-question-cards) QUESTION_CARDS=1; shift;;
    --with-cat-cursor) CAT_CURSOR=1; shift;;
    *) echo "unknown flag $1" >&2; exit 2;;
  esac
done
[[ -n "$TARGET" ]] || { echo "--target required" >&2; exit 2; }
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
BACKUP="$TARGET/backups/$TS"
mkdir -p "$BACKUP" "$TARGET/Shared/genshin-agents"
[[ -f "$TARGET/AGENTS.md" ]] && cp "$TARGET/AGENTS.md" "$BACKUP/AGENTS.md" || true
[[ -d "$TARGET/rules" ]] && cp -r "$TARGET/rules" "$BACKUP/rules" || true
cp -r "$ROOT/core" "$ROOT/agents" "$ROOT/tools/agent-factory" "$ROOT/tools/motion-script-factory" "$TARGET/Shared/genshin-agents/"
if [[ -f "$ROOT/domain-packs/$DOMAIN/pack.env" ]]; then
  cp "$ROOT/domain-packs/$DOMAIN/pack.env" "$TARGET/Shared/genshin-agents/domain.env"
fi
"$ROOT/scripts/smoke-check.sh"
echo "installed harness into $TARGET/Shared/genshin-agents (backup: $BACKUP)"
if [[ "$CAT_CURSOR" == "1" ]]; then
  if [[ "$(uname -s)" == "Darwin" && -d "$ROOT/tools/cat-cursor" ]]; then
    mkdir -p "$TARGET/Shared/genshin-agents/cat-cursor"
    if [[ -f "$ROOT/tools/cat-cursor/build.sh" ]]; then
      (cd "$ROOT/tools/cat-cursor" && bash build.sh) || echo "warning: Cat Cursor build failed (Xcode tools needed)" >&2
      [[ -d "$ROOT/tools/cat-cursor/build/Cat Cursor.app" ]] && cp -R "$ROOT/tools/cat-cursor/build/Cat Cursor.app" "$TARGET/Shared/genshin-agents/cat-cursor/"
    fi
  else
    echo "note: --with-cat-cursor skipped (macOS + submodule checkout required)"
  fi
fi
echo "note: apply agent profiles via OpenBot local tools; run smoke-check after applying."
