# Printed parts (CAD)

Parametric OpenSCAD models of every printed part, with STLs ready to slice.

![3-level assembly](assembly.png)

- `paint_roller.scad`: all parts in one file. Parameters (bearing type, fits, bottle size) are at the top.
- `assembly.scad`: the whole stack for checking fits. Set `levels` (1 to 3) and `phi` (crank angle) at the top.
- `export.sh`: re-exports every STL into `stl/` after you change a parameter.
- `stl/`: the STLs, already turned onto the bed in their print orientation.

## Designed for FDM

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

## Fewer parts (revision 3)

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

## Chamfered edges (revision 4)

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

## Revision 5 improvements

![Level 1 with the O-ring rollers, slotted stop-bar posts and the display cradle](rev5_detail.png)

Six changes, all made in `paint_roller.scad`. Nothing here has been test printed, so print `fit_test` first.

**Adjustable stop bars (fits other bottle lengths).** Both stop bars now sit in slots, so one deck takes any dropper bottle from 84 to 96 mm long (`bottle_l_min`, `bottle_l_max`). Lay a bottle in, slide the bar against it with about 1 mm of play, and tighten. The front screw is now an M3 × 30 that comes up from under the deck through a slotted post into the bar. Its head sits flush in a recess. The back screw goes through a slot in the back wall. The posts stand 5 mm out from the front of the deck so the slot walls stay thick, and the stop bars are 5 mm longer to match. The deck is now 128 mm deep at the posts, but the footprint doesn't change.

**O-rings instead of silicone sleeves.** Each roller core has three 45° grooves per bottle for NBR O-rings, 10 mm ID × 3 mm. That's 6 per roller and 24 per level. The rings stretch about 2 % onto a 10.2 mm root, which brings the outside diameter back to about 16 mm, so the bottles sit where they did before. The rings are at X = −64, −33 and −3 on the drive half and 33, 64 and 95 on the cap half, which suits every bottle length the stop bars can be set for. You no longer need to cut any tube.

**Ribs in the rail channels.** The flat inside faces of each rail are set back 0.8 mm, leaving narrow vertical ribs for the lifter to slide on: two on each flange and two on the back. The rib tips sit where the old faces were, so `fit_slide` means the same thing. There's less rubbing area, and a blob or a bit of elephant foot on one face no longer binds the lifter.

**Tunable yoke slot.** The slot for the crank-pin bearing was fixed at the bearing OD + 0.5 mm, which can click every time the stroke reverses. The gap is now `fit_yoke` (default 0.2). `fit_test` has a new coupon with slots at OD + 0.1, 0.2, 0.3 and 0.4 mm (1 to 4 notches), printed flat like the yoke. Choose the tightest slot the bearing rolls through freely, set `fit_yoke` to that value, and re-export.

**Pockets for the Bambu X1C feet.** The base floor has four pockets 28.6 mm across and 3 mm deep, so the 28 × 9 mm feet stand 6 mm proud. Each pocket has a 7.2 mm centre hole for the push-in stem, inside a boss so the floor isn't weakened. If your feet are the glued type, glue them into the pockets. They sit at X = ±86 and Y = ±60, about 39 mm in from the ends, because the yoke beams swing to within 4 mm of the floor at |X| = 102 to 117. The pocket roofs are 29 mm bridges, which the X1C handles without supports.

**Ender 3 display and knob.** `display = "ender3"` (the default) replaces the OLED window and encoder hole with a ribbon-cable slot and two screw holes. A new part, `display_cradle`, bolts to the front of the base and holds the stock Ender 3 display in its own case, leaning back 15°. The case slides in from the top and is held by 45° bevelled lips. There is a pocket behind it for the connector. The MIX button moves to the left end of the front wall (X = −100). **The case size (`disp_w`, `disp_h`, `disp_d` = 100 × 62 × 26 mm) is a guess. Measure your display and set these before you print the cradle.** Set `display = "oled"` to go back to the OLED.

