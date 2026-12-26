// Paint Bottle Roller - printed parts (parametric OpenSCAD), revision 10
//
// One motor turns one upright shaft through a pair of gears. A worm at the bottom
// of the shaft turns the crankshaft (rocking), and a worm at each level turns
// roller 4, which small gears link to rollers 3 and 2 (rolling). No belts.
//
// Revision 10 is built from old Ender 3 printers. Their 2020 extrusion makes the four
// uprights, strips of their belt are the grips on the rollers, and an unmodified
// Ender board, supply and display run it. The roller rods, crankshaft and gears are
// printed. Rods print lying down with a flat on the bed, so their layers run
// lengthwise (strong), and that flat also keys the parts that sit on them. Two
// frames slide in the corners of the base and hold the uprights, and the decks hang
// on collars clamped to the uprights.
//
// Designed for FDM: thick solid sections, wide flat faces on the bed, 45 degree
// chamfers and gussets, no supports. Largest part 232 x 180 mm (256 mm bed).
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
rod_d     = 7.9;        // printed 8 mm rods: the size that slides into a 608's bore
fit_d     = 0.25;       // clearance of the keyed bores on printed rods
fit_grip  = 0.05;       // the last 6 mm of roller_right's bore: grips the rod so it can't walk out
pin_d     = 6;          // printed idler axles
pin_clr   = 6.3;
piv_d     = 7;          // pivot on a collar, and its hole in the deck
piv_clr   = 7.4;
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
roller_d  = 16;                        // over the belt strips
roller_ys = [-43.5, -14.5, 14.5, 43.5];
valley_ys = [-29, 0, 29];
bottle_z  = roller_z + sqrt(pow((bottle_d + roller_d)/2, 2) - pow(29/2, 2));  // 29.2
dome_h = 2;  dome_r = 4;               // bumpers on the bottle's axis
post_t = 8;                            // stop posts, along X
x_in = ceil(post_t/2 + 2*dome_h + 1 + bottle_l);   // 101: 0.5 mm of play at each end of a bottle
hx   = x_in + end_t;                   // 109
rod_l = 2*hx - 2;                      // roller rods, 216
ring_x = [-85, -50, 20, 55];           // belt grips: two under each bottle's straight part
plate_top = 39;  wall_h = 24;  lip_h = 10;
boss_x0 = hx - 21;  boss_y0 = 49;  boss_z0 = 24;   // deck-pin bosses
pin_dz = 32;                           // deck pin height above the deck underside

// Frames, uprights, stack
lift_x  = hx - 12;                     // 97: uprights and deck pivots
lift_y  = 58;                          // inner face of the sockets and collars
sock_w  = 3.2;                         // their wall
sock    = ext + fit_ext + 2*sock_w;    // 26.7 outside
ext_y   = lift_y + sock/2;             // 71.35: centre of the uprights
pitch   = 90;                          // level spacing
collar_h = 12;  piv_z = piv_d/2*cos(45);   // pivot height above the collar's flat bottom
crank_l = 2*(lift_x - 9);              // crankshaft, 176
crank_r = 17;                          // +/-17 mm at each end = +/-9.9 degrees
bias_deg = 3;                          // caps-up bias at mid stroke
bias    = lift_x * tan(bias_deg);
rock_clear = 30;                       // base top to the level 1 deck at mid stroke

// Base
base_l = 2*(hx + 7);  base_w = 180;  base_h = 62;   // 232 x 180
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
guide_top = 90;

