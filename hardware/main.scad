use <frame.scad>
use <tank.scad>
use <holder.scad>
use <z_axis.scad>
use <x_axis.scad>
use <toolhead.scad>

/* [Position] */
// Board height: 0 = up, 60 = end of exposure, 135 = etching
board_drop = 135; // [0:1:135]
// Tool carriage position, park at 83 before dipping
tool_x = 83; // [-83:1:83]
// Spindle offset from its relaxed position, 5 = cut through
spindle_offset = 0; // [0:0.5:5]

/* [Board] */
board_w = 128; // [20:1:128]
board_t = 1.6; // [0.4:0.2:2.4]

/* [Show] */
show_frame = true;
show_sides = true;
show_tank = true;
$fn=32;

if (show_frame) frame(show_sides);
if (show_tank) tank();
platform(board_drop, board_w, board_t);
z_axis(board_drop);
x_axis();
translate([tool_x, 0, 0]) toolhead(spindle_offset, beam = abs(tool_x) < 83);
