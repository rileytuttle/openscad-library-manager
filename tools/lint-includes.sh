#!/usr/bin/env bash
# Verify every include/use target actually exists, without running OpenSCAD.
#
# Instant, because it is pure path resolution. This catches the exact failure
# this repo keeps hitting -- a file moves, and the includes pointing at it go
# stale silently -- so it is cheap enough to run on every commit. For the
# thorough pass (unknown modules, bad arguments, real parse errors) use
# check.sh, which actually evaluates each model and takes minutes.
#
# Every include here is relative to the including file; there is no search path
# to fall back on, which is what makes a static check sufficient.
#
# usage: tools/lint-includes.sh [path ...]      (default: everything tracked)
set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# default scope: both this repo and its parent, if we are a submodule
if [ "$#" -gt 0 ]; then
    files=("$@")
else
    mapfile -t files < <(
        git -C "$root" ls-files '*.scad' | sed "s|^|$root/|"
        parent="$(cd "$root/.." && git rev-parse --show-toplevel 2>/dev/null)" || true
        [ -n "${parent:-}" ] && [ "$parent" != "$root" ] &&
            git -C "$parent" ls-files '*.scad' | sed "s|^|$parent/|"
    )
fi

bad=0 n=0
for f in "${files[@]}"; do
    [ -e "$f" ] || continue
    n=$((n+1))
    dir="$(dirname "$f")"
    while IFS=$'\t' read -r lineno target; do
        [ -n "$target" ] || continue
        if [ ! -e "$dir/$target" ]; then
            printf '%s:%s: unresolved include <%s>\n' \
                   "$(realpath --relative-to="$(pwd)" "$f")" "$lineno" "$target"
            bad=$((bad+1))
        fi
    done < <(grep -nE '^[[:space:]]*(include|use)[[:space:]]*<[^>]+>' "$f" \
             | sed -E 's/^([0-9]+):[[:space:]]*(include|use)[[:space:]]*<([^>]+)>.*/\1\t\3/')
done

echo
if [ "$bad" -eq 0 ]; then
    echo "ok: every include in $n .scad file(s) resolves"
else
    echo "FAIL: $bad unresolved include(s)"
    exit 1
fi
