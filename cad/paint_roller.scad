// Paint Bottle Roller v1 - printed parts (parametric OpenSCAD)
//
// Designed for FDM: thick solid sections (structural walls 6-8 mm), wide flat
// faces on the bed, gussets at corners, no thin tabs or tongues, no supports.
//
// Revision 3 merges parts to suit a 256 x 256 x 256 mm bed (Bambu X1C): the
// end plates are part of the deck, the collars are part of the roller cores,
// the level 1 lifters are part of the yoke beams, and the front panel is part
// of the base shell.
//
// Revision 4 chamfers the outer edges (45 degrees, so bed edges print without
// supports) and adds 0.4 mm elephant-foot relief to every part's bed face.
//
// Revision 6 turns the level-to-level belt 90 degrees (its shafts now lie along
// the tilt axis, so the rocking can't pull it out of line) and moves the drive
// stop bar's front screw clear of the corner rail.
//
// Revision 7 drives rocking and rolling with one motor, fixed in the base. A
// worm on a jackshaft turns the crankshaft, and a belt runs from the jackshaft
// up to a pulley on level 1's tilt axis, which hardly moves as the deck rocks.
//
// Every printed part is modelled in its assembled position in one global
// frame, and print_part() turns it onto the print bed.
//   X = bottle axis (caps toward +X, drive end at -X)
//   Y = depth (front = -Y, back wall = +Y)
//   Z = up, z = 0 is the table under the base
//
// Export one part:   openscad -D 'part="deck_frame"' -o deck_frame.stl paint_roller.scad
// Export all parts:  ./export.sh
// Assembly view:     open assembly.scad
//
// Hardware assumed: 5 mm shafts, 625ZZ bearings (MR105ZZ: set bearing="MR105"),
// M3 / M4 / M5 screws, GT2 6 mm belts, NEMA 17 motors.

part = "deck";   // see the list at the bottom of the file

/* [Fit - tune these with fit_test.stl first] */
bearing   = "625";      // "625" (5x16x5) or "MR105" (5x10x4)
fit_brg   = 0.0;        // added to the bearing OD for press-fit seats
fit_hole  = 0.2;        // clearance on 5 mm shaft holes
fit_slide = 0.3;        // gap each side between lifter bar and guard rail
m3_tap    = 2.6;        // hole for M3 screws threading into plastic
m3_clr    = 3.4;
m4_clr    = 4.4;
m5_clr    = 5.3;
fit_yoke  = 0.2;        // gap over the bearing OD in the yoke slot (test with fit_test's yoke coupon)

/* [Bottle lengths the stop bars can be set for] */
bottle_l_min = 84;
bottle_l_max = 96;

/* [Rubber feet] - Bambu X1 Carbon feet, 28 mm across and 9 mm thick */
foot_d      = 28;
foot_pocket = 3;        // pocket depth, so the foot stands 6 mm proud
foot_stem   = 7.2;      // centre hole for the push-in stem (the X1C's own holes are 7 mm)

/* [Display] */
display = "ender3";     // "ender3" = stock Ender 3 12864 display in its case, "oled" = 0.96" OLED + KY-040
disp_w = 100;  disp_h = 62;  disp_d = 26;   // Ender 3 display case, outside size. MEASURE YOURS.
disp_tilt = 15;         // case leans back by this much
disp_x    = 62;         // cradle centre along the front of the base

/* [Bottle] */
bottle_d = 26;
bottle_l = 92;

$fn = 64;

// ---------------------------------------------------------------- derived
brg_od = bearing == "625" ? 16 : 10;
brg_w  = bearing == "625" ? 5 : 4;
seat_d = brg_od + fit_brg;
bore   = 5 + fit_hole;

// Base
base_l = 250;  base_w = 160;  base_h = 62;      // fits a 256 mm bed
lid_t  = 6;    shell_h = base_h - lid_t;
wall   = 4;    floor_t = 3;
hb = base_l/2; wb = base_w/2;

// Rocking crank (one 5 mm shaft along X, two cranks 180 deg apart)
crank_r = 19;           // +/-19 mm at each deck end
crank_z = 35;
tower_x = 84;           // crankshaft bearing towers at X = +/-84 (8 thick)
beam_h  = 24.5;         // Scotch-yoke beam height
slot_h  = brg_od + fit_yoke; // yoke slot for the crank-pin bearing (was a fixed +0.5)
bias_deg = 3;           // caps-up bias at mid stroke

// Stack
lift_x  = 110;          // lifter / rail centre X
lift_y  = 58;           // lifter inner face |Y|
lifter_w = 14;  lifter_t = 12;
rock_clear = 32;        // base top to level-1 deck underside at mid stroke
pitch   = 90;           // level spacing
seg_pin = 66;           // pin height inside a standard lifter segment
lap     = 20;           // lifter lap-joint length

bias     = lift_x * tan(bias_deg);   // 5.76: +X lifters longer, -X shorter
deck_z1  = base_h + rock_clear;      // 94
pin_dz   = 32;                       // deck pin height above deck underside
pin1     = deck_z1 + pin_dz;         // 126
beam_top = crank_z + beam_h/2;
L1_len   = pin1 + (90 - seg_pin) - beam_top;   // 102.75 nominal
rail_L1  = deck_z1 + 72 - base_h;              // 104

// Guard-rail profile: a thick U channel (7 mm flanges, 8 mm back)
back_y0 = lift_y + lifter_t + fit_slide;   // 70.3
back_y1 = back_y0 + 8;                     // 78.3
fl_in   = lifter_w/2 + fit_slide;          // 7.3
fl_out  = fl_in + 7;                       // 14.3
tongue  = 10;                              // stacking tongue height
bolt_y  = (back_y0 + back_y1) / 2;         // cross-bolt line

// Deck (one level)
hx = 122;  hy = 57.5;          // deck 244 x 115
deck_floor = 3;
roller_z  = 14;                // roller centres above deck underside
roller_d  = 16;                // 12 mm core + silicone sleeve
roller_ys = [-43.5, -14.5, 14.5, 43.5];   // roller 2 (driven) = -14.5
end_t     = 8;   x_in = hx - end_t;        // end plates |X| 114..122
plate_top = 39;
boss_x0 = 105;  boss_y0 = 49;  boss_z0 = 24;   // pin bosses
back_top = 42;  lip_h = 10;
bottle_z = roller_z + sqrt(pow((bottle_d + roller_d)/2, 2) - pow(29/2, 2)); // 29.2
bar_w = 8;  bar_z0 = 24;  bar_z1 = 36;  dome_h = 1.5;  dome_r = 4;
valley_ys = [-29, 0, 29];
drive_bar_x = -91.5;
cap_stop_x  = x_in - dome_h;                       // 112.5
centre_bar_x = (drive_bar_x + bar_w/2 + dome_h + cap_stop_x) / 2;   // 13.25
collar_x0 = -x_in + 0.5;                           // -113.5
core_x0 = -94;  core_x1 = 104;
gear_x0 = -hx - 2.5;                               // roller 2's gear starts here

// Level-to-level drive. The decks tilt about Y but stack straight up, so a belt
// round pulleys on X shafts would be dragged sideways by pitch*sin(tilt), up to
// 20 mm. Instead a 1:1 bevel pair turns the drive onto a short cross shaft along
// Y, the tilt axis, and the belts run between cross shafts. Tilting only moves
// those pulleys within the belt's own plane, and their spacing stays at `pitch`.
gear_n  = 16;  gear_m = 1.5;                       // bevel teeth, module at the heel
gear_r  = gear_n * gear_m / 2;                     // 12: pitch radius at the heel
gear_a  = 16;                                      // apex to the back of the gear's 45 degree cone
gear_bl = 0.25;                                    // backlash at the heel
gear_x  = -152.5;                                  // cross shaft X; apex of both cones
cross_y0 = -51;                                    // outboard (-Y) end of the belt gear
belt_ys  = [-37.5, -46];                           // belt planes V1 (level 1 to 2) and V2 (2 to 3)
box_x0   = gear_x - 18;                            // outer face of the drive box (-170.5)
box_y1   = 8;

// One motor for everything (all in the base, axes along Y):
//   motor 20T -> 32T jackshaft -> worm, 18T wheel on the crankshaft  (rocking)
//                              -> 20T, 36T on the level 1 tilt axis, 36T on the
//                                 level 1 cross shaft, 1:1 bevels   (rolling)
// so 1 crank turn = 18 jackshaft turns = 10 roller turns = 28.8 motor turns.
jack = [3, 17];                                    // jackshaft X, Z
drive_motor = [50.8, 27];                          // motor shaft X, Z (GT2 150 loop)
motor_y  = 32;                                     // motor face; the body runs back to Y = 72
jpost_f  = [-20.5, -13];  jpost_r = [50, 58];      // jackshaft bearing posts (Y ranges)
belt_y_m = 17;  belt_y_up = 71.2;  belt_y_deck = 84.5;   // belt planes: motor, base to level 1, along the deck
worm_m = 1.25;  worm_r = 6.75;  wheel_n = 18;  worm_pa = 25;  worm_bl = 0.25;
wheel_r = wheel_n * worm_m / 2;                    // 11.25; worm_r + wheel_r = crank_z - jack z
tilt_x = 2;                                        // tilt pulley X. 2 mm off centre keeps the belt from the base within 0.15 mm of its length
tens_x = -40;                                      // deck belt tensioner
idler_y0 = 66.6;                                   // front of the tilt-axis pulley

