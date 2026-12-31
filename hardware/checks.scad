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

module clamp_mates() {
    plate();
    lip();
    plate_bolts();
    translate([0, 0, hang]) z_carriage();
}

color("red") {
    for (p = [[0, 0], [hook_lift / 2, 0], [hook_lift, 0], [hook_lift, 2.5], [hook_lift, 5]])
        intersection() { translate([0, -p[1] - 0.01, p[0]]) lip(); plate(); }
    intersection() { plate(); translate([0, 0.02, hang]) z_carriage(); }
    for (b = [[20, 0.4], [30, 1.6], [60, 1.6], [90, 1.6], [110, 1.6], [max_board_w, max_board_t]]) {
        for (up = [0, clamp_lift]) intersection() { clamps(b[0], b[1], up); clamp_mates(); }
        intersection() { board(b[0], b[1], 0.03); union() { clamps(b[0], b[1]); plate(); lip(); } }
    }
    for (i = [0 : right_n - 1], p = [[0.5, 0], [1, 0], [1, 4], [1, 9]])
        intersection() {
            translate([0, -p[1], 0]) key_clamp(i, clamp_lift + p[0] * key_rise);
            clamp_mates();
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
