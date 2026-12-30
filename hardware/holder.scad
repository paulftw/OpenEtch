include <@scriptcad/scriptie/NopSCADlib/core.scad>
include <config.scad>

/* [Show] */
show_plate = true;
show_board = true;
show_clamps = true;
clamp_up = 0; // [0:0.5:8]

/* [Clamp] */
clamp_w = 17;
bolt_x = 10;
clamp_top = clamp_z + 12;
front = platform_y[0];
slack = 0.05;
lift = 8;
press = 1.5;

bridge_w = 6;
bridges = [-62, -37, 0, 22, 52];
slot_x = max_board_w / 2 + bolt_x;

function bite(t) = (wedge_open - t) / tan(wedge_a);

function is_free(x) = abs(x) <= slot_x && min([for (b = bridges) abs(x - b)]) >= bridge_w / 2 + screw_clearance_radius(M4_hex_screw);

function shift_x(w, t) = let (d = w / 2 - bite(t) + bolt_x)
    [for (a = [0 : 0.1 : 6], s = [1, -1]) if (is_free(a * s - d) && is_free(a * s + d)) a * s][0];

module lip_2d() {
    polygon([[0.1, -ledge_h], [front, -ledge_h], [front, lip_top - 1.5], [-wedge_open - 0.8, lip_top],
             [-wedge_open, lip_top], [-wedge_shut, lip_top - wedge_d], [0.1, lip_top - wedge_d]]);
}

module clamp_2d() {
    polygon([[0, -wedge_open], [0, -wedge_open - 0.8], [1.5, front], [clamp_w, front], [clamp_w, -slack],
             [wedge_d, -slack], [wedge_d, -wedge_shut]]);
}

module clamp(up = 0) {
    color(c_petg) translate([0, 0, up]) difference() {
        union() {
            linear_extrude(clamp_top) clamp_2d();
            translate([wedge_d + 1, 0, 0]) rotate([90, 0, 90]) linear_extrude(clamp_w - wedge_d - 1)
                polygon([[-slack, 0.1], [-wedge_open + 0.2, 0.1], [-wedge_open + 0.2, lip_top],
                         [-wedge_shut - 0.2, lip_top - wedge_d + 0.8], [-slack, lip_top - wedge_d + 0.8]]);
        }
        hull() for (z = [clamp_z - lift, clamp_z + press])
            translate([bolt_x, 0, z]) rotate([90, 0, 0]) cylinder(r = screw_clearance_radius(M4_hex_screw), h = 20, center = true, $fn = 24);
    }
    translate([bolt_x, 0, clamp_z]) rotate([90, 0, 0]) {
        translate([0, 0, -plate_t]) rotate([180, 0, 0]) screw(M4_hex_screw, 16);
        translate([0, 0, -front]) {
            washer(M4_washer);
            translate([0, 0, washer_thickness(M4_washer)]) wingnut(M4_wingnut);
        }
    }
}

module clamps(w, t, up = 0) {
    translate([shift_x(w, t), 0, 0]) for (s = [0, 1]) mirror([s, 0, 0])
        translate([w / 2 - bite(t), 0, 0]) clamp(up);
}

module board(w, t, shrink = 0) {
    color("#2f7d4f") translate([shift_x(w, t) - w / 2 + shrink, -t + shrink, lip_top - bite(t) + shrink])
        cube([w - 2 * shrink, t - 2 * shrink, blank_h]);
}

module plate() {
    color(c_print) difference() {
        union() {
            translate([-platform_w / 2, 0, -ledge_h]) cube([platform_w, plate_t, ledge_h + hang + z_car_h]);
            translate([-platform_w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(platform_w) lip_2d();
        }
        for (x = [-72 : 12 : 72]) translate([x - 3, -wedge_open, -ledge_h - 1]) cube([6, wedge_open, ledge_h + 1]);
        difference() {
            hull() for (s = [-1, 1]) translate([s * slot_x, 0, clamp_z])
                rotate([90, 0, 0]) cylinder(r = screw_clearance_radius(M4_hex_screw), h = 20, center = true, $fn = 24);
            for (x = bridges) translate([x - bridge_w / 2, -15, clamp_z - 5]) cube([bridge_w, 30, 10]);
        }
        for (s = [-1, 1], z = z_plate_bolts)
            translate([s * z_rod_x, 0, hang + z]) rotate([90, 0, 0]) cylinder(r = screw_clearance_radius(M4_dome_screw), h = 20, center = true, $fn = 24);
    }
}

module plate_bolts() {
    for (s = [-1, 1], z = z_plate_bolts) translate([s * z_rod_x, 0, hang + z]) rotate([90, 0, 0]) screw(M4_dome_screw, 10);
}

module platform(drop = 0, w = max_board_w, t = 1.6) {
    translate([0, 0, -drop]) {
        plate();
        plate_bolts();
        board(w, t);
        clamps(w, t);
    }
}

if (show_plate) {
    plate();
    plate_bolts();
}
if (show_board) board(max_board_w, 1.6);
if (show_clamps) clamps(max_board_w, 1.6, clamp_up);