// ------------------------------------------------------------------ helpers
module box(x0, x1, y0, y1, z0, z1)
    translate([min(x0,x1), min(y0,y1), min(z0,z1)])
        cube([abs(x1-x0), abs(y1-y0), abs(z1-z0)]);

module rbox(x0, x1, y0, y1, z0, z1, r)
    hull() for (x = [x0+r, x1-r], y = [y0+r, y1-r])
        translate([x, y, z0]) cylinder(r=r, h=z1-z0);

module xcyl(x0, x1, y, z, d, fn=64)           // cylinder along X
    translate([min(x0,x1), y, z]) rotate([0,90,0]) cylinder(d=d, h=abs(x1-x0), $fn=fn);

module ycyl(x, y0, y1, z, d, fn=64)           // cylinder along Y
    translate([x, min(y0,y1), z]) rotate([-90,0,0]) cylinder(d=d, h=abs(y1-y0), $fn=fn);

module zcyl(x, y, z0, z1, d, fn=64)
    translate([x, y, min(z0,z1)]) cylinder(d=d, h=abs(z1-z0), $fn=fn);

module hexagon(af, h) cylinder(d=af/cos(30), h=h, $fn=6);

// ----------------------------------------------------------------- chamfers
// Revision 4 breaks the outer edges with 45 degree chamfers. A chamfer on a
// bed-facing edge is a 45 degree overhang, so it prints cleanly and also acts
// as elephant-foot relief. Fit faces, bearing seats, bores and lap faces are
// left sharp.
bed_relief = 0.4;   // extra 45 degree relief on every bed edge (2 layers at 0.2 mm)

// Box with all 12 edges chamfered by c.
module cbox(x0, x1, y0, y1, z0, z1, c)
    hull() {
        box(x0, x1, y0+c, y1-c, z0+c, z1-c);
        box(x0+c, x1-c, y0, y1, z0+c, z1-c);
        box(x0+c, x1-c, y0+c, y1-c, z0, z1);
    }
// Box with only its top edges chamfered (lead-in on a tongue).
module tbox(x0, x1, y0, y1, z0, z1, c)
    hull() {
        box(x0, x1, y0, y1, z0, z1-c);
        box(x0+c, x1-c, y0+c, y1-c, z0, z1);
    }
// Rounded box (vertical corner radius r) with a cb chamfer round the bottom
// edge and a ct chamfer round the top edge.
module crbox(x0, x1, y0, y1, z0, z1, r, cb, ct)
    hull() {
        if (cb > 0) rbox(x0+cb, x1-cb, y0+cb, y1-cb, z0, z0+0.01, r-cb);
        rbox(x0, x1, y0, y1, z0+cb, z1-ct, r);
        if (ct > 0) rbox(x0+ct, x1-ct, y0+ct, y1-ct, z1-0.01, z1, r-ct);
    }
// Disc along X with both faces chamfered by c.
module cxcyl(x0, x1, y, z, d, c, fn=64)
    hull() {
        xcyl(x0, x1, y, z, d-2*c, fn);
        xcyl(x0+c, x1-c, y, z, d, fn);
    }
// Bar along Z with a chamfered rectangular section. f = which corners to
// chamfer, in the order [x0y0, x1y0, x1y1, x0y1].
module cbar_z(x0, x1, y0, y1, z0, z1, c, f=[1,1,1,1])
    translate([0, 0, z0]) linear_extrude(z1-z0) polygon([
        [x0 + f[0]*c, y0], [x1 - f[1]*c, y0], [x1, y0 + f[1]*c], [x1, y1 - f[2]*c],
        [x1 - f[2]*c, y1], [x0 + f[3]*c, y1], [x0, y1 - f[3]*c], [x0, y0 + f[0]*c]]);

// Edge cutters: remove a 45 degree chamfer c from the edge at the given corner.
// (sa, sb) = +1/-1, the directions from the edge into the material.
module chamfer_pts(a, b, sa, sb, c)
    polygon([[a + sa*c, b - sb], [a + sa*c, b], [a, b + sb*c], [a - sa, b + sb*c], [a - sa, b - sb]]);
module cham_x(x0, x1, y, z, sy, sz, c)          // edge along X at (y, z)
    translate([min(x0,x1), 0, 0]) rotate([90,0,90]) linear_extrude(abs(x1-x0)) chamfer_pts(y, z, sy, sz, c);
module cham_y(y0, y1, x, z, sx, sz, c)          // edge along Y at (x, z)
    translate([0, max(y0,y1), 0]) rotate([90,0,0]) linear_extrude(abs(y1-y0)) chamfer_pts(x, z, sx, sz, c);
module cham_z(z0, z1, x, y, sx, sy, c)          // edge along Z at (x, y)
    translate([0, 0, min(z0,z1)]) linear_extrude(abs(z1-z0)) chamfer_pts(x, y, sx, sy, c);

// Elephant-foot relief for a part already turned onto the bed: the bottom
// bed_relief mm of its footprint is stepped in by 45 degrees, one layer at a time.
module bed_chamfer(c=bed_relief, step=0.2) {
    n = round(c/step);
    difference() {
        children();
        if (n > 0) for (i = [0:n-1]) translate([0, 0, i*step - 0.01]) linear_extrude(step + 0.01)
            difference() {
                square(600, center=true);
                offset(delta=-(c - i*step)) projection(cut=true) translate([0, 0, -0.1]) children();
            }
    }
}

// Domed bumper on a face at x = xf pointing in direction dir (+1/-1)
module dome(xf, y, z, dir)
    intersection() {
        translate([xf - dir*(dome_r - dome_h), y, z]) sphere(r=dome_r, $fn=32);
        box(xf, xf + dir*(dome_h + 0.01), y-dome_r, y+dome_r, z-dome_r, z+dome_r);
    }

// GT2 2 mm tooth gap (from the widely used parametric pulley profile)
gt2_pts = [[0.747183,-0.5],[0.747183,0],[0.647876,0.037218],[0.598311,0.130528],
  [0.578556,0.238423],[0.547158,0.343077],[0.504649,0.443762],[0.451556,0.53975],
  [0.358229,0.636924],[0.2484,0.707276],[0.127259,0.750044],[0,0.76447],
  [-0.127259,0.750044],[-0.2484,0.707276],[-0.358229,0.636924],[-0.451556,0.53975],
  [-0.504649,0.443762],[-0.547158,0.343077],[-0.578556,0.238423],[-0.598311,0.130528],
  [-0.648009,0.037218],[-0.747183,0],[-0.747183,-0.5]];

module gt2_ring(teeth, h) {    // toothed section, axis Z, z 0..h
    od = teeth * 2 / PI - 0.508;
    difference() {
        cylinder(d=od, h=h, $fn=teeth*4);
        for (i = [0:teeth-1]) rotate([0,0,i*360/teeth])
            translate([0, -od/2, -1]) linear_extrude(h+2) polygon(gt2_pts);
    }
}

// Radial M3 grub screw with nut slot, in a hub along Z (local coords)
module grub_m3(zc, hub_r, from_z) {
    translate([0, 0, zc]) rotate([0,90,0]) cylinder(d=3.1, h=hub_r+1, $fn=24);
    // nut slot, open toward the hub end face at from_z
    box(3.3, 5.9, -2.9, 2.9, from_z < zc ? from_z - 1 : zc - 2.9,
                             from_z < zc ? zc + 2.9 : from_z + 1);
}

// =================================================================== BASE
lid_screws = [[121,50],[121,-50],[-121,50],[-121,-50],[0,-72],[-45,72]];
pcb = [-79, -9, -74, 16];              // 70 x 90 perfboard footprint
usb_x = -30;                           // USB slot in the front wall
jack_x = -60;                          // DC jack in the back wall
mplate = [motor_y-6, motor_y];         // motor plate Y range (6 mm)
motor_u = (drive_motor - jack) / norm(drive_motor - jack);   // belt tension direction

// Right-angle gusset: triangle in the plane spanned by X and Z, thickness in Y.
// Corner at (x0, z0); legs run dx along X and dz along Z (signs give direction).
module gusset_xz(x0, z0, dx, dz, y0, y1)
    translate([0, min(y0,y1), 0]) rotate([90,0,0]) mirror([0,0,1])
        linear_extrude(abs(y1-y0)) polygon([[x0,z0],[x0+dx,z0],[x0,z0+dz]]);
// Same in the plane spanned by Y and Z, thickness in X.
module gusset_yz(y0, z0, dy, dz, x0, x1)
    translate([min(x0,x1), 0, 0]) rotate([90,0,90])
        linear_extrude(abs(x1-x0)) polygon([[y0,z0],[y0+dy,z0],[y0,z0+dz]]);

