include <../BOSL2/std.scad>
include <../BOSL2/screws.scad>

// thickness=10; //TODO: calc from screw or nut
slit_height=(3/8) * INCH;
slit_tab_height = 7;
// additional_fudge_factor = 3;
additional_fudge_factor = 0;
tab_length = 12;
one_u_length = 3*INCH;
rounding_r = 3;
nub_d = 1.75;
hook_depth = 4;

module slatwall_adapter(u_count=3, thickness=10, depth=8, anchor=CENTER, orient=UP, spin=0, rounding=true) {
  rounding_outside_r = rounding ? rounding_r : 0;
  attachable(anchor=anchor, orient=orient, spin=spin, size=[depth, (one_u_length*u_count)+slit_height, thickness]) {
    cuboid([depth, (one_u_length*u_count)+slit_height, thickness], rounding=rounding_outside_r, edges=[FRONT+LEFT, BACK+LEFT]) {
      position(RIGHT+FRONT) cuboid([tab_length, slit_height,thickness], anchor=FRONT+LEFT, rounding=rounding_r, edges=[FRONT+RIGHT, BACK+RIGHT]) position(RIGHT+BACK) left(5) cyl(d=nub_d, l=thickness);
      position(BACK+RIGHT) cuboid([tab_length, slit_height, thickness], anchor=BACK+LEFT, rounding=rounding_r, edges=FRONT+RIGHT) position(RIGHT+BACK) cuboid([hook_depth, 8, thickness], anchor=FRONT+RIGHT, rounding=hook_depth/2, edges=[BACK+LEFT, BACK+RIGHT]);
      // put for loop for everything over 1 u, and go 3 inches * i up from the bottom and place
      if (u_count > 1)
      {
        for (i=[1 : u_count-1]) {
          position(FRONT+RIGHT)
          // back(slit_height/2)
          back(additional_fudge_factor/2)
          back(one_u_length*i) cuboid([tab_length, slit_height, thickness], anchor=LEFT, rounding=rounding_r, edges=FRONT+RIGHT) position(RIGHT+BACK) {
            cuboid([hook_depth, depth, thickness], rounding=hook_depth/2, anchor=FRONT+RIGHT, edges=[BACK+LEFT, BACK+RIGHT]);
            left(5) cyl(d=nub_d, l=thickness);
          }
        }
      }
    }
    children();
  }
}