// Drive
//   motor 33T -> 35T on the shaft
//     -> one-start worm, 30T wheel on the crankshaft           (rocking)
//     -> three-start worm at each level, 12T gear on roller 4  (rolling)
// so 1 crank turn = 30 shaft turns = 7.5 roller turns = 31.8 motor turns.
// The decks only move in the XZ plane, so roller 4 keeps the same distance (in
// Y) from the shaft however far they rock. The tilt changes only the angle
// between worm and gear (-7 to +13 degrees), and the backlash allows for that.
worm_m = 1.25;  worm_pa = 25;                      // both worm drives
lw_r = 7;  lw_n = 3;  lw_bl = 1.5;  lw_len = 22;   // level worm: pitch radius, starts, backlash, length
rg_n = 12;  rg_w = 8;  rg_bl = 1.0;                // roller gear. Keep rg_bl at 1.0 or less: the teeth get too thin and vanish
rg_twist = -5.5;                                   // helix correction for the mean tilt (degrees), found by the mesh check
rg_r = rg_n*worm_m/2;                              // 7.5
shaft = [-19, roller_ys[3] + rg_r + lw_r];         // upright shaft X, Y (58)
bw_r = 10.5;  bw_bl = 0.35;  wheel_n = 30;         // base worm and the crankshaft's wheel
wheel_r = wheel_n*worm_m/2;
crank_y = shaft[1] - bw_r - wheel_r;               // 28.75
brg_lo = 1.2;                                      // underside of the floor bearing
brg_hi = base_h - 2.5 - b608[1];                   // underside of the lid bearing
link_n = [14, 15];                                 // roller and idler spurs, module 1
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
// The outer edges have 45 degree chamfers. A chamfer on a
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
pcb = [-61, 61, -84, 3];               // 122 x 87 mm bay for the control board, on board_plate
port = [-50, 50, 9, 29];               // opening in the front wall: SD card, USB, display cable, air
jack_x = -50;                          // supply cable (XT60 plug) through the back wall
mix_button = false;                    // true adds a 12 mm hole for a push button (ESP32 version only)
mix_x = 60;
feet = [[72, 60], [72, -60], [-72, 60], [-72, -60]];
lid_x = 75;                            // the lid stops short of the cranks
lid_posts = [[-62,-81.5],[62,-81.5],[-62,81.5],[62,81.5]];
sw_z = [brg_lo + b608[1] + 0.2, brg_hi - 0.1];  sw_grub_z = 21.7;   // shaft_worm's ends, and its grub screws

