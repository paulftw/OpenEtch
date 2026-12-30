can_d = 42;
can_l = 66.7;
ring_d = 44.5;
boss = [17.4, 4.7];
shaft_d = 5;
hole_pitch = 29;
chuck_l = 40;
chuck_d = 16;
nut_d = 19;
stickout = 14;
face_z = stickout + chuck_l + 1 + boss[1];

steel = "#c4c8ce";
ring_steel = "#8a9099";
dark = "#2a2c30";
chuck_steel = "#2b2d31";
nut_steel = "#141517";
carbide = "#45484d";

function motor_face() = face_z;

module cutter() {
    color(carbide) {
        linear_extrude(8.5, twist = 520, slices = 60) {
            intersection() { circle(d = 2, $fn = 24); union() { square([2, 0.8], center = true); circle(d = 1.1, $fn = 20); } }
        }
        translate([0, 0, 8.5]) cylinder(d1 = 2, d2 = 3.175, h = 1.5, $fn = 32);
        translate([0, 0, 10]) cylinder(d = 3.175, h = 14, $fn = 32);
    }
}

module er11_chuck() {
    color("#6b6d70") difference() {
        cylinder(d1 = 8.6, d2 = 9, h = 3, $fn = 48);
        translate([0, 0, -1]) cylinder(d = 3.175, h = 6, $fn = 24);
        for (a = [0 : 60 : 150]) rotate(a) translate([-6, -0.3, -1]) cube([12, 0.6, 3]);
    }
    color(nut_steel) difference() {
        intersection() {
            union() {
                translate([0, 0, 0.8]) cylinder(d1 = 14, d2 = nut_d, h = 3, $fn = 64);
                translate([0, 0, 3.8]) cylinder(d = nut_d, h = 9.5, $fn = 64);
            }
            union() {
                translate([0, 0, -1]) cylinder(d = 17 / cos(30), h = 11.3, $fn = 6);
                translate([0, 0, 10.3]) cylinder(d = nut_d, h = 4, $fn = 64);
            }
        }
        translate([0, 0, -1]) cylinder(d = 9, h = 6, $fn = 48);
    }
    color(chuck_steel) difference() {
        union() {
            translate([0, 0, 12]) cylinder(d = 13, h = 3, $fn = 48);
            translate([0, 0, 14.4]) cylinder(d1 = 14.8, d2 = chuck_d, h = 0.6, $fn = 64);
            translate([0, 0, 15]) cylinder(d = chuck_d, h = chuck_l - 15.6, $fn = 64);
            translate([0, 0, chuck_l - 0.6]) cylinder(d1 = chuck_d, d2 = chuck_d - 1.2, h = 0.6, $fn = 64);
        }
        for (s = [-1, 1]) translate([s * 11.5 - 5, -10, 17]) cube([10, 20, 6]);
        translate([0, 0, 22]) cylinder(d = shaft_d, h = 30, $fn = 32);
    }
}

module motor_775() {
    r = can_d / 2;
    color("#b8692e") translate([0, 0, 4]) cylinder(d = 31, h = 10, $fn = 24);
    color("#55585e") translate([0, 0, 14]) cylinder(d = 32, h = 38, $fn = 40);
    color("#b8692e") translate([0, 0, 52]) cylinder(d = 28, h = 7, $fn = 24);
    color(steel) difference() {
        rotate_extrude($fn = 96) difference() {
            hull() {
                translate([0, 2.5]) square([r, can_l - 9.5]);
                square([r - 2.5, 1]);
                translate([r - 2.5, 2.5]) circle(r = 2.5, $fn = 32);
            }
            translate([-1, 1.5]) square([r - 0.5, can_l]);
        }
        for (a = [45, 135, 225, 315]) for (i = [-18 : 6 : 18]) rotate(a + i) translate([14.2, 0, -1]) cylinder(d = 5, h = 4, $fn = 20);
        for (a = [0, 180]) rotate(a) translate([hole_pitch / 2, 0, -1]) cylinder(d = 4, h = 4, $fn = 24);
        for (a = [45 : 90 : 315]) rotate(a) translate([r, 0, 6.3]) hull() for (s = [-1, 1]) translate([0, s * 5, 0]) rotate([0, 90, 0]) cylinder(d = 3.4, h = 6, center = true, $fn = 20);
    }
    color(steel) translate([0, 0, -boss[1]]) difference() {
        cylinder(d = boss[0], h = boss[1] + 1, $fn = 64);
        translate([0, 0, -0.1]) cylinder(d = 13, h = 0.9, $fn = 48);
    }
    color("#6d727a") translate([0, 0, -boss[1] + 0.3]) cylinder(d = 11.5, h = 0.6, $fn = 48);
    color("#e4e6ea") translate([0, 0, -17]) cylinder(d = shaft_d, h = 18, $fn = 32);
    color(ring_steel) translate([0, 0, 11]) difference() {
        cylinder(d = ring_d, h = 38, $fn = 96);
        translate([0, 0, -1]) cylinder(d = can_d + 0.02, h = 40, $fn = 96);
        rotate(90) translate([r - 1, -0.6, -1]) cube([4, 1.2, 40]);
    }
    color(dark) translate([0, 0, can_l - 7]) difference() {
        union() {
            cylinder(d = can_d, h = 4.5, $fn = 96);
            translate([0, 0, 4.5]) cylinder(d1 = can_d, d2 = can_d - 5, h = 2.5, $fn = 96);
            cylinder(d = 17, h = 11, $fn = 48);
        }
        for (a = [30 : 60 : 330]) rotate(a) translate([14.5, 0, -1]) hull() for (s = [-1, 1]) translate([0, s * 3, 0]) cylinder(d = 3.5, h = 12, $fn = 20);
        translate([0, 0, 9.5]) cylinder(d = 11, h = 3, $fn = 40);
    }
    for (s = [-1, 1]) color("#d8b04a") translate([s * 13.5, 0, can_l + 3.5]) difference() {
        cube([0.8, 6.3, 9], center = true);
        translate([0, 0, 2]) rotate([0, 90, 0]) cylinder(d = 1.8, h = 3, center = true, $fn = 16);
    }
    color("#d98236") translate([0, -8.5, can_l + 4.5]) rotate([90, 0, 0]) cylinder(d = 7.5, h = 2.5, center = true, $fn = 32);
    color("silver") for (s = [-1, 1]) hull() {
        translate([s * 2.5, -8.5, can_l + 3.5]) sphere(d = 0.7, $fn = 10);
        translate([s * 13.2, -3, can_l + 3]) sphere(d = 0.7, $fn = 10);
    }
}

module spindle_775() {
    cutter();
    translate([0, 0, stickout]) er11_chuck();
    translate([0, 0, face_z]) motor_775();
}

spindle_775();
