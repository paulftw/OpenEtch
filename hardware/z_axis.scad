include <@scriptcad/scriptie/NopSCADlib/lib.scad>
include <config.scad>
use <bushing.scad>

module z_carriage() {
    tower = 24;
    belt_clamp_z = 30;
    color(c_print) difference() {
        union() {
            for (s = [-1, 1]) translate([s * z_rod_x - tower / 2, platform_y[1], 0])
                cube([tower, z_rod_y + 11 - platform_y[1], z_car_h]);
            translate([-z_rod_x, z_rod_y + 3, 0]) cube([2 * z_rod_x, 8, z_car_h]);
            translate([-rib_w / 2, platform_y[1] + rib_h + 0.1, 0]) cube([rib_w, 4.4, 18]);
            translate([1, z_rod_y + 10, belt_clamp_z - 8]) cube([11, z_belt_y + 4 - z_rod_y - 10, 16]);
        }
        for (s = [-1, 1]) translate([s * z_rod_x, z_rod_y, 0]) bushing_bore(z_car_h);
        translate([-rib_w / 2 - 1, platform_y[1] - 1, -1]) cube([rib_w + 2, rib_h + 1.1, clamp_z - hang + rib_z + 1.3]);
        for (x = key_x) translate([x - key_d / 2, platform_y[1] - 1, clamp_z - hang]) cube([key_d, rib_h + 1.1, key_rise + key_d / 2 + 0.5]);
        for (s = [-1, 1], z = z_plate_bolts) translate([s * z_rod_x, platform_y[1], z]) rotate([90, 0, 0]) insert_hole(F1BM4, 2);
    }
    for (s = [-1, 1], z = z_plate_bolts) translate([s * z_rod_x, platform_y[1], z]) rotate([90, 0, 0]) insert(F1BM4);
    for (s = [-1, 1]) translate([s * z_rod_x, z_rod_y, 0]) bushings(z_car_h);
}

module z_mounts() {
    color(c_print) for (s = [-1, 1], z = [z_rod_z, z_rod_z + z_rod_l - z_mount_h]) difference() {
        translate([s * z_rod_x - 9, z_rod_y - 9, z]) cube([18, back_y - z_rod_y + 9, z_mount_h]);
        translate([s * z_rod_x, z_rod_y, z - 1]) cylinder(d = rod_d, h = z_mount_h + 2, $fn = 48);
    }
}

module idler_spacer() {
    h = back_y - z_belt_y - pulley_height(GT2x20_toothed_idler) / 2;
    color(c_print) translate([0, back_y, z_idler_z]) rotate([90, 0, 0]) difference() {
        cylinder(d = 7, h = h, $fn = 48);
        translate([0, 0, -1]) cylinder(r = screw_clearance_radius(M4_cap_screw), h = h + 2, $fn = 32);
    }
}

module z_axis(drop = 0) {
    for (s = [-1, 1]) translate([s * z_rod_x, z_rod_y, z_rod_z + z_rod_l / 2]) rod(d = rod_d, l = z_rod_l);
    translate([0, 0, z_car_low + z_travel - drop]) z_carriage();
    z_mounts();
    idler_spacer();

    translate([0, back_y + panel_t, z_pulley_z]) rotate([90, 0, 0]) NEMA(NEMA17_40);
    translate([0, back_y, z_pulley_z]) rotate([90, 0, 0]) NEMA_screw_positions(NEMA17_40) screw(M3_cap_screw, 10);
    translate([0, z_belt_y - pulley_height(GT2x20_toothed_idler) / 2, z_idler_z]) rotate([90, 0, 0]) screw(M4_cap_screw, 25);
    translate([0, back_y + panel_t, z_idler_z]) rotate([-90, 0, 0]) nut(M4_nut);
    translate([0, z_belt_y, z_pulley_z]) rotate([90, 0, 0]) pulley_assembly(GT2x20ob_pulley);
    translate([0, z_belt_y, z_idler_z]) rotate([90, 0, 0]) pulley_assembly(GT2x20_toothed_idler);
    translate([0, z_belt_y, 0]) rotate([90, 0, 0])
        belt(GT2x6, [[0, z_idler_z, GT2x20_toothed_idler], [0, z_pulley_z, GT2x20ob_pulley]]);
}

z_axis();
