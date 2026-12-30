/* [Show] */
explode = 0; // [0:1:30]
show_lead = true;

/* [Hidden] */
barrel_d = 13;
length = 42;
cap_l = 5.5;
neck_l = 1.5;
wire_d = 4;
nickel = "#8d8c84";
black = "#1d1e21";

module focus_cap() {
    color(nickel) difference() {
        union() {
            rotate_extrude($fn = 72) polygon([[0, 0], [5.7, 0], [6.5, 0.8], [6.5, cap_l - 0.6], [5.9, cap_l], [0, cap_l]]);
            translate([0, 0, cap_l - 0.1]) cylinder(d = 10.6, h = 6, $fn = 48);
            for (i = [0 : 7]) translate([0, 0, cap_l + 0.2 + i * 0.7]) {
                cylinder(d1 = 10.6, d2 = 11.4, h = 0.35, $fn = 48);
                translate([0, 0, 0.35]) cylinder(d1 = 11.4, d2 = 10.6, h = 0.35, $fn = 48);
            }
        }
        translate([0, 0, -0.1]) cylinder(d1 = 7.4, d2 = 5, h = 1.6, $fn = 48);
        translate([0, 0, 1]) cylinder(d = 5, h = 20, $fn = 48);
        translate([0, 0, 3]) cylinder(d = 8, h = 20, $fn = 48);
        translate([-7, -0.6, -0.1]) cube([14, 1.2, 1.1]);
        for (a = [0 : 10 : 350]) rotate(a) translate([6.65, 0, 1.4]) cylinder(d = 0.55, h = cap_l - 2.8, $fn = 6);
    }
}

module lens() {
    color("#9fc4ee") {
        cylinder(d = 7.6, h = 0.8, $fn = 48);
        translate([0, 0, 0.8]) intersection() {
            translate([0, 0, -5]) sphere(r = 6.2, $fn = 64);
            cylinder(d = 6.4, h = 3, $fn = 48);
        }
    }
}

module spring(h) {
    color("#b9bcc2") linear_extrude(h, twist = -360 * 5, slices = 140) translate([3.3, 0]) circle(d = 0.7, $fn = 10);
}

module wrap(r, z, h, a, w, t = 0.05)
    translate([0, 0, z]) rotate(a) rotate_extrude(angle = w, $fn = 120) translate([r, 0]) square([t, h]);

module label() {
    r = barrel_d / 2;
    color("#eceae4") wrap(r - 0.01, 13, 19, -125, 250);
    color("#c8322c") for (i = [-4 : 4]) let (h = 5 * sqrt(1 - pow(i / 4.7, 2)))
        wrap(r + 0.03, 17.2 - h / 2, h, i * 9 - 4.7 - 60, 9.4);
    color("#2a2a2a") {
        for (i = [0 : 4]) wrap(r + 0.03, 21.5 + i * 2, 0.45, -100, 60 - (i % 2) * 14);
        for (i = [0 : 4]) wrap(r + 0.03, 21.5 + i * 2, 0.45, -25, 40 + (i % 3) * 9);
        for (i = [0 : 4]) wrap(r + 0.03, 21.2 + i * 2, 1, 52, 9);
        for (i = [0 : 2]) wrap(r + 0.03, 15 + i * 2, 0.45, 10, 70 - i * 12);
    }
    color("#eceae4") for (i = [0 : 4]) wrap(r + 0.05, 21.45 + i * 2, 0.5, 54, 5);
}

module barrel() {
    front = cap_l + neck_l;
    color(black) difference() {
        translate([0, 0, front]) rotate_extrude($fn = 96) polygon([[0, 0], [barrel_d / 2 - 0.3, 0], [barrel_d / 2, 0.3],
            [barrel_d / 2, length - front - 0.6], [barrel_d / 2 - 0.6, length - front], [0, length - front]]);
        translate([0, 0, front - 1]) cylinder(d = 11.4, h = 9, $fn = 48);
        translate([4.9, -3, front - 1]) cube([5, 6, 5]);
    }
    color(nickel) translate([4.6, -3, front]) cube([0.32, 6, 4]);
    color("#d8b04a") translate([0, 0, front + 6.5]) cylinder(d = 5.6, h = 1.6, $fn = 40);
    color("#c9ccd2") translate([0, 0, front + 4.4]) cylinder(d = 3.6, h = 2.2, $fn = 32);
    color("#7a3fd0") translate([0, 0, front + 4.3]) cylinder(d = 1.4, h = 0.2, $fn = 20);
    label();
}

module dc_socket() {
    color(black) difference() {
        union() {
            for (i = [0 : 5]) translate([0, 0, i * 2]) cylinder(d1 = 5.4 + i * 0.6, d2 = 5.8 + i * 0.6, h = 1.4, $fn = 40);
            cylinder(d1 = 4.6, d2 = 8, h = 12, $fn = 40);
            translate([0, 0, 12]) cylinder(d = 10.5, h = 20, $fn = 64);
            translate([0, 0, 11]) cylinder(d1 = 8.5, d2 = 10.5, h = 1.1, $fn = 64);
        }
        translate([0, 0, 22]) cylinder(d = 5.6, h = 11, $fn = 40);
    }
    color("silver") translate([0, 0, 22]) cylinder(d = 2, h = 8, $fn = 20);
}

module lead() {
    r = 32;
    color(black) {
        translate([0, 0, length - 0.1]) cylinder(d = wire_d, h = 12.1, $fn = 32);
        translate([r, 0, length + 12]) rotate([90, 0, 0]) rotate_extrude(angle = 180, $fn = 96) translate([r, 0]) circle(d = wire_d, $fn = 32);
        translate([2 * r, 0, length - 14]) cylinder(d = wire_d, h = 26, $fn = 32);
    }
    translate([2 * r, 0, length - 14]) rotate([180, 0, 0]) dc_socket();
}

module laser_module(pull = 0, cable = true) {
    translate([0, 0, -pull]) focus_cap();
    translate([0, 0, 3.1 - pull * 0.6]) lens();
    translate([0, 0, 4.6 - pull * 0.35]) spring(6 + pull * 0.15);
    barrel();
    if (cable) color(black) translate([0, 0, length - 0.1]) cylinder(d = wire_d, h = 45, $fn = 32);
}

laser_module(explode, false);
if (show_lead) lead();
