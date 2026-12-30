include <@scriptcad/scriptie/NopSCADlib/lib.scad>
include <config.scad>
use <sarrus.scad>
use <rail.scad>
use <spindle_775.scad>

/* [Show] */
show_mount = true;
show_rails = true;

function mount_z() = motor_face() - mount_t;
function ring_z() = sarrus_z + sarrus_base + sarrus_h() + sarrus_foot + relaxed_depth - mount_z();

module motor_mount() {
    color(c_mount) difference() {
        union() {
            cylinder(d = mount_d, h = mount_t, $fn = 96);
            for (a = rail_at) rotate(a) {
                translate([10, -mount_w / 2, 0]) cube([rail_r - 10, mount_w, mount_t]);
                translate([mount_r, -mount_w / 2, 0]) cube([rail_r - mount_r, mount_w, ring_z() + ring_t]);
                translate([18, -mount_w / 2, motor_tie_z - 5]) cube([mount_r - 17, mount_w, 10]);
            }
            translate([0, 0, ring_z()]) {
                cylinder(r = rail_r, h = ring_t, $fn = 96);
                for (a = sarrus_at) rotate(a) translate([18, -sarrus_w / 2, 0]) cube([sarrus_r, sarrus_w, ring_t]);
                hull() {
                    translate(drive_xy) cylinder(d = 12, h = ring_t, $fn = 48);
                    translate(drive_xy * 0.8) cylinder(d = 12, h = ring_t, $fn = 48);
                }
            }
        }
        translate([0, 0, -1]) cylinder(d = 18, h = mount_t + 2, $fn = 64);
        translate([0, 0, mount_t]) cylinder(d = motor_d, h = 200, $fn = 96);
        translate([0, 0, ring_z() - 1]) cylinder(d = ring_bore, h = ring_t + 2, $fn = 96);
        rotate(motor_turn) for (s = [-1, 1]) translate([s * 14.5, 0, -1]) cylinder(r = screw_clearance_radius(M4_cap_screw), h = mount_t + 2, $fn = 24);
        for (a = rail_at) rotate(a) {
            translate([23.9, -mount_w, motor_tie_z - tie_w / 2]) cube([1.5, 2 * mount_w, tie_w]);
            translate([0, 0, mount_t]) linear_extrude(rail_l + 0.2) rail_2d(0.05);
        }
        translate([0, 0, ring_z() - 0.01]) for (a = sarrus_at) rotate(a) {
            dovetail(0.15, [-20, sarrus_w / 2 + 0.2], 0);
            translate([36, -20, ring_t - 1.2]) cube([tie_w, 40, 2]);
        }
        translate([drive_xy.x, drive_xy.y, ring_z()]) {
            translate([0, 0, -1]) cylinder(r = screw_clearance_radius(M4_cap_screw), h = ring_t + 2, $fn = 32);
            translate([0, 0, ring_t - nut_well]) cylinder(r = nut_trap_radius(M4_nut) + 0.1, h = ring_t, $fn = 6);
        }
    }
    rotate(motor_turn) for (s = [-1, 1]) translate([s * 14.5, 0, 0]) rotate([180, 0, 0]) screw(M4_cap_screw, 8);
}

module rails() for (a = rail_at) rotate(a) translate([0, 0, mount_t]) rail();

if (show_mount) motor_mount();
if (show_rails) rails();