module base_shell() {
    difference() {
        union() {
            difference() {
                crbox(-hb, hb, -wb, wb, 0, shell_h, 6, 1.5, 1);
                rbox(-hb+wall, hb-wall, -wb+wall, wb-wall, floor_t, shell_h+1, 3);
            }
            // crank towers: 8 mm thick, wide tapered foot
            for (s = [-1,1]) hull() {
                box(s*(tower_x-4), s*(tower_x+4), -12, 12, 0, crank_z+11);
                box(s*(tower_x-4), s*(tower_x+4), -28, 28, 0, 4);
            }
            // motor plate, 6 mm, with a gusset each side: one in front, one behind to leave the belt free
            box(drive_motor[0]-30, drive_motor[0]+25, mplate[0], mplate[1], 0, 50);
            gusset_yz(mplate[1]-0.01, floor_t-0.01, 17, 45, drive_motor[0]-30, drive_motor[0]-24.5);
            gusset_yz(mplate[0]+0.01, floor_t-0.01, -10, 40, drive_motor[0]+19, drive_motor[0]+25);
            // jackshaft bearing posts, 7.5 to 8 mm thick with a wide foot
            for (p = [jpost_f, jpost_r]) hull() {
                box(jack[0]-11, jack[0]+11, p[0], p[1], 0, jack[1]+11);
                box(jack[0]-11, jack[0]+(p[0] < 0 ? 15 : 19), p[0]-(p[0] < 0 ? 4 : 0), p[1], 0, 4);
            }
            for (x = [pcb[0]+2, pcb[1]-2], y = [pcb[2]+2, pcb[3]-2])
                zcyl(x, y, 0, floor_t+5, 8);                          // PCB standoffs
            hull() {                                                  // endstop post
                box(83, 89, 30, 44, 0, 48);
                box(83, 89, 26, 48, 0, 4);
            }
            for (p = feet) {                                          // foot bosses
                zcyl(p[0], p[1], 0, foot_pocket + 2, foot_d + 5, 96);
                zcyl(p[0], p[1], 0, foot_pocket + 10, foot_stem + 6, 48);
            }
            for (p = lid_screws)
                intersection() {
                    box(p[0]-3.5, p[0]+3.5, p[1]-4, p[1]+4, 0, shell_h);
                    box(-hb+1, hb-1, -wb+1, wb-1, 0, shell_h);
                }
        }
        for (s = [-1,1]) {
            xcyl(s*(tower_x-5), s*(tower_x+5), 0, crank_z, 6);               // shaft hole
            xcyl(s*(tower_x+4.1), s*(tower_x+4-brg_w-0.2), 0, crank_z, seat_d); // seat, arm side
        }
        // motor: centre slot and four slotted screw holes (belt tension)
        hull() for (d = [-2,2]) ycyl(drive_motor[0]+d*motor_u[0], mplate[0]-1, mplate[1]+1, drive_motor[1]+d*motor_u[1], 23);
        for (a = [-1,1], b = [-1,1])
            hull() for (d = [-2,2])
                ycyl(drive_motor[0]+a*15.5+d*motor_u[0], mplate[0]-1, mplate[1]+1, drive_motor[1]+b*15.5+d*motor_u[1], m3_clr, 24);
        // jackshaft: bearing seats open to the inside, and a hole to push the rod in from the back
        ycyl(jack[0], jpost_f[0]-1, jpost_r[1]+1, jack[1], 6.5);
        ycyl(jack[0], jpost_f[1]+0.1, jpost_f[1]-brg_w-0.2, jack[1], seat_d);
        ycyl(jack[0], jpost_r[0]-0.1, jpost_r[0]+brg_w+0.2, jack[1], seat_d);
        ycyl(jack[0], wb-wall-1, wb+1, jack[1], 6.5);
        for (x = [pcb[0]+2, pcb[1]-2], y = [pcb[2]+2, pcb[3]-2]) zcyl(x, y, 1, 20, m3_tap, 24);
        if (display == "oled") panel_holes();                        // controls in the front wall
        else display_holes();
        for (p = feet) {                                             // rubber feet
            zcyl(p[0], p[1], -1, foot_pocket, foot_d + 0.6, 96);
            zcyl(p[0], p[1], -1, foot_pocket + 8, foot_stem, 32);
        }
        box(usb_x-6, usb_x+6, -wb-1, -wb+wall+1, 8, 16);            // USB
        ycyl(jack_x, wb-wall-1, wb+1, 22, 11.2);                     // DC jack
        for (z = [34, 42]) hull() for (y = [32, 42]) xcyl(82, 90, y, z, 3.2, 24); // endstop slots
        for (p = lid_screws) zcyl(p[0], p[1], shell_h-14, shell_h+1, m3_tap, 24);
    }
}

// Stacking tongue (on top of the base lid and of every rail) and its cross bolt.
module tongue_block(z0)                   // 0.8 mm lead-in round the top
    tbox(lift_x-fl_in+0.3, lift_x+fl_in-0.3, back_y0+0.3, back_y1, z0, z0+tongue, 0.8);
module cross_bolt(z)                       // M3 x 30 along X through rail, tongue, rail
    xcyl(lift_x-fl_out-1, lift_x+fl_out+1, bolt_y, z, m3_clr, 24);

module base_lid() {
    difference() {
        union() {
            crbox(-hb, hb, -wb, wb, shell_h, base_h, 6, 1, 2);
            for (mx = [0,1], my = [0,1]) mirror([mx,0,0]) mirror([0,my,0]) tongue_block(base_h-1);
        }
        for (s = [-1,1]) {
            lid_slot(s*87, s*101.75, -36, 36);                                         // crank arm + flag
            lid_slot(s*101.75, s*(lift_x+7.25), -36, 36);                              // yoke beam
            lid_slot(s*(lift_x-7.25), s*(lift_x+7.25), -(lift_y+lifter_t+0.2), lift_y+lifter_t+0.2); // lifters
        }
        lid_slot(jack[0]-13, jack[0]+10, belt_y_up-4.7, belt_y_up+4.5);  // belt up to level 1
        for (p = lid_screws) {
            zcyl(p[0], p[1], shell_h-1, base_h+1, m3_clr, 24);
            translate([p[0], p[1], base_h-1.8]) cylinder(d1=m3_clr, d2=6.6, h=1.81, $fn=24);
        }
        for (mx = [0,1], my = [0,1]) mirror([mx,0,0]) mirror([0,my,0]) cross_bolt(base_h+5);
    }
}

// Slot through the lid with a 1 mm lead-in chamfer round its top edge.
module lid_slot(x0, x1, y0, y1)
    hull() {
        box(x0, x1, y0, y1, shell_h-1, base_h-1);
        box(min(x0,x1)-2, max(x0,x1)+2, y0-2, y1+2, base_h+1, base_h+1.01);
    }

// Four Bambu X1C feet. They sit 39 mm in from the ends because the yoke beams
// swing down to 4 mm above the floor at |X| = 102..117.
feet = [[86, 60], [86, -60], [-86, 60], [-86, -60]];

// Stock Ender 3 display: it stays in its own case, in a cradle on the front of
// the base. The ribbon (EXP1) goes through a slot in the front wall. MIX moves
// to the left of the front wall.
mix_ender3 = [-100, 30];
module display_holes() {
    box(disp_x-14, disp_x+14, -wb-1, -wb+wall+1, 22, 34);             // ribbon cable
    for (a = [-1,1]) ycyl(disp_x + a*40, -wb-1, -wb+wall+1, 30, m3_clr, 24); // cradle screws (from inside)
    ycyl(mix_ender3[0], -wb-1, -wb+wall+1, mix_ender3[1], 12.3);       // MIX button
}

// Cradle for the Ender 3 display case. Sleeve-local frame: x across the case,
// v out of the face, z up the face; origin at the back-bottom of the cavity.
cr_w = 4;  cr_lip = 4;  cr_plate = 6;
module cradle_frame()
    translate([disp_x, -wb - cr_plate - cr_w*cos(disp_tilt) - disp_h*sin(disp_tilt), 7])
        rotate([-disp_tilt, 0, 0]) mirror([0,1,0]) children();
module cradle_sleeve() {
    W = disp_w + 0.6;  H = disp_h;  D = disp_d + 0.5;
    difference() {
        box(-W/2-cr_w, W/2+cr_w, -cr_w, D + cr_lip + 1.5, -cr_w, H);
        box(-W/2, W/2, -0.01, D + 0.01, 0, H + 1);                        // the case slides in from the top
        hull() {                                                          // face opening, 45 degree bevelled lips
            box(-W/2, W/2, D, D + 0.01, 0, H + 1);
            box(-W/2 + cr_lip, W/2 - cr_lip, D + cr_lip, D + cr_lip + 2, cr_lip, H + 1);
        }
    }
}
module display_cradle() {
    difference() {
        union() {
            cradle_frame() cradle_sleeve();
            hull() {                                                      // solid wedge back to the mounting plate
                box(disp_x - disp_w/2 - cr_w, disp_x + disp_w/2 + cr_w, -wb - cr_plate, -wb, 4, 54);
                cradle_frame() box(-disp_w/2-0.3-cr_w, disp_w/2+0.3+cr_w, -cr_w, 0, -cr_w, disp_h);
            }
        }
        cradle_frame() box(-disp_w/2, disp_w/2, 0, disp_d + 0.5, 0, disp_h + 1);   // keep the cavity clear
        difference() {                                                    // pocket behind the case for its connector
            cradle_frame() box(-disp_w/2 + 12, disp_w/2 - 12, -40, 0.1, 8, disp_h - 8);
            box(-200, 200, -wb - cr_plate - 0.01, 0, -1, 100);
        }
        box(disp_x-14, disp_x+14, -wb - cr_plate - 30, -wb + 1, 22, 34);  // ribbon slot through the plate
        for (a = [-1,1]) ycyl(disp_x + a*40, -wb - cr_plate - 12, -wb + 1, 30, m3_tap, 24);
        for (z = [4, 54]) cham_x(disp_x - 80, disp_x + 80, -wb - cr_plate, z, 1, z < 10 ? 1 : -1, 1.5);
    }
}

