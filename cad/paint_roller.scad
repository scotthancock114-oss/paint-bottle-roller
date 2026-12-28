// Paint Bottle Roller - printed parts (parametric OpenSCAD), revision 11
//
// One motor turns one upright shaft through a pair of gears. A worm at the bottom
// of the shaft turns the crankshaft (rocking), and a worm at each level turns
// roller 4, which two idler gears link to rollers 3 and 2 (rolling). No belts.
//
// Revision 11 is revision 10 with fewer than half the printed parts. Each roller is one
// piece with its gears, grips the bottles with O-rings and snaps into open slots
// in the deck. The decks pivot on bolts and 625 bearings, held to the 2020 uprights
// by T-nuts. The crankshaft carries one of its arms and drops into open towers that
// the lid closes. The Ender control board stays in its own case beside the machine.
//
// Designed for FDM: thick solid sections, wide flat faces on the bed, chamfered
// edges, 45 degree gussets, no supports. Largest part 241 x 187 mm (256 mm bed).
//
// Every part is modelled in its assembled position in one global frame, and
// print_part() turns it onto the print bed.
//   X = bottle axis (caps toward +X)
//   Y = depth (front = -Y, shaft at the back)
//   Z = up, z = 0 is the table under the base
//
// Export one part:   openscad -D 'part="deck"' -o deck.stl paint_roller.scad
// Export all parts:  ./export.sh
// Assembly view:     open assembly.scad

part = "deck";   // see print_part() at the bottom of the file

/* [Fit - tune these with fit_test.stl first] */
fit_brg   = 0.0;        // added to the bearing OD for press-fit seats
fit_hole  = 0.2;        // clearance on the lead screw and the motor shaft
rod_d     = 7.9;        // printed 8 mm journals: the size that slides into a 608's bore
fit_d     = 0.25;       // clearance of the keyed bores on the crankshaft
fit_snap  = 0.5;        // the roller slots are this much narrower than a 608, so the bearings snap in
fit_piv   = 0.2;        // clearance of a deck pivot's 625 in the slots at the cap end
ext       = 20;         // 2020 extrusion
fit_ext   = 0.3;        // clearance on it, total
m4_tap    = 3.5;        // hole for M4 screws threading into plastic
fit_slide = 0.3;        // gap each side between a frame's socket and the base's corner guide
fit_yoke  = 0.2;        // gap over the crank-pin bearing in the yoke slot
m3_tap    = 2.6;        // hole for M3 screws threading into plastic
m3_clr    = 3.4;
m5_clr    = 5.3;

/* [Bottle - measure yours before printing a deck: the stops are fixed] */
bottle_d = 26;
bottle_l = 92;

/* [Rubber feet] - Bambu X1 Carbon feet, 28 mm across and 9 mm thick */
foot_d      = 28;
foot_pocket = 3;        // pocket depth, so the foot stands 6 mm proud

$fn = 64;

// ---------------------------------------------------------------- derived
b625 = [16, 5];                        // 625ZZ (5 mm bore): OD, width. Crank pins
b608 = [22, 7];                        // 608ZZ (8 mm bore): OD, width. Everything else
brg_od = b625[0];  brg_w = b625[1];
bore   = 5 + fit_hole;                 // on the 5 mm motor shaft
shaft_bore = 8 + fit_hole;             // on the lead screw

// Deck (one level). Its length follows the bottle length.
hy = 57.5;  deck_floor = 3;  end_t = 8;
roller_z  = 14;                        // roller centres above the deck underside
roller_d  = 16;                        // over the O-rings (16.2 when new)
roller_ys = [-43.5, -14.5, 14.5, 43.5];
valley_ys = [-29, 0, 29];
bottle_z  = roller_z + sqrt(pow((bottle_d + roller_d)/2, 2) - pow(29/2, 2));  // 29.2
dome_h = 2;  dome_r = 4;               // bumpers on the bottle's axis
post_t = 17;                           // centre stops, along X. The idlers turn in a slot in them
x_in = post_t/2 + 2*dome_h + 1 + bottle_l;   // 105.5: 0.5 mm of play at each end of a bottle, the same on both sides
hx   = x_in + end_t;                   // 113.5
rol_h = hx - 1;                        // half length of a roller, 112.5
// Each half of a roller is the mirror image of the other, with four O-ring grooves. A bottle
// touches three of them; the fourth is under its thin cap and stays empty.
bot_x0  = post_t/2 + dome_h + 0.5;     // 11: where the +X bottle starts
ring_l  = [14, 38, 54, 78];            // grooves, from either end of a bottle (each pair adds up to bottle_l)
ring_x  = [for (l = [0:2]) each [-(bot_x0 + bottle_l) + ring_l[l], bot_x0 + ring_l[l]]];   // where the rings go
groove_x = [for (s = [-1,1], l = ring_l) s*(bot_x0 + l)];
plate_top = 39;  wall_h = 24;  lip_h = 10;
pin_dz = 32;                           // deck pin height above the deck underside

// Frames, uprights, stack
lift_x  = hx - 12;                     // 101.5: uprights and deck pivots
lift_y  = 61.5;                        // inner face of the sockets: leaves room to lift the outer rollers out past the pivots
sock_w  = 3.2;                         // their wall
sock    = ext + fit_ext + 2*sock_w;    // 26.7 outside
ext_y   = lift_y + sock/2;             // 74.85: centre of the uprights
pitch   = 90;                          // level spacing
piv_y1  = ext_y - ext/2 - 1;            // outer face of the pivot bearings: a 1 mm shim off the upright
piv_y0  = piv_y1 - b625[1];             // 58.85
piv_run = 5.6;                         // the cap-end pivots move this far along the deck as it tilts
sock_drop = 24;                        // socket tops, below the lower pivots
crank_l = 2*(lift_x - 9);              // crankshaft, 185
crank_r = 17;                          // +/-17 mm at each end = +/-9.5 degrees
bias_deg = 3;                          // caps-up bias at mid stroke
bias    = lift_x * tan(bias_deg);
rock_clear = 30;                       // base top to the level 1 deck at mid stroke

// Base
base_l = 2*(hx + 7);  base_w = 187;  base_h = 62;   // 241 x 187
lid_t  = 6;    shell_h = base_h - lid_t;
wall   = 4;    floor_t = 3;
hb = base_l/2; wb = base_w/2;
crank_z = 35;
tower_x = lift_x - 26;                 // crankshaft bearing towers
beam_h  = 24.5;                        // yoke beam height
beam_top = crank_z + beam_h/2;
slot_h  = brg_od + fit_yoke;
pin1    = base_h + rock_clear + pin_dz;   // 124: level 1 deck pins at mid stroke
back_y0 = lift_y + sock + fit_slide;      // corner guides
fl_in   = sock/2 + fit_slide;
fl_out  = fl_in + 5.3;
guide_top = 86;

