#!/usr/bin/env bash
# check-no-private-content.sh — fail-closed pre-publish scan for private/internal
# identifiers that must never ship in this public distribution.
#
# [CHANGE 2026-11-04] what: new pre-publish leak scan — fails if any fingerprinted
#   private term appears in the tree. why: a public distribution must not carry
#   internal hostnames, customer names, private paths or internal endpoints.
#   verify: seed a term in a fixture dir -> exit 1 + file:line; clean -> exit 0.
#
# The forbidden terms live in a PRIVATE fingerprints file supplied at run time
# (local file via --fingerprints, or the LEAK_FINGERPRINTS CI secret written to a
# temp file). This script hardcodes NO sensitive terms, so it is safe to publish.

set -uo pipefail

usage() {
  cat <<'EOF'
check-no-private-content.sh — fail-closed pre-publish leak scanner.

Usage: check-no-private-content.sh [TARGET_DIR] --fingerprints FILE
  TARGET_DIR      directory to scan (default: current directory)
  --fingerprints  private forbidden-terms file (required; or set LEAK_FINGERPRINTS_FILE)

Exit: 0 = clean · 1 = leak(s) found · 2 = config error (missing target/fingerprints — fail-closed).
Fingerprints file: one term per line; default match = case-insensitive literal;
  prefix a line with `re:` for an extended-regex pattern; lines starting with # are comments.
EOF
}

TARGET=""
FINGERPRINTS="${LEAK_FINGERPRINTS_FILE:-}"

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --fingerprints) FINGERPRINTS="${2:?--fingerprints needs a path}"; shift 2 ;;
    --fingerprints=*) FINGERPRINTS="${1#*=}"; shift ;;
    --) shift ;;
    *) TARGET="$1"; shift ;;
  esac
done
TARGET="${TARGET:-.}"

if [ ! -d "$TARGET" ]; then
  echo "ERROR: target dir not found: $TARGET (fail-closed)" >&2
  exit 2
fi
if [ -z "$FINGERPRINTS" ] || [ ! -f "$FINGERPRINTS" ]; then
  echo "ERROR: fingerprints file not provided/found (fail-closed — refusing to pass blind)." >&2
  echo "       pass --fingerprints FILE or set LEAK_FINGERPRINTS_FILE." >&2
  exit 2
fi

hits=0
while IFS= read -r raw || [ -n "$raw" ]; do
  term="$(printf '%s' "$raw" | tr -d '\r' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
  [ -z "$term" ] && continue
  case "$term" in \#*) continue ;; esac

  if [ "${term#re:}" != "$term" ]; then
    pat="${term#re:}"; gmode="-E"
  else
    pat="$term"; gmode="-F"
  fi

  matches="$(grep -rniI "$gmode" \
      --exclude-dir=.git --exclude-dir=node_modules \
      --exclude='*.bak' --exclude='*.bak.*' \
      -e "$pat" "$TARGET" 2>/dev/null || true)"

  if [ -n "$matches" ]; then
    hits=$((hits + 1))
    printf '### forbidden term: %s\n%s\n\n' "$term" "$matches" >&2
  fi
done < "$FINGERPRINTS"

if [ "$hits" -gt 0 ]; then
  echo "FAIL: $hits forbidden term(s) found in $TARGET — private content must not ship." >&2
  exit 1
fi

echo "OK: clean — no private-content leaks in $TARGET"
exit 0
