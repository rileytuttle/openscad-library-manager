# examples

Runnable files. Open one in OpenSCAD and it renders — that is the difference between this
directory and the library directories, where a file must be safe to `include`.

Two things live here:

- **Customizer entry points** — set the parameters at the top, render, export.
- **Remembered patterns** — "how did I do X", kept as something that actually compiles.

Every file here must compile standalone, which is what `tools/check.sh` enforces. That matters:
`compliant-fins.scad` and `sheetmetal.scad` were deleted in 2024 while three files still
referenced them, and nothing noticed for a year because nothing ever tried to build them.

| file | what it shows |
|---|---|
| `wingnut.scad` | a wingnut sized to a given screw profile — customizer entry point |
| `double-ball-socket-arm.scad` | a two-ended ball socket arm — customizer entry point |
| `bearing-plate.scad` | `bearing_plate()` with a matched dimension set, `sim_bearings()` as a child for visualisation |
| `hexagon-pattern.scad` | `hexagonal_pattern()`, and how to diff it as a perforation mask |
| `sheetmetal-bend.scad` | chained `sheetmetal_bend()` sections inside `flatten()`, laid out flat for a DXF cutting pattern |
