include <config.scad>
use <frame.scad>
use <tank.scad>
use <holder.scad>
use <tools.scad>
use <toolhead.scad>
use <z_axis.scad>
use <x_axis.scad>

self_test = false;

park = x_travel / 2;

module fixed() {
    tank();
    z_mounts();
    back();
    base();
    sides();
    x_brackets();
}

module tools_at(x, p = 0) translate([x, 0, 0]) toolhead(p);

module moving(drop, w, t) {
    platform(drop, w, t);
    translate([0, 0, hang - drop]) z_carriage();
}

color("red") {
    for (b = [[20, 0.4], [30, 1.6], [60, 1.6], [90, 1.6], [110, 1.6], [max_board_w, max_board_t]]) {
        intersection() { clamps(b[0], b[1]); union() { plate(); translate([0, 0, hang]) z_carriage(); } }
        intersection() { board(b[0], b[1], 0.03); union() { clamps(b[0], b[1]); plate(); } }
    }
    for (b = [[20, 0.4], [max_board_w, max_board_t]], d = [0, 60, 100, z_travel])
        intersection() {
            moving(d, b[0], b[1]);
            union() { fixed(); tools_at(park); }
        }
    for (d = [0, work_h / 2, work_h], x = [-park, 0, park])
        intersection() { moving(d, max_board_w, max_board_t); tools_at(x); }
    for (x = [-park, park], p = [0, plunge_travel])
        intersection() { tools_at(x, p); fixed(); }
    for (p = [0, plunge_travel]) {
        intersection() {
            union() { translate([tool_gap / 2, 0, 0]) spindle(p); mount(p); }
            union() { x_carriage(); drive(p); translate([-tool_gap / 2, 0, 0]) laser(beam = false); }
        }
        intersection() {
            blades(p);
            union() { x_carriage(); drive(p); translate([tool_gap / 2, 0, 0]) spindle(p); translate([-tool_gap / 2, 0, 0]) laser(beam = false); }
        }
    }
    intersection() { x_carriage(); translate([-tool_gap / 2, 0, 0]) laser(beam = false); }
    if (self_test) intersection() { moving(z_travel + 10, max_board_w, max_board_t); fixed(); }
}
