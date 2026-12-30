include <@scriptcad/scriptie/NopSCADlib/lib.scad>
include <config.scad>
use <sarrus.scad>

/* [Position] */
spindle_offset = 0; // [0:0.5:5]

motor = geared_steppers[0];

module at_drive(z = 0) translate([drive_xy.x, drive_xy.y, z]) children();

module drive_ears() at_drive(drive_z) rotate(drive_at) for (s = [-1, 1])
    translate([gs_offset(motor), s * gs_pitch(motor) / 2, 0]) children();

module drive_platform(h) {
    at_drive(drive_z) rotate(drive_at) translate([gs_offset(motor), 0, 0]) cylinder(d = gs_diameter(motor), h = h, $fn = 64);
    hull() drive_ears() cylinder(d = gs_lug_w(motor) + 1, h = h, $fn = 32);
}

module coupler() {
    color(c_petg) difference() {
        translate([0, 0, drive_z + 3]) cylinder(d = 11, h = 14, $fn = 48);
        translate([0, 0, drive_nut_z]) cylinder(r = nut_trap_radius(M4_nut), h = 10, $fn = 6);
        intersection() {
            translate([0, 0, drive_z]) cylinder(d = gs_shaft_d(motor) + 0.1, h = 12, $fn = 32);
            translate([-5, -gs_shaft_flat(motor) / 2 - 0.05, drive_z]) cube([10, gs_shaft_flat(motor) + 0.1, 12]);
        }
    }
}

module y_drive(p = 0) {
    nut_t = nut_thickness(M4_nut);
    at_drive() {
        translate([0, 0, drive_z]) rotate(drive_at - 90) rotate([180, 0, 0]) geared_stepper(motor);
        coupler();
        for (i = [0, 1]) translate([0, 0, drive_nut_z + i * nut_t]) nut(M4_nut);
        translate([0, 0, drive_nut_z + 2 * nut_t + bb_width(BB624) / 2]) ball_bearing(BB624);
        translate([0, 0, drive_nut_z + drive_screw / 2]) studding(4, drive_screw);
        translate([0, 0, sarrus_z + sarrus_base + sarrus_h() + sarrus_foot + ring_t - nut_well + 0.05 - p]) nut(M4_nut);
    }
    drive_ears() rotate([180, 0, 0]) translate([0, 0, gs_lug_t(motor)]) screw(M3_dome_screw, 6);
}

y_drive(spindle_offset);