// Drive
//   motor 33T -> 35T on the shaft
//     -> one-start worm, 30T wheel on the crankshaft           (rocking)
//     -> three-start worm at each level, 12T gear on roller 4  (rolling)
// so 1 crank turn = 30 shaft turns = 7.5 roller turns = 31.8 motor turns.
// The decks only move in the XZ plane, so roller 4 keeps the same distance (in
// Y) from the shaft however far they rock. The tilt changes only the angle
// between worm and gear (-7 to +12 degrees), and the backlash allows for that.
worm_m = 1.25;  worm_pa = 25;                      // both worm drives
lw_r = 7;  lw_n = 3;  lw_bl = 1.5;  lw_len = 22;   // level worm: pitch radius, starts, backlash, length
rg_n = 12;  rg_w = 8;  rg_bl = 1.0;                // roller gear. Keep rg_bl at 1.0 or less: the teeth get too thin and vanish
rg_twist = -5.5;                                   // helix correction for the mean tilt (degrees), found by the mesh check
rg_r = rg_n*worm_m/2;                              // 7.5
shaft = [0, roller_ys[3] + rg_r + lw_r];         // upright shaft X, Y (58)
bw_r = 10.5;  bw_bl = 0.35;  wheel_n = 30;         // base worm and the crankshaft's wheel
wheel_r = wheel_n*worm_m/2;
crank_y = shaft[1] - bw_r - wheel_r;               // 28.75
brg_lo = 1.2;                                      // underside of the floor bearing
brg_hi = base_h - 2.5 - b608[1];                   // underside of the lid bearing
idl_n = 11;  idl_w = 8;  idl_bl = 0.1;             // idlers. They mesh with the same roller gears as the worm
spur_n = [33, 35];  spur_z = [9.5, 17.5];          // motor pinion and shaft gear, module 1
motor_z = 19;                                      // motor face; it stands shaft down on four posts
motor_xy = [shaft[0] + (spur_n[0]+spur_n[1])/2, shaft[1]];
tun_x = 15;  tun_y0 = 48.8;  tun_t = 5;  tun_h = 38;   // tunnel in the deck for the shaft
tun_y1 = shaft[1] + lw_r + 0.9*worm_m + 0.4;       // its back wall steadies the worm (0.4 mm gap)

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
// Every outer edge has a 45 degree chamfer, about 1 mm, and openings have a small one.
// A chamfer on a bed-facing edge is a 45 degree overhang, so it prints cleanly and also
// acts as elephant-foot relief. Only the bearing seats, screw holes and tooth flanks are
// left sharp. fit_test is a gauge, so it has none.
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
// Post: top and upright edges chamfered, foot left square. f as in cbar_z.
module post(x0, x1, y0, y1, z0, z1, c, f=[1,1,1,1])
    hull() {
        cbar_z(x0, x1, y0, y1, z0, z1-c, c, f);
        box(x0+(f[0]||f[3] ? c : 0), x1-(f[1]||f[2] ? c : 0), y0+(f[0]||f[1] ? c : 0), y1-(f[2]||f[3] ? c : 0), z0, z1);
    }
// Disc along Z, chamfered by c0 at the bottom and c1 at the top
module czcyl(z0, z1, d, c0, c1, fn=96) rotate_extrude($fn=fn)
    polygon([[0,z0], [d/2-c0,z0], [d/2,z0+c0], [d/2,z1-c1], [d/2-c1,z1], [0,z1]]);
module bore_cham(z, d, dir, c=0.5)             // funnel at the mouth of a bore; dir = +1 if the part is above z
    translate([0, 0, z]) scale([1, 1, dir]) translate([0, 0, -0.01]) cylinder(d1=d+2*c, d2=d, h=c, $fn=48);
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

// Corner at (x0, z0); legs run dx along X and dz along Z (signs give direction).
module gusset_xz(x0, z0, dx, dz, y0, y1)
    translate([0, min(y0,y1), 0]) rotate([90,0,0]) mirror([0,0,1])
        linear_extrude(abs(y1-y0)) polygon([[x0,z0],[x0+dx,z0],[x0,z0+dz]]);
// Same in the plane spanned by Y and Z, thickness in X.
module gusset_yz(y0, z0, dy, dz, x0, x1)
    translate([min(x0,x1), 0, 0]) rotate([90,0,90])
        linear_extrude(abs(x1-x0)) polygon([[y0,z0],[y0+dy,z0],[y0,z0+dz]]);

// Printed rod or pin, axis Z: a circle with a flat on -Y where the wall passes 45
// degrees, so it prints lying on that flat without supports.
module d_shape(d, c=0) intersection() { circle(d=d+c); translate([-d, -d/2*cos(45) - c/2]) square(2*d); }
module d_bore(h, d=rod_d) translate([0,0,-1]) linear_extrude(h+2) d_shape(d, fit_d);
module d_rod(d, len) rotate([90,0,90]) linear_extrude(len) d_shape(d);   // along +X, flat down

// =================================================================== BASE
board_bay = false;                     // true: posts, windows and a plate for the control board inside the base, as in revision 10
pcb = [-61, 61, -84, 3];               // 122 x 87 mm bay for the control board, on board_plate
port = [-50, 50, 9, 29];               // opening in the front wall: SD card, USB, display cable, air
jack_x = -50;                          // cables through the back wall
mix_button = false;                    // true adds a 12 mm hole for a push button (ESP32 version only)
mix_x = 60;
feet = [[72, 60], [72, -60], [-72, 60], [-72, -60]];
lid_x = tower_x + 4;                            // the lid stops short of the cranks
lid_posts = [for (x = [-62,62], y = [-1,1]) [x, y*(wb-8.5)]];

// Optional Ender 3 screen on the front: the bare board with its knob, without the Ender's metal bracket. Board sizes are
// from Creality's published lcd.step. Face axes: x, v up the slope, w out of the face, with zero at the middle of the
// board's back. Every base has the two slots the holder hooks into, so the screen can be added later.
disp_a    = 70;                        // slope of the face: 90 is upright. Steeper is shallower but taller
disp_o    = [38, 38];                  // that zero: distance in front of the base, height above the table frame
disp_z    = -5;                        // lower edge of the holder, 1 mm above the table on 6 mm feet
disp_w    = 50;                        // half width of the holder. The board is 93 x 87
disp_t    = 3;                         // its walls
disp_top  = 46.5;                      // its top, above that zero
disp_f    = 15;                        // front of the face. The glass is at 14.6
disp_hole = [43.95, -23.95, 40.95];    // the board's four 3.1 mm holes: +-x, v, v
disp_win  = [-39.9, 39.5, -17.7, 34.7];// window: the screen's metal frame (78 x 51) + 0.7 all round
disp_knob = [31.1, -33.5];             // knob shaft
disp_slot = [36, 50.8];                // the hooks' slots in the front wall (z)
sw_z = [brg_lo + b608[1] + 0.2, brg_hi - 0.1];  sw_grub_z = 21.7;   // shaft_worm's ends, and its grub screws