// Controls, cut straight into the 4 mm front wall of the base shell (there is
// no separate front panel). The OLED, encoder and button mount from inside.
module panel_holes() {
    box(52-12.5, 52+12.5, -wb-1, -wb+wall+1, 34-7, 34+7);              // OLED window 25 x 14
    for (a = [-1,1], b = [-1,1]) ycyl(52+a*11.75, -wb-1, -wb+wall+1, 32+b*11.9, 2.2, 16); // OLED M2
    ycyl(76, -wb-1, -wb+wall+1, 37, 7.4);                             // encoder
    ycyl(76, -wb-1, -wb+wall+1, 18, 12.3);                            // MIX button
}

// Crank arm, +X (with home flag) or -X. phi = crank angle of this arm's pin.
// A solid 12 mm disc-and-lobe, no thin web.
module crank_arm(s, phi) {
    mirror([s < 0 ? 1 : 0, 0, 0]) translate([0, 0, crank_z]) rotate([phi,0,0])
    difference() {
        union() {
            hull() { cxcyl(lift_x-21, lift_x-9, 0, 0, 18, 1); cxcyl(lift_x-15, lift_x-9, crank_r, 0, 15, 1); }
            xcyl(tower_x+3.5, lift_x-20.9, 0, 0, 8);                              // race boss
            if (s > 0) hull() {                                                   // home flag
                xcyl(lift_x-21, lift_x-9, 0, 0, 10);
                box(lift_x-21, lift_x-9, -3, 3, -30, -26);
            }
        }
        xcyl(0, 200, 0, 0, bore, 32);
        xcyl(lift_x-25, lift_x, crank_r, 0, m5_clr, 32);
        // grub screw on +Z, nut slot open to the hub's inner end face
        translate([lift_x-17, 0, 0]) {
            zcyl(0, 0, 0, 10, 3.1, 24);
            box(-2.9 - 5, 2.9, -2.9, 2.9, 3.4, 6.0);
        }
    }
}

// Scotch-yoke beam carrying the two lifters at one end. z_off = crank height offset.
module yoke_beam(s, z_off=0, screws=true) {
    mirror([s < 0 ? 1 : 0, 0, 0]) translate([0, 0, crank_z + z_off])
    difference() {
        union() {
            cbox(lift_x-8, lift_x+7, -33, 33, -beam_h/2, beam_h/2, 1);
            cbox(lift_x-7, lift_x+7, -(lift_y+lifter_t), lift_y+lifter_t, -beam_h/2, beam_h/2, 1);
        }
        box(lift_x-9, lift_x+8, -(crank_r+slot_h/2), crank_r+slot_h/2, -slot_h/2, slot_h/2);
        if (screws) for (sy = [-1,1], dx = [-3.5,3.5]) {
            zcyl(lift_x+dx, sy*(lift_y+lifter_t/2), -beam_h, beam_h, m3_clr, 24);
            zcyl(lift_x+dx, sy*(lift_y+lifter_t/2), -beam_h, -beam_h/2+4, 6, 24);
        }
    }
}

// Worm drive for the crankshaft. The thread is a straight-sided rack in the
// plane through both axes, and the wheel is an involute helical gear, so they
// mesh exactly there. 25 degree flanks print standing up without supports.
// The lead angle is 5.3 degrees, so the worm can't be driven backwards: the
// levels stay where they stop.
worm_p = PI * worm_m;                              // axial pitch, one start
worm_lead = atan(worm_m / (2*worm_r));
function worm_rad(u) =                             // radius at axial distance u from a thread's centre
    min(worm_r + worm_m, max(worm_r - 1.2*worm_m,
        worm_r + (worm_p/4 - worm_bl/4 - abs(u)) / tan(worm_pa)));
module worm_thread(len)
    intersection() {
        linear_extrude(height=len, twist=-360*len/worm_p, slices=ceil(len/worm_p*48))
            polygon([for (i = [0:95]) let(a = i*360/96) worm_rad((i <= 48 ? i : i-96)/96*worm_p) * [cos(a), sin(a)]]);
        hull() {                                   // chamfered thread ends
            cylinder(r=worm_r - 1.2*worm_m, h=len);
            translate([0, 0, 3]) cylinder(r=worm_r + worm_m + 0.1, h=len-6);
        }
    }

function w_half(q) = let(rb = wheel_r*cos(worm_pa), a = q > rb ? acos(rb/q) : 0)   // half tooth angle, degrees
    ((PI*worm_m/2 - worm_bl/2)/(2*wheel_r) + g_inv(worm_pa) - g_inv(a)) * 180/PI;
wheel_w = 10;
module crank_wheel_local() {                       // gear at z 0..10, grub hub above
    qs = [for (i = [0:8]) wheel_r - 1.2*worm_m + i*2.2*worm_m/8];
    difference() {
        union() {
            linear_extrude(height=wheel_w, twist=-wheel_w*tan(worm_lead)/wheel_r*180/PI, slices=20) union() {
                circle(r=qs[0] + 0.05, $fn=96);
                for (k = [0:wheel_n-1]) rotate(k*360/wheel_n)
                    polygon(concat([[0,0]],
                        [for (q = qs) q*[cos(-w_half(q)), sin(-w_half(q))]],
                        [for (i = [8:-1:0]) let(q = qs[i]) q*[cos(w_half(q)), sin(w_half(q))]]));
            }
            translate([0, 0, wheel_w-0.01]) cylinder(d=17, h=7.5);
        }
        translate([0,0,-1]) cylinder(d=bore, h=30, $fn=32);
        translate([0, 0, wheel_w + 7.5]) mirror([0,0,1]) grub_m3(3.75, 9, 0);
    }
}
wheel_x0 = jack[0] - wheel_w/2;
module crank_wheel(phi=0) translate([wheel_x0, 0, crank_z]) rotate([phi, 0, 0]) rotate([0,90,0]) crank_wheel_local();

// Jackshaft piece: grub hub, 32T pulley (motor belt) and worm. Local axis Z,
// z = 0 at the rear (+Y) end, against the rear bearing. Prints standing on it.
jw_y0 = jpost_r[0] - 0.2;                          // global Y of local z = 0
jw_len = jw_y0 - jpost_f[1] - 0.2;
pulley32_r = 11.4;
module jack_worm_local() {
    zb = jw_y0 - belt_y_m;                         // belt centre
    zw = jw_y0;                                    // worm centre (Y = 0)
    difference() {
        union() {
            cylinder(d=8, h=0.6);                                            // race boss
            translate([0,0,0.5]) cylinder(d=16, h=zb-0.5);
            translate([0,0,zb-4.6-pulley32_r+8]) cylinder(d1=16, d2=2*pulley32_r, h=pulley32_r-8+0.01);
            translate([0,0,zb-4.6]) cylinder(r=pulley32_r, h=1.01);          // flange
            translate([0,0,zb-3.6]) gt2_ring(32, 7.2);
            translate([0,0,zb+3.59]) cylinder(r=pulley32_r, h=1);            // flange
            translate([0,0,zb+4.5]) cylinder(r=worm_r-1.2*worm_m+0.02, h=jw_len-zb-5);
            translate([0,0,zw-8]) worm_thread(16);
            translate([0,0,jw_len-1]) cylinder(d=8, h=1);                    // race boss
        }
        translate([0,0,-1]) cylinder(d=bore, h=jw_len+2, $fn=32);
        grub_m3(4.2, 8, 0);
    }
}
module jack_worm() translate([jack[0], jw_y0, jack[1]]) rotate([90,0,0]) jack_worm_local();

