include <config.scad>

module bushing() {
    color("#4a4d52") difference() {
        cylinder(d = bushing_d, h = bushing_l, $fn = 48);
        translate([0, 0, -1]) cylinder(d = rod_d, h = bushing_l + 2, $fn = 48);
    }
}

module bushings(l) for (z = [0, l - bushing_l]) translate([0, 0, z]) bushing();

module bushing_bore(l) {
    translate([0, 0, -1]) cylinder(d = rod_d + 1, h = l + 2, $fn = 48);
    for (z = [-1, l - bushing_l]) translate([0, 0, z]) cylinder(d = bushing_d, h = bushing_l + 1, $fn = 48);
}

bushing();
