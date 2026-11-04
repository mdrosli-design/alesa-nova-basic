#!/usr/bin/env bash
# check-gate-wiring.sh — fail-closed pre-publish check: every gate hook shipped in hooks/
# must be referenced by hooks/hooks.json. A gate that nothing invokes enforces nothing.
#
# [CHANGE 2026-11-04] what: new pre-publish gate-wiring check · why: a hooks/*.sh that is not
#   wired in hooks.json is "shipped but never fired" — a false sense of security; this catches
#   that drift (a hook added but forgotten in hooks.json) · verify: move a hook out of hooks.json
#   -> exit 1 names it; all wired -> exit 0. Library files (name starting with _) are skipped.
#
# Exit: 0 = every gate wired · 1 = orphan hook found · 2 = config error (fail-closed).

set -uo pipefail

ROOT="${1:-.}"
REG="$ROOT/hooks/hooks.json"
DIR="$ROOT/hooks"

[ -f "$REG" ] || { echo "ERROR: $REG not found (fail-closed)" >&2; exit 2; }
[ -d "$DIR" ] || { echo "ERROR: $DIR not found (fail-closed)" >&2; exit 2; }

orphans=0
for f in "$DIR"/*.sh; do
  [ -e "$f" ] || continue
  b="$(basename "$f")"
  case "$b" in _*) continue ;; esac   # skip library files (_lib.sh etc.)
  if ! grep -q "$b" "$REG"; then
    echo "ORPHAN: $b (present in hooks/ but not referenced in hooks.json)" >&2
    orphans=$((orphans + 1))
  fi
done

if [ "$orphans" -gt 0 ]; then
  echo "FAIL: $orphans gate hook(s) shipped but unwired — wire it in hooks.json or remove it." >&2
  exit 1
fi
echo "OK: every gate hook in hooks/ is wired in hooks.json"
exit 0