// Tilt-axis pulley: two 36T rings on two 625ZZ bearings, free on a fixed M5 bolt
// in the level 1 deck's back wall. Local axis Z, z = 0 at the front (-Y) face.
pulley36_r = 12.2;
idler_len = belt_y_deck + 4.6 - idler_y0;          // 22.5
module tilt_pulley_local() {
    difference() {
        union() {
            z1 = belt_y_up - idler_y0;  z2 = belt_y_deck - idler_y0;
            cylinder(r=pulley36_r, h=1.01);
            translate([0,0,z1-3.6]) gt2_ring(36, 7.2);
            translate([0,0,z1+3.59]) cylinder(r=pulley36_r, h=z2-z1-7.18);
            translate([0,0,z2-3.6]) gt2_ring(36, 7.2);
            translate([0,0,z2+3.59]) cylinder(r=pulley36_r, h=1.01);
        }
        translate([0,0,-1]) cylinder(d=brg_od-3, h=40);
        translate([0,0,-1]) cylinder(d=seat_d, h=brg_w+1);
        translate([0,0,idler_len-brg_w]) cylinder(d=seat_d, h=brg_w+1);
    }
}
// Spacers: one between the tilt pulley's bearings, one behind the tensioner bearing.
module spacers() {
    difference() { cylinder(d=8.5, h=idler_len-2*brg_w); translate([0,0,-1]) cylinder(d=m5_clr, h=40, $fn=32); }
    translate([16,0,0]) tens_spacer();
}
pad_y1 = hy + 8;                                   // 65.5: back face of the deck's pulley pads
module tens_spacer() difference() {
    h = belt_y_deck - brg_w/2 - pad_y1;
    union() { cylinder(d=12, h=h-3); cylinder(d=8.5, h=h); }
    translate([0,0,-1]) cylinder(d=m5_clr, h=40, $fn=32);
}
// 36T pulley on the back end of the level 1 cross shaft. Local axis Z, z = 0 at
// the outer (+Y) end of its hub.
p36_hub = 7;
module pulley36_local() {
    difference() {
        union() {
            cylinder(d=17, h=p36_hub+0.01);
            translate([0,0,p36_hub-pulley36_r+8.5]) cylinder(d1=17, d2=2*pulley36_r, h=pulley36_r-8.5+0.01);
            translate([0,0,p36_hub]) cylinder(r=pulley36_r, h=1.01);
            translate([0,0,p36_hub+1]) gt2_ring(36, 7.2);
            translate([0,0,p36_hub+8.19]) cylinder(r=pulley36_r, h=0.8);
            translate([0,0,p36_hub+8.98]) cylinder(d=8, h=0.6);              // race boss
        }
        translate([0,0,-1]) cylinder(d=bore, h=30, $fn=32);
        grub_m3(3.4, 9, 0);
    }
}
p36_y1 = belt_y_deck + 4.6 + p36_hub;              // global Y of its outer end

// =================================================================== RAILS
// Guard-rail segment: thick U channel, modelled at the (+X, +Y) corner. The
// same part fits all four corners. A 10 mm tongue on top fits a notch at the
// bottom of the next segment, held by one M3 x 30 bolt across.
module rail_seg(len, z0=0) {
    translate([0, 0, z0]) difference() {
        union() {
            hull() {                                                   // back
                box(lift_x-fl_out+2, lift_x+fl_out-2, back_y0, back_y1, 0, len);
                box(lift_x-fl_out, lift_x+fl_out, back_y0, back_y1-2, 0, len);
            }
            box(lift_x-fl_out, lift_x-fl_in, lift_y, back_y0+0.01, 0, len);    // flanges
            box(lift_x+fl_in,  lift_x+fl_out, lift_y, back_y0+0.01, 0, len);
            tongue_block(len);
        }
        box(lift_x-fl_in, lift_x+fl_in, back_y0-0.01, back_y1+1, -1, tongue+0.5); // notch
        cross_bolt(5);
        cross_bolt(len+5);
        rail_recess(len);
        cham_z(-1, len+1, lift_x-fl_out, lift_y,  1, 1, 1);           // flange tips
        cham_z(-1, len+1, lift_x+fl_out, lift_y, -1, 1, 1);
        for (sx = [-1,1]) translate([lift_x+sx*(fl_out+0.01), bolt_y, 5]) rotate([0, sx*90, 0])
            translate([0,0,-2.5]) rotate([0,0,30]) hexagon(5.8, 3);        // nut / head pockets
    }
}

// The channel faces are set back by rib_h, leaving narrow vertical ribs that
// the lifter slides on (less friction, less fussy about tolerance). The rib
// tips sit where the flat faces were, so the fit_slide gap is unchanged.
rib_h = 0.8;  rib_w = 1.5;
rib_ys = [lift_y + 3, lift_y + 9];      // on each flange
rib_xs = [-4, 4];                        // on the back
module rail_recess(len)
    translate([0, 0, -1]) linear_extrude(len + 1) difference() {
        union() {
            translate([lift_x-fl_in-rib_h, lift_y-1]) square([rib_h, back_y0-lift_y+1]);
            translate([lift_x+fl_in, lift_y-1]) square([rib_h, back_y0-lift_y+1]);
            translate([lift_x-fl_in-rib_h, back_y0-0.01]) square([2*(fl_in+rib_h), rib_h+0.01]);
        }
        for (y = rib_ys, sx = [-1,1]) let(x0 = lift_x + sx*fl_in, x1 = lift_x + sx*(fl_in + rib_h))
            polygon([[x0, y - rib_w/2], [x0, y + rib_w/2], [x1, y + rib_w/2 + rib_h], [x1, y - rib_w/2 - rib_h]]);
        for (x = rib_xs) let(c = lift_x + x)
            polygon([[c - rib_w/2, back_y0], [c + rib_w/2, back_y0],
                     [c + rib_w/2 + rib_h, back_y0 + rib_h], [c - rib_w/2 - rib_h, back_y0 + rib_h]]);
    }

// Top lid frame: an 8 mm ring with solid corner blocks over the rail tongues.
module lid_frame(z0) {
    ox = lift_x + fl_out + 0.7;  oy = back_y1 + 1.7;
    translate([0, 0, z0]) difference() {
        union() {
            difference() {
                crbox(-ox, ox, -oy, oy, 0, 8, 6, 1, 1.5);
                rbox(-(lift_x-fl_out-0.5), lift_x-fl_out-0.5, -(lift_y+3), lift_y+3, -1, 9, 4);
            }
            for (mx = [0,1], my = [0,1]) mirror([mx,0,0]) mirror([0,my,0])   // corner blocks
                crbox(lift_x-fl_out-0.5, ox, lift_y-1, oy, 0, 14, 6, 1, 1.5);
        }
        for (mx = [0,1], my = [0,1]) mirror([mx,0,0]) mirror([0,my,0]) {
            box(lift_x-fl_in, lift_x+fl_in, back_y0, back_y1+0.3, -1, tongue+0.5);
            box(lift_x-lifter_w/2-0.5, lift_x+lifter_w/2+0.5, lift_y-0.5, back_y0-0.1, -1, 15);
            xcyl(lift_x-ox-1, lift_x+ox, bolt_y, 5, m3_clr, 24);
        }
    }
}

// ================================================================= LIFTERS
// Local frame: X centred (width 14), Y = 0 inner face .. 12 outer face, Z along
// the bar. Standard segment: 6 mm outer-half tongue below 0, full section 0..70,
// 6 mm inner-half lap 70..90. The tongue overlaps the segment below.
module lifter_pin(zp) {
    ycyl(0, -1, lifter_t+1, zp, m4_clr, 24);
    ycyl(0, lifter_t-4.5, lifter_t+1, zp, 7.6, 32);                   // M4 head
    translate([0, -0.01, zp]) rotate([-90,0,0]) rotate([0,0,30]) hexagon(7.2, 3.5); // nut
}
module lap_csk(zs) for (z = zs) {                                     // lower part of a lap
    ycyl(0, -1, lifter_t, z, m3_clr, 24);
    translate([0, -0.01, z]) rotate([-90,0,0]) cylinder(d1=6.4, d2=m3_clr, h=1.7, $fn=24);
}
module lap_slot(zs) for (z = zs) {                                    // tongue: slot + nut pocket
    hull() for (d = [-4,4]) ycyl(0, -1, lifter_t+1, z+d, m3_clr, 24);
    hull() for (d = [-4,4]) translate([0, lifter_t-3, z+d]) rotate([-90,0,0]) rotate([0,0,30]) hexagon(5.8, 4);
}
hw = lifter_w/2;
lc = 1;            // chamfer on the lifter's long edges (clears the rail's inside corners)
module lifter_std() {
    difference() {
        union() {
            cbar_z(-hw, hw, lifter_t/2, lifter_t, -lap, 0.01, lc, [0,0,1,1]);   // lap faces stay sharp
            cbar_z(-hw, hw, 0, lifter_t, 0, 90-lap, lc);
            cbar_z(-hw, hw, 0, lifter_t/2, 90-lap-0.01, 90, lc, [1,1,0,0]);
        }
        lifter_pin(seg_pin);
        lap_csk([90-15, 90-5]);
        lap_slot([-15, -5]);
    }
}
module lifter_L1(s, screws=true) {   // s = +1 cap end (longer), -1 drive end
    len = L1_len + s*bias;
    difference() {
        union() {
            cbar_z(-hw, hw, 0, lifter_t, screws ? 0 : -1, len-lap, lc);
            cbar_z(-hw, hw, 0, lifter_t/2, len-lap-0.01, len, lc, [1,1,0,0]);
            if (!screws) gusset_yz(0, 0, -8, 8, -hw, hw);             // fillet onto the beam
        }
        lifter_pin(len - 24);
        lap_csk([len-15, len-5]);
        if (screws) for (dx = [-3.5,3.5]) zcyl(dx, lifter_t/2, -1, 14, m3_tap, 24);
    }
}

// Yoke beam and its two level 1 lifters as one U-shaped part (one per end).
// s = +1 cap end, -1 drive end; z_off = crank height offset.
module yoke_lifter(s, z_off=0) {
    yoke_beam(s, z_off, screws=false);
    for (sy = [-1,1])
        translate([s*lift_x, sy*lift_y, beam_top + z_off]) rotate(sy > 0 ? [0,0,0] : [0,0,180])
            lifter_L1(s, screws=false);
}

