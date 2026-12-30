include <@scriptcad/scriptie/NopSCADlib/lib.scad>
include <config.scad>

module side_2d() {
    difference() {
        polygon([[front_y, base_z - panel_t], [back_y + panel_t, base_z - panel_t],
                 [back_y + panel_t, top_z], [-15, top_z], [front_y, 80]]);
        for (s = [-1, 1]) translate([x_rod_y, s * x_rod_z]) circle(d = rod_d, $fn = 48);
        translate([x_rod_y - 6, x_belt_z - 11]) square([12, 22]);
    }
}

module back_2d() {
    difference() {
        translate([frame_x - inner_w / 2, base_z]) square([inner_w, top_z - base_z]);
        translate([0, z_pulley_z]) {
            circle(NEMA_big_hole(NEMA17_40), $fn = 48);
            NEMA_screw_positions(NEMA17_40) circle(screw_clearance_radius(M3_cap_screw), $fn = 24);
        }
        translate([0, z_idler_z]) circle(screw_clearance_radius(M4_cap_screw), $fn = 24);
    }
}

module sides() {
    for (x = [-inner_w / 2 - panel_t, inner_w / 2])
        translate([frame_x + x, 0, 0]) rotate([90, 0, 90]) linear_extrude(panel_t) side_2d();
}

module back() {
    translate([0, back_y + panel_t, 0]) rotate([90, 0, 0]) linear_extrude(panel_t) back_2d();
}

module base() {
    translate([frame_x - inner_w / 2, front_y, base_z - panel_t]) cube([inner_w, back_y + panel_t - front_y, panel_t]);
}

module frame(show_sides = true) {
    color(c_panel) {
        back();
        base();
    }
    if (show_sides) color(c_panel, 0.25) sides();
}

frame();