module base() difference() {
    union() {
        difference() {
            crbox(-hb, hb, -wb, wb, 0, base_h, 6, 1.5, 1);
            rbox(-hb+wall, hb-wall, -wb+wall, wb-wall, floor_t, base_h+1, 3);
            hull() { rbox(-hb+wall, hb-wall, -wb+wall, wb-wall, base_h-0.8, base_h, 3);  rbox(-hb+wall-1, hb-wall+1, -wb+wall-1, wb-wall+1, base_h+0.2, base_h+1, 4); }
        }
        for (mx = [0,1], my = [0,1]) mirror([mx,0,0]) mirror([0,my,0]) difference() {   // corner guides
            crbox(lift_x-fl_out, hb, lift_y+2, wb, 0, guide_top, 3, 1.5, 1);
            box(lift_x-fl_in, lift_x+fl_in, 0, back_y0, floor_t, guide_top+1);
            hull() { box(lift_x-fl_in, lift_x+fl_in, 0, back_y0, guide_top-1, guide_top);  box(lift_x-fl_in-1.2, lift_x+fl_in+1.2, 0, back_y0+1.2, guide_top+0.2, guide_top+1); }
            for (a = [-1,1]) cham_z(floor_t+7, guide_top+1, lift_x+a*fl_in, lift_y+2, a, 1, 1);
        }
        for (s = [-1,1]) hull() {                                          // crank towers
            post(min(s*(tower_x-4), s*(tower_x+4)), max(s*(tower_x-4), s*(tower_x+4)), crank_y-18, crank_y+18, 0, crank_z+13, 1);
            box(s*(tower_x-4), s*(tower_x+4), crank_y-28, crank_y+18, 0, 4);
        }
        zcyl(shaft[0], shaft[1], 0, brg_lo+b608[1]-0.7, 30);
        for (a = [-1,1], b = [-1,1]) translate([motor_xy[0]+a*15.5, motor_xy[1]+b*15.5, 0]) {   // motor posts
            cylinder(d=7, h=motor_z);  cylinder(d1=12.5, d2=7, h=7.5);
        }
        if (board_bay) for (x = [pcb[0]+3, pcb[1]-3], y = [pcb[2]+3, pcb[3]-3]) zcyl(x, y, 0, floor_t+3, 8);
        hull() {                                                           // home switch post
            post(lift_x-28, lift_x-22, crank_y-44, crank_y-30, 0, 48, 1);
            box(lift_x-28, lift_x-22, crank_y-48, crank_y-26, 0, 4);
        }
        for (p = feet) zcyl(p[0], p[1], 0, foot_pocket + 2, foot_d + 5, 96);
        for (p = lid_posts) hull() {                                       // hang off the walls, off the floor
            cbar_z(p[0]-4, p[0]+4, p[1] - (p[1] < 0 ? 5 : 4.5), p[1] + (p[1] < 0 ? 4.5 : 5), 30, shell_h, 1, p[1] < 0 ? [0,0,1,1] : [1,1,0,0]);
            box(p[0]-4, p[0]+4, p[1] < 0 ? -wb+wall+0.1 : wb-wall-0.1, p[1] < 0 ? -wb+wall-0.5 : wb-wall+0.5, 19, 31);
        }
    }
    for (s = [-1,1]) {
        hull() for (z = [0, 40]) xcyl(s*(tower_x-5), s*(tower_x+5), crank_y, crank_z+z, 12);       // open at the top: the crankshaft drops in
        hull() for (z = [0, 40]) xcyl(s*(tower_x+4.1), s*(tower_x+4-b608[1]-0.1), crank_y, crank_z+z, b608[0]+fit_brg+0.1);
        hull() for (d = [0,1.5]) box(s*(tower_x-5), s*(tower_x+4.1), crank_y-6.5-d, crank_y+6.5+d, crank_z+12+d, crank_z+12.5+d);      // lead-in
        for (b = [-1,1]) box(s*(lift_x-fl_in), s*(lift_x+fl_in), b*50, b*(lift_y+3), floor_t, 10);
    }
    translate([shaft[0], shaft[1], brg_lo]) cylinder(d=b608[0]+fit_brg, h=20);
    for (a = [-1,1], b = [-1,1]) {                                         // motor screws, M3 x 20 from below
        zcyl(motor_xy[0]+a*15.5, motor_xy[1]+b*15.5, -1, motor_z+1, m3_clr, 24);
        zcyl(motor_xy[0]+a*15.5, motor_xy[1]+b*15.5, -1, 3, 6.5, 24);
    }
    for (s = [-1,1]) hull() {                                              // slots for the optional screen holder's hooks
        x = s*(disp_w - disp_t/2);  w = disp_t/2 + 0.35;
        box(x-w, x+w, -wb+0.8, -wb+wall+1, disp_slot[0], disp_slot[1]);
        box(x-w-0.8, x+w+0.8, -wb-0.01, -wb, disp_slot[0]-0.8, disp_slot[1]+0.8);
    }
    zcyl(motor_xy[0], motor_xy[1], -1, floor_t+1, 16);
    if (board_bay) for (x = [pcb[0]+3, pcb[1]-3], y = [pcb[2]+3, pcb[3]-3]) zcyl(x, y, 1, 20, m3_tap, 24);
    if (mix_button) ycyl(mix_x, -wb-1, -wb+wall+1, 30, 12.3);
    for (p = feet) zcyl(p[0], p[1], -1, foot_pocket, foot_d + 0.6, 96);
    if (board_bay) for (x = [port[0], 2]) translate([x, -wb-1, 0]) rotate([90,0,0]) mirror([0,0,1]) linear_extrude(wall+2)   // two windows, 30 mm bridges
        polygon([[0,port[2]], [48,port[2]], [48,port[3]], [39,port[3]+9], [9,port[3]+9], [0,port[3]]]);
    box(jack_x-10, jack_x+10, wb-wall-1, wb+1, 16, 27);
    hull() { box(jack_x-10, jack_x+10, wb-1, wb, 16, 27);  box(jack_x-11, jack_x+11, wb, wb+1, 15, 28); }
    ycyl(shaft[0], wb-wall-1, wb+1, sw_grub_z, 8);
    for (z = [34, 42]) hull() for (y = [crank_y-42, crank_y-32]) xcyl(lift_x-29, lift_x-21, y, z, 3.2, 24);
    for (p = lid_posts) zcyl(p[0], p[1], shell_h-14, shell_h+1, m3_tap, 24);
}

module base_lid() difference() {
    union() {
        crbox(-lid_x, lid_x-0.5, -wb+wall+0.4, wb-wall-0.4, shell_h, base_h, 3, 0.4, 1);
        for (s = [-1,1]) cbox(min(s*(tower_x+4-b608[1]+0.2), s*(lid_x-0.5)), max(s*(tower_x+4-b608[1]+0.2), s*(lid_x-0.5)), crank_y-10.7, crank_y+10.7, crank_z+4, shell_h+2, 0.8);   // hold the crankshaft bearings down
    }
    for (s = [-1,1]) xcyl(s*(tower_x-5), s*(lid_x+1), crank_y, crank_z, b608[0]+0.2);

    translate([shaft[0], shaft[1], shell_h-1]) cylinder(d=b608[0]+fit_brg, h=brg_hi+b608[1]-shell_h+1);
    zcyl(shaft[0], shaft[1], shell_h, base_h+1, 12);
    box(motor_xy[0]-21.8, motor_xy[0]+21.8, motor_xy[1]-21.8, motor_xy[1]+21.8, shell_h-1, motor_z+40.3);   // top of a 40 mm motor
    for (p = lid_posts) {
        zcyl(p[0], p[1], shell_h-1, base_h+1, m3_clr, 24);
        translate([p[0], p[1], base_h-1.8]) cylinder(d1=m3_clr, d2=6.6, h=1.81, $fn=24);
    }
    // corner guides
    for (mx = [0,1], my = [0,1]) mirror([mx,0,0]) mirror([0,my,0]) box(lift_x-fl_out-0.5, 130, lift_y+0.5, 100, 0, 100);
}