// =================================================================== DECK
// Deck-local frame: X, Y as global, z = 0 at the deck underside.
back_t = 4.3;  lip_t = 5;
// Stop-bar positions for a bottle length L (nominal 92 gives drive_bar_x / centre_bar_x).
function cbar_x(L) = centre_bar_x + (bottle_l - L);
function dbar_x(L) = drive_bar_x + 2*(bottle_l - L);
bar_range = [[dbar_x(bottle_l_max), dbar_x(bottle_l_min)], [cbar_x(bottle_l_max), cbar_x(bottle_l_min)]];
post_ext = 5;          // the posts stand 5 mm proud of the deck front, so the slot has thick walls
bar_y0 = -hy - post_ext;
// The drive bar sits right beside the corner rail (inner edge at X = -95.7), so
// its front screw is offset inboard on a foot. Nothing proud of the deck front
// comes further out than X = -89.5, which clears the rail at every tilt.
foot_dx = 14;
post_range = [[bar_range[0][0]+foot_dx, bar_range[0][1]+foot_dx], bar_range[1]];
// The centre bar's back screw sits on a foot too, so the level 1 tilt pulley
// doesn't cover it.
back_dx = 12;
back_range = [bar_range[0], [bar_range[1][0]+back_dx, bar_range[1][1]+back_dx]];
module deck_frame() {
    difference() {
        union() {
            deck_body();
            // solid pads on the back wall, used on level 1: tilt-axis pulley and belt tensioner
            pad(tilt_x-12, tilt_x+12, back_top-1);
            pad(tens_x-12, tens_x+12, 27);
        }
        pad_bolt(tilt_x, pin_dz-3, pin_dz+3);
        pad_bolt(tens_x, 9, 16);
    }
}
module pad(x0, x1, h) difference() {
    cbar_z(x0, x1, hy-0.5, pad_y1, 0, h, 1.5, [0,0,1,1]);
    cham_x(x0-1, x1+1, pad_y1, 0, -1, 1, 1);
    cham_x(x0-1, x1+1, pad_y1, h, -1, -1, 1);
}
module deck_body() {
    difference() {
        union() {
            box(-hx, hx, -hy, hy, 0, deck_floor);
            box(-(boss_x0+0.5), boss_x0+0.5, hy-back_t, hy, 0, back_top);         // back wall (now runs into the bosses)
            gusset_yz(hy-back_t+0.01, deck_floor-0.01, -4, 4, -(boss_x0-0.5), boss_x0-0.5); // its fillet
            box(-(boss_x0+0.5), boss_x0+0.5, hy-back_t-1, hy, back_top-5, back_top); // top bead
            for (x = [-60, 60]) gusset_yz(hy-0.01, deck_floor-0.01, 8, back_top-6, x-2.5, x+2.5); // buttresses
            box(-90, 90, hy-0.01, hy+8, 0, deck_floor);                           // buttress foot strip
            box(-x_in, x_in, -hy, -hy+lip_t, 0, lip_h);                           // front lip
            for (s = [-1,1]) end_plate(s);                                        // end plates, printed in place
            for (r = post_range) hull() {                                         // bar posts, long enough for the slots
                box(r[0]-bar_w/2, r[1]+bar_w/2, bar_y0, -hy+lip_t, 0, bar_z0);
                box(r[0]-bar_w/2-(r[0] < -80 ? 0 : 6), r[1]+bar_w/2+6, -hy, -hy+lip_t, 0, lip_h); // no flare next to the rail
            }
            box(bar_range[0][0]-bar_w/2, post_range[0][0], -hy, -hy+lip_t, 0, bar_z0); // flush ledge under the drive bar's end
        }
        for (s = [-1,1]) end_plate_holes(s);
        xcyl(-x_in-1, collar_x0 + 21, roller_ys[0], roller_z, 21);  // clear roller 1's drive collar (was 0.5 mm into the lip)
        for (r = back_range)                                                // slots: slide the bar to suit the bottle
            hull() for (x = r) ycyl(x, hy-back_t-2, hy+1, 30, m3_clr, 24);  // back screw, from behind
        for (r = post_range) {
            hull() for (x = r) zcyl(x, -hy, -1, bar_z0+1, m3_clr, 24);      // front M3 x 30, up from under the deck
            hull() for (x = r) zcyl(x, -hy, -1, 3, 6.4, 24);                // its head, flush with the underside
        }
        deck_chamfers();
    }
}
// Vertical slot for an M5 bolt through a pad. The hex head sits in a recess
// inside the tray that stops it turning.
module pad_bolt(x, z0, z1) {
    hull() for (z = [z0, z1]) ycyl(x, hy-back_t-2, pad_y1+1, z, m5_clr, 32);
    box(x-4.15, x+4.15, hy-back_t-4.5, hy+1, z0-4.8, z1+4.8);
}

// Outer edges of the deck. The bearing seats, pin bosses' bores, stop-bar
// posts and the bracket face on the -X end plate are left as they are.
module deck_chamfers() {
    for (s = [-1,1]) {
        cham_y(-hy-1, hy+1, s*hx, plate_top, -s, -1, 2);                    // end plate, top outer
        cham_y(-boss_y0, boss_y0, s*x_in, plate_top, s, -1, 1);             // end plate, top inner
        for (sy = [-1,1]) {
            cham_y(sy*boss_y0, sy*(sy > 0 ? hy-back_t-1 : hy+1), s*boss_x0, plate_top, s, -1, 1); // boss, top inner
            cham_x(s*boss_x0, s*x_in, sy*boss_y0, plate_top, sy, -1, 1);
            cham_x(s*(boss_x0+0.5), s*(hx+1), sy*hy, plate_top, -sy, -1, 1.5); // boss, top outer
            cham_z(-1, plate_top+1, s*hx, sy*hy, -s, -sy, 2);               // end plate corners
        }
        cham_y(-hy-1, hy+1, s*hx, 0, -s, 1, 1);                             // bed edge, ends
        cham_z(plate_top, back_top+1, s*(boss_x0+0.5), hy, -s, -1, 1);      // back wall ends, above the bosses
        cham_y(hy-back_t-2, hy+1, s*(boss_x0+0.5), back_top, -s, -1, 1);
        cham_x(s*90, s*(hx+1), hy, 0, -1, 1, 1);                            // bed edge, back
    }
    cham_x(-hx-1, hx+1, -hy, 0, 1, 1, 1);                                   // bed edge, front
    for (r = post_range) cham_x(r[0]-bar_w/2-1, r[1]+bar_w/2+1, bar_y0, bar_z0, 1, -1, 1); // post tops, front edge
    cham_x(-90, 90, hy+8, 0, -1, 1, 1);                                     // buttress foot strip
    cham_x(-90, 90, hy+8, deck_floor, -1, -1, 1);
    cham_x(-(boss_x0+0.5), boss_x0+0.5, hy, back_top, -1, -1, 1);           // back wall top
    cham_x(-(boss_x0+0.5), boss_x0+0.5, hy-back_t-1, back_top, 1, -1, 1);
    for (r = [[post_range[0][1]+bar_w/2+6, bar_range[1][0]-bar_w/2-6],
              [bar_range[1][1]+bar_w/2+6, x_in]]) {                         // front lip top, between posts
        cham_x(r[0], r[1], -hy, lip_h, 1, -1, 1);
        cham_x(r[0], r[1], -hy+lip_t, lip_h, -1, -1, 1);
    }
}

// End plate: 8 mm plate, full-depth pin bosses. Printed upright as part of the
// deck, so every boss underside is a 45 degree slope: a strip along the outer
// 3.5 mm slopes down to the plate, and the rest slopes up from that strip. The
// strip stays clear of the drive collars and O-rings (|y| <= 53.5).
boss_strip = hy - 3.5;
module end_plate(s) {          // s = -1 drive end (round pin holes), +1 cap end (slots, bumpers)
    box(s*x_in, s*hx, -hy, hy, 0, plate_top);
    for (sy = [-1,1]) {
        hull() {
            box(s*boss_x0, s*hx, sy*boss_strip, sy*hy, boss_z0, plate_top);
            box(s*boss_x0, s*hx, sy*boss_y0, sy*hy, boss_z0 + (boss_strip - boss_y0), plate_top);
        }
        hull() {
            box(s*boss_x0, s*hx, sy*boss_strip, sy*hy, boss_z0, boss_z0 + 0.01);
            box(s*(x_in-0.01), s*hx, sy*boss_strip, sy*hy, boss_z0 - (x_in - boss_x0), boss_z0);
        }
    }
    if (s > 0) for (y = valley_ys) dome(x_in, y, bottle_z, -1);
}
module end_plate_holes(s) {
        for (y = roller_ys) {
            xcyl(s*(x_in-1), s*(x_in+brg_w+0.2), y, roller_z, seat_d);      // bearing seat
            xcyl(s*(x_in-1), s*(hx+1), y, roller_z, 6.5);                    // shaft clearance
        }
        for (sy = [-1,1]) {                                                 // deck pins
            if (s < 0) ycyl(-lift_x, sy*(boss_y0-1), sy*(hy+1), pin_dz, m4_clr, 24);
            else hull() for (x = [lift_x-0.3, lift_x+6]) ycyl(x, sy*(boss_y0-1), sy*(hy+1), pin_dz, m4_clr, 24);
        }
        if (s < 0) for (p = concat(back_bolts, box_bolts))
            xcyl(-hx-1, -hx+7, p[0], p[1], m3_tap, 24);                     // drive box
}

