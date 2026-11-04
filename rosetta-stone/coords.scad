// Part of rileytuttle's rosetta-stone OpenSCAD library.
// GPL v3 or later, non-commercial without consulting the author. See ../gpl-3.0.txt

// Coordinate math and anchor-name helpers.

function polar_to_cart(r, theta) = [r*cos(theta), r*sin(theta)];
function cart_to_polar(x, y) = [sqrt(x^2+y^2), atan(y/x)];

function get_sequential_anchor_names(prefix, number_of_anchors=4) = [
        for (i=[0:number_of_anchors-1]) str(prefix,i)
    ];

function rotate_coords(coords, angle) = [
    coords[0] * cos(angle) - coords[1] * sin(angle),
    coords[0] * sin(angle) + coords[1] * cos(angle)
];

function dist_between_points2d(p1, p2) = sqrt((p1[0]-p2[0])^2 + (p1[1]-p2[1])^2);
function angle_between_points2d(p1, p2) = atan2(p2[1]-p1[1],p2[0]-p1[0]);
