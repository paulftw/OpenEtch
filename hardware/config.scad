work_w = 120;
work_h = 60;
grip = 4;
max_board_w = work_w + 2 * grip;
max_board_t = 2.4;
blank_h = 65;

plate_t = 3;
clamp_t = 2;
platform_w = 162;
platform_y = [-max_board_t - clamp_t, plate_t];
platform_t = platform_y[1] - platform_y[0];
wedge_a = 25;
wedge_open = max_board_t + 0.5;
wedge_shut = 0.2;
wedge_d = (wedge_open - wedge_shut) / tan(wedge_a);
lip_top = -1;
lip_floor = 2;
ledge_h = -lip_top + wedge_d + lip_floor;
clamp_z = work_h + 40;

air_gap = 10;
submerge = 5;
liquid_z = -(work_h + air_gap);
z_travel = 2 * work_h + air_gap + submerge;

tank_gap = 2;
tank_side = 5;
tank_wall = 3;
tank_rim = 20;
tank_in = [platform_w + 2 * tank_side, platform_t + 2 * tank_gap];
tank_y = (platform_y[0] + platform_y[1]) / 2;
tank_floor_z = liquid_z - submerge - work_h - ledge_h - 3;
tank_rim_z = liquid_z + tank_rim;

rod_d = 8;
bushing_d = 10;
bushing_l = 10;
z_rod_l = 220;
z_rod_x = 50;
z_rod_y = 25;
z_belt_y = 46;
z_mount_h = 12;
z_car_h = 50;
z_car_low = tank_rim_z + 8;
hang = z_car_low + z_travel;
z_rod_z = z_car_low - 4 - z_mount_h;
z_pulley_z = z_rod_z + z_rod_l - 11;
z_idler_z = z_rod_z + 6;
z_plate_bolts = [22, z_car_h - 8];

x_rod_l = 300;
x_rod_y = -86;
x_rod_z = 42;
x_car = [-38, 64];
x_car_d = 22;
spindle_bore = 48.5;
laser_bore = 13.4;
laser_nose = 8;
laser_dist = -x_rod_y - x_car_d / 2 - laser_nose;
tool_gap = 42;
plunge_travel = 5;
relaxed_depth = -5;
overrun = 2;
x_travel = work_w + tool_gap + 2 * overrun;
x_belt_z = 64;
frame_x = 15;
x_motor_x = -173;
x_idler_x = 165;

sarrus_at = [0, 120, 240];
sarrus_l = 18;
sarrus_t = 2.4;
sarrus_w = 30;
sarrus_fold = 39;
sarrus_r = 25;
sarrus_gap = 7;
sarrus_base = 4;
sarrus_foot = 4;
sarrus_pad = 6;
sarrus_z = -x_rod_y + x_car_d / 2 + sarrus_pad;
hinge_t = 0.4;
hinge_l = 6;
dove_r = 33.25;
dove_w = 7.5;
dove_h = 3.5;
dove_taper = 0.018;

mount_t = 5;
mount_d = 46.4;
mount_r = 25.25;
mount_w = 10;
ring_t = 7;
ring_bore = 46.5;
motor_d = 44.7;
motor_turn = 90;
motor_tie_z = 50.8;
tie_w = 5;

rail_at = [60, 180, 300];
rail_r = 28.5;
rail_w = 7;
rail_t = 3.5;
rail_l = 55;
rail_gap = 0.2;

drive_xy = [27.5, 20];
drive_at = 40;
drive_z = 71;
drive_nut_z = 82;
drive_bore = 13.1;
drive_screw = 70;
nut_well = 3.6;

panel_t = 6;
inner_w = x_rod_l - 10;
back_y = 56;
front_y = -116;
top_z = z_pulley_z + 27;
base_z = tank_floor_z - tank_wall;

c_print = "#f07020";
c_panel = "#d8dce2";
c_petg = "#e8c020";
c_mount = "#3a6ea5";

assert(z_car_low + z_travel + z_car_h <= z_rod_z + z_rod_l - z_mount_h, "Z rods too short");
assert(x_travel / 2 + max(-x_car[0] + frame_x, x_car[1] - frame_x) <= inner_w / 2, "X rods too short");
assert(tank_rim_z < -15, "Tank rim hits the spindle");
