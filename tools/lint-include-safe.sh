#!/usr/bin/env bash
# Enforce that library files are safe to `include`.
#
# A library file must define modules, functions and constants and do nothing
# else. Two things make an include unsafe, and both have bitten this repo:
#   - top-level geometry: rosetta-stone/hexagon-pattern.scad ended with a bare
#     hexagonal_pattern(...) call, so including it dropped a 100x100 panel into
#     the consumer's model
#   - top-level $fn/$fa/$fs: rosetta-stone/handles.scad set $fn=50, silently
#     overriding the facet count of every model that included it
#
# examples/ is exempt -- rendering something when opened is the whole point there.
set -uo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LIBDIRS=(rosetta-stone ball-mount tmat)

bad=0
for d in "${LIBDIRS[@]}"; do
    for f in "$root/$d"/*.scad; do
        [ -e "$f" ] || continue
        rel="${f#"$root"/}"
        while IFS=: read -r n line; do
            [ -n "$n" ] || continue
            echo "$rel:$n: top-level \$f* assignment in a library file: $line"
            bad=$((bad+1))
        done < <(grep -nE '^\$f[nas][[:space:]]*=' "$f")
        while IFS=: read -r n line; do
            [ -n "$n" ] || continue
            echo "$rel:$n: top-level geometry call in a library file: $line"
            bad=$((bad+1))
        done < <(grep -nE '^[a-z_][a-zA-Z0-9_]*[[:space:]]*\(' "$f" \
                 | grep -vE ':(module|function|include|use|echo|assert)[[:space:](]')
    done
done

echo
if [ "$bad" -eq 0 ]; then
    echo "ok: all library files are include-safe"
else
    echo "FAIL: $bad include-safety violation(s)"
    exit 1
fi
