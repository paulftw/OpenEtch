include <@scriptcad/scriptie/NopSCADlib/core.scad>
include <config.scad>

/* [Show] */
explode = false;
show_plate = true;
show_lip = true;
show_board = true;
show_clamps = true;
clamp_up = 0; // [0:0.5:8]
key_shown = 0; // [0:1:3]
show_cap = false;
show_wheel = false;
board_w = 128; // [20:1:128]
board_t = 1.6; // [0.4:0.2:2.4]

/* [Clamp] */
clamp_w = 17;
clamp_top = clamp_z + 12;
front = platform_y[0];
slack = 0.05;
press = 1.5;
wheel_d = 20;
wheel_h = 7;
wheel_floor = 2.5;
drain_d = 4;

function is_free(x) = len([for (i = [0 : right_n - 1])
    if (x >= right_slots[i][0] && x <= right_slots[i][1] && abs(x - key_x[i]) >= slot_w) i]) > 0;

function bolts(w, t) = let (span = w + 2 * reach(t))
    [for (l = [max_board_w / 2 + reach(t) : -0.1 : -left_slot[1]]) if (is_free(span - l)) [-l, span - l]][0];

module bolt_hole(x, z, r = slot_w / 2) {
    translate([x, 0, z]) rotate([90, 0, 0]) cylinder(r = r, h = 20, center = true, $fn = 32);
}

module bolt_cap() {
    color(c_petg) difference() {
        linear_extrude(cap_t) intersection() {
            circle(d = cap_d, $fn = 64);
            square([cap_d, cap_h], center = true);
        }
        translate([0, 0, -1]) cylinder(d = slot_w, h = cap_t, $fn = 32);
        translate([0, 0, cap_floor]) cylinder(r = screw_head_radius(M4_hex_screw) + 0.2, h = cap_t, $fn = 6);
    }
}

module wheel() {
    color(c_petg) difference() {
        linear_extrude(wheel_h) difference() {
            circle(d = wheel_d, $fn = 64);
            for (a = [0 : 36 : 324]) rotate(a) translate([wheel_d / 2 + 1.2, 0]) circle(r = 2.4, $fn = 24);
        }
        translate([0, 0, -1]) cylinder(d = slot_w, h = wheel_h, $fn = 32);
        translate([0, 0, wheel_floor]) cylinder(r = nut_radius(M4_nut) + 0.2, h = wheel_h, $fn = 6);
    }
}

module lip_2d() {
    polygon([[0, -ledge_h], [front, -ledge_h], [front, lip_top - 1.5], [-wedge_open - 0.8, lip_top],
             [-wedge_open, lip_top], [-wedge_shut, lip_top - wedge_d], [0, lip_top - wedge_d]]);
}

module dovetail(y, z, c = 0) {
    polyhedron([for (a = z, b = y, s = [-1, 1]) [s * (hook_half(b, a) + c), b, a]],
        [[0, 1, 3, 2], [4, 5, 1, 0], [6, 7, 5, 4], [5, 7, 3, 1], [7, 6, 2, 3], [6, 4, 0, 2]]);
}

module hook() {
    dovetail([0.15, plate_t], [-ledge_h, hook_top], -0.02);
    translate([-hook_w / 2 + 0.02, -0.5, -ledge_h]) cube([hook_w - 0.04, 1, lip_floor]);
}

module hook_hole() {
    half = hook_half(plate_t, hook_top) + 0.4;
    dovetail([-1, plate_t + 1], [-ledge_h - 1, hook_top + 0.1]);
    translate([-half, -1, hook_top]) cube([2 * half, plate_t + 2, hook_l + 0.5]);
}

