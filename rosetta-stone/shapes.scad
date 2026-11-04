// Part of rileytuttle's rosetta-stone OpenSCAD library.
// GPL v3 or later, non-commercial without consulting the author. See ../gpl-3.0.txt

// Prisms, regular polygons and tiling patterns.

include <../BOSL2/std.scad>
include <../BOSL2/rounding.scad>

module trapezoid3d(bottomwidth, topwidth, height, length, anchor=CENTER, spin=0, orient=UP, joint_top=0, joint_bot=0, joint_sides=0, chamfer=false) {
    splinesteps = chamfer ? 1 : 16;
    size = [bottomwidth, length, height];
    attachable(anchor=anchor, spin=spin, orient=orient, size=size) {
        rounded_prism(rect([bottomwidth, length]), rect([topwidth, length]), height=height, joint_top=joint_top, joint_bot=joint_bot, joint_sides=joint_sides, splinesteps=splinesteps);
        children();
    }
}

module regular_polygon_3d(sides, r, height, spin=0, orient=UP, anchor=CENTER)
{
    attachable(spin=spin, orient=orient, anchor=anchor, size=[2*r, 2*r, height]) {
        down(height/2)
        linear_extrude(height) {
            circle(r=r, $fn=sides);
        }
        children();
    }
}

module hexagon3d(r,minor_width,height,spin=0, orient=UP, anchor=CENTER)
{
    assert(!(r == undef && minor_width == undef));
    rad = r==undef ?
        minor_width / (2 * sin(60)) :
        r;
    echo(str("major diam of hexagon is ", rad));
    attachable(size=[0, 0, height], anchor=anchor, spin=spin, orient=orient) {
        regular_polygon_3d(6, rad, height);
        children();
    }
}


module hexagonal_pattern(size=[100,100,10], hexagon_r=10, span=2, spin=0, orient=UP, anchor=CENTER) {
  echo(str("size=", size));
  nxcopies = ceil(size[0] / (hexagon_r + span/2)) + 1;
  nycopies = ceil(size[1] / (sqrt(3) * (hexagon_r + span/2))) + 1;
  echo(str(nxcopies, " hexagons in x direction"));
  echo(str(nycopies, " hexagons in y direction"));
  attachable(size=size, anchor=anchor, spin=spin, orient=orient) {
    linear_extrude(height=size[2], center=true)
    grid_copies(n=[nxcopies, nycopies], spacing=hexagon_r*2 + span, stagger=true) regular_ngon(n=6, ir=hexagon_r, spin=30);
    children();
  }
}
