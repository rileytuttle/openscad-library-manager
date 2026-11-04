#!/usr/bin/env bash
# Parse every tracked .scad and fail on any warning.
#
# Uses --export-format=ast so OpenSCAD parses without rendering: fast enough to
# run on every commit (~0.07s for a file with a bad include, ~2s for one that
# pulls in all of BOSL2). --hardwarnings turns "Can't open include file" into a
# non-zero exit, which plain rendering does NOT do -- it warns, writes an empty
# STL, and exits 0.
#
# Only WARNING:/ERROR: lines count as failures. Matching positively matters:
# BOSL2 reports some problems through echo(), and a multi-line echo's later
# lines do not carry the ECHO: prefix, so an exclusion filter leaks them.
#
# Needs no environment setup: every include is relative to the including file.
#
# usage: tools/check.sh [path ...]      (default: everything tracked)
set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
jobs="${JOBS:-8}"
list=$(mktemp); report=$(mktemp)
trap 'rm -f "$list" "$report"' EXIT

if [ "$#" -gt 0 ]; then
    printf '%s\n' "$@"
else
    git -C "$root" ls-files '*.scad' | sed "s|^|$root/|"
fi > "$list"

total=$(wc -l < "$list")

check_one() {
    local f="$1" rel="${1#"$2"/}" out
    out=$(cd "$(dirname "$f")" && env -u OPENSCADPATH openscad \
            --hardwarnings --export-format=ast -o /dev/null "$(basename "$f")" 2>&1 \
          | grep -E '^(WARNING|ERROR):')
    [ -n "$out" ] && printf '%s: %s\n' "$rel" "$(printf '%s' "$out" | head -1)"
    return 0
}
export -f check_one

xargs -a "$list" -P "$jobs" -I@ bash -c 'check_one "$1" "$2"' _ @ "$root" > "$report"

sort "$report"
bad=$(wc -l < "$report")
echo
if [ "$bad" -eq 0 ]; then
    echo "ok: $total .scad files parse clean"
else
    echo "FAIL: $bad of $total .scad files have warnings"
    exit 1
fi
