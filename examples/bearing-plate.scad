// Example: a ball-bearing thrust plate, showing bearing_plate() driven by a
// matched set of dimensions plus sim_bearings() as a child for visualisation.
include <../rosetta-stone/ball-bearings.scad>

$fn = 50;

module example_bearing_plate() {
    screw_name = "M7-1";
    plate_size=[30,30,10];
    bearing_diam = 6;
    channel_bearing_diam = 6.25;
    roll_portion = 0.2; // percentage of ball exposed to be rolled on
    exposed_ball_portion = roll_portion * channel_bearing_diam;
    channel_radius = 9.75;
    n_bearings = 10;
    flat_height = 4;
    flat_diam = channel_bearing_diam-1;
    threaded_portion = plate_size[2] - (channel_bearing_diam-exposed_ball_portion)-(flat_height-channel_bearing_diam/2);
    bearing_plate(
        plate_size,
        channel_bearing_diam,
        exposed_ball_portion,
        channel_radius,
        flat_height,
        screw_name) {
        position("bearing-center")
        sim_bearings(channel_radius, bearing_diam, n_bearings);
        // position("bearing-center")
        // translate([channel_radius, 0, 0])
        // fill_plug(screw_name, threaded_portion, flat_height, flat_diam, channel_bearing_diam, channel_radius, anchor=BOTTOM, orient=DOWN);
    }
}

example_bearing_plate();
