# Printed parts (CAD)

Parametric OpenSCAD models of every printed part, with STLs ready to slice.

![3-level assembly](assembly.png)

- `paint_roller.scad`: all parts in one file. Parameters (bearing type, fits, bottle size) are at the top.
- `assembly.scad`: the whole stack for checking fits. Set `levels` (1 to 3) and `phi` (crank angle) at the top.
- `export.sh`: re-exports every STL into `stl/` after you change a parameter.
- `stl/`: the STLs, already turned onto the bed in their print orientation.

## Revision 11: fewer than half the parts

![One roller lifted out of the deck](../render/roller-lift-out.png)

| Revision 10 | Now |
| --- | --- |
| `roller_rod`, `roller_left` and `roller_right`, belt strips and glue | `roller`: one piece, the same on both sides of its middle, with eight O-ring grooves. Its bearings snap into slots that open upward |
| Four `collar` per level, and `gauge` | An M5 screw, a 625ZZ and a T-nut at each deck corner |
| `pin` | M4 × 16 screws |
| `crank_shaft`, `crank_arm_cap` and `crank_arm_drive` | `crank_shaft` with its +X arm in one piece, and `crank_arm`. They drop into open towers |
| `board_plate` and a bay in the base | The board stays in its Ender case. `board_bay = true` brings the bay back |

- **Base:** 7 mm deeper (187 mm), so that the outer rollers lift out past the deck pivots.
- **Frames:** both are the same height now, and mirror images of each other. The bolts set the 3° caps-up bias.
- **Matching halves:** the rollers have one gear exactly in the middle, used by both the worm and the idlers, and both bottle spaces are 97 mm between the stops. The shaft moved to X = 0. The idlers turn in slots in the centre stops, on screws held at both ends. The base and decks grew 9 mm longer for this.
- **`level_worm`:** the hub is under the thread, so the back roller can be lifted past it.
- **Chamfers:** every printed part has 0.5 to 1.5 mm chamfers on its outer edges, slots and pockets. Three things stay sharp on purpose, because a chamfer would spoil the fit: bearing seats, screw holes and the flanks of the gear teeth. `fit_test` is a gauge, so it stays plain too.
- **Fixed from revision 10:** at full caps-down tilt the level worm just touched the edge of the back roller's link gear, and the idlers overlapped `roller_right` by 0.3 mm.

**Checks.** All STLs are closed solids. With 3 levels, the moving parts, uprights, pivots, bottles, O-rings, bearings and motor were checked against each other every 15° of crank angle, and nothing overlaps. The gears mesh freely, with at least 4.5° of play between level worm and roller. Each roller was also moved straight up out of the deck: only the snap lips touch it. The script is [`tools/clash_check.py`](../tools/clash_check.py). Nothing has been test printed.

## Print list

PETG, 0.4 mm nozzle, 0.2 mm layers, 4 walls, 25 % gyroid unless noted. Every part fits a 256 × 256 mm bed, and no part needs supports. Print gears, worms, rollers and the crankshaft at 100 % infill.

### Base kit (print once)

| STL | Qty | Notes |
| --- | --- | --- |
| `fit_test` | 1 | Print first. See below |
| `base` | 1 | 241 × 187 mm, floor down. Holds the crank towers, motor posts and the guides for the frames |
| `base_lid` | 1 | Top face down, so the bearing seat and motor pocket open upward. Holds the upper shaft bearing, and its ribs hold the crankshaft bearings down |
| `frame_cap` | 1 | +X frame with two sockets, lying on its outer face. 6 walls |
| `frame_drive` | 1 | −X frame, the mirror image. 6 walls |
| `crank_shaft` | 1 | With the +X arm and home flag, lying on its flat. Use a brim |
| `crank_arm` | 1 | −X arm |
| `crank_wheel` | 1 | 30T worm wheel. 0.12 mm layers |
| `shaft_worm` | 1 | 35T gear and base worm. 0.12 mm layers |
| `motor_pinion` | 1 | 33T gear. 0.12 mm layers |

### Per level

| STL | Qty | Notes |
| --- | --- | --- |
| `deck` | 1 | 232 × 135 mm, tray side down |
| `level_worm` | 1 | Standing on its hub. 0.12 mm layers |
| `roller` | 4 | 225 mm, standing on either end. 0.12 mm layers through the gear, 100 % infill, a wide brim, and slow above 150 mm |
| `link_idler` | 2 | Flat |

### Optional