module lip() {
    color(c_print) {
        difference() {
            translate([-platform_w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(platform_w) lip_2d();
            for (x = hook_x, s = [-1, 1]) translate([x + s * hook_pitch / 3, drain_d / 2 - wedge_open, -ledge_h - 1])
                cylinder(d = drain_d, h = ledge_h + 1, $fn = 32);
        }
        for (x = hook_x) translate([x, 0, 0]) hook();
    }
}

module clamp_2d() {
    polygon([[0, -wedge_open], [0, -wedge_open - 0.8], [1.5, front], [clamp_w, front], [clamp_w, -slack],
             [wedge_d, -slack], [wedge_d, -wedge_shut]]);
}

module clamp(up = 0, e = 0) {
    color(c_petg) translate([0, -35 * e, up]) difference() {
        union() {
            linear_extrude(clamp_top) clamp_2d();
            translate([wedge_d + 1, 0, 0]) rotate([90, 0, 90]) linear_extrude(clamp_w - wedge_d - 1)
                polygon([[-slack, 0.1], [-wedge_open + 0.2, 0.1], [-wedge_open + 0.2, lip_top],
                         [-wedge_shut - 0.2, lip_top - wedge_d + 0.8], [-slack, lip_top - wedge_d + 0.8]]);
        }
        hull() for (z = [clamp_z - clamp_lift, clamp_z + press])
            translate([bolt_x, 0, z]) rotate([90, 0, 0]) cylinder(r = screw_clearance_radius(M4_hex_screw), h = 20, center = true, $fn = 24);
    }
    translate([bolt_x, 0, clamp_z + max(0, up - clamp_lift)]) rotate([90, 0, 0]) {
        translate([0, 0, -plate_t - 15 * e]) rotate([180, 0, 0]) {
            bolt_cap();
            translate([0, 0, cap_floor + 20 * e]) screw(M4_hex_screw, 16);
        }
        translate([0, 0, -front + 50 * e]) {
            wheel();
            translate([0, 0, wheel_floor + 12 * e]) nut(M4_nut);
        }
    }
}

module clamps(w, t, up = 0, e = 0) {
    b = bolts(w, t);
    translate([b[0] + bolt_x, 0, 0]) mirror([1, 0, 0]) clamp(up, e);
    translate([b[1] - bolt_x, 0, 0]) clamp(up, e);
}

module key_clamp(i, up) {
    translate([key_x[i] - bolt_x, 0, 0]) clamp(up);
}

module board(w, t, shrink = 0) {
    color("#2f7d4f") translate([bolts(w, t)[0] + reach(t) + shrink, -t + shrink, lip_top - bite(t) + shrink])
        cube([w - 2 * shrink, t - 2 * shrink, blank_h]);
}

module channel() {
    half = cap_h / 2 + 0.25;
    straight = 3;
    flare = rib_h - straight;
    gap = key_d / 2;
    translate([0, 0, clamp_z]) difference() {
        translate([-rib_w / 2, plate_t - 1, -rib_z]) cube([rib_w, rib_h + 1, 2 * rib_z]);
        translate([-rib_w / 2 - 1, plate_t, 0]) rotate([90, 0, 90]) linear_extrude(rib_w + 2)
            polygon([[-2, -half], [straight, -half], [rib_h, -half - flare], [rib_h + 1, -half - flare],
                     [rib_h + 1, half + flare], [rib_h, half + flare], [straight, half], [-2, half]]);
        for (x = key_x) translate([x, plate_t + 15, 0]) rotate([90, 0, 0]) linear_extrude(17)
            polygon([[-gap - 1.5, 0], [-gap - 1.5, half], [-gap, half + 1.5], [-gap, 20],
                     [gap, 20], [gap, half + 1.5], [gap + 1.5, half], [gap + 1.5, 0]]);
    }
}

module plate() {
    color(c_print) difference() {
        union() {
            translate([-platform_w / 2, 0, -ledge_h]) cube([platform_w, plate_t, ledge_h + hang + z_car_h]);
            channel();
        }
        for (x = hook_x) translate([x, 0, 0]) hook_hole();
        hull() for (x = left_slot) bolt_hole(x, clamp_z);
        for (s = right_slots) hull() for (x = s) bolt_hole(x, clamp_z);
        for (x = key_x) {
            hull() for (z = [0, key_rise]) bolt_hole(x, clamp_z + z);
            bolt_hole(x, clamp_z + key_rise, key_d / 2);
        }
        for (x = [-z_rod_x, z_rod_x], z = z_plate_bolts) {
            bolt_hole(x, hang + z);
            translate([x, 0, hang + z]) rotate([90, 0, 0]) screw_countersink(M4_cs_cap_screw);
        }
    }
}

module plate_bolts() {
    for (s = [-1, 1], z = z_plate_bolts) translate([s * z_rod_x, 0, hang + z]) rotate([90, 0, 0]) screw(M4_cs_cap_screw, 10);
}

module platform(drop = 0, w = max_board_w, t = 1.6) {
    translate([0, 0, -drop]) {
        plate();
        lip();
        plate_bolts();
        board(w, t);
        clamps(w, t);
    }
}

e = explode ? 1 : 0;
if (show_plate) {
    plate();
    translate([0, -20 * e, 0]) plate_bolts();
}
if (show_lip) translate([0, -35 * e, -20 * e]) lip();
if (show_board) translate([0, -15 * e, 0]) board(board_w, board_t);
if (show_clamps) clamps(board_w, board_t, clamp_up, e);
if (key_shown > 0) key_clamp(key_shown - 1, clamp_lift + key_rise);
if (show_cap) translate([0, -40, 0]) bolt_cap();
if (show_wheel) translate([30, -40, 0]) wheel();