// Crank arm, +X (with home flag) or -X, in its own frame: shaft along X, pin toward +Y,
// flag toward -Z. A solid 12 mm disc-and-lobe, no thin web. The +X arm is one piece with
// the crankshaft, which prints lying on its flat; the lobe then points 20 degrees up from
// the bed, so the pin hole has solid material under it.
flat_a = 110;                              // direction the shaft's flat faces in that frame, from +Y toward +Z
module arm_body(s) difference() {
    union() {
        hull() {
            cxcyl(lift_x-21, lift_x-9, 0, 0, 18, 1);
            for (d = s > 0 ? [0, 4] : [0]) cxcyl(lift_x-15, lift_x-9, crank_r + d*cos(flat_a), d*sin(flat_a), 15, 1);   // the +X lobe reaches down to the bed
        }
        xcyl(tower_x+3.9, lift_x-20.9, 0, 0, 11.5);                              // race boss
        if (s > 0) hull() {                                                   // home flag
            xcyl(lift_x-21, lift_x-9, 0, 0, 10);
            cbox(lift_x-21, lift_x-9, -3, 3, -28.6, -24.6, 1);
        }
    }
    xcyl(lift_x-25, lift_x, crank_r, 0, m5_clr, 32);
    xcyl(lift_x-25, lift_x-16, crank_r, 0, 11, 48);                           // flat seat for the bolt head, clear of the bearing tower
}
module crank_shaft_local() union() {
    rotate([flat_a+90,0,0]) translate([-crank_l/2,0,0]) { translate([0.6,0,0]) d_rod(rod_d, crank_l-1.6);  hull() { translate([0.6,0,0]) d_rod(rod_d, 0.1);  rotate([90,0,90]) linear_extrude(0.1) offset(delta=-0.6) d_shape(rod_d); } }
    difference() {
        arm_body(1);
        rotate([flat_a+90,0,0]) box(0, 200, -50, 50, -50, -rod_d/2*cos(45));    // cut flush with the shaft's flat
    }
}
module crank_shaft(phi=0) translate([0, crank_y, crank_z]) rotate([phi,0,0]) mirror([0,0,1]) crank_shaft_local();
module crank_arm(phi=0) translate([0, crank_y, crank_z]) rotate([phi,0,0]) mirror([0,0,1]) mirror([1,0,0]) difference() {   // the -X arm. phi = angle of its own pin
    arm_body(-1);
    translate([50, 0, 0]) rotate([90,0,90]) rotate(flat_a+90-180) d_bore(60);
    translate([lift_x-13, 0, 0]) rotate([90,0,0]) cylinder(d=m3_tap, h=20, $fn=24);   // grub, stops the arm sliding off
}

// Worm with n starts, axis Z, centred on z = 0. The thread is a straight-sided
// rack in the plane through both axes, and its wheel is an involute helical gear.
// 25 degree flanks print standing up without supports. bl = backlash.
function worm_rad(u, rp, bl) =                     // radius at axial distance u from a thread's centre
    min(rp + 0.9*worm_m, max(rp - 1.2*worm_m, rp + (PI*worm_m/4 - bl/4 - abs(u)) / tan(worm_pa)));
module worm(rp, n, len, bl) {
    p = PI*worm_m;
    translate([0, 0, -len/2]) intersection() {
        linear_extrude(height=len, twist=-360*len/(p*n), slices=round(len*18/(p*n)))   // 20 degrees a slice
            polygon([for (i = [0:95]) let(f = n*i/96) worm_rad((f - round(f))*p, rp, bl) * [cos(i*3.75), sin(i*3.75)]]);
        hull() {                                   // chamfered thread ends
            translate([0, 0, -1]) cylinder(r=rp - 1.2*worm_m, h=len+2);
            translate([0, 0, 3]) cylinder(r=rp + worm_m, h=len-6);
        }
    }
}
// Involute gear teeth, axis Z, z 0..w: n teeth, module m, helix twist per mm in degrees.
function g_inv(a) = tan(a) - a*PI/180;
module gear(n, m, w, pa, bl, twist=0) {
    R = n*m/2;  rb = R*cos(pa);
    half = function(q) ((PI*m/2 - bl/2)/(2*R) + g_inv(pa) - g_inv(q > rb ? acos(rb/q) : 0)) * 180/PI;
    qs = [for (i = [0:8]) R - 1.2*m + i*2.1*m/8];
    linear_extrude(height=w, twist=twist*w, slices=twist == 0 ? 1 : 2*w) union() {
        circle(r=qs[0] + 0.05, $fn=96);
        for (k = [0:n-1]) rotate(k*360/n)
            polygon(concat([[0,0]], [for (q = qs) q*[cos(-half(q)), sin(-half(q))]],
                [for (i = [8:-1:0]) qs[i]*[cos(half(qs[i])), sin(half(qs[i]))]]));
    }
}
function worm_lead(rp, n) = atan(n*worm_m/(2*rp));
// Worm wheel along X, centred on x = 0, for a vertical worm on its +Y side.
module worm_wheel_x(n, w, bl, lead)
    rotate([90,0,90]) translate([0, 0, -w/2]) gear(n, worm_m, w, worm_pa, bl, -tan(lead)/(n*worm_m/2)*180/PI);

// Crankshaft wheel, local axis Z: teeth at z 0..10, grub hub above.
wheel_w = 10;
module crank_wheel_local() difference() {
    union() {
        intersection() { translate([0, 0, wheel_w/2]) rotate([0,-90,0]) worm_wheel_x(wheel_n, wheel_w, bw_bl, worm_lead(bw_r, 1));  czcyl(0, wheel_w, 2*wheel_r+1.8*worm_m+0.1, 0.6, 0.6); }
        translate([0, 0, wheel_w-0.01]) czcyl(0, 7.5, 17, 0, 1);
    }
    rotate(-flat_a) d_bore(20);
    bore_cham(0, rod_d, 1);  bore_cham(wheel_w+7.49, rod_d, -1);
    translate([0, 0, wheel_w+3.75]) rotate([-90,0,0]) cylinder(d=m3_tap, h=20, $fn=24);   // grub, stops it sliding along
}
module crank_wheel(phi=0) translate([shaft[0]-wheel_w/2, crank_y, crank_z]) rotate([phi+180,0,0]) rotate([0,90,0]) crank_wheel_local();   // +180 lines its keyed bore up with the arms'

