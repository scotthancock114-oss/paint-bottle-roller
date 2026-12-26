// Assembly view of the paint roller stack (for checking fits, not for printing).
include <paint_roller.scad>
part = "none";
levels = 3;        // 1..3
phi = 90;          // crank angle: 90 = cap end at the top of its stroke
show_bottles = true;

function hS(s) = s*bias + s*crank_r*sin(phi);            // pin offset at each end
function pinz(n) = pin1 + pitch*(n-1);
theta = atan((hS(1) - hS(-1)) / (2*lift_x));

module deck_place(n)
    translate([-lift_x, 0, pinz(n) + hS(-1)]) rotate([0, -theta, 0]) translate([lift_x, 0, -pin_dz]) children();

module level(n) deck_place(n) {
    color("SteelBlue") deck_frame();
    color("SkyBlue") { stop_bar(drive_bar_x, false); stop_bar(centre_bar_x, true); }
    color("Orange") roller_parts();
    color("DimGray") for (y = roller_ys) xcyl(y == roller_ys[1] ? -146 : -120, 120, y, roller_z, 5, 16);
    color("Black") for (y = roller_ys, x = concat(ring_x_drive, ring_x_cap))   // 10 x 3 O-rings the bottles ride on
        translate([x, y, roller_z]) rotate([0,90,0]) rotate_extrude($fn=32) translate([(oring_root+3)/2, 0]) circle(d=3, $fn=12);
    color("LightSteelBlue") drive_box(n == 1);                                // cross-shaft drive
    color("Gold") translate([gear_x, cross_y0, roller_z]) rotate([-90,0,0]) rotate([0,0,180/gear_n]) belt_gear_local();
    color("DimGray") ycyl(gear_x, -57.5, n == 1 ? p36_y1 : 7.5, roller_z, 5, 16);
    if (n == 1) {                                                             // drive coming up from the base
        color("Gold") translate([tilt_x, idler_y0, pin_dz]) rotate([-90,0,0]) tilt_pulley_local();
        color("Gold") translate([gear_x, p36_y1, roller_z]) rotate([90,0,0]) pulley36_local();
        color("DimGray") ycyl(tilt_x, hy-back_t, 93.4, pin_dz, 5, 16);
        color("DimGray") { ycyl(tens_x, hy-back_t, 92, 11, 5, 16); ycyl(tens_x, belt_y_deck-2.5, belt_y_deck+2.5, 11, 16); }
        color("Gold") translate([tens_x, pad_y1, 11]) rotate([-90,0,0]) tens_spacer();
        color("Black") belt([tilt_x, pin_dz], [gear_x, roller_z], 11.8, 11.8, belt_y_deck);
    }
    if (show_bottles) color("Crimson", 0.8) for (y = valley_ys) {
        xcyl(drive_bar_x + bar_w/2 + dome_h + 1, drive_bar_x + bar_w/2 + dome_h + 1 + bottle_l, y, bottle_z, bottle_d, 32);
        xcyl(cap_stop_x - 1 - bottle_l, cap_stop_x - 1, y, bottle_z, bottle_d, 32);
    }
}

// Straight runs of a belt between two pulleys on Y shafts, centres [x, z].
module belt(a, b, ra, rb, y) {
    d = (b-a)/norm(b-a);  n = [-d[1], d[0]];
    for (s = [-1,1]) hull() for (p = [a + s*ra*n, b + s*rb*n]) translate([p[0], y-3, p[1]]) rotate([-90,0,0]) cylinder(d=1.4, h=6, $fn=8);
}

module lifters() for (s = [-1,1]) for (sy = [-1,1]) {
    pl = (sy > 0) ? [0,0,0] : [0,0,180];
    color("Goldenrod") {
        for (n = [2:levels]) if (levels >= 2)
            translate([s*lift_x, sy*lift_y, pinz(n) + hS(s) - seg_pin]) rotate(pl) lifter_std();
    }
}

module rails() for (mx = [0,1], my = [0,1]) mirror([mx,0,0]) mirror([0,my,0]) color("Silver") {
    rail_seg(rail_L1, base_h);
    for (n = [2:levels]) if (levels >= 2) rail_seg(pitch, base_h + rail_L1 + pitch*(n-2));
}

color("DarkSlateGray") base_shell();
color("SlateGray") base_lid();
if (display == "ender3") {
    color("SteelBlue") display_cradle();
    color("Black", 0.8) cradle_frame() translate([-disp_w/2, 0, 0]) cube([disp_w, disp_d, disp_h]);   // the display case
}
color("Orange") { crank_arm(1, phi); crank_arm(-1, phi+180); crank_wheel(phi); }
color("Tomato") { yoke_lifter(1, crank_r*sin(phi)); yoke_lifter(-1, -crank_r*sin(phi)); }
color("DimGray") xcyl(-101, 101, 0, crank_z, 5, 16);
// the one motor, the jackshaft and their belts
color("Black") box(drive_motor[0]-21, drive_motor[0]+21, motor_y, motor_y+40, drive_motor[1]-21, drive_motor[1]+21);
color("Orange") jack_worm();
color("DimGray") { ycyl(jack[0], -19, 76, jack[1], 5, 16); ycyl(jack[0], 59, 75, jack[1], 15); ycyl(drive_motor[0], 10, 26, drive_motor[1], 15); }
color("Black") {
    belt(jack, drive_motor, 10.6, 6.8, belt_y_m);
    belt(jack, [-lift_x + (lift_x+tilt_x)*cos(theta), pinz(1) + hS(-1) + (lift_x+tilt_x)*sin(theta)], 6.8, 11.8, belt_y_up);
}
rails();
lifters();
for (n = [1:levels]) level(n);
color("SlateGray") lid_frame(base_h + rail_L1 + pitch*(levels-1));