| STL | Qty | Notes |
| --- | --- | --- |
| `display_stand` | 1 | Holds the bare stock Ender 3 screen board and knob on the front of the base. Face down, 100 × 104 mm and 62 mm tall, about 65 g. Set `show_display = true` in `assembly.scad` to see it |
| `bushing` | as needed | Stands in for a 608ZZ if you run short. It adds friction and wears, so use it on the rollers only |

**What `fit_test` checks:** bearing seats at −0.1 / 0 / +0.1 / +0.2 mm (`fit_brg`); keyed holes at +0.05 / 0.15 / 0.25 / 0.35 mm for the piece of crankshaft that prints with it (`fit_d`); M4 screw holes (`m4_tap`); two roller slots to snap a 608ZZ into (`fit_snap`); a deck pivot's seat; the yoke slot (`fit_yoke`); a slice of socket that should slide over an upright (`fit_ext`) and in its guide (`fit_slide`); and the end of a roller, to try a 608ZZ and an O-ring on.

## Hardware the printed parts need

| Item | Where | Qty | From |
| --- | --- | --- | --- |
| 608ZZ (8 × 22 × 7 mm) | 8 per level, 2 on the crankshaft, 2 on the drive shaft | 12 / 20 / 28 for 1 / 2 / 3 levels | your stock |
| 625ZZ (5 × 16 × 5 mm) | Deck pivots, 4 per level, and 2 crank pins | 6 / 10 / 14 | Ender 3 wheels |
| 8 mm lead screw, 140 / 230 / 320 mm | Drive shaft for 1 / 2 / 3 levels | 1 | Ender 3 |
| NEMA 17, up to 40 mm long | Motor | 1 | Ender 3 |
| Endstop | Home switch | 1 | Ender 3 |
| 2020 extrusion, 120 / 210 / 300 mm | Uprights for 1 / 2 / 3 levels | 4 | Ender 3 X beams and top bars |
| O-ring AS568-111, 7/16" × 5/8" × 3/32" (or 11 × 2.5 mm) | Rollers, 3 under each bottle | 24 per level | buy |
| M5 × 12 button-head screw (head up to 9.5 mm across and 2.75 mm tall) and M5 T-nut for 2020 | Deck pivots | 4 of each per level | Ender 3, or buy |
| 1 mm M5 shim, up to 10 mm across | Both sides of each deck pivot bearing | 8 per level | Ender 3 wheels |
| M4 × 16 | Idlers and sockets | 2 per level + 4 | Ender 3 |
| M5 × 25 to 30 bolt (head up to 5 mm tall), lock nut and 1 mm shim | Crank pins | 2 of each | Ender 3 wheels |
| M3 × 20 | Motor, up through the base floor | 4 | Ender 3 |
| M3 × 8 to 12 | Lid (4 countersunk), endstop | 6 | Ender 3 |
| M3 × 6 grub screw | `shaft_worm` 2, `crank_wheel` 1, `crank_arm` 1, `motor_pinion` 1, `level_worm` 1 per level | 5 + 1 per level | Ender 3 pulleys and coupling |
| M3 × 12 | Optional screen: its board | 4 | Ender 3, or your stock |
| Bambu X1C feet, 28 × 9 mm | Base floor pockets | 4 | owned |

The screw lengths are what the parts need. Check them against what your Ender 3 gave you before you start.

## Assembly notes