module base() difference() {
    union() {
        difference() {
            crbox(-hb, hb, -wb, wb, 0, base_h, 6, 1.5, 1);
            rbox(-hb+wall, hb-wall, -wb+wall, wb-wall, floor_t, base_h+1, 3);
        }
        for (mx = [0,1], my = [0,1]) mirror([mx,0,0]) mirror([0,my,0]) difference() {   // corner guides
            crbox(lift_x-fl_out, hb, lift_y+2, wb, 0, guide_top, 3, 0, 1);
            box(lift_x-fl_in, lift_x+fl_in, 0, back_y0, floor_t, guide_top+1);
        }
        for (s = [-1,1]) hull() {                                          // crank towers
            box(s*(tower_x-4), s*(tower_x+4), crank_y-14, crank_y+14, 0, crank_z+15);
            box(s*(tower_x-4), s*(tower_x+4), crank_y-28, crank_y+18, 0, 4);
        }
        zcyl(shaft[0], shaft[1], 0, brg_lo+b608[1]-0.7, 30);
        for (a = [-1,1], b = [-1,1]) translate([motor_xy[0]+a*15.5, motor_xy[1]+b*15.5, 0]) {   // motor posts
            cylinder(d=7, h=motor_z);  cylinder(d1=12.5, d2=7, h=7.5);
        }
        for (x = [pcb[0]+3, pcb[1]-3], y = [pcb[2]+3, pcb[3]-3]) zcyl(x, y, 0, floor_t+3, 8);
        hull() {                                                           // home switch post
            box(lift_x-28, lift_x-22, crank_y-44, crank_y-30, 0, 48);
            box(lift_x-28, lift_x-22, crank_y-48, crank_y-26, 0, 4);
        }
        for (p = feet) zcyl(p[0], p[1], 0, foot_pocket + 2, foot_d + 5, 96);
        for (p = lid_posts) hull() {                                       // hang off the walls, off the floor
            box(p[0]-4, p[0]+4, p[1] - (p[1] < 0 ? 5 : 4.5), p[1] + (p[1] < 0 ? 4.5 : 5), 30, shell_h);
            box(p[0]-4, p[0]+4, p[1] < 0 ? -wb+wall+0.1 : wb-wall-0.1, p[1] < 0 ? -wb+wall-0.5 : wb-wall+0.5, 19, 31);
        }
    }
    for (s = [-1,1]) {
        xcyl(s*(tower_x-5), s*(tower_x+5), crank_y, crank_z, 10);
        xcyl(s*(tower_x+4.1), s*(tower_x+4-b608[1]-0.1), crank_y, crank_z, b608[0]+fit_brg);
        for (b = [-1,1]) box(s*(lift_x-fl_in), s*(lift_x+fl_in), b*50, b*(lift_y+3), floor_t, 10);
    }
    translate([shaft[0], shaft[1], brg_lo]) cylinder(d=b608[0]+fit_brg, h=20);
    for (a = [-1,1], b = [-1,1]) {                                         // motor screws, M3 x 20 from below
        zcyl(motor_xy[0]+a*15.5, motor_xy[1]+b*15.5, -1, motor_z+1, m3_clr, 24);
        zcyl(motor_xy[0]+a*15.5, motor_xy[1]+b*15.5, -1, 3, 6.5, 24);
    }
    zcyl(motor_xy[0], motor_xy[1], -1, floor_t+1, 16);
    for (x = [pcb[0]+3, pcb[1]-3], y = [pcb[2]+3, pcb[3]-3]) zcyl(x, y, 1, 20, m3_tap, 24);
    if (mix_button) ycyl(mix_x, -wb-1, -wb+wall+1, 30, 12.3);
    for (p = feet) zcyl(p[0], p[1], -1, foot_pocket, foot_d + 0.6, 96);
    for (x = [port[0], 2]) translate([x, -wb-1, 0]) rotate([90,0,0]) mirror([0,0,1]) linear_extrude(wall+2)   // two windows, 30 mm bridges
        polygon([[0,port[2]], [48,port[2]], [48,port[3]], [39,port[3]+9], [9,port[3]+9], [0,port[3]]]);
    box(jack_x-10, jack_x+10, wb-wall-1, wb+1, 16, 27);
    ycyl(shaft[0], wb-wall-1, wb+1, sw_grub_z, 8);
    for (z = [34, 42]) hull() for (y = [crank_y-42, crank_y-32]) xcyl(lift_x-29, lift_x-21, y, z, 3.2, 24);
    for (p = lid_posts) zcyl(p[0], p[1], shell_h-14, shell_h+1, m3_tap, 24);
}

module base_lid() difference() {
    crbox(-lid_x, lid_x-0.5, -wb+wall+0.4, wb-wall-0.4, shell_h, base_h, 3, 0.4, 1);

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

// Crank arm, +X (with home flag) or -X. phi = crank angle of this arm's pin.
// A solid 12 mm disc-and-lobe, no thin web.
module crank_arm(s, phi) {
    mirror([s < 0 ? 1 : 0, 0, 0]) translate([0, crank_y, crank_z]) rotate([phi,0,0]) mirror([0,0,1])   // flag to the front
    difference() {
        union() {
            hull() { cxcyl(lift_x-21, lift_x-9, 0, 0, 18, 1); cxcyl(lift_x-15, lift_x-9, crank_r, 0, 15, 1); }
            xcyl(tower_x+3.9, lift_x-20.9, 0, 0, 11.5);                              // race boss
            if (s > 0) hull() {                                                   // home flag
                xcyl(lift_x-21, lift_x-9, 0, 0, 10);
                box(lift_x-21, lift_x-9, -3, 3, -28.6, -24.6);
            }
        }
        translate([50, 0, 0]) rotate([90,0,90]) rotate(s*90) d_bore(60);         // keyed on the crankshaft, so the arms sit 180 degrees apart
        xcyl(lift_x-25, lift_x, crank_r, 0, m5_clr, 32);
        xcyl(lift_x-25, lift_x-16, crank_r, 0, 11, 48);                       // flat seat for the bolt head, clear of the bearing tower
    }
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
        translate([0, 0, wheel_w/2]) rotate([0,-90,0]) worm_wheel_x(wheel_n, wheel_w, bw_bl, worm_lead(bw_r, 1));
        translate([0, 0, wheel_w-0.01]) cylinder(d=17, h=7.5);
    }
    d_bore(20);
    translate([0, 0, wheel_w+3.75]) rotate([-90,0,0]) cylinder(d=m3_tap, h=20, $fn=24);   // grub, stops it sliding along
}
module crank_shaft() d_rod(rod_d, crank_l);
module crank_wheel(phi=0) translate([shaft[0]-wheel_w/2, crank_y, crank_z]) rotate([phi+180,0,0]) rotate([0,90,0]) crank_wheel_local();   // +180 lines its keyed bore up with the arms'