// Shaft piece in the base: 35T gear and the worm, between two 608 bearings.
// The recess under the gear leaves only the hub touching the bearing's inner race.
module shaft_worm() difference() {
    union() {
        zcyl(0, 0, sw_z[0], sw_z[1], 11);                                 // bearing bosses
        difference() {
            intersection() { translate([0,0,sw_z[0]]) gear(spur_n[1], 1, spur_z[1]-sw_z[0], 20, 0.3);  czcyl(sw_z[0], spur_z[1], spur_n[1]+1.9, 0.6, 0.6); }
            translate([0,0,sw_z[0]-1]) cylinder(d=24, h=1.6);
        }
        translate([0,0,spur_z[0]]) cylinder(r=bw_r-1.2*worm_m-0.2, h=sw_z[1]-0.6-spur_z[0]);
        translate([0,0,crank_z]) worm(bw_r, 1, 18, bw_bl);
    }
    translate([0,0,-1]) cylinder(d=shaft_bore, h=80);
    for (a = [90, 210]) rotate(a) translate([0,0,sw_grub_z]) rotate([0,90,0]) cylinder(d=m3_tap, h=20, $fn=24);   // two M3 x 6 grubs
}
// Motor gear, 33T. The hub hangs below the teeth; prints teeth down.
module motor_pinion() difference() {
    union() {
        intersection() { translate([0,0,spur_z[0]]) gear(spur_n[0], 1, spur_z[1]-spur_z[0], 20, 0.3);  czcyl(spur_z[0], spur_z[1], spur_n[0]+1.9, 0.6, 0.6); }
        czcyl(1.5, spur_z[0]+0.01, 14, 1, 0);
    }
    translate([0,0,-1]) cylinder(d=bore, h=30, $fn=32);
    bore_cham(1.5, bore, 1);  bore_cham(spur_z[1], bore, -1);
    translate([0,0,5]) rotate([0,90,0]) cylinder(d=m3_tap, h=20, $fn=24);
}

// Adapter for the control board. The bay and its four posts stay the same whatever
// board you use: only this small plate changes. Measure your board, set these three
// and print it. The holes take M3 screws, threading into the plastic.
board_hole_dx = 0;  board_hole_dy = 0;             // hole spacing; 0 = a plain grid plate to drill or tie to
board_off = [0, 0];
module board_plate() difference() {
    w = pcb[1]-pcb[0];  d = pcb[3]-pcb[2];
    union() {
        rbox(0, w, 0, d, 0, 2.4, 4);
        if (board_hole_dx > 0) for (a = [-1,1], b = [-1,1]) zcyl(w/2 + board_off[0] + a*board_hole_dx/2, d/2 + board_off[1] + b*board_hole_dy/2, 0, 6.4, 7, 24);
    }
    for (x = [3, w-3], y = [3, d-3]) zcyl(x, y, -1, 4, m3_clr, 24);
    if (board_hole_dx > 0) for (a = [-1,1], b = [-1,1]) zcyl(w/2 + board_off[0] + a*board_hole_dx/2, d/2 + board_off[1] + b*board_hole_dy/2, -1, 8, m3_tap, 24);
    else for (x = [11 : 10 : w-10], y = [8.5 : 10 : d-8]) zcyl(x, y, -1, 4, 3.4, 16);
}

// ================================================================= FRAMES
// One frame per end: the yoke beam with a socket for an upright at each end. The two are
// mirror images. The sockets stop below the level 1 pivots, which bolt to the bare
// uprights. Prints lying on its outer face.
beam_x0 = lift_x - 8;  beam_x1 = lift_x + sock/2;    // the beam, flush with the sockets' outer face
sock_z = crank_z - beam_h/2;
sock_top = pin1 - bias - sock_drop;                   // 94.7 at mid stroke
module frame(s, z_off=0) translate([0,0,z_off]) difference() {
    zb = sock_z;  zt = sock_top;
    union() {
        cbox(min(s*beam_x0, s*beam_x1), max(s*beam_x0, s*beam_x1), -(lift_y+1), lift_y+1, zb, beam_top, 1);
        for (sy = [-1,1]) translate([s*lift_x, sy*ext_y, 0]) {
            cbox(-sock/2, sock/2, -sock/2, sock/2, zb, zt, 1);
            hull() {                                                      // boss for the locking screw
                cbox(-7, 7, min(-sy*(sock/2+4), -sy*(sock/2-2)), max(-sy*(sock/2+4), -sy*(sock/2-2)), 64, 76, 1);
                box(-7, 7, -sy*(sock/2-0.5), -sy*(sock/2-1), 60, 80);
            }
        }
    }
    box(s*lift_x-20, s*lift_x+20, crank_y-(crank_r+slot_h/2), crank_y+crank_r+slot_h/2, crank_z-slot_h/2, crank_z+slot_h/2);
    for (x = [beam_x0, beam_x1]) hull() for (d = [0, 1]) {                 // the slot's edges
        xf = s*(x + (x == beam_x0 ? 1 : -1)*(0.8-d));
        box(xf-0.01, xf+0.01, crank_y-(crank_r+slot_h/2)-d, crank_y+crank_r+slot_h/2+d, crank_z-slot_h/2-d, crank_z+slot_h/2+d);
    }
    for (sy = [-1,1]) translate([s*lift_x, sy*ext_y, 0]) {
        box(-(ext+fit_ext)/2, (ext+fit_ext)/2, -(ext+fit_ext)/2, (ext+fit_ext)/2, zb+3, zt+1);
        hull() for (d = [0, 1]) box(-(ext+fit_ext)/2-d, (ext+fit_ext)/2+d, -(ext+fit_ext)/2-d, (ext+fit_ext)/2+d, zt-0.9+d, zt-0.89+d);   // lead-in
        ycyl(0, 0, -sy*30, 70, m4_tap, 24);
    }
}

