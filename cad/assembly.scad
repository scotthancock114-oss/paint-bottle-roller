// Assembly view of the paint roller stack (for checking fits, not for printing).
include <paint_roller.scad>
part = "none";
levels = 3;        // 1..3
phi = 90;          // crank angle: 90 = cap end at the top of its stroke
show_bottles = true;

function hS(s) = s*bias + s*crank_r*sin(phi);            // pin offset at each end
function pinz(n) = pin1 + pitch*(n-1);
theta = atan((hS(1) - hS(-1)) / (2*lift_x));

module level(n) translate([-lift_x, 0, pinz(n) + hS(-1)]) rotate([0, -theta, 0]) translate([lift_x, 0, -pin_dz]) {
    color("SteelBlue") deck();
    color("Wheat") level_parts();
    color("Black") for (y = roller_ys, x = ring_x) xcyl(x-3, x+3, y, roller_z, roller_d);   // belt grips
    if (show_bottles) color("Crimson", 0.8) for (y = valley_ys, x = [-x_in+dome_h+0.5, post_t/2+dome_h+0.5]) {
        xcyl(x, x+64, y, bottle_z, bottle_d, 32);
        xcyl(x+64, x+79, y, bottle_z, 17, 32);
        xcyl(x+79, x+bottle_l, y, bottle_z, 8, 32);
    }
}

color("DarkSlateGray") base();
color("SlateGray") base_lid();
color("Orange") { crank_arm(1, phi); crank_arm(-1, phi+180); crank_wheel(phi); }
color("Tomato") { frame(1, crank_r*sin(phi)); frame(-1, -crank_r*sin(phi)); }
for (s = [-1,1], sy = [-1,1]) translate([s*lift_x, sy*ext_y, 0]) {
    color("LightGray") translate([0, 0, sock_z + 3 + s*crank_r*sin(phi)]) translate([-10,-10,0]) cube([20, 20, 30 + pitch*levels]);   // 2020 uprights
    for (n = [1:levels]) color("Orange") translate([0, 0, pinz(n) + hS(s)]) rotate(sy > 0 ? 0 : 180) collar();
}
color("SlateGray") translate([pcb[0], pcb[2], floor_t+3]) board_plate();
color("Wheat") translate([-crank_l/2, crank_y, crank_z]) rotate([phi+90,0,0]) crank_shaft();
// the motor, its gear, the upright shaft and the worms
color("Black") box(motor_xy[0]-21, motor_xy[0]+21, motor_xy[1]-21, motor_xy[1]+21, motor_z, motor_z+40);
color("Gold") translate([motor_xy[0], motor_xy[1], 0]) rotate(180/spur_n[0]) motor_pinion();
color("Silver") zcyl(shaft[0], shaft[1], 1.3, 140 + pitch*(levels-1), 8, 24);
color("Gold") translate([shaft[0], shaft[1], 0]) shaft_worm();
for (n = [1:levels]) color("Gold") translate([shaft[0], shaft[1], pinz(n) - 19]) level_worm();
for (n = [1:levels]) level(n);
