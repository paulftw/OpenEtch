include <@scriptcad/scriptie/NopSCADlib/lib.scad>
include <config.scad>

module x_brackets() translate([frame_x, 0, 0]) {
    side = inner_w / 2 + panel_t;
    r = 21.5;
    color(c_print) {
        difference() {
            union() {
                translate([x_motor_x - r, x_rod_y + 8, x_belt_z - r]) cube([-side - x_motor_x + r, 4, 2 * r]);
                translate([-side - 4, x_rod_y + 8, x_belt_z - r]) cube([4, 40, 2 * r]);
            }
            translate([x_motor_x, x_rod_y + 10, x_belt_z]) rotate([90, 0, 0]) {
                cylinder(r = NEMA_big_hole(NEMA17_40), h = 10, center = true, $fn = 48);
                NEMA_screw_positions(NEMA17_40) cylinder(r = screw_clearance_radius(M3_cap_screw), h = 10, center = true, $fn = 24);
            }
        }
        difference() {
            union() {
                translate([side, x_rod_y + 5, x_belt_z - 12]) cube([x_idler_x - side + 10, 5, 24]);
                translate([x_idler_x, x_rod_y + 6, x_belt_z]) rotate([90, 0, 0]) cylinder(d = 7, h = 6 - pulley_height(GT2x20_toothed_idler) / 2, $fn = 48);
            }
            translate([x_idler_x, x_rod_y + 7, x_belt_z]) rotate([90, 0, 0]) cylinder(r = screw_clearance_radius(M4_cap_screw), h = 10, center = true, $fn = 24);
        }
        translate([side, x_rod_y + 5, x_belt_z - 12]) cube([4, 30, 24]);
    }
}

module x_axis() {
    x_brackets();
    translate([frame_x, 0, 0]) {
    for (s = [-1, 1]) translate([0, x_rod_y, s * x_rod_z]) rotate([0, 90, 0]) rod(d = rod_d, l = x_rod_l);

    translate([x_motor_x, x_rod_y + 12, x_belt_z]) rotate([90, 0, 0]) NEMA(NEMA17_40);
    translate([x_motor_x, x_rod_y + 8, x_belt_z]) rotate([90, 0, 0]) NEMA_screw_positions(NEMA17_40) screw(M3_cap_screw, 8);
    translate([x_idler_x, x_rod_y - pulley_height(GT2x20_toothed_idler) / 2, x_belt_z]) rotate([90, 0, 0]) screw(M4_cap_screw, 20);
    translate([x_idler_x, x_rod_y + 10, x_belt_z]) rotate([-90, 0, 0]) nut(M4_nut);
    translate([x_motor_x, x_rod_y, x_belt_z]) rotate([90, 0, 0]) pulley_assembly(GT2x20ob_pulley);
    translate([x_idler_x, x_rod_y, x_belt_z]) rotate([90, 0, 0]) pulley_assembly(GT2x20_toothed_idler);
    translate([0, x_rod_y, 0]) rotate([90, 0, 0])
        belt(GT2x6, [[x_motor_x, x_belt_z, GT2x20ob_pulley], [x_idler_x, x_belt_z, GT2x20_toothed_idler]]);
    }
}

x_axis();