// =================================================================== DECK
// Deck-local frame: X, Y as global, z = 0 at the deck underside.
// End plates: 8 mm, with a slot from the top for each roller's bearing. The slot is a
// little narrower than the bearing, which snaps past its middle and stays put.
module end_plate(s) {          // s = -1 drive end, +1 cap end
    box(s*x_in, s*hx, -hy, hy, 0, plate_top);
    for (y = valley_ys) dome(s*x_in, y, bottle_z, -s);                       // bumpers
}
// Corner block for a pivot: a 625 bearing in a seat that opens toward the upright. The seats
// at the cap end are slots, because the pivots move piv_run along the deck as it tilts. Every
// underside is a 45 degree slope or steeper.
piv_top = pin_dz + 11;  piv_bot = pin_dz - 11;
module pivot_block(s, sy) {
    x0 = lift_x - 12;  x1 = s > 0 ? lift_x + piv_run + b625[0]/2 + 3 : hx;  yi = 53;
    intersection() {
        hull() {
            cbox(min(s*x0,s*x1), max(s*x0,s*x1), min(sy*yi,sy*piv_y1), max(sy*yi,sy*piv_y1), piv_bot, piv_top, 1);
            box(s*(x0+1), s*(x1-1), sy*(yi+1), sy*hy, piv_bot - (piv_y1-hy), piv_bot);
            box(s*x_in, s*hx, sy*(yi+1), sy*hy, piv_bot - (piv_y1-hy) - (x_in-x0), piv_bot);
        }
        box(-200, 200, -100, 100, 0, 100);
    }
}
post_w = 10;  post_h = 35;  idl_slot = 9;
module deck() {
    difference() {
        union() {
            difference() {
                union() {
                    box(-hx, hx, -hy, hy, 0, deck_floor);
                    box(-hx, hx, hy-4.3, hy, 0, wall_h);
                    box(-hx, hx, -hy, -hy+5, 0, lip_h);
                    for (s = [-1,1]) end_plate(s);
                }
                for (s = [-1,1]) {
                    cham_y(-hy-1, hy+1, s*hx, 0, -s, 1, 1);  cham_y(-hy-1, hy+1, s*hx, plate_top, -s, -1, 2);
                    for (sy = [-1,1]) cham_z(-1, plate_top+1, s*hx, sy*hy, -s, -sy, 2);
                }
                cham_x(-hx-1, hx+1, -hy, 0, 1, 1, 1);
                cham_x(-x_in, x_in, -hy, lip_h, 1, -1, 1);  cham_x(-x_in, x_in, -hy+5, lip_h, -1, -1, 1);
                cham_x(-hx-1, hx+1, hy, 0, -1, 1, 1);
                cham_x(-x_in, x_in, hy, wall_h, -1, -1, 1);  cham_x(-x_in, x_in, hy-4.3, wall_h, 1, -1, 1);
                for (s = [-1,1]) cham_y(-hy-1, hy+1, s*x_in, plate_top, s, -1, 1);
            }
            for (s = [-1,1], sy = [-1,1]) pivot_block(s, sy);
            for (y = valley_ys) {                                           // bottle stops. Two of them also carry the idlers' screws
                post(-post_t/2, post_t/2, y-post_w/2, y+post_w/2, 0, post_h, 1);
                for (s = [-1,1]) {
                    dome(s*post_t/2, y, bottle_z, s);
                    hull() { gusset_xz(s*(post_t/2-1), deck_floor-0.01, s*8, 13.7, y-post_w/2+1, y+post_w/2-1);  gusset_xz(s*(post_t/2-1), deck_floor-0.01, s*7, 12, y-post_w/2, y+post_w/2); }
                }
            }
            hull() for (d = [0, 1]) {
                cbar_z(shaft[0]-tun_x-tun_t+d, shaft[0]+tun_x+tun_t-d, hy-3.8, tun_y1+tun_t-d, 1-d, tun_h-1+d, 2, [0,0,1,1]);
            }
        }
        for (a = [-1,1]) {                                                  // the tunnel's edges
            cham_z(wall_h, tun_h+1, shaft[0]+a*(tun_x+tun_t), hy-3.8, -a, 1, 1);  cham_z(wall_h, tun_h+1, shaft[0]+a*tun_x, hy-3.8, a, 1, 1);
            cham_z(deck_floor, wall_h+1, shaft[0]+a*tun_x, hy-4.3, a, 1, 1);
        }
        cham_x(shaft[0]-tun_x-tun_t-1, shaft[0]+tun_x+tun_t+1, hy-3.8, tun_h, 1, -1, 1);
        hull() for (d = [0, 1]) box(shaft[0]-tun_x-d, shaft[0]+tun_x+d, 60, tun_y1+d, tun_h-1+d, tun_h-0.9+d);
        hull() for (d = [0, 1]) box(shaft[0]-tun_x-d, shaft[0]+tun_x+d, 50, 61, tun_h-1+d, tun_h-0.9+d);
        for (y = [0, 29]) {                                                 // the edges of the idlers' slots
            hull() for (d = [0, 0.8]) box(-idl_slot/2-d, idl_slot/2+d, y-10, y+10, post_h-0.8+d, post_h-0.7+d);
            for (a = [-1,1], b = [-1,1]) cham_z(deck_floor, post_h+1, a*idl_slot/2, y+b*post_w/2, a, -b, 0.8);
        }
        for (s = [-1,1], y = roller_ys) {                                   // roller bearings: round seat, slot above it
            w = b608[0] - fit_snap;  xa = s*(x_in-1);  xb = s*(x_in+b608[1]+0.1);
            xcyl(xa, xb, y, roller_z, b608[0]+fit_brg);
            box(xa, xb, y-w/2, y+w/2, roller_z, 60);
            hull() { box(s*(x_in-0.1), s*x_in, y-w/2-0.6, y+w/2+0.6, roller_z+4, 60);  box(s*x_in, s*(x_in+0.6), y-w/2, y+w/2, roller_z+4, 60); }
            hull() { box(xa, xb, y-w/2, y+w/2, plate_top-2, 60);  box(xa, xb, y-w/2-1.5, y+w/2+1.5, plate_top, 60); }   // lead-in
        }
        for (s = [-1,1], sy = [-1,1]) hull() for (d = s > 0 ? [-0.4, piv_run] : [0]) {
            ycyl(s*(lift_x+d), sy*(piv_y0-0.1), sy*(piv_y1+1), pin_dz, b625[0] + (s > 0 ? fit_piv : fit_brg));
        }
        for (s = [-1,1], sy = [-1,1]) hull() for (d = s > 0 ? [-0.4, piv_run] : [0])
            ycyl(s*(lift_x+d), sy*50, sy*piv_y1, pin_dz, 11.6);              // the bolt's head goes in from the inside
        box(shaft[0]-tun_x, shaft[0]+tun_x, tun_y0, tun_y1, -1, tun_h+1);
        for (y = [0, 29]) {                                                 // idlers: a slot, and an M4 x 16 across it
            box(-idl_slot/2, idl_slot/2, y-10, y+10, deck_floor, post_h+1);
            xcyl(-post_t/2-1, 0, y, roller_z, 4.3, 32);  xcyl(0, post_t/2+8, y, roller_z, m4_tap, 32);
            xcyl(-post_t/2, -post_t/2-8, y, roller_z, 8.5, 32);             // room for the screw's head in the gusset
        }
    }
}

// The hub is under the thread, so roller 4 can be lifted out past the worm.
lw_hub = 11;
module level_worm() rotate([180,0,0]) difference() {
    union() {
        worm(lw_r, lw_n, lw_len, lw_bl);
        czcyl(lw_len/2-0.01, lw_len/2+lw_hub, 15, 0, 1);
        translate([0,0,lw_len/2-2]) cylinder(r1=lw_r-1.2*worm_m, r2=7.5, h=2);
    }
    translate([0,0,-20]) cylinder(d=shaft_bore, h=60);
    translate([0,0,lw_len/2+7]) rotate([-90,0,0]) cylinder(d=m3_tap, h=20, $fn=24);
}
// Rollers: one piece, with 8 mm ends for two 608 bearings, eight O-ring grooves and one
// gear exactly in the middle, for both the worm and the idlers. The two halves match, so
// a roller fits either way round. All four on a level are the same; roller 1's gear just
// has nothing to mesh with. Prints standing on its -X end, with a brim: every step is 45 degrees.
//   O-ring: AS568-111, 7/16" ID x 5/8" OD x 3/32" (10.77 x 2.62 mm). 11 x 2.5 mm also fits.
or_seat = 11.0;              // groove floor: stretches the ring about 2 %
or_cs   = 2.62;              // ring thickness
body_d  = 14;
module cone(x0, x1, d0, d1) translate([x0,0,0]) rotate([0,90,0]) cylinder(d1=d0, d2=d1, h=x1-x0, $fn=96);
module ring_groove(x) { b = 1.2;  t = (body_d - or_seat)/2;
    difference() {
        cone(x-b/2-t-1, x+b/2+t+1, body_d+4, body_d+4);
        cone(x-b/2-t-1.01, x-b/2-t, body_d, body_d);  cone(x-b/2-t, x-b/2, body_d, or_seat);
        cone(x-b/2, x+b/2, or_seat, or_seat);
        cone(x+b/2, x+b/2+t, or_seat, body_d);  cone(x+b/2+t, x+b/2+t+1.01, body_d, body_d);
    } }
module roller_rings() for (x = ring_x) translate([x,0,0]) rotate([0,90,0]) rotate_extrude($fn=96)
    translate([or_seat/2 + or_cs/2, 0]) circle(d=or_cs, $fn=32);

