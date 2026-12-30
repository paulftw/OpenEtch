include <config.scad>

module rail_2d(gap = 0) {
    polygon([[rail_r + 0.01, -2.5 - gap], [rail_r - 1.5, -3.3 - gap], [rail_r - 1.5, 3.3 + gap], [rail_r + 0.01, 2.5 + gap]]);
}

module rail() {
    color(c_petg) linear_extrude(rail_l) {
        rail_2d();
        translate([rail_r, -rail_w / 2]) square([rail_t, rail_w]);
    }
}

rail();
