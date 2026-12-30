include <@scriptcad/scriptie/NopSCADlib/lib.scad>
include <config.scad>
use <tools.scad>
use <sarrus.scad>
use <motor_mount.scad>
use <rail.scad>
use <y_drive.scad>
use <bushing.scad>

/* [Position] */
spindle_offset = 0; // [0:0.5:5]

/* [Show] */
show_carriage = true;
show_sarrus = true;
show_mount = true;
show_tools = true;
show_drive = true;

module on_spindle(z = 0) translate([tool_gap / 2, -z, 0]) rotate([90, 0, 0]) children();

module x_carriage() {
    h = 2 * x_rod_z + 24;
    strand_z = x_belt_z - pulley_pr(GT2x20ob_pulley);
    color(c_print) difference() {
        union() {
            translate([x_car[0], x_rod_y - x_car_d / 2, -h / 2]) cube([x_car[1] - x_car[0], x_car_d, h]);
            translate([-12, x_rod_y - 5, h / 2 - 1]) cube([24, 10, strand_z + 3 - h / 2 + 1]);
            on_spindle(sarrus_z) for (a = sarrus_at) rotate(a)
                translate([spindle_bore / 2, -sarrus_w / 2 - 2, -sarrus_pad - 1]) cube([43.5 - spindle_bore / 2, sarrus_w + 4, sarrus_pad + 1]);
            on_spindle(sarrus_z) for (a = rail_at) rotate(a) translate([20, -mount_w / 2 - 2, -sarrus_pad - 1]) cube([rail_r + rail_t - 17, mount_w + 4, sarrus_pad + 1]);
            on_spindle() drive_platform(-x_rod_y - x_car_d / 2 - drive_z + 1);
        }
        for (s = [-1, 1]) translate([x_car[0], x_rod_y, s * x_rod_z]) rotate([0, 90, 0]) bushing_bore(x_car[1] - x_car[0]);
        on_spindle(sarrus_z) {
            translate([0, 0, -sarrus_pad - x_car_d - 1]) {
                cylinder(d = spindle_bore, h = sarrus_pad + x_car_d + 2, $fn = 96);
                for (a = rail_at) rotate(a) linear_extrude(sarrus_pad + x_car_d + 2) {
                    translate([0, -mount_w / 2 - 0.5]) square([rail_r + 0.5, mount_w + 1]);
                    translate([rail_r, -rail_w / 2 - rail_gap]) square([rail_t + rail_gap, rail_w + 2 * rail_gap]);
                }
            }
            mirror([0, 0, 1]) for (a = sarrus_at) rotate(a) translate([0, 0, -0.01]) dovetail(0.1, [-20, sarrus_w / 2 + 2.5]);
        }
        on_spindle() {
            at_drive(drive_nut_z + 2 * nut_thickness(M4_nut) + bb_width(BB624)) {
                translate([0, 0, -40]) cylinder(d = drive_bore, h = 40, $fn = 64);
                cylinder(d = 8, h = 20, $fn = 48);
            }
            drive_ears() translate([0, 0, -1]) cylinder(r = screw_pilot_hole(M3_dome_screw), h = 6.6, $fn = 24);
        }
        translate([-tool_gap / 2, 0, 0]) rotate([90, 0, 0]) cylinder(d = laser_bore, h = 200, $fn = 64);
        translate([x_car[0] - 1, x_rod_y, 0]) rotate([0, 90, 0]) {
            cylinder(r = screw_clearance_radius(M3_grub_screw), h = -x_car[0] - tool_gap / 2 - 10, $fn = 24);
            cylinder(r = screw_pilot_hole(M3_grub_screw), h = -x_car[0] - tool_gap / 2 + 1, $fn = 24);
        }
    }
    for (s = [-1, 1]) translate([x_car[0], x_rod_y, s * x_rod_z]) rotate([0, 90, 0]) bushings(x_car[1] - x_car[0]);
    translate([-(tool_gap + laser_bore) / 2 - 10, x_rod_y, 0]) rotate([0, -90, 0]) screw(M3_grub_screw, 10);
}

module drive(p = 0) on_spindle() y_drive(p);

module blades(p = 0) on_spindle(sarrus_z) for (a = sarrus_at) rotate(a) sarrus(p);

module mount(p = 0) on_spindle(mount_z() - relaxed_depth - p) {
    motor_mount();
    rails();
}

module toolhead(p = 0, tools = true, beam = false) {
    x_carriage();
    drive(p);
    blades(p);
    mount(p);
    if (tools) translate([tool_gap / 2, 0, 0]) spindle(p);
    if (tools) translate([-tool_gap / 2, 0, 0]) laser(beam);
}

if (show_carriage) x_carriage();
if (show_drive) drive(spindle_offset);
if (show_sarrus) blades(spindle_offset);
if (show_mount) mount(spindle_offset);
if (show_tools) {
    translate([tool_gap / 2, 0, 0]) spindle(spindle_offset);
    translate([-tool_gap / 2, 0, 0]) laser(false);
}