## Revision 6: drive between levels and stop-bar clearance

![Drive end with the covers see-through: bevel gears, cross shafts and the belt between levels](rev6_drive.png)

Moving the revision 5 parts through a full rock cycle showed three clashes. This revision fixes them.

**The belt between levels now stays in line.** The levels stack straight up but tilt together, so a belt round pulleys on roller 2 (shafts along X) was pulled sideways by 90 mm × sin(tilt): up to 20 mm one way and 11 mm the other, on a 6 mm belt. Each level now has a short **cross shaft along Y**, the tilt axis. A 1:1 pair of 16-tooth bevel gears links roller 2 to it, and the GT2 220 belt runs between cross shafts. Rocking only moves those pulleys within the belt's own plane, their spacing stays exactly 90 mm, and there is still one roll motor.

- `roller_gear` replaces `double_pulley` on roller 2. It has the pulley for the roll motor belt and one bevel gear.
- `belt_gear` goes on the cross shaft. It has the mating bevel gear and two pulleys, V1 (level 1 to 2, Y = −37.5) and V2 (level 2 to 3, Y = −46).
- `drive_box` replaces `belt_guard`. It holds the cross shaft in two 625ZZ bearings, covers the gears and pulleys, and bolts to the end plate with four M3 screws. The belt itself is open for about 50 mm between boxes. A stack of 2 or 3 levels needs one box and one `belt_gear` on every level. A single level needs neither.

**The drive stop bar clears the corner rail.** In revision 5 its front post overlapped the front −X rail and lifter by about 7 × 4.5 mm. The front screw is now on a foot 14 mm inboard, so nothing in front of the deck comes near the rail. The bottle range is still 84 to 96 mm.

**The motor bracket clears the motor pulley.** The side web was 1 mm into the pulley's hub, so it now stops above it.

**Checks.** All 22 STLs are closed solids. With 3 levels, the moving parts were checked against each other, the belts, the rails, the lid and the base every 15° of crank angle, with the stop bar at both ends and the middle of its travel. Nothing overlaps, and the smallest gap between a deck and the rails is 0.5 mm. The gears turn through a full tooth without interference, with about 0.5 mm of backlash. Nothing has been test printed. Print `roller_gear` and `belt_gear` first and check that they mesh freely.

## Revision 7: one motor for rocking and rolling

Revision 7 moved to one motor in the base, driving a jackshaft, a worm for the rocking and a chain of belts for the rolling. It worked on paper but had too many parts, so revision 8 replaces the whole drive.

## Revision 8: one shaft, no belts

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

## Print list

PETG, 0.4 mm nozzle, 0.2 mm layers, 4 walls, 25 % gyroid unless noted. Every part fits a 256 × 256 mm bed (the largest is the 250 × 160 mm base shell). No part needs supports.

### Base kit (print once)

| STL | Qty | Notes |
| --- | --- | --- |
| `fit_test` | 1 | Print first. Bearing seats at −0.1/0/+0.1/+0.2 mm (1 to 4 notches), 5.0 to 5.3 mm rod holes, M4 and M3 holes, an M3 nut trap, a short ribbed rail with a lifter stub to check the sliding fit, and the yoke-slot coupon (`fit_yoke`) |
| `base_shell` | 1 | Floor down. Crank towers, shaft bearing seat, motor posts, PCB standoffs, endstop post, four foot pockets, and the display ribbon slot and MIX button hole in the front wall |
| `display_cradle` | 1 | Holds the Ender 3 display case on the front of the base. Prints on its mounting plate. Measure your display first (`disp_w`, `disp_h`, `disp_d`) |
| `base_lid` | 1 | Flat, rail tongues up. Holds the four guard rails and, underneath, the middle shaft bearing |
| `crank_arm_cap` | 1 | +X arm with the home flag. 100 % infill |
| `crank_arm_drive` | 1 | −X arm. 100 % infill |
| `yoke_lifter_cap` | 1 | +X yoke beam with both level 1 lifters (108.5 mm, carry the caps-up bias). Lies flat on its outer face. 6 walls |
| `yoke_lifter_drive` | 1 | −X yoke beam with both level 1 lifters (97 mm). 6 walls |
| `crank_wheel` | 1 | 30T worm wheel on the crankshaft. Gear side down, 0.12 mm layers, 100 % infill |
| `shaft_worm` | 1 | 35T gear and base worm. Stands on its gear, 0.12 mm layers, 100 % infill |
| `motor_pinion` | 1 | 33T gear on the motor shaft. Teeth down, 0.12 mm layers |
| `rail_L1` | 4 | First guard-rail segment (104 mm), standing upright on its 28 × 20 mm footprint |
| `lid_frame` | 1 | Sits on the top rail tongues and holds the top shaft bearing |

