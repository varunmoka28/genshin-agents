#!/usr/bin/env bash
set -euo pipefail
TARGET="" REFRESH_MOTION=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2;;
    --refresh-motion) REFRESH_MOTION=1; shift;;
    *) echo "unknown flag $1" >&2; exit 2;;
  esac
done
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[[ "${1:-}" != "" ]] || true
PREV="$(git -C "$ROOT" rev-parse HEAD 2>/dev/null || echo none)"
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git -C "$ROOT" submodule update --remote --merge || true
fi
if ! "$ROOT/scripts/smoke-check.sh"; then
  [[ "$PREV" != "none" ]] && git -C "$ROOT" checkout "$PREV" || true
  echo "update rolled back: smoke check failed" >&2; exit 1
fi
if [[ -n "$TARGET" ]]; then
  EXTRA=()
  [[ "$REFRESH_MOTION" == "1" ]] && EXTRA=(--refresh-motion)
  "$ROOT/scripts/install.sh" --target "$TARGET" "${EXTRA[@]}" || true
fi
echo "update OK (previous pin: $PREV)"
