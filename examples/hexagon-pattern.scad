// Example: hexagonal_pattern() as a cutting mask.
// This is the call that used to sit at the bottom of rosetta-stone/hexagon-pattern.scad,
// where any `include` of the library dropped this panel into the consumer's model.
include <../rosetta-stone/shapes.scad>

hexagonal_pattern(size=[100, 100, 5 + 1], hexagon_r=12, span=4);

// To use it as a mask rather than a solid, diff it out of the plate you want perforated:
//
// diff()
// cuboid([100, 100, 5])
//     tag("remove") hexagonal_pattern(size=[100 - 5, 100 - 5, 5 + 1], hexagon_r=12, span=4);
