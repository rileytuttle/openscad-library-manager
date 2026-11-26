include <../BOSL2/std.scad>

$fn=50;
thickness=10; //TODO: calc from screw or nut
slit_height=7; // 6.84 was close to og
// slit_height=6.84;
// additional_fudge_factor = 3;
additional_fudge_factor = 0;
tab_length = 12;
one_u_length = 3*INCH;
rounding_r = 3;

module slatwall_adapter(u_count=3, anchor=CENTER, orient=UP, spin=0) {
  attachable(anchor=anchor, orient=orient, spin=spin, size=[8, one_u_length*u_count, thickness]) {
    #cuboid([8, (one_u_length*u_count)+additional_fudge_factor, thickness], rounding=rounding_r, edges=[FRONT+LEFT, BACK+LEFT], anchor=FRONT+LEFT+BOTTOM) {
      position(RIGHT+FRONT) cuboid([tab_length, slit_height,thickness], anchor=FRONT+LEFT, rounding=rounding_r, edges=[FRONT+RIGHT, BACK+RIGHT]) position(RIGHT+BACK) left(5) cyl(d=3, l=thickness);
      position(BACK+RIGHT) cuboid([tab_length, slit_height, thickness], anchor=BACK+LEFT, rounding=rounding_r, edges=FRONT+RIGHT) position(RIGHT+BACK) cuboid([3, 8, thickness], anchor=FRONT+RIGHT, rounding=1.5, edges=[BACK+LEFT, BACK+RIGHT]);
      // put for loop for everything over 1 u, and go 3 inches * i up from the bottom and place
      if (u_count > 1)
      {
        for (i=[1 : u_count-1]) {
          position(FRONT+RIGHT)
          // back(slit_height/2)
          back(additional_fudge_factor/2)
          back(one_u_length*i) cuboid([tab_length, slit_height, thickness], anchor=LEFT, rounding=rounding_r, edges=FRONT+RIGHT) position(RIGHT+BACK) {
            cuboid([3, 8, thickness], rounding=1.5, anchor=FRONT+RIGHT, edges=[BACK+LEFT, BACK+RIGHT]);
            left(5) cyl(d=3, l=thickness);
          }
        }
      }
    }
    children();
  }
}

slatwall_adapter();