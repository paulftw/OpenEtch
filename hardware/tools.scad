include <config.scad>
use <laser_module.scad>
use <spindle_775.scad>

module spindle(plunge = 0) {
    translate([0, plunge + relaxed_depth, 0]) rotate([90, 0, 0]) rotate(motor_turn) spindle_775();
}

module laser(beam = true) {
    translate([0, -laser_dist, 0]) rotate([90, 0, 0]) laser_module();
    if (beam) color("#8a2be2") rotate([90, 0, 0]) cylinder(d = 0.8, h = laser_dist + 1.5, $fn = 12);
}

translate([tool_gap / 2, 0, 0]) spindle();
translate([-tool_gap / 2, 0, 0]) laser();