wg_h = 6.3;                                         // half width of the gear, with a 45 degree ramp at each end
wg_t = -tan(worm_lead(lw_r, lw_n) + rg_twist)/rg_r*180/PI;   // its twist per mm
module roller_gear() intersection() {
    worm_wheel_x(rg_n, 2*wg_h, rg_bl, worm_lead(lw_r, lw_n) + rg_twist);
    union() { cone(-wg_h, -wg_h+2, body_d, body_d+4);  cone(-wg_h+2, wg_h-2, 18, 18);  cone(wg_h-2, wg_h, body_d+4, body_d); }
}
module roller() difference() {
    union() {
        cone(-rol_h, -rol_h+0.5, rod_d-1, rod_d);  cone(-rol_h+0.5, rol_h-0.5, rod_d, rod_d);  cone(rol_h-0.5, rol_h, rod_d, rod_d-1);
        cone(-x_in+0.1, -x_in+0.1+(body_d-rod_d)/2, rod_d, body_d);      // 45 degree shoulders: the bearings' bores centre on them
        cone(x_in-0.1-(body_d-rod_d)/2, x_in-0.1, body_d, rod_d);
        cone(-x_in+3.1, -wg_h, body_d, body_d);
        cone(-wg_h-1, wg_h+0.1, 2*rg_r-3.2, 2*rg_r-3.2);
        cone(wg_h, wg_h+1.1, 2*rg_r-3.2, body_d);
        cone(wg_h+1.1, x_in-3.1, body_d, body_d);
        roller_gear();
    }
    for (x = groove_x) ring_groove(x);
}
module bushing() difference() { czcyl(0, b608[1], b608[0]-0.1, 0.5, 0.5);  translate([0,0,-1]) cylinder(d=8.3, h=9);  bore_cham(0, 8.3, 1);  bore_cham(b608[1], 8.3, -1); }   // stands in for a 608
// Idler between two rollers, 11 teeth. It turns on an M4 x 16 screw in a slot in a centre stop.
idl_lead = atan(tan(worm_lead(lw_r, lw_n) + rg_twist)*idl_n/rg_n);   // same helix as the roller gears, other hand
module link_idler() difference() {
    union() { intersection() { translate([0,0,idl_w/2]) rotate([0,-90,0]) worm_wheel_x(idl_n, idl_w, idl_bl, -idl_lead);  czcyl(0, idl_w, (idl_n+1.8)*worm_m+0.1, 0.5, 0.5); }  translate([0,0,-0.4]) cylinder(d=8, h=1); }
    translate([0,0,-1]) cylinder(d=4.3, h=20, $fn=32);
}

// Everything on a deck, in place, deck-local.
module level_parts() {
    for (y = roller_ys) translate([0, y, roller_z]) roller();
    for (y = [0, 29]) translate([idl_w/2, y, roller_z]) rotate([0,-90,0]) rotate(6) link_idler();
}

// ================================================================ FIT TEST
module fit_test() {
    // Seats flat on the bed, at -0.1 / 0 / +0.1 / +0.2 mm (1 to 4 notches): 625 in front, 608 behind
    difference() {
        box(0, 112, 0, 58, 0, 9);
        for (i = [0:3]) {
            translate([14 + i*28, 12, 4]) cylinder(d=b625[0] + (i-1)*0.1, h=10);
            translate([14 + i*28, 12, -1]) cylinder(d=6, h=10);
            translate([14 + i*28, 36, 2]) cylinder(d=b608[0] + (i-1)*0.1, h=10);
            translate([14 + i*28, 36, -1]) cylinder(d=10, h=10);
            for (k = [0:i]) box(5 + i*28 + k*2.5, 6 + i*28 + k*2.5, -1, 1.5, -1, 10);
        }
        for (i = [0:3]) translate([9 + i*11.5, 53, -1]) linear_extrude(12) d_shape(rod_d, 0.05 + i*0.1);   // keyed bores: fit_d = 0.05 / 0.15 / 0.25 / 0.35
        for (i = [0:2]) translate([56 + i*8, 53, -1]) cylinder(d=m4_tap - 0.1 + i*0.1, h=11, $fn=32);      // M4 screw holes 3.4 to 3.6
        translate([82.5, 53, -1]) cylinder(d=shaft_bore, h=11);
        translate([91, 53, -1]) cylinder(d=bore, h=11, $fn=32);
        translate([100, 53, -1]) cylinder(d=m3_tap, h=11, $fn=24);
    }
    // The deck's roller slots, printed the same way up: 1 notch = fit_snap, 2 = 0.2 mm looser
    difference() {
        box(0, 60, -16, -8, 0, 32);
        for (i = [0,1]) {
            w = b608[0] - fit_snap + i*0.2;
            ycyl(15 + i*30, -17, -9, roller_z, b608[0] + fit_brg);
            box(15 + i*30 - w/2, 15 + i*30 + w/2, -17, -9, roller_z, 40);
            for (k = [0:i]) box(1 + i*52 + k*2.5, 2 + i*52 + k*2.5, -17, -7, 30.5, 33);
        }
    }
    // A deck pivot's seat for a 625, printed the same way up
    difference() {
        box(66, 88, -16, -8, 0, 22);
        ycyl(77, -17, -10.9, 11, b625[0] + fit_brg);
        ycyl(77, -17, -7, 11, 11.6);
    }
    // Yoke slot for the crank-pin bearing: OD + 0.1 / 0.2 / 0.3 / 0.4 (1 to 4 notches). Set fit_yoke to the best one.
    difference() {
        box(0, 92, 64, 90, 0, 8);
        for (i = [0:3]) {
            translate([12 + i*22 - (brg_od + 0.1*(i+1))/2, 68, -1]) cube([brg_od + 0.1*(i+1), 22, 10]);
            for (k = [0:i]) box(5 + i*22 + k*2.5, 6 + i*22 + k*2.5, 63, 65.5, -1, 10);
        }
    }
    // A slice of socket: it should slide in the guide beside it, and over an upright
    translate([118 + fl_out, 0, 0]) difference() {
        box(-fl_out, fl_out, 0, sock + fit_slide + 5, 0, 15);
        box(-fl_in, fl_in, -1, sock + fit_slide, -1, 26);
    }
    translate([118 + fl_out, 54, sock/2]) rotate([90,0,0]) translate([0,0,-10]) difference() {
        cbar_z(-sock/2, sock/2, -sock/2, sock/2, 0, 15, 1);
        box(-(ext+fit_ext)/2, (ext+fit_ext)/2, -(ext+fit_ext)/2, (ext+fit_ext)/2, -1, 16);
    }
    // The end of a roller: try a 608 and an O-ring on it
    translate([30, 112, rol_h]) rotate([0,-90,0]) intersection() { roller();  cone(-rol_h-1, -74, 40, 40); }
    // A piece of the crankshaft to try in the keyed bores
    translate([50, 112, rod_d/2*cos(45)]) d_rod(rod_d, 50);
}