### Per level (print once for each level)

| STL | Qty | Notes |
| --- | --- | --- |
| `deck` | 1 | Tray side down, 244 × 134 mm. Shaft tunnel in the back wall. End plates included: −X has round deck-pin holes, +X has slotted ones and the domed bottle stops |
| `stop_bar_drive` | 1 | Drive-end bottle stop, slides 32 mm for bottles of 84 to 96 mm |
| `stop_bar_centre` | 1 | Centre stop between the two bottles in each valley, slides 12 mm |
| `roller_drive` | 3 | Drive half of rollers 1 to 3: 12 mm core with two bottle O-ring grooves, a 14T link gear and the grub hub. 121 mm, standing on the core end. Use a brim |
| `roller_drive_geared` | 1 | The same for roller 4, with the 10T worm gear at the core end. Stands on that gear. 0.12 mm layers, use a brim |
| `roller_cap` | 4 | Cap half of each roller: 12 mm core with two bottle O-ring grooves and the end spacer. 106 mm, standing on the core end. Use a brim |
| `level_worm` | 1 | Three-start worm on the drive shaft. Stands on its hub, 0.12 mm layers, 100 % infill |
| `link_idler` | 2 | 15T gear between two rollers. Flat face down |

### Extra parts for each of levels 2 and 3

| STL | Qty | Notes |
| --- | --- | --- |
| `rail` | 4 | 90 mm guard-rail segment |
| `lifter` | 4 | 90 mm lifter segment with a lap joint. 6 walls |

## Hardware the printed parts need

| Item | Where | Qty |
| --- | --- | --- |
| 5 mm rod, 240 mm | Rollers | 4 per level |
| 8 mm rod, or the Ender 3 lead screw: 175, 265 or 355 mm | Drive shaft for 1, 2 or 3 levels | 1 |
| 608ZZ (8 × 22 × 7 mm) | Drive shaft: base floor, base lid, lid frame | 3 |
| 5 mm rod, 202 mm | Crankshaft | 1 |
| 625ZZ (or MR105ZZ) | 8 per level, 2 crankshaft, 2 crank pins | 8 per level + 4 |
| M5 × 20 bolt + nut + 2 washers | Crank pins | 2 |
| M4 × 16 screw | Link idlers, threads into the end plate | 2 per level |
| M4 × 20 SHCS + nut | Deck pins | 4 per level |
| M3 grub screw + nut | Crank arms | 2 |
| M3 × 6 grub screw | Threads into the plastic: rollers (4 per level), `level_worm` (1 per level), `shaft_worm` (2), `crank_wheel`, `motor_pinion` | 5 per level + 4 |
| M3 × 20 | Motor, up through the base floor and posts | 4 |
| M3 countersunk × 8 to 12 | Lifter laps, lid | 8 per lap joint + 6 |
| M3 × 30 + nut | Rail stacking joints (cross bolts) | 4 per level + 4 |
| M3 × 30 | Stop bars, front (up from under the deck) | 2 per level |
| M3 × 8 to 16 | Stop bars (back, 2 per level), PCB, endstop, display cradle (2) | ~8 + 2 per level |
| Bambu X1C rubber feet, 28 × 9 mm | Base floor pockets | 4 (owned) |
| 74HCT125 + 10-pin IDC socket or the Ender ribbon | Ender 3 display | 1 |
| NBR O-ring 10 × 3 mm | Bottle rings on the roller cores | 16 per level |