// Stop bar: 8 x 12 mm solid bar, sits on a post on the front lip.
// The drive bar's front screw is in a foot (foot_dx) that clears the corner rail.
module stop_bar(xc, both) {
    fx = both ? 0 : foot_dx;
    bx = both ? back_dx : 0;
    y0 = both ? bar_y0 : -hy + 0.5;
    difference() {
        union() {
            box(xc-bar_w/2, xc+bar_w/2, y0, hy-back_t, bar_z0, bar_z1);
            if (both) box(xc, xc+bx+bar_w/2, hy-back_t-10, hy-back_t, bar_z0, bar_z1);     // back foot, behind the bottles
            if (!both) {
                box(xc, xc+fx+bar_w/2, -hy+0.5, -hy+7.5, bar_z0, bar_z1);              // foot, in front of the bottles
                box(xc+fx-bar_w/2, xc+fx+bar_w/2, bar_y0, -hy+7.5, bar_z0, bar_z1);
            }
            for (y = valley_ys) {
                dome(xc+bar_w/2, y, bottle_z, 1);
                if (both) dome(xc-bar_w/2, y, bottle_z, -1);
            }
        }
        zcyl(xc+fx, -hy, bar_z0-1, bar_z0+10, m3_tap, 24);                 // front screw comes up from below
        ycyl(xc+bx, hy-back_t-12, hy, 30, m3_tap, 24);
        for (sx = [-1,1]) {                                                 // the back end butts the wall: left sharp
            cham_y(both || sx < 0 ? y0-1 : -hy+7.5, both && sx > 0 ? hy-back_t-10 : hy, xc+sx*bar_w/2, bar_z1, -sx, -1, 1); // top edges
            cham_z(bar_z0-1, bar_z1+1, xc+fx+sx*bar_w/2, bar_y0, -sx, 1, 1); // front corners
        }
        cham_x(xc+fx-bar_w, xc+fx+bar_w, bar_y0, bar_z1, 1, -1, 1);
    }
}

// Roller parts, local axis Z
module drive_collar_local() {      // two O-ring grooves G1 / G2, 14 mm root
    difference() {
        union() {
            cylinder(d=8, h=0.6);
            translate([0,0,0.5]) cylinder(d=16, h=7);
            translate([0,0,7.5])  cylinder(d=19, h=1.5);
            translate([0,0,9])    cylinder(d=14, h=3.4);
            translate([0,0,12.4]) cylinder(d=19, h=2);
            translate([0,0,14.4]) cylinder(d=14, h=3.4);
            translate([0,0,17.8]) cylinder(d=19, h=1.5);
        }
        translate([0,0,-1]) cylinder(d=bore, h=30, $fn=32);
        grub_m3(4.2, 8, 0);
    }
}
module end_collar_local() {
    difference() {
        union() { cylinder(d=8, h=0.6); translate([0,0,0.5]) cylinder(d=10, h=9); }
        translate([0,0,-1]) cylinder(d=bore, h=12, $fn=32);
    }
}
core_len = (core_x1 - core_x0) / 2;   // 99
drive_len = 19.3;                     // drive collar length (incl. 0.5 mm race spacer)
end_len   = 9.5;                      // end collar length
// The bottles ride on NBR O-rings (10 mm ID x 3 mm) in grooves on the cores,
// instead of a silicone sleeve. Three per bottle on each roller. The groove
// flanks are 45 degrees so the cores still print standing up.
oring_root = 10.2;                     // groove root: a 10 x 3 ring stretches 2 %, OD about 16.1 = roller_d
oring_w    = 3.0;                      // flat at the groove root
ring_x_drive = [-64, -33, -3];         // ring positions (global X) on the drive and cap halves; they suit
ring_x_cap   = [33, 64, 95];           // any bottle length from bottle_l_min to bottle_l_max
module oring_groove(zc) {
    gd = 6 - oring_root/2;
    rotate_extrude($fn=64) polygon([
        [oring_root/2, zc - oring_w/2], [oring_root/2, zc + oring_w/2],
        [oring_root/2 + gd + 0.5, zc + oring_w/2 + gd + 0.5],
        [oring_root/2 + gd + 0.5, zc - oring_w/2 - gd - 0.5]]);
}
module core_local(grooves=[]) {
    difference() {
        hull() {
            cylinder(d=11, h=core_len);
            translate([0,0,0.5]) cylinder(d=12, h=core_len-1);
        }
        translate([0,0,-1]) cylinder(d=bore, h=core_len+2, $fn=32);
        for (z = grooves) oring_groove(z);
    }
}
// Drive-end roller: groove collar and first core in one piece, local axis Z with
// the core end at z = 0 (print it standing on that end, collar up). A 45 degree
// cone under the collar flange means nothing overhangs.
module roller_drive_local() {
    difference() {
        union() {
            core_local([for (x = ring_x_drive) (core_x0 + core_len) - x]);   // local z = 5 - x
            translate([0, 0, core_len + 0.2 - 3.5]) cylinder(d1=12, d2=19, h=3.52); // under the flange (overlaps it slightly so the mesh is closed)
            translate([0, 0, core_len + drive_len + 0.2]) mirror([0,0,1]) drive_collar_local();
        }
        translate([0,0,-1]) cylinder(d=bore, h=core_len + drive_len + 2, $fn=32);
    }
}
// Cap-end roller: second core and the end spacer in one piece, core end at z = 0.
module roller_cap_local() {
    difference() {
        union() {
            core_local([for (x = ring_x_cap) x - (core_x0 + core_len)]);     // local z = x - 5
            translate([0, 0, core_len + end_len]) mirror([0,0,1]) end_collar_local();
        }
        translate([0,0,-1]) cylinder(d=bore, h=core_len + end_len + 2, $fn=32);
    }
}
// Straight bevel gear, 45 degree pitch cone (1:1 at right angles). Local axis Z
// with the apex at the origin and the gear below it (z = -gear_a .. -8). The
// involute is laid out on the back cone (Tredgold) and projected onto a plane.
// The heel is trimmed to the back cone (r = 2*gear_r - distance), which also
// forms the hub, so the mating teeth clear it and it prints without supports.
gear_re = gear_r * sqrt(2);                        // cone distance = back-cone radius at 45 degrees
gear_h0 = 13.4;  gear_h1 = 8;                      // teeth are extruded between these distances from the apex
function g_inv(a) = tan(a) - a*PI/180;
function g_rad(q) = gear_h0 * tan(45 + atan((q - gear_re)/gear_re));
function g_half(q) = let(rb = gear_re*cos(20), a = q > rb ? acos(rb/q) : 0)  // half tooth angle, degrees
    ((PI*gear_m/2 - gear_bl)/(2*gear_re) + g_inv(20) - g_inv(a)) * 180/PI * sqrt(2);
gear_qs = [for (i = [0:8]) gear_re - 1.2*gear_m + i*2.2*gear_m/8];
module bevel_gear() {
    intersection() {
        translate([0, 0, -gear_h0]) linear_extrude(height=gear_h0-gear_h1, scale=gear_h1/gear_h0) union() {
            circle(r=g_rad(gear_qs[0]) + 0.05, $fn=96);
            for (k = [0:gear_n-1]) rotate(k*360/gear_n)
                polygon(concat([[0,0]],
                    [for (q = gear_qs) g_rad(q)*[cos(-g_half(q)), sin(-g_half(q))]],
                    [for (i = [8:-1:0]) let(q = gear_qs[i]) g_rad(q)*[cos(g_half(q)), sin(g_half(q))]]));
        }
        translate([0, 0, -gear_a]) cylinder(r1=2*gear_r-gear_a, r2=2*gear_r-gear_h1, h=gear_a-gear_h1, $fn=96);
    }
    translate([0, 0, -gear_a]) cylinder(r1=2*gear_r-gear_a, r2=2*gear_r-gear_h0+0.02, h=gear_a-gear_h0+0.02, $fn=96);
}

// Roller 2's drive piece: grub hub and bevel gear. Local axis Z, z = 0 at the
// deck's end plate. Prints standing on the hub.
module roller_gear_local() {
    za = gear_x0 - gear_x;                       // apex in local Z (28)
    difference() {
        union() {
            cylinder(d=16, h=za-gear_a+0.01);
            translate([0,0,za])    bevel_gear();
        }
        translate([0,0,-1]) cylinder(d=bore, h=40, $fn=32);
        grub_m3(3.75, 8, 0);
    }
}
// Cross-shaft piece: two GT2 20T rings (V2, V1) and the mating bevel. Local axis
// Z, z = 0 at the -Y end against the bearing.
module belt_gear_local() {
    za = roller_ys[1] - cross_y0;                  // apex in local Z (36.5)
    difference() {
        union() {
            cylinder(d=8, h=0.6);
            translate([0,0,0.5])   cylinder(d=16, h=1);
            translate([0,0,1.4])   gt2_ring(20, 7.2);        // V2
            translate([0,0,8.5])   cylinder(d=16, h=1.5);
            translate([0,0,9.9])   gt2_ring(20, 7.2);        // V1
            translate([0,0,17])    cylinder(d=16, h=za-gear_a-17+0.01);
            translate([0,0,za])    bevel_gear();
        }
        translate([0,0,-1]) cylinder(d=bore, h=40, $fn=32);
        translate([0,0,19.2]) rotate([0,90,0]) cylinder(d=m3_tap, h=20, $fn=24);   // M3 x 6 grub, threads into the hub
    }
}

