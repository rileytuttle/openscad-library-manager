# openscad-library-manager

The OpenSCAD libraries rileytuttle uses regularly, plus `rosetta-stone` — a scrapbook of
patterns worth remembering. Other project repos depend on this one as a submodule.

## Setup

```sh
git clone --recursive <repo>        # or: git submodule update --init --recursive
```

That's the whole setup. There is nothing to install, no environment variable to export, and
no symlink to create.

## The include convention

**Every include is a path relative to the including file.** Nothing relies on a library
search path:

```openscad
// a model at the repo root
include <openscad-library-manager/BOSL2/std.scad>
include <openscad-library-manager/rosetta-stone/std.scad>

// a model one directory deep
include <../openscad-library-manager/BOSL2/std.scad>

// a model two directories deep
include <../../openscad-library-manager/BOSL2/std.scad>
```

Inside this repo, files reach each other the same way — relative, never prefixed:

```openscad
// rosetta-stone/handles.scad
include <../BOSL2/std.scad>
include <std.scad>                  // a sibling, not <rosetta-stone/std.scad>
```

### Why not OPENSCADPATH or the user library path

Both were tried and abandoned. `OPENSCADPATH` is not inherited by snap or flatpak builds, and
the user library path (`~/.local/share/OpenSCAD/libraries`) is sandboxed away from flatpak
entirely. Relative paths work in every OpenSCAD build, native or containerized, and there is no
setup step to forget on a new machine.

The tradeoff is that a file's depth is baked into its includes, so **moving a `.scad` file breaks
every include in it**. That is not hypothetical: commit `003288a` moved four files out of
`rosetta-stone/` and left 15 includes across both repos pointing at nothing for a year. Run
`tools/check.sh` after moving anything.

## Layout

| path | what it is |
|---|---|
| `BOSL2/` | submodule — the Belfry OpenSCAD library, pinned at a tag |
| `gridfinity-rebuilt-openscad/` | submodule |
| `threads-scad/` | submodule |
| `vendor/` | third-party code: `RJ45KeystoneReceiver/` (submodule), `ikea_skadis/` (no upstream repo, plain files) |
| `rosetta-stone/` | authored utility library — the pattern scrapbook |
| `ball-mount/` | authored library for ball-mount parts |
| `tmat/` | authored library for t-slot mat blocks |
| `examples/` | runnable files: open one and it renders |
| `tools/` | `check.sh`, `lint-include-safe.sh` |

## Library files vs examples

A **library file** (`rosetta-stone/`, `ball-mount/`, `tmat/`) defines modules, functions and
constants and does nothing else. No top-level geometry, no `$fn`/`$fa`/`$fs` assignment.
Constants like `INCH = 25.4` are the point of `include` and belong here.

An **example** (`examples/`) renders something when you open it, and must compile standalone.
This is where a parameters-then-call customizer file goes, and where "how did I do X" lives.

Both rules exist because both have been broken in ways that were hard to notice:
`hexagon-pattern.scad` ended in a bare `hexagonal_pattern(...)` call, so including it dropped a
100×100 panel into the consumer's model, and `handles.scad` set `$fn=50`, silently overriding the
facet count of every model that included it. `tools/lint-include-safe.sh` now enforces both.

## Checking

```sh
tools/lint-includes.sh         # fast: every include resolves (seconds)
tools/check.sh                 # thorough: OpenSCAD parses and evaluates every model (minutes)
tools/check.sh path/to/one.scad
tools/lint-include-safe.sh     # library files must be safe to include
```

`check.sh` exists because **OpenSCAD does not fail on a missing include** — it prints a warning,
renders nothing where the missing modules were, writes the output file, and exits 0:

```
$ openscad --export-format=binstl -o /dev/null washer.scad
WARNING: Can't open include file 'BOSL2/std.scad'.
WARNING: Ignoring unknown module 'tube' in file washer.scad, line 9
exit=0
```

`check.sh` runs OpenSCAD with `--hardwarnings --export-format=ast`, which turns that warning into
a non-zero exit. Note that `ast` export still *evaluates* each model, so a repo-wide run takes
minutes, not seconds — it belongs in CI.

`lint-includes.sh` is the commit-time guard instead: it resolves every include path without
running OpenSCAD at all, so it finishes in seconds. That is sufficient to catch the failure this
repo actually keeps hitting — a file moves and the includes pointing at it go stale — because
there is no search path to fall back on when a relative path is wrong.

## Updating a library

```sh
cd BOSL2 && git checkout v2.0.800 && cd ..
tools/check.sh && git commit -am 'bump BOSL2 to v2.0.800'
```

Submodules are pinned deliberately, so a model opened in two years still renders the way it did
when it was designed. Note that OpenSCAD has no package manager and cannot include by URL —
`include`/`use`/`import` are filesystem-only ([openscad#3124](https://github.com/openscad/openscad/issues/3124)
has been open since 2019) — so a pinned checkout is the mechanism available.
