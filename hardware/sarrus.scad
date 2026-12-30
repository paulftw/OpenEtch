include <config.scad>

/* [Position] */
plunge = 0; // [0:0.5:5]

function fold(p) = asin(sin(sarrus_fold) + p / (2 * sarrus_l));
function sarrus_h(p = 0) = 2 * sarrus_l * sin(fold(p)) + hinge_l;
function bend(a, b, c, n = 10) = [for (i = [0 : n]) let (t = i / n) (1 - t) * (1 - t) * a + 2 * t * (1 - t) * b + t * t * c];

module hinge(a, b, c) {
    pts = bend(a, b, c);
    for (i = [1 : len(pts) - 1]) hull() {
        translate(pts[i - 1]) circle(d = hinge_t, $fn = 12);
        translate(pts[i]) circle(d = hinge_t, $fn = 12);
    }
}

module beam(a, b) {
    d = (b - a) / norm(b - a);
    n = [-d[1], d[0]] * sarrus_t / 2;
    polygon([a + n, a - n, b - n, b + n]);
}

module vee(p) {
    a = fold(p);
    h = hinge_l / 2;
    u = [cos(a), -sin(a)];
    v = [-cos(a), -sin(a)];
    top = [0, -h];
    knee = top + sarrus_l * u;
    low = knee + sarrus_l * v;
    hinge([0, 0], top, top + h * u);
    beam(top + h * u, knee - h * u);
    hinge(knee - h * u, knee, knee + h * v);
    beam(knee + h * v, low - h * v);
    hinge(low - h * v, low, low - [0, h]);
}

module dovetail(gap = 0, y = [-sarrus_w / 2, sarrus_w / 2], taper = dove_taper) {
    hull() for (e = y) {
        w = dove_w / 2 + gap - e * taper;
        translate([dove_r, e, 0]) rotate([90, 0, 0]) linear_extrude(0.01, center = true)
            polygon([[-w, 0], [w, 0], [w + 2, dove_h + gap], [-w - 2, dove_h + gap]]);
    }
}

module sarrus(p = 0) {
    h = sarrus_h(-p);
    color(c_petg) {
        mirror([0, 0, 1]) {
            rotate([90, 0, 0]) linear_extrude(sarrus_w, center = true) {
                for (i = [0, 1]) translate([sarrus_r + i * sarrus_gap, -sarrus_base]) vee(-p);
                translate([sarrus_r - 0.6, -sarrus_base]) square([15.6, sarrus_base]);
            }
            translate([0, 0, -0.01]) dovetail();
        }
        translate([0, 0, sarrus_base + h]) {
            difference() {
                translate([sarrus_r - 0.6, -sarrus_w / 2, 0]) cube([18.6, sarrus_w, sarrus_foot]);
                translate([36, -sarrus_w / 2 - 1, -0.01]) cube([tie_w, sarrus_w + 2, 1.2]);
            }
            translate([0, 0, sarrus_foot - 0.01]) dovetail(taper = 0);
        }
    }
}

sarrus(plunge);