// ============================================================ OPTIONAL DISPLAY
// A one-piece holder for the bare Ender 3 / Ender 3 Pro screen board. Four M3 screws from behind hold the board on posts.
// It is open below and behind. A hook on each side wall drops into a slot in the front of the base. Printed face down.
function disp_p(v, w) = [v*cos(disp_a) - w*sin(disp_a), v*sin(disp_a) + w*cos(disp_a)];
module disp_frame() translate([0, -wb - disp_o[0], disp_o[1]]) children();
module disp_face() disp_frame() rotate([disp_a,0,0]) children();           // x, v, w
module yz(x0, x1) translate([x0,0,0]) rotate([90,0,90]) linear_extrude(x1-x0) children();
module disp_side() {                                                       // side view, in the frame of disp_frame()
    lo = disp_z - disp_o[1];
    function on(z, w) = -w/sin(disp_a) + z/tan(disp_a);                    // y of the plane w, at height z
    polygon([[on(lo, disp_f), lo], [on(disp_top, disp_f), disp_top], [disp_o[0]-9.5, disp_top], [disp_o[0], disp_top-9.5], [disp_o[0], lo]]);
}
module cut_corners(c) offset(delta=c, chamfer=true) offset(delta=-c) children();
module hook_part(k, z) {                                                   // side view, y from the front of the base
    // The prong's inner face is a 45 degree overhang on the bed, and wedges on the wall.
    if (k == 0) polygon([[-6, z], [wall+5.6, z], [wall+5.6, z+6.5], [wall+4.1, z+8], [-6, z+8]]);
    else polygon([[wall-0.15 - 2*tan(disp_a-45), z+2], [wall-0.15 + 6*tan(disp_a-45), z-6], [wall+4.6, z-6], [wall+5.6, z-5], [wall+5.6, z+6.5], [wall-0.15 - 2*tan(disp_a-45), z+6.5]]);
}
module display_stand() {
    c = 1.5;  b = disp_w - disp_t;
    difference() {
        union() {
            disp_frame() hull() {                                          // every outer edge chamfered
                yz(-disp_w+c, disp_w-c) cut_corners(c) disp_side();
                yz(-disp_w, disp_w) offset(delta=-c) disp_side();
            }
            for (s = [-1,1]) translate([0, -wb, 0]) hook(s);
        }
        disp_frame() {
            yz(-b, b) intersection() {                                     // hollow, open below and behind
                offset(delta=-disp_t) for (q = [0,-20]) translate([0,q]) { disp_side();  translate([20,0]) intersection() { disp_side();  translate([-100,-100]) square([200, 100+disp_top-9.5]); } }
                rotate(disp_a) translate([-200,-200]) square([400, 200+disp_f-3]);
            }
            hull() for (d = [0, 0.8]) translate([0, 0, disp_z-disp_o[1]+0.8-d]) box(-b-d, b+d, -26, disp_o[0]+9, -0.01, 0);   // inner edges, below and behind
            hull() for (d = [0, 0.8]) box(-b-d, b+d, disp_o[0]-0.8+d-0.01, disp_o[0]-0.8+d, -60, 30);
            hull() for (d = [0, 0.8]) box(-disp_w-1, disp_w+1, disp_o[0]-17-d, disp_o[0]+9, -60, disp_z-disp_o[1]+8.8-d);   // ribbon out at either side, against the base
        }
        disp_face() {
            hull() {                                                       // window, wider at the front
                box(disp_win[0], disp_win[1], disp_win[2], disp_win[3], disp_f-4, disp_f-1.2);
                box(disp_win[0]-1.2, disp_win[1]+1.2, disp_win[2]-1.2, disp_win[3]+1.2, disp_f, disp_f+1);
            }
            zcyl(disp_knob[0], disp_knob[1], disp_f-4, disp_f+1, 10);
            translate([disp_knob[0], disp_knob[1], disp_f-0.8]) cylinder(d1=10, d2=11.8, h=0.9);
        }
    }
    intersection() {
        disp_face() for (x = [-1,1]*disp_hole[0], v = [disp_hole[1], disp_hole[2]]) difference() {
            union() { zcyl(x, v, 6, disp_f-2, 7);  translate([x, v, disp_f-4.2]) cylinder(d1=7, d2=9.4, h=1.2); }
            zcyl(x, v, 5, disp_f-1.5, m3_tap, 24);
        }
        disp_frame() yz(-disp_w+c, disp_w-c) offset(delta=-c) disp_side();
    }
}
module hook(s) {                                                           // tab and prong, each with 0.6 mm chamfers
    x0 = s*(disp_w-disp_t/2) - disp_t/2;  x1 = x0 + disp_t;  z = disp_slot[0] + 0.35;
    for (k = [0,1]) hull() {
        yz(x0+0.6, x1-0.6) hook_part(k, z);
        yz(x0, x1) offset(delta=-0.6) hook_part(k, z);
    }
}
// The screen itself, for the assembly view and the clash check only
module ender_display() disp_face() {
    color("SeaGreen") {
        box(-46.5, 46.5, -43.5, 43.5, 0, 1.5);
        box(-46.5, 46.5, -26.5, 43.5, 4.5, 6);
    }
    color("RoyalBlue") box(-39.2, 38.8, -17, 34, 6, 14.6);
    color("DimGray") {
        box(-16.5, 4.5, 28.5, 38.5, -20, 0);
        box(10.5, 31.5, 28.5, 38.5, -20, 0);
        zcyl(8.5, -34.5, -10, 0, 13);
        zcyl(disp_knob[0], disp_knob[1], 1.5, 16.5, 7);
        zcyl(disp_knob[0], disp_knob[1], 16.5, 29.5, 25);
    }
}

// ============================================================ PRINT LAYOUT
// Each part turned onto the bed (z = 0).
module print_part(p) {
    if (p == "base") base();
    else if (p == "base_lid") translate([0,0,base_h]) rotate([180,0,0]) base_lid();   // top face down, so its pockets open upward
    else if (p == "crank_shaft") translate([0,0,rod_d/2*cos(45)]) rotate([-90-flat_a,0,0]) crank_shaft_local();
    else if (p == "crank_arm") translate([0,0,lift_x-9]) rotate([0,-90,0]) translate([0,-crank_y,-crank_z]) crank_arm(90);
    else if (p == "crank_wheel") crank_wheel_local();
    else if (p == "shaft_worm") translate([0,0,-sw_z[0]]) shaft_worm();
    else if (p == "frame_cap") translate([0,0,lift_x+sock/2]) rotate([0,90,0]) translate([0,0,-crank_z]) frame(1);
    else if (p == "frame_drive") translate([0,0,lift_x+sock/2]) rotate([0,-90,0]) translate([0,0,-crank_z]) frame(-1);
    else if (p == "deck") deck();
    else if (p == "level_worm") translate([0,0,lw_len/2+lw_hub]) level_worm();
    else if (p == "motor_pinion") translate([0,0,spur_z[1]]) rotate([180,0,0]) motor_pinion();
    else if (p == "roller") translate([0,0,rol_h]) rotate([0,-90,0]) roller();
    else if (p == "bushing") bushing();
    else if (p == "link_idler") translate([0,0,idl_w]) rotate([180,0,0]) link_idler();
    else if (p == "board_plate") board_plate();
    else if (p == "display_stand") translate([0,0,disp_f]) rotate([180,0,0]) rotate([-disp_a,0,0]) translate([0, wb+disp_o[0], -disp_o[1]]) display_stand();   // face down
    else if (p == "fit_test") fit_test();
}

if (part != "none") bed_chamfer() print_part(part);