- **Rollers:** roll the O-rings on from the nearer end, so none has to pass the gears. Slide a 608ZZ onto each end, line both bearings up with their slots and press down until they snap in. If they are too tight or too loose, change `fit_snap`.
- **Crankshaft:** build it on the bench with its bearings, wheel, both arms and both crank pins, hook the frames on, and lower it all in from above. Turn `shaft_worm` to wind the wheel down into mesh.
- **Levels:** tighten the pivot screws from inside the deck before the rollers go in. Slide the level worm onto the shaft before the back roller too.
- The [design document](../docs/design.md#assembly-and-adding-a-level) has the full order.
- **Worm grub screws:** reach the ones on `shaft_worm` through the hole in the back of the base, and each level worm's from behind, just under the deck. File the lead screw's thread flat at each grub.
- Check the endstop post and the cable slot at the back against your parts before printing the base.

## Earlier revisions

These notes describe how the design got here. Many of the parts they mention no longer exist.

### Revision 10: built from old Enders

| Part of the Ender | Used for |
| --- | --- |
| 2020 extrusion | The four uprights. They replace the printed frame legs and lifters |
| GT2 belt | Grips: 48 mm strips glued to the roller sleeves. They replace O-rings |
| Control board, supply, display | Runs the machine. It replaces the ESP32 and driver |

- **`collar`** clamps to an upright and carries a corner of a deck. Levels can go at any height, and nothing is drilled.
- **`board_plate`** is the only part that depends on the control board.
- **Fixed from revision 9:** the slots at the cap end of the deck were too short for the pivots' 5 mm of travel, so the decks would have jammed near full tilt.

**Changed after the first release of revision 10:**

- **`crank_arm_cap` and `crank_arm_drive`** have a flat 11 mm seat for the bolt head. The arm sloped there, and a head sitting on the slope could reach the bearing tower. The seat leaves 7 mm of arm and room for a head up to 5 mm tall.
- **`base_lid`** now exports top face down. The other way up, the motor pocket was a 43 mm bridge. The part itself is the same.

**Checks.** All STLs are closed solids. With 3 levels, the moving parts, uprights, collars, bottles, bearings, motor and a 104 × 83 mm board space were checked against each other every 15° of crank angle, and nothing overlaps. The gears still mesh freely, as in revision 9. Nothing has been test printed.

### Revision 9: the shortest shopping list

Everything that can be printed now is, and everything else comes from the Ender 3 where possible. There are no bought rods, belts or pins.

| Was bought | Now |
| --- | --- |
| Roller rods | `roller_rod`: a printed 7.9 mm rod with a flat along it, printed lying down, in 608ZZ bearings |
| Crankshaft rod | `crank_shaft`: the same kind of rod |
| M4 deck pins and idler screws | `pin` |
| Grub screws on rollers and crank arms | The flat on each rod keys the parts that sit on it |
| O-rings, 10 × 3 mm | 12 × 2 mm O-rings, or `grip_ring` printed in TPU |
| Display wiring, MIX button, 5 V converter, perfboard | Not needed. The machine is run from a phone page or the ESP32's own button |

- **Rod strength:** the layers run along each rod, not across it, so bending doesn't pull the layers apart. Sleeves 14 mm across carry the bottles and stiffen the rod.
- **No guide rails, lid frame or stop bars.** Two U-shaped frames slide in the corners of the base and carry levels 1 and 2. Only level 3 needs extra `lifter` parts. The bottle stops are posts on the deck, so the deck fits one bottle length (`bottle_l`, 92 mm).
- **Drive:** as in revision 8, with a 12T roller gear, so one rock takes 7.5 roller turns.

**Checks.** All STLs are closed solids. With 3 levels, the moving parts, bottles, bearings, motor and electronics were checked against each other every 15° of crank angle, and nothing overlaps. Gears were checked separately: the roller always has at least 3° of free play in the level worm over the full tilt, the base worm wheel 1.25°, the motor gears 1° and the link gears 1.5°. Nothing has been test printed.

### Designed for FDM

Revision 2 reworked every part for 3D printing rather than as stamped plate:

- **Guard rails** are a thick U channel (7 mm flanges, 8 mm back, chamfered outer corners). Segments stack on a solid 14 × 8 × 10 mm tongue held by one M3 × 30 cross bolt, replacing the 2.6 mm tenon.
- **Lifter bars** are 14 × 12 mm (were 12 × 9.5), so each half of the lap joint is 6 mm thick.
- **Base shell** has 4 mm walls, A-frame crank towers with a wide foot, a 6 mm rock-motor plate with three gussets, and a tapered endstop post.
- **Deck** has a 5 mm front lip, a filleted back wall with a stiffening bead on top and three buttresses behind it, and flared posts under the stop bars. The stop bars are 8 × 12 mm solid bars.
- **End plates** have gussets under the deck-pin bosses.
- **Crank arms** are a solid 12 mm lobe, and the home flag is part of that lobe instead of a thin fin.
- **Motor bracket** is one box-section part with 6 mm walls. The belt guard has 3 mm walls on a 6 mm mounting block.
- **Lid frame** is an 8 mm ring with solid corner blocks.

To fit the thicker rails and lifters, the base is now 160 mm deep (was 152).

### Fewer parts (revision 3)

Revision 3 merges parts that only existed because they were small or bolted together, sized for a 256 × 256 × 256 mm bed (Bambu X1C). The largest parts are the base shell and lid (250 × 160 mm) and the deck (244 × 123 mm). The deck and base already needed a 256 mm bed, so a 220 mm Ender 3 bed won't fit this design.

| Merged part | Replaces | Saved |
| --- | --- | --- |
| `deck` | `deck_frame` + `end_plate_drive` + `end_plate_cap` | 2 parts and 6 M3 screws per level |
| `roller_drive` | `drive_collar` + one `roller_core` | 4 parts per level |
| `roller_cap` | `end_collar` + one `roller_core` | 4 parts per level |
| `yoke_lifter_cap`, `yoke_lifter_drive` | 2 × `yoke_beam` + 4 level-1 lifters | 4 parts and 8 M3 screws |
| `base_shell` | `base_shell` + `front_panel` | 1 part and 4 M3 screws |

| Stack | Parts before | Parts now |
| --- | --- | --- |
| Base + 1 level | 40 | 25 |
| Base + 2 levels | 71 | 46 |
| Base + 3 levels | 102 | 67 |

Unique STLs go from 25 to 20 (counting `fit_test`). The motion is unchanged: the same lifters, cranks and deck pins, and every level is still identical.

How the merged parts print without supports:

- **Deck:** the end plates now stand upright at each end of the tray. The deck-pin bosses have 45° undersides: a 3.5 mm strip on the outside slopes down to the end plate, and the rest of the boss slopes up from that strip. The roller bearing seats are now sideways holes, so check them with the new sideways seats on `fit_test`.
- **Rollers:** each one stands on the plain core end with the collar on top. A 45° cone under the drive collar's flange replaces the flat step. (Revision 5 drops the silicone sleeves for O-rings.)
- **Yoke + lifters:** a flat U, 140 × 133 mm and 15 mm thick, printed lying on its outer face. An 8 mm fillet joins each lifter to the beam. It drops into the base through the same lid slots as before.
- **Base shell:** the OLED window, encoder and MIX button holes are cut into the 4 mm front wall. Mount the parts from inside.

**Kept separate on purpose:**

- **Stop bars** stay as separate parts, so you can reprint them for a different bottle length without reprinting the deck. The 26 × 92 mm bottle size is still a guess.
- **Rail segments** stay separate. Fixing the first rails to the base lid would block the deck-pin bolts during assembly.
- **Motor bracket and belt guard** (now the drive box) stay separate, because they print in different orientations and the bracket only goes on level 1.
- **Each roller stays in two pieces**, because a single 227 mm, 12 mm-wide roller standing on end would wobble as it printed.

This revision also fixes a clash from revision 2: roller 1's drive collar ran 0.5 mm into the front lip. The lip now has a 21 mm clearance groove there.

**This CAD hasn't been test printed.** Print `fit_test.stl` first, set the fit parameters from it, and re-export before printing the big parts.

### Chamfered edges (revision 4)

![Deck end plate and back wall with the new chamfers](chamfer_detail.png)

Revision 4 breaks the outer edges with 45° chamfers. Nothing that mates, slides or holds a bearing was changed, and every part keeps its size and print orientation.

- **Every part** gets a 0.4 mm, 45° elephant-foot relief round its bed face (two 0.2 mm layers, from `bed_chamfer()` in `print_part`). Holes that open onto the bed get the same small lead-in. Keep the slicer's own elephant-foot compensation low (0 to 0.1 mm) so the two don't add up.
- **Base shell:** 1.5 mm chamfer round the bottom, 1 mm round the top. **Base lid:** 1 mm round the bottom, 2 mm round the top. The two 1 mm chamfers make a small V reveal at the seam, which hides any mismatch. The lid's crank, yoke and lifter slots have a 1 mm lead-in on top, so the yoke U drops in more easily.
- **Stacking tongues** (on the lid and on every rail) have a 0.8 mm lead-in round the top, so the next rail starts on more easily.
- **Rails:** 1 mm chamfers on the outer tips of both flanges. The back already had 2 mm chamfers.
- **Lifters** (and the lifters on the yoke U): 1 mm chamfers on the four long edges. This also clears the inside corners of the rail channel. The lap faces stay sharp.
- **Yoke beam:** 1 mm on all edges.
- **Crank arms:** 1 mm on both faces of the lobe. The race boss stays sharp because it bears on the bearing's inner race.
- **Deck:** 2 mm on the top outer edges and outer corners of both end plates, 1.5 mm on the outer top of the pin bosses, 1 mm on the inner top edges, the back wall and bead, the front lip top (between the stop-bar posts) and round the bed edge. The bearing seats, pin bores, the stop-bar post tops and the -X end plate face where the bracket and belt guard bolt on stay sharp. The back wall now runs into the pin bosses; before, it stopped 0.5 mm short and left a thin slit at each end.
- **Stop bars:** 1 mm on the top edges and the front corners. The back end, which butts the back wall, stays square.
- **Motor bracket:** 1.5 mm on the motor plate, side web, top arm and mount plate edges. The faces against the motor and the end plate stay flat.
- **Belt guard:** 1 mm on its outer corners and top edges.
- **Lid frame:** 1 mm round the bottom, 1.5 mm round the top, and the corner blocks are rounded to match the ring.

Not chamfered: the rollers (their ends were already chamfered 0.5 mm), the GT2 pulleys and `fit_test`, which only gets the bed relief so it still measures what the real parts will be.

This revision also closes a gap in the `roller_drive` mesh, where the cone under the collar flange met the flange on the same plane. It was 194 loose pieces before and is now one solid.

### Revision 5 improvements

![Level 1 with the O-ring rollers, slotted stop-bar posts and the display cradle](rev5_detail.png)

Six changes, all made in `paint_roller.scad`. Nothing here has been test printed, so print `fit_test` first.

**Adjustable stop bars (fits other bottle lengths).** Both stop bars now sit in slots, so one deck takes any dropper bottle from 84 to 96 mm long (`bottle_l_min`, `bottle_l_max`). Lay a bottle in, slide the bar against it with about 1 mm of play, and tighten. The front screw is now an M3 × 30 that comes up from under the deck through a slotted post into the bar. Its head sits flush in a recess. The back screw goes through a slot in the back wall. The posts stand 5 mm out from the front of the deck so the slot walls stay thick, and the stop bars are 5 mm longer to match. The deck is now 128 mm deep at the posts, but the footprint doesn't change.

**O-rings instead of silicone sleeves.** Each roller core has three 45° grooves per bottle for NBR O-rings, 10 mm ID × 3 mm. That's 6 per roller and 24 per level. The rings stretch about 2 % onto a 10.2 mm root, which brings the outside diameter back to about 16 mm, so the bottles sit where they did before. The rings are at X = −64, −33 and −3 on the drive half and 33, 64 and 95 on the cap half, which suits every bottle length the stop bars can be set for. You no longer need to cut any tube.

**Ribs in the rail channels.** The flat inside faces of each rail are set back 0.8 mm, leaving narrow vertical ribs for the lifter to slide on: two on each flange and two on the back. The rib tips sit where the old faces were, so `fit_slide` means the same thing. There's less rubbing area, and a blob or a bit of elephant foot on one face no longer binds the lifter.

**Tunable yoke slot.** The slot for the crank-pin bearing was fixed at the bearing OD + 0.5 mm, which can click every time the stroke reverses. The gap is now `fit_yoke` (default 0.2). `fit_test` has a new coupon with slots at OD + 0.1, 0.2, 0.3 and 0.4 mm (1 to 4 notches), printed flat like the yoke. Choose the tightest slot the bearing rolls through freely, set `fit_yoke` to that value, and re-export.

**Pockets for the Bambu X1C feet.** The base floor has four pockets 28.6 mm across and 3 mm deep, so the 28 × 9 mm feet stand 6 mm proud. Each pocket has a 7.2 mm centre hole for the push-in stem, inside a boss so the floor isn't weakened. If your feet are the glued type, glue them into the pockets. They sit at X = ±86 and Y = ±60, about 39 mm in from the ends, because the yoke beams swing to within 4 mm of the floor at |X| = 102 to 117. The pocket roofs are 29 mm bridges, which the X1C handles without supports.

**Ender 3 display and knob.** `display = "ender3"` (the default) replaces the OLED window and encoder hole with a ribbon-cable slot and two screw holes. A new part, `display_cradle`, bolts to the front of the base and holds the stock Ender 3 display in its own case, leaning back 15°. The case slides in from the top and is held by 45° bevelled lips. There is a pocket behind it for the connector. The MIX button moves to the left end of the front wall (X = −100). **The case size (`disp_w`, `disp_h`, `disp_d` = 100 × 62 × 26 mm) is a guess. Measure your display and set these before you print the cradle.** Set `display = "oled"` to go back to the OLED.

### Revision 6: drive between levels and stop-bar clearance

![Drive end with the covers see-through: bevel gears, cross shafts and the belt between levels](rev6_drive.png)

Moving the revision 5 parts through a full rock cycle showed three clashes. This revision fixes them.

**The belt between levels now stays in line.** The levels stack straight up but tilt together, so a belt round pulleys on roller 2 (shafts along X) was pulled sideways by 90 mm × sin(tilt): up to 20 mm one way and 11 mm the other, on a 6 mm belt. Each level now has a short **cross shaft along Y**, the tilt axis. A 1:1 pair of 16-tooth bevel gears links roller 2 to it, and the GT2 220 belt runs between cross shafts. Rocking only moves those pulleys within the belt's own plane, their spacing stays exactly 90 mm, and there is still one roll motor.

- `roller_gear` replaces `double_pulley` on roller 2. It has the pulley for the roll motor belt and one bevel gear.
- `belt_gear` goes on the cross shaft. It has the mating bevel gear and two pulleys, V1 (level 1 to 2, Y = −37.5) and V2 (level 2 to 3, Y = −46).
- `drive_box` replaces `belt_guard`. It holds the cross shaft in two 625ZZ bearings, covers the gears and pulleys, and bolts to the end plate with four M3 screws. The belt itself is open for about 50 mm between boxes. A stack of 2 or 3 levels needs one box and one `belt_gear` on every level. A single level needs neither.

**The drive stop bar clears the corner rail.** In revision 5 its front post overlapped the front −X rail and lifter by about 7 × 4.5 mm. The front screw is now on a foot 14 mm inboard, so nothing in front of the deck comes near the rail. The bottle range is still 84 to 96 mm.

**The motor bracket clears the motor pulley.** The side web was 1 mm into the pulley's hub, so it now stops above it.

**Checks.** All 22 STLs are closed solids. With 3 levels, the moving parts were checked against each other, the belts, the rails, the lid and the base every 15° of crank angle, with the stop bar at both ends and the middle of its travel. Nothing overlaps, and the smallest gap between a deck and the rails is 0.5 mm. The gears turn through a full tooth without interference, with about 0.5 mm of backlash. Nothing has been test printed. Print `roller_gear` and `belt_gear` first and check that they mesh freely.

### Revision 7: one motor for rocking and rolling

Revision 7 moved to one motor in the base, driving a jackshaft, a worm for the rocking and a chain of belts for the rolling. It worked on paper but had too many parts, so revision 8 replaces the whole drive.

### Revision 8: one shaft, no belts

![The drive from the back, with the base and decks see-through](rev8_drive.jpg)

One upright 8 mm shaft behind the decks now drives everything. All belts, pulleys, tensioners, bevel gears, cross shafts, drive boxes and roller O-ring loops are gone.

| Step | Parts | Ratio |
| --- | --- | --- |
| Motor to shaft | `motor_pinion` 33T to the 35T gear on `shaft_worm` | 1.06 : 1 |
| Shaft to crankshaft (rocking) | one-start worm on `shaft_worm` to the 30T `crank_wheel` | 30 : 1 |
| Shaft to roller 4 (rolling) | three-start `level_worm` to the 10T gear on `roller_drive_geared` | 10 : 3 |
| Roller 4 to 3 to 2 | 14T gears on the rollers, 15T `link_idler` between them | 1 : 1 |

That makes one rock for every 9 roller turns, and 31.8 motor turns per rock.

- **Why it stays in mesh:** the decks only move along X and Z, so the back roller's distance to the shaft (in Y) never changes. Only the angle between worm and gear changes, from −7° to +13°. The level worm has 1.1 mm of backlash to allow for that.
- **Base:** still 62 mm tall. The motor stands beside the shaft on four posts, shaft down. The crankshaft moved 27.5 mm toward the back so that its wheel meets the worm. A 40 mm long motor reaches 3 mm into a pocket in the lid.
- **Deck:** a tunnel in the middle of the back wall lets the shaft through, with a hole for the hex key. All four roller rods are now 240 mm. The centre stop bar's back foot moved to X + 15 mm, clear of the tunnel.
- **Rollers:** they meet at X = 7 so that roller 4's gear sits right at the shaft. Each roller has four bottle O-rings instead of six; the two at the caps are gone.
- **Lid frame:** a pad at the back holds the top shaft bearing.
- **Home switch:** it mounts on the outer face of its post, next to the +X crank arm.

**Checks.** All 23 STLs are closed solids. With 3 levels, the moving parts, bottles, motor, shaft and electronics were checked against each other every 15° of crank angle, with the drive stop bar at both ends and the middle of its travel. Nothing overlaps. The smallest running gaps are 0.5 mm (deck to rails, yoke to base floor and lid slots). The level worm and its gear were checked every 30° of crank angle at five shaft positions each: the roller always has at least 3° of free play, so nothing binds. The base worm, the motor gears and the link gears also turn freely, with about 1° of play. Nothing has been test printed.