module roller_parts() {
    for (y = roller_ys) {
        translate([collar_x0 + drive_len + 0.2 + core_len, y, roller_z]) rotate([0,-90,0]) roller_drive_local();
        translate([core_x0 + core_len, y, roller_z]) rotate([0,90,0]) roller_cap_local();
    }
    translate([gear_x0, roller_ys[1], roller_z]) rotate([0,-90,0]) roller_gear_local();
}

// Drive box (one on every level): one solid part that carries the cross shaft in
// two bearings and covers the bevel gears and pulleys. It bolts to the -X end
// plate, is open underneath, and prints roof down with no supports. The level 1
// box runs on to the back, behind the corner rail, with a third bearing beside
// the 36T pulley that brings the drive in.
box_bolts = [[-29,8], [-29,32], [-47,32], [0,32]];
back_bolts = [[30,8], [30,26], [52,26]];           // level 1 box only
arm_y1 = 79.5;                                     // back face of the level 1 box
arm_x1 = gear_x + 12;                              // its back end stays clear of the rail
module drive_box(L1=false) {
    wy = L1 ? arm_y1 : box_y1;                     // how far back the outer wall runs
    z0 = 2;  roof = plate_top - 6;
    ya = 1.5;                                      // inner face of the +Y arm
    tn = [tan(8), tan(14)];                        // belt lean allowed for (caps down, caps up)
    difference() {
        union() {
            box(-hx-6, -hx, -hy, -30, z0, plate_top);                         // mounting plate
            box(-hx-6, -hx, -30.01, box_y1, 24, plate_top);                   // ... over the motor belt
            box(box_x0, -hx-5.99, -hy, box_y1, roof, plate_top);              // roof
            box(box_x0, -hx-5.99, -hy, cross_y0, z0, roof+0.01);              // -Y arm
            box(box_x0, gear_x+16, ya, box_y1, z0, roof+0.01);                // +Y arm
            box(gear_x+15.99, -hx-5.99, ya, box_y1, 24, roof+0.01);           // ... arched over the motor belt
            box(box_x0, box_x0+4, -hy, wy, z0, roof+0.01);                    // outer wall
            if (L1) {
                box(-hx-6, -hx, box_y1-0.01, hy, z0, plate_top);              // mounting plate, back half
                box(box_x0, -hx-5.99, box_y1-0.01, hy, roof, plate_top);      // roof
                box(box_x0, arm_x1, hy-0.01, arm_y1, roof, plate_top);
                box(box_x0, -hx-5.99, hy-6, hy, z0, roof+0.01);               // rib in line with the end plate's edge
                box(box_x0, arm_x1, arm_y1-8, arm_y1, z0, roof+0.01);         // back arm
            }
        }
        ycyl(gear_x, cross_y0+1, cross_y0-brg_w-0.2, roller_z, seat_d);       // bearing seats, open to the inside
        ycyl(gear_x, ya-1, ya+brg_w+0.2, roller_z, seat_d);
        ycyl(gear_x, -hy-1, wy+1, roller_z, 6.5);
        if (L1) ycyl(gear_x, arm_y1+1, arm_y1-brg_w-0.2, roller_z, seat_d);   // back bearing, open to the outside
        box(gear_x - 7.5 - (plate_top-roller_z)*tn[0] - 1, gear_x + 7.5 + (plate_top-roller_z)*tn[1] + 1,
            belt_ys[1]-4.5, belt_ys[0]+4.5, roof-1, plate_top+1);             // belts to the level above
        for (p = L1 ? concat(box_bolts, back_bolts) : box_bolts) {
            xcyl(-hx-7, -hx+1, p[0], p[1], m3_clr, 24);
            xcyl(box_x0-1, -hx-3, p[0], p[1], 6.5, 24);                       // head access
        }
        for (y = [[-hy, 1], [wy, -1]]) {                                      // outer edges, 1.5 mm
            cham_z(z0-1, plate_top+1, box_x0, y[0], 1, y[1], 1.5);
            cham_x(box_x0-1, -hx+1, y[0], plate_top, y[1], -1, 1.5);
        }
        cham_y(-hy-1, wy+1, box_x0, plate_top, 1, -1, 1.5);
    }
}

// ================================================================ FIT TEST
module fit_test() {
    difference() {
        box(0, 92, 0, 30, 0, 6);
        for (i = [0:3]) {
            translate([12 + i*22, 10, 1]) cylinder(d=brg_od + (i-1)*0.1, h=10);
            translate([12 + i*22, 10, -1]) cylinder(d=6, h=10);
            for (k = [0:i]) box(5 + i*22 + k*2.5, 6 + i*22 + k*2.5, -1, 1.5, -1, 10); // notch count = i+1
        }
        for (i = [0:3]) translate([10 + i*10, 24, -1]) cylinder(d=5 + i*0.1, h=10, $fn=32);
        translate([56, 24, -1]) cylinder(d=m4_clr, h=10, $fn=24);
        translate([66, 24, -1]) cylinder(d=m3_tap, h=10, $fn=24);
        translate([66, 24, 3.5]) hexagon(5.7, 3);
        translate([80, 24, -1]) cylinder(d=m3_clr, h=10, $fn=24);
    }
    // the deck's bearing seats print sideways: check them here too
    // (1 notch = nominal, 2 notches = +0.1 mm)
    difference() {
        box(0, 48, -14, -6, 0, 26);
        for (i = [0,1]) {
            ycyl(12 + i*24, -14-1, -14+brg_w+0.2, roller_z, seat_d + i*0.1);
            ycyl(12 + i*24, -15, -5, roller_z, 6.5);
            for (k = [0:i]) box(3 + i*24 + k*2.5, 4 + i*24 + k*2.5, -15, -5, 24.5, 27);
        }
    }
    // yoke slot coupon: the crank-pin bearing in slots of OD + 0.1 / 0.2 / 0.3 / 0.4
    // (1 to 4 notches), printed flat like the yoke. Pick the one it rolls in
    // without rattle and set fit_yoke to that.
    difference() {
        box(0, 92, 64, 90, 0, 8);
        for (i = [0:3]) {
            translate([12 + i*22 - (brg_od + 0.1*(i+1))/2, 68, -1]) cube([brg_od + 0.1*(i+1), 22, 10]);
            for (k = [0:i]) box(5 + i*22 + k*2.5, 6 + i*22 + k*2.5, 63, 65.5, -1, 10);
        }
    }
    // short rail and lifter stub to check the sliding fit
    translate([0, -lift_y + 40, 0]) rail_seg(25);
    translate([150, 40, 0]) box(-hw, hw, 0, lifter_t, 0, 30);
}

// ============================================================ PRINT LAYOUT
// Each part turned onto the bed (z = 0).
module print_part(p) {
    if (p == "base_shell") base_shell();
    else if (p == "base_lid") translate([0,0,-shell_h]) base_lid();
    else if (p == "crank_arm_cap") translate([0,0,lift_x-9]) rotate([0,90,0]) translate([0,0,-crank_z]) crank_arm(1, 90);
    else if (p == "crank_arm_drive") translate([0,0,lift_x-9]) rotate([0,-90,0]) translate([0,0,-crank_z]) crank_arm(-1, 90);
    else if (p == "yoke_lifter_cap") translate([0,0,lift_x+7]) rotate([0,90,0]) translate([0,0,-crank_z]) yoke_lifter(1);
    else if (p == "yoke_lifter_drive") translate([0,0,lift_x+7]) rotate([0,-90,0]) translate([0,0,-crank_z]) yoke_lifter(-1);
    else if (p == "crank_wheel") crank_wheel_local();
    else if (p == "jack_worm") jack_worm_local();
    else if (p == "tilt_pulley") tilt_pulley_local();
    else if (p == "pulley_36T") pulley36_local();
    else if (p == "spacers") spacers();
    else if (p == "rail_L1") rail_seg(rail_L1);
    else if (p == "rail") rail_seg(pitch);
    else if (p == "lifter") rotate([0,-90,0]) translate([hw,0,lap]) lifter_std();
    else if (p == "deck") deck_frame();
    else if (p == "stop_bar_drive") translate([0,0,-bar_z0]) stop_bar(drive_bar_x, false);
    else if (p == "stop_bar_centre") translate([0,0,-bar_z0]) stop_bar(centre_bar_x, true);
    else if (p == "roller_drive") roller_drive_local();
    else if (p == "roller_cap") roller_cap_local();
    else if (p == "roller_gear") roller_gear_local();
    else if (p == "belt_gear") belt_gear_local();
    else if (p == "drive_box_L1") rotate([180,0,0]) translate([0, 0, -plate_top]) drive_box(true);
    else if (p == "drive_box") rotate([180,0,0]) translate([0, 0, -plate_top]) drive_box();
    else if (p == "lid_frame") lid_frame(0);
    else if (p == "fit_test") fit_test();
    else if (p == "display_cradle") translate([-disp_x, 0, -wb]) rotate([-90,0,0]) display_cradle();
}

if (part != "none") bed_chamfer() print_part(part);
