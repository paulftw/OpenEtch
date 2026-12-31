include <config.scad>

module tank() {
    h = tank_rim_z - tank_floor_z;
    out = [tank_in[0] + 2 * tank_wall, tank_in[1] + 2 * tank_wall];
    color("#4a9fd8", 0.6) translate([0, tank_y, tank_floor_z]) difference() {
        union() {
            translate([-out[0] / 2, -out[1] / 2, -tank_wall]) cube([out[0], out[1], h + tank_wall]);
            translate([-out[0] / 2, -30, -tank_wall]) cube([out[0], 60, tank_wall]);
            translate([-out[0] / 2 - 3, -out[1] / 2 - 3, h - 4]) cube([out[0] + 6, out[1] + 6, 4]);
        }
        translate([-tank_in[0] / 2, -tank_in[1] / 2, 0]) cube([tank_in[0], tank_in[1], h + 1]);
    }
}

function tank_ml() = tank_in[0] * tank_in[1] * (liquid_z - tank_floor_z) / 1000;

tank();
echo(str("Etchant without board: ", tank_ml(), " ml"));