## What changed from the design doc

Turning the concept into parts moved some numbers. Everything is a parameter, so these can be changed back.

- **Base is 250 × 160 × 62 mm** (was 260 × 152 × 55). 250 mm fits the X1C bed in one piece. The extra height fits the crank, which needs 38 mm of stroke plus a 24 mm Scotch-yoke beam. The yoke beams rise a few mm through slots in the base lid at the top of their stroke.
- **Rock clearance is 32 mm** (was 20). With the 3° caps-up bias and the deck ends reaching past the lifters, the −X end of level 1 drops about 30 mm at the bottom of its stroke, not 19. Heights to the top of the lid frame are now about 180 / 270 / 360 mm for 1 / 2 / 3 levels.
- **The caps-up bias is split ±5.8 mm** (the +X lifters are 11.5 mm longer than the −X ones). The doc's "+X pair 5.8 mm longer" gives only 1.5°; this gives the intended 3°.
- **Deck is 244 mm long** (was 228) so two 92 mm bottles, the drive collars and three domed stops fit with about 3.7 mm spare per bottle. It still fits the bed.
- **One motor in the base drives everything** (revision 7), through one upright shaft (revision 8). The doc's separate roll and rock motors are gone.
- **There are no belts** (revision 8). The crankshaft is 5 mm rod in 625ZZ, matching the low-cost BOM.
- **The deck pins sit 32 mm above the deck floor**, above the rollers, in bosses on the end plates.

## Assembly notes

- The crank arms are set exactly 180° apart with their grub screws. File a small flat on the shaft for each grub.
- Lifter segments overlap by 20 mm. The upper segment has slotted holes: slide it until its deck sits exactly 90 mm above the one below, then tighten the countersunk M3s.
- **Motor:** fix `motor_pinion` to the motor shaft, teeth toward the motor, 1.5 mm off the motor's face. Lower the motor onto the posts and screw it from below.
- **Base worm and crank wheel:** stand `shaft_worm` on the floor bearing first, then bring `crank_wheel` in beside it and push the crankshaft through the towers and the wheel. Centre the wheel on the worm, tighten its grub, and grease the teeth.
- **Drive shaft:** it goes in from the top once the lid is on. Turn the shaft until each grub screw on `shaft_worm` lines up with the hole in the back wall of the base, then tighten. File a small flat for each grub. If you use the lead screw, file the thread flat there.
- **Level worms:** slide each one down the shaft with its hub up and turn it into mesh with the back roller. Its grub screw should line up with the hole in the deck's tunnel when the deck is near mid-stroke. A millimetre or two up or down doesn't matter.
- Rails stack with a tongue in a notch and one M3 × 30 bolt across each joint. The lid frame just sits on the top tongues.
- Fit the rollers before the stop bars. Press the 8 bearings into the end-plate seats from inside the tray, roll the 10 × 3 O-rings into the core grooves, lay each roller's two halves in place (drive half at −X), then push the rod in from outside through the −X bearing, both halves and the +X bearing. Tighten the collar grub, then fit the stop bars: back screw through the wall slot, front M3 × 30 up through the post slot. Set them against a bottle and tighten.
- The yoke + lifter U drops in from above through the lid slots. Fit the crank-pin bearing in its slot and push the M5 bolt through the crank arm.
- The deck pins are M4 bolts locked to the lifter with a nut. They turn freely in the end-plate bosses. The cap-end holes are slots, because the pin spacing changes as the deck tilts.
- Push the four feet into the floor pockets. Bolt the display cradle on with two M3s from inside the base before fitting the electronics.
- Check the endstop post, the DC jack hole (11.2 mm), the USB slot position, the ribbon slot and the MIX button hole against your actual parts before printing the base shell. Their positions are parameters near the top of the base section.