// Shaft piece in the base: 35T gear and the worm, between two 608 bearings.
// The recess under the gear leaves only the hub touching the bearing's inner race.
module shaft_worm() difference() {
    union() {
        zcyl(0, 0, sw_z[0], sw_z[1], 11);                                 // bearing bosses
        difference() {
            translate([0,0,sw_z[0]]) gear(spur_n[1], 1, spur_z[1]-sw_z[0], 20, 0.3);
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
        translate([0,0,spur_z[0]]) gear(spur_n[0], 1, spur_z[1]-spur_z[0], 20, 0.3);
        zcyl(0, 0, 1.5, spur_z[0]+0.01, 14);
    }
    translate([0,0,-1]) cylinder(d=bore, h=30, $fn=32);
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
// One frame per end: the yoke beam with a socket for an upright at each end. The
// level 1 collars rest on the sockets' tops. Prints lying on its outer face.
beam_x0 = lift_x - 8;  beam_x1 = lift_x + sock/2;    // the beam, flush with the sockets' outer face
sock_z = crank_z - beam_h/2;
module frame(s, z_off=0) translate([0,0,z_off]) difference() {
    zb = sock_z;  zt = pin1 + s*bias - piv_z;
    union() {
        cbox(min(s*beam_x0, s*beam_x1), max(s*beam_x0, s*beam_x1), -(lift_y+1), lift_y+1, zb, beam_top, 1);
        for (sy = [-1,1]) translate([s*lift_x, sy*ext_y, 0]) {
            cbar_z(-sock/2, sock/2, -sock/2, sock/2, zb, zt, 1);
            hull() {                                                      // boss for the locking screw
                box(-7, 7, -sy*(sock/2+4), -sy*(sock/2-1), 64, 76);
                box(-7, 7, -sy*(sock/2-0.5), -sy*(sock/2-1), 60, 80);
            }
        }
    }
    box(s*lift_x-20, s*lift_x+20, crank_y-(crank_r+slot_h/2), crank_y+crank_r+slot_h/2, crank_z-slot_h/2, crank_z+slot_h/2);
    for (sy = [-1,1]) translate([s*lift_x, sy*ext_y, 0]) {
        box(-(ext+fit_ext)/2, (ext+fit_ext)/2, -(ext+fit_ext)/2, (ext+fit_ext)/2, zb+3, zt+1);
        ycyl(0, 0, -sy*30, 70, m4_tap, 24);
    }
}

// Collar on an upright, with the deck's pivot. The M4 screw goes through the slot and
// presses on the bottom of it. Local frame: upright along Z, pivot toward -Y, pivot axis at z = 0.
module collar() difference() {
    i = (ext+fit_ext)/2;
    union() {
        translate([0,0,-piv_z]) cbar_z(-sock/2, sock/2, -sock/2, sock/2, 0, collar_h, 1);
        translate([0,0,-piv_z]) cbar_z(-8, 8, sock/2-1, sock/2+5, 0, collar_h, 1);
        translate([0, -sock/2+0.5, 0]) rotate([90,0,0]) linear_extrude(9.5) d_shape(piv_d);
    }
    box(-i, i, -i, i, -20, 20);
    ycyl(0, 0, 40, collar_h/2 - piv_z, m4_tap, 24);
}
module gauge() cbox(0, pitch-collar_h, 0, 14, 0, 10, 0.6);     // sets the gap between two collars

// =================================================================== DECK
// Deck-local frame: X, Y as global, z = 0 at the deck underside.
// End plate: 8 mm plate, full-depth pin bosses. Printed upright as part of the
// deck, so every boss underside is a 45 degree slope: a strip along the outer
// 3.5 mm slopes down to the plate, and the rest slopes up from that strip. 
boss_strip = hy - 3.5;
module end_plate(s) {          // s = -1 drive end (round pin holes), +1 cap end (slots)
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
    for (y = valley_ys) dome(s*x_in, y, bottle_z, -s);                       // bumpers
}
post_w = 10;  post_h = 35;
module deck() {
    difference() {
        union() {
            box(-hx, hx, -hy, hy, 0, deck_floor);
            box(-hx, hx, hy-4.3, hy, 0, wall_h);
            box(-hx, hx, -hy, -hy+5, 0, lip_h);
            for (s = [-1,1]) end_plate(s);                                  // plate, pin bosses, cap-end bumpers
            for (y = valley_ys) {                                           // bottle stops, also the idlers' axles
                box(-post_t/2, post_t/2, y-post_w/2, y+post_w/2, 0, post_h);
                for (s = [-1,1]) dome(s*post_t/2, y, bottle_z, s);
                gusset_xz(post_t/2-0.01, deck_floor-0.01, 7, 14, y-post_w/2, y+post_w/2);
            }
            cbar_z(shaft[0]-tun_x-tun_t, shaft[0]+tun_x+tun_t, hy-4.3, tun_y1+tun_t, 0, tun_h, 2, [0,0,1,1]);
        }
        for (s = [-1,1], y = roller_ys) {
            xcyl(s*(x_in-1), s*(x_in+b608[1]+0.1), y, roller_z, b608[0]+fit_brg);
            xcyl(s*(x_in-1), s*(hx+1), y, roller_z, 10);
        }
        for (sy = [-1,1]) {
            ycyl(-lift_x, sy*(boss_y0-1), sy*(hy+1), pin_dz, piv_clr, 32);
            hull() for (d = [-0.4, 5.6]) ycyl(lift_x+d, sy*(boss_y0-1), sy*(hy+1), pin_dz, piv_clr, 32);
        }
        box(shaft[0]-tun_x, shaft[0]+tun_x, tun_y0, tun_y1, -1, tun_h+1);
        ycyl(shaft[0], tun_y1-1, 80, roller_z + lw_len/2 + 4, 8);
        for (y = [0, 29]) xcyl(-10, 5, y, roller_z, pin_d+0.1, 32);
        for (s = [-1,1]) {
            cham_y(-hy-1, hy+1, s*hx, 0, -s, 1, 1);  cham_y(-hy-1, hy+1, s*hx, plate_top, -s, -1, 2);
            for (sy = [-1,1]) cham_z(-1, plate_top+1, s*hx, sy*hy, -s, -sy, 2);
        }
        cham_x(-hx-1, hx+1, -hy, 0, 1, 1, 1);
        cham_x(-x_in, x_in, -hy, lip_h, 1, -1, 1);
    }
}

module level_worm() difference() {
    union() {
        worm(lw_r, lw_n, lw_len, lw_bl);
        zcyl(0, 0, lw_len/2-0.01, lw_len/2+8, 15);
        translate([0,0,lw_len/2-2]) cylinder(r1=lw_r-1.2*worm_m, r2=7.5, h=2);
    }
    translate([0,0,-20]) cylinder(d=shaft_bore, h=60);
    translate([0,0,lw_len/2+4]) rotate([90,0,180]) cylinder(d=m3_tap, h=20, $fn=24);
}
// Rollers: a printed D rod in two 608 bearings, with two sleeves keyed on it. All
// four rollers are the same; roller 1's gears just have nothing to mesh with.
// Sleeves print standing on the end that faces the middle.
sleeve_d = 14;                                     // sleeve OD
belt_n = 24;  belt_w = 6.4;                        // belt grip: a 48 mm strip (24 teeth) of 6 mm GT2 belt, glued teeth inward
gear_x0 = -post_t/2 - 1;                            // left sleeve starts here, 1 mm from the stop post
// Seat for a belt grip: a 24-tooth GT2 pulley, 14.77 mm over its teeth, so the back
// of the belt sits at 16 mm. The sleeve closes the grooves' ends and stops the strip
// sliding. seat adds the lands, cut takes out the tooth grooves.
belt_od = belt_n*2/PI - 0.508;
module belt_seat(z) translate([0,0,z]) { cylinder(d=belt_od, h=belt_w+0.8, center=true, $fn=96); translate([0,0,-belt_w/2-0.8]) cylinder(d1=sleeve_d, d2=belt_od, h=0.41); }
module belt_cut(z) translate([0,0,z-belt_w/2]) linear_extrude(belt_w) for (i = [0:belt_n-1]) rotate(i*360/belt_n)
    translate([belt_od/2, 0]) hull() { translate([-0.22,0]) circle(r=0.58, $fn=16); translate([0.3,0]) square([0.2,1.3], center=true); }
module roller_left() difference() {                 // spur 0..8, worm gear 10..18, then the sleeve
    L = x_in - 0.1 + gear_x0;
    union() {
        gear(link_n[0], 1, 8, 20, 0.2);
        translate([0,0,14]) cylinder(d=2*rg_r-3.2, h=12.02, center=true);
        translate([0,0,14]) rotate([0,90,0]) worm_wheel_x(rg_n, rg_w, rg_bl, worm_lead(lw_r, lw_n) + rg_twist);
        translate([0,0,19.99]) cylinder(d1=2*rg_r-3.2, d2=sleeve_d, h=1.5);
        translate([0,0,21.4]) cylinder(d=sleeve_d, h=L-0.6-21.4);
        cylinder(d=11.5, h=L);                      // touches only the bearing's inner race
        for (x = [ring_x[0], ring_x[1]]) belt_seat(gear_x0 - x);
    }
    d_bore(L);
    for (x = [ring_x[0], ring_x[1]]) belt_cut(gear_x0 - x);
}
module roller_right() difference() {
    L = x_in - 0.1 - gear_x0 - 0.2;
    union() {
        cylinder(d=sleeve_d, h=L-0.6);  cylinder(d=11.5, h=L);
        for (x = [ring_x[2], ring_x[3]]) belt_seat(x - gear_x0 - 0.2);
    }
    d_bore(L-7);
    translate([0,0,L-6.01]) linear_extrude(8) d_shape(rod_d, fit_grip);
    for (x = [ring_x[2], ring_x[3]]) belt_cut(x - gear_x0 - 0.2);
}
module roller_rod() d_rod(rod_d, rod_l);
module bushing() difference() { cylinder(d=b608[0]-0.1, h=b608[1]);  translate([0,0,-1]) cylinder(d=8.3, h=9); }   // stands in for a 608
// Idler axle, along +X, head at x < 0. Prints lying on its flat.
pin_l = 17;
module pin() {
    d_rod(pin_d, pin_l);
    intersection() { translate([-3,0,0]) rotate([0,90,0]) cylinder(d=9.4, h=3.01);  box(-4, 1, -9, 9, -pin_d/2*cos(45), 9); }
}
// Idler between two rollers. It turns on a printed pin in the stop posts.
module link_idler() difference() {
    union() { gear(link_n[1], 1, 8, 20, 0.2); translate([0,0,-0.5]) cylinder(d=8, h=1); }
    translate([0,0,-1]) cylinder(d=pin_clr, h=20, $fn=32);
}

// Everything on a deck, in place, deck-local.
module level_parts() {
    for (y = roller_ys) translate([0, y, roller_z]) {
        translate([-rod_l/2, 0, 0]) roller_rod();
        translate([gear_x0, 0, 0]) rotate([0,-90,0]) rotate(-90) roller_left();
        translate([gear_x0+0.2, 0, 0]) rotate([0,90,0]) rotate(90) roller_right();
    }
    for (y = [0, 29]) translate([gear_x0+0.5, y, roller_z]) {
        rotate([0,-90,0]) rotate(12) link_idler();
        translate([-8.6, 0, 0]) pin();
    }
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
        for (i = [0:3]) translate([9 + i*11.5, 53, -1]) linear_extrude(12) d_shape(rod_d, 0.05 + i*0.1);   // keyed bores: 0.05 (fit_grip), then fit_d = 0.15 / 0.25 / 0.35
        for (i = [0:2]) translate([54 + i*9.5, 53, -1]) cylinder(d=pin_d + 0.1 + i*0.1, h=11);           // pin holes 6.1 to 6.3
        translate([82.5, 53, -1]) cylinder(d=shaft_bore, h=11);
        translate([91, 53, -1]) cylinder(d=bore, h=11, $fn=32);
        translate([100, 53, -1]) cylinder(d=m3_tap, h=11, $fn=24);
    }
    // The deck's 608 seats print sideways: 1 notch = nominal, 2 = +0.1 mm
    difference() {
        box(0, 60, -16, -8, 0, 28);
        for (i = [0,1]) {
            ycyl(15 + i*30, -17, -16 + b608[1] + 0.1, roller_z, b608[0] + fit_brg + i*0.1);
            ycyl(15 + i*30, -17, -7, roller_z, 10);
            for (k = [0:i]) box(1 + i*30 + k*2.5, 2 + i*30 + k*2.5, -17, -7, 26.5, 29);
        }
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
    // A belt grip to try a strip on
    translate([30, 118, 0]) difference() {
        union() { cylinder(d=sleeve_d, h=12); belt_seat(6); }
        belt_cut(6);  translate([0,0,-1]) cylinder(d=6, h=14);
    }
    // A piece of rod and a pin to try in the holes and in a 608
    translate([0, 100, rod_d/2*cos(45)]) d_rod(rod_d, 60);
    translate([80, 100, pin_d/2*cos(45)]) pin();
}

// ============================================================ PRINT LAYOUT
// Each part turned onto the bed (z = 0).
module print_part(p) {
    if (p == "base") base();
    else if (p == "base_lid") translate([0,0,base_h]) rotate([180,0,0]) base_lid();   // top face down, so its pockets open upward
    else if (p == "crank_arm_cap") translate([0,0,lift_x-9]) rotate([0,90,0]) translate([0,-crank_y,-crank_z]) crank_arm(1, 90);
    else if (p == "crank_arm_drive") translate([0,0,lift_x-9]) rotate([0,-90,0]) translate([0,-crank_y,-crank_z]) crank_arm(-1, 90);
    else if (p == "crank_wheel") crank_wheel_local();
    else if (p == "shaft_worm") translate([0,0,-sw_z[0]]) shaft_worm();
    else if (p == "frame_cap") translate([0,0,lift_x+sock/2]) rotate([0,90,0]) translate([0,0,-crank_z]) frame(1);
    else if (p == "frame_drive") translate([0,0,lift_x+sock/2]) rotate([0,-90,0]) translate([0,0,-crank_z]) frame(-1);
    else if (p == "deck") deck();
    else if (p == "level_worm") translate([0,0,lw_len/2+8]) rotate([180,0,0]) level_worm();
    else if (p == "motor_pinion") translate([0,0,spur_z[1]]) rotate([180,0,0]) motor_pinion();
    else if (p == "crank_shaft") translate([-crank_l/2, 0, rod_d/2*cos(45)]) crank_shaft();
    else if (p == "roller_rod") translate([-rod_l/2, 0, rod_d/2*cos(45)]) roller_rod();
    else if (p == "roller_left") roller_left();
    else if (p == "roller_right") roller_right();
    else if (p == "pin") translate([0, 0, pin_d/2*cos(45)]) pin();
    else if (p == "bushing") bushing();
    else if (p == "link_idler") translate([0,0,8]) rotate([180,0,0]) link_idler();
    else if (p == "collar") translate([0,0,piv_z]) collar();
    else if (p == "gauge") gauge();
    else if (p == "board_plate") board_plate();
    else if (p == "fit_test") fit_test();
}

if (part != "none") bed_chamfer() print_part(part);
