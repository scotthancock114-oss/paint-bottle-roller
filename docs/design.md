# Paint Bottle Roller: design

Revision 11 · December 2026 · Scott Hancock

## Summary

A modular, lab-style roller-rocker for miniature paint. You start with a base plus 1 or 2 levels and can add up to **3 levels** of 6 bottles each. The levels are **90 mm apart, so you can reach in and load or grab bottles by hand**. **One motor in the base drives everything through one upright shaft, with no belt drive.** A worm at the bottom of the shaft raises and lowers the two ends of every level in opposition, by ±17 mm (about ±10°), and a worm at each level spins its rollers.

Revision 11 has **fewer than half the printed parts of revision 10**, with the same motion and drive. Rollers are one piece and drop in, decks bolt straight to the uprights, and the control board stays in its Ender case.

It is **built from Scott's three old Ender 3 style printers**. One of their control boards, a power supply and a display run it with the firmware they already have. Their extrusion makes the uprights, and they supply the motor, shaft, switch and screws. **The things to buy are filament, O-rings and perhaps a few T-nuts and screws** (see [BOM](#bom)).

| Stack | Bottles | Height | Printed parts |
| --- | --- | --- | --- |
| Base + 1 level | 6 | about 165 mm | 17 |
| Base + 2 levels | 12 | about 255 mm | 25 |
| Base + 3 levels (maximum) | 18 | about 345 mm | 33 |

Heights are at the top of the stroke with the uprights cut to length. With uncut uprights every version is about 390 mm tall. The rubber feet add 6 mm. Pictures are in the [main README](../README.md).

![The 2-level version](../render/2-level-roller.png)

The design assumes a 26 × 92 mm bottle. **Measure one before printing anything but the fit test.** The length sets the size of the base, lid, crankshaft, rollers and decks.

## Layout and dimensions

Axes: **X** is the bottle axis, with the caps toward +X. **Y** is depth, with the shaft at the back. **Z** is up.

| Part | Size | Contents |
| --- | --- | --- |
| Base (fixed) | 241 × 187 × 62 mm, corner guides to 86 mm | The motor, the foot of the shaft with its worm, the crankshaft and the home switch |
| Rock clearance | 30 mm | Room for the −X end of level 1 at the bottom of its stroke |
| Level (rocks) | 232 × 135 mm deck, 90 mm pitch | 4 rollers, 6 bottles, drip tray floor, bottle stops, link gears and a worm on the shaft |
| Frames (move up and down) | One at each end, at X = ±101.5 mm | A printed beam with a socket at each end, holding two uprights of 2020 extrusion. The levels bolt to the uprights |

Each level leaves about 48 mm between the top of a bottle and the underside of the level above.

## Loading and unloading by hand

The 90 mm level pitch replaces the pull-out drawers from the previous revision. It costs 40 mm of height per level but needs no slides, clutches or extra width, and it leaves room for one straight shaft up the back.

- **Open front:** each deck has a full-height back wall but only a 10 mm lip at the front, and the uprights sit at the corners. Reach in from the front at any level.
- **Front valley:** lift the bottle straight up and out.
- **Middle and back valleys:** lift the bottle about 20 mm so it clears the rollers, then slide it forward over the front rollers. The 48 mm of hand room above the bottles allows for this.
- **Cap end:** the end plate comes up to about 3 mm below the top of the bottles, so lift the outer bottles about 25 mm to take them out over it.
- **Stop first:** let the file finish, or choose Stop print, before reaching in. A finished session parks caps up at about +12°, so bottles you drop in roll back against the drive-end stop.
- **Pinch points:** the frames at the four corners move ±17 mm. Keep fingers out of the corners while it rocks. Also keep fingers away from the turning shaft at the back and the gears in the middle of each level. The motor runs at low current, but treat it like any moving machine.

## Roller geometry

Each level has 4 rollers, 16 mm in diameter at 29 mm pitch, running the length of the deck. They form 3 valleys, and each valley holds 2 bottles end to end with both caps toward the loading end. Each bottle sits at a 43.7° contact angle with a 3 mm gap to its neighbours.

```latex
\sin\theta = \frac{p/2}{(D+d)/2} = \frac{14.5}{21} = 0.690 \;\Rightarrow\; \theta = 43.7^\circ \qquad h = \sqrt{21^2 - 14.5^2} = 15.2\ \text{mm}
```

Here D = 26 mm is the bottle, d = 16 mm is the roller (14 mm, with O-rings standing 1 mm proud), p = 29 mm is the pitch, and h is the height of the bottle centre above the roller centres.

- **Gaps:** neighbouring bottles are p − D = 3 mm apart, so the labels never touch. The 13 mm gap between rollers is far too small for a bottle to fall through.
- **Other bottle sizes:** a 24 mm bottle sits at 46.5° with a 5 mm gap, and a 27 mm bottle at 42.4° with a 2 mm gap. Both work.
- **Stacking:** inside one 90 mm level there's a 3 mm floor, roller centres at 14 mm, bottle centres at 29.2 mm and bottle tops at 42.2 mm. That leaves about 48 mm under the next floor, enough to reach in and lift bottles out by hand.
- **End stops:** posts in the middle of the deck and the two end plates stop the bottles, with 0.5 mm of play at each end. Both spaces are the same length, 97 mm between the stops, and sit the same distance from the middle. Each stop has a small domed bumper on the bottle's axis, so the contact is at the centre of the cap or base, where nothing rubs. The posts are part of the deck, so the deck fits one bottle length, and a shorter bottle slides by the difference.

**How a roller is built:** one printed part, 225 mm long, with an 8 mm end for a 608ZZ bearing at each side and one gear exactly in the middle. The two halves match, so it fits either way round. All four on a level are the same. It prints standing up, so its layers run across it. The load is only a few bottles, so the stress stays low, but a knock could snap an end.

**Lifting out:** the bearings snap into slots that are open at the top. Pull a roller straight up at both ends to take it out, and turn it a little as its gear comes out of mesh.

**Grips:** three O-rings under each bottle on every roller, so 6 per roller and 24 per level. Each half of a roller has four matching grooves, 14, 38, 54 and 78 mm from the end of the bottle. With both caps toward +X, fill the three nearest each bottle's base and leave the one under its thin cap empty. The size is AS568-111, 7/16" × 5/8" × 3/32" (10.77 × 2.62 mm). They stretch about 2 % over 11 mm grooves, need no glue, and stand at about 16.2 mm. Metric 11 × 2.5 mm rings also fit.

## Drive (one motor, one shaft, no belts)

The motor is **one spare Ender 3 NEMA 17** (up to 40 mm long), standing shaft down in the base. A 33 : 35 pair of printed gears turns **one 8 mm vertical shaft**, the Ender's lead screw, at X = 0, Y = 58. The shaft does both jobs:

- **Rocking:** a one-start worm in the base turns a 30-tooth wheel on the crankshaft, 30 : 1.
- **Rolling:** a three-start worm at each level turns a 12-tooth gear on roller 4 (the back roller), 4 : 1.

**Why the rocking doesn't upset the mesh:** a deck only moves along its length and height (X and Z), never in Y. So roller 4 keeps exactly the same distance from the shaft at every tilt. Only the angle between worm and gear changes, from −7° to +12°, and the worm's backlash allows for it. The shaft is on the middle line of the deck, where the height hardly changes, so the rolling speed stays almost even over each rock.

**Inside a level:** two 11-tooth idlers mesh with the same 12-tooth gears and link rollers 4, 3 and 2, so all three turn the same way at the same speed. Roller 1 (the front one) turns freely, and the front bottles are driven by roller 2.

**Fixed ratio:** one rock takes 7.5 roller turns, 30 shaft turns or 31.8 motor turns: 13.8 s at 20 RPM on the bottles, 28 s at 10 RPM and 7 s in 40 RPM boost. To change it, change the starts on the level worm (`lw_n`) or the teeth on the roller gear or crank wheel.

**Speed:** the target is 20 RPM at the bottle. That needs 32.5 RPM at the rollers, 130 RPM at the shaft and 138 RPM at the motor, or 7353 steps a second.

**Holding:** the base worm should not turn backwards, so the levels should stay where they stop with the power off. Check this on the first build, because grease lowers the friction.

**Shaft support:** two 608ZZ bearings, in the base floor and the lid. The back wall of each deck's tunnel steadies the shaft higher up.

## Rocking (end frames, like a lab roller-rocker)

There is no centre pin. Each deck hangs at its four corners from four **uprights of 2020 extrusion**, two at each end. A printed frame joins each pair and slides in guides in the corners of the base. The ends move up and down in opposition, so the deck tilts about its own middle.

- **Crankshaft:** a printed 7.9 mm shaft in one piece with its +X arm. The −X arm is keyed on by a flat and held by a grub screw, 180° from the other, r = 17 mm. Each crank pin is an M5 bolt with a 625ZZ bearing in a slot in the frame (a Scotch yoke). The whole crankshaft drops into two open towers with its 608ZZ bearings on it, and ribs under the lid hold them down.
- **Pivots:** each deck corner holds a 625ZZ bearing. An M5 × 12 screw clamps the bearing's inner ring to a T-nut in the upright, with a 1 mm shim on each side, so the deck turns on the bearing. The seats at the cap end are slots, because the pivots move about 5 mm further apart as the deck tilts. No drilling is needed.
- **Caps-up bias:** the +X pivots are bolted 10 mm higher than the −X ones, so the decks sit at +3° at mid-stroke. The two frames are the same height.
- **Identical motion on every level:** all decks hang from the same four uprights.
- **Home and park:** a flag on the +X crank arm trips the endstop with the caps at the top. After a session the motor turns slowly on until it trips.

Tilt at crank angle φ: h\_R = 5.3 + 17 sin φ, h\_L = −h\_R, tilt = atan((h\_R − h\_L) / 203 mm).

![Caps up at 12° and caps down at 7°](../render/rocking.png)

## Torque

These are estimates.

| Load, 3 levels | At the motor |
| --- | --- |
| Rolling: bearings, link gears and 18 bottles, about 45 mNm at the rollers, through a worm about 45 % efficient | about 25 mNm |
| Rocking: about 90 mNm at the crankshaft, through a worm about 17 % efficient | about 17 mNm |
| Shaft bearings | a few mNm |
| **Total** | **about 45 mNm** |

The motor gives roughly 0.2 Nm at this speed, so there should be about 4× margin. The most stressed printed rod is the crankshaft: a 10 N load on one crank gives about 6 MPa in bending, against roughly 40 MPa or more for PETG along the layers.

## Paint handling

- **Agitator balls (optional):** two 6 mm **316 stainless** balls per bottle speed up mixing if your bottles have none. Avoid 52100 chrome steel, which rusts in water-based paint. They aren't on the shopping list, because the machine works without them.
- **Leaks:** all caps point to +X and the deck is biased +3° caps up, so paint sits away from the dropper tip. Close caps firmly. Parking always ends caps up.
- **Drip trays:** each deck floor is a shallow tray under the rollers, so a leak stays on its own level and wipes out.
- **No walking off:** bottles touch axis-centred bumpers at both ends of each valley. Reversing direction each cycle also cancels creep.
- **No label wear:** bottles ride on O-rings, all rollers turn at the same surface speed, and the link gears keep the driven rollers in step.
- **Is rocking needed?** Rolling alone keeps pigment suspended, but it leaves a ring of settled paint near the shoulder and the tip. A slow rock moves the agitator balls end to end and clears it. Rocking runs whenever the bottles roll.

## BOM

### To buy

| Part | Cost |
| --- | --- |
| PETG filament, roughly 1.2, 1.5 or 1.9 kg for 1, 2 or 3 levels | what you have, or ~$15 a kg |
| #111 nitrile O-rings, 7/16" × 5/8" × 3/32": 24 per level | a pack of 100 covers 3 levels |
| M5 T-nuts for 2020 extrusion: 4 per level | only if the Enders have too few |
| M5 × 12 button-head screws: 4 per level | or cut longer Ender ones to 12 mm |

That is the whole list, provided one of the three control boards works with the motion files.

### From the Enders

Lengths are for a standard Ender 3, so check yours.

| Part | Needed for 3 levels | One printer has |
| --- | --- | --- |
| Control board, 24 V power supply, display and cables | 1 set | 1 set |
| NEMA 17 motor | 1 | 4 |
| 8 mm lead screw, cut to 140 / 230 / 320 mm | 1 | 1, about 400 mm |
| 2020 extrusion for the uprights, 120 / 210 / 300 mm | 4 | 2: the X beam (345 mm) and the top bar (330 mm) |
| Endstop switch | 1 | 3 |
| M5 × 25 to 30 bolts and lock nuts, and thin shims from the wheels | 2 of each | plenty |
| M4 × 16 screws | 10: 4 for the frames, 2 per level for the idlers | some |
| M3 screws and grub screws | see the [hardware list](../cad/README.md#hardware-the-printed-parts-need) | plenty |
| 625ZZ bearings, from the wheels | 14: 2 crank pins, 4 per level | plenty |
| 1 mm shims for M5, from the wheels (or washers up to 10 mm across) | 26: 8 per level, 2 on the crank pins | some |

So strip **two printers** for a 2 or 3 level machine. One gives enough for 1 level, except for two uprights.

### From your bearings and spares

- 608ZZ bearings: 12, 20 or 28 for 1, 2 or 3 levels. If you run short, `bushing` is a printed stand-in for the rollers.
- Four Bambu X1C rubber feet.

### Not used, and why

- **Belts and pulleys:** the printed gears do the job without belt tension to set, and O-rings replace the belt strips.
- **The bare lead screw as the worm at each level:** the levels tilt too far. The gear teeth would have to be so thin that almost nothing is left of them.
- **Wheels and more extrusion:** a full extrusion frame would need more cutting and more parts, and would be larger than the printed base.
- **Hotends, heated beds and their fans:** leave them unplugged.

## Printed parts

The STLs, quantities and settings are in [cad/README.md](../cad/README.md#print-list): 9 parts once and 8 per level, plus `display_stand` if you want the screen on the front. PETG throughout, no supports. Every part is chamfered except at bearing seats, screw holes and gear teeth, where a chamfer would spoil the fit.

## Electronics, wiring and pinout

Everything plugs into an Ender board with its own cables. Nothing is soldered.

| Socket on the board | Plug in |
| --- | --- |
| X motor | The roller's motor |
| X endstop | The home switch in the base |
| Display ribbon | The Ender display |
| Power in | The 24 V supply's lead |
| Y and Z motors and endstops, extruder, heaters | Leave empty |

- **Leave the Y endstop socket empty.** Newer firmware also homes Y after you press Stop. An empty socket reads as "already home", so nothing happens.
- **Power supply:** keep it in its original metal case with its cover and switch on, and stand it beside or behind the machine. It has live mains terminals inside. Never run it with the terminals bare. Check that the voltage switch on its side is set for your country.
- **Which board:** any of the three should do, since the files use only standard commands. Use the quietest one.
- **Mounting:** the board stays in its Ender case, beside or behind the machine, so nothing has to be measured. Only the motor and switch cables go into the base, through the slot at the back. To put a board inside instead, set `board_bay = true` in the CAD, which brings back the bay and `board_plate` from revision 10.

- **Display:** it sits beside the machine on its ribbon cable, or its bare screen goes on the front in the optional holder below.

### Optional: Ender 3 screen on the front

![The Ender 3 screen on the front of the base](../render/with-display.png)

One extra part, `display_stand`, holds the bare stock Ender 3 screen board and its knob. The Ender's metal bracket is not used. Four M3 × 12 screws from behind hold the board on posts, with the screen in a window. A hook on each side of the holder then goes into a slot in the front of the base: push it on, then down. The hooks wedge on the wall, so it does not rattle. Those slots are in every base, so the screen can be added or taken off without tools.

- **Size:** 100 mm wide, and it adds 69 mm at the front, so the machine is 256 mm deep. The face leans back 20° from upright, because a flatter face would stick out further. Its top is about 22 mm above the base top, below the bottles on level 1.
- **Printing:** face down, no supports. The face comes off the print bed smooth. About 65 g.
- **Cable:** the ribbon leaves at either side, through a notch against the base. The stock one is 470 mm long, so stand the control board beside the machine, not behind it.
- **Which screens fit:** the stock Ender 3 one, with the blue screen and the knob at the lower right. The sizes come from [Creality's published 3D model](https://github.com/CrealityOfficial/Ender-3): a board 93 × 87 mm, with four holes 87.9 mm apart across and 64.9 mm apart up. Check yours before you print, because copies and later models such as the V2 differ. For another board, change `disp_hole`, `disp_win` and `disp_knob`.
- **Checked:** the holder was fitted around Creality's own 3D model of the board. The board slides straight in from behind, a screwdriver reaches all four screws, and the moving levels stay at least 20 mm away. It has not been test printed.

## Firmware and controls

**The Ender board keeps the firmware it has.** It plays a motion file from its SD card, as if it were printing. The files are in [`firmware/ender-sdcard/`](../firmware/ender-sdcard/README.md).

| File | What it does |
| --- | --- |
| `MIX.GCO` | One session of about 10 minutes at 20 RPM |
| `BOOST.GCO` | About 4 minutes at 40 RPM |
| `AUTO.GCO` | A session every 6 hours for 30 days |

- **Start:** choose Print from the display's menu and pick a file. **Stop:** choose Stop print. During a wait it can take up to 30 s to react. Older firmware stops where it is, and newer firmware should turn on to caps up.
- **Speed:** turn the knob on the status screen, as for a print. That changes the rolling and the rocking together.
- **Parking:** each session starts by turning until the home switch trips, with the caps up. It then runs the same distance forward and back, so it ends caps up too, and switches the motor off.
- **Other settings:** `make_gcode.py` writes new files with your own speed, times and schedule.
- **Checked:** the files were run through a small simulation of the limits in Marlin 1.1.9 and 2.0.9, whose source was read for the homing, stop and temperature rules. **They have not been run on a real board yet.** Creality's own versions may differ.

If none of the boards works, [an ESP32 version](../firmware/esp32-fallback/README.md) is kept as plan B.

## Assembly and adding a level

**Crankshaft, on the bench**

1. Slide onto `crank_shaft`, in this order: a 608ZZ, `crank_wheel` (hub toward the arm), a second 608ZZ, and `crank_arm`. The flat sets the arm half a turn from the other one. Leave both grub screws loose.
2. Push an M5 bolt through each arm from its inner side, head in the flat seat. Add a thin shim, a 625ZZ and a lock nut.

**Base**

3. Fit `motor_pinion` to the motor, lower the motor onto its posts shaft down, and screw it from below with M3 × 20.
4. Press a 608ZZ into the floor seat and stand `shaft_worm` on it, in mesh with the pinion. Fit the home switch to its post, screws loose. Lead the motor and switch cables out through the slot at the back. Grease the teeth.
5. Put each crank pin's bearing into its frame's slot, hold the crankshaft and both frames level, and lower them into the base together. The frames go down the corner guides and the 608ZZ bearings into the open towers. When the wheel reaches the worm, turn `shaft_worm` by hand to wind it down.
6. Centre the wheel on the worm and tighten its grub screw, then the one in `crank_arm`, with the arms just clear of the bearings. Turn the worm through a whole rock (30 turns). With the +X end at the top, slide the home switch until the flag trips it, and tighten its screws.
7. Press a 608ZZ into the underside of the lid and screw the lid down. Its ribs hold the crankshaft bearings.
8. Push the lead screw down through the lid and `shaft_worm` into the floor bearing. Tighten both grub screws through the hole in the back of the base.
9. Push an upright into each frame socket, right to the bottom, and clamp it with an M4 screw.

**Each level**

10. Drop the two idlers into the slots in the back two centre stops and put an M4 × 16 through each from the −X side, just loose enough to spin. Put a 625ZZ in each corner seat of the deck. From inside, push an M5 × 12 with a shim through each one, then add a second shim and a T-nut, a turn or two on.
11. Lower the deck over the uprights and the shaft, with the four T-nuts sliding down the slots.
12. Set the height of each pivot screw above the top of its frame socket, and tighten it from inside the deck. All four must be right, or the deck twists.

| Level | −X end | +X end (caps) |
| --- | --- | --- |
| 1 | 24 mm | 34 mm |
| 2 | 114 mm | 124 mm |
| 3 | 204 mm | 214 mm |

13. Slide a level worm down the shaft into the deck's tunnel, hub down.
14. Roll six O-rings onto each roller, in the grooves nearest each bottle's base, and slide a 608ZZ onto each end. Snap the rollers into their slots. Turn the back one a little so it winds onto the worm.
15. With the deck near mid-stroke, set the worm level with the back roller and tighten its grub screw from behind, just under the deck. Grease the teeth. Do this before adding the next level.

**Lengths:** the shaft is 140, 230 or 320 mm for 1, 2 or 3 levels, and the uprights are 120, 210 or 300 mm. If you expect to add levels, cut for 3 at the start. The uprights can also stay uncut, as long as the two at each end match.

## Test checklist

- [ ] The board starts and shows its normal screen with only the motor, switch and display plugged in, and no temperature error.
- [ ] `M119` or a trial Home X shows that the switch works. The motor should stop with the caps up.
- [ ] One finished roller turns freely in its bearings and doesn't wobble.
- [ ] Every roller snaps in, stays in while it runs, and lifts out without force.
- [ ] The motor is warm, not hot, after 10 minutes.
- [ ] Turning the drive shaft by hand moves everything smoothly, and both ends move in opposition.
- [ ] With the power off and all bottles loaded, the levels stay where they are at any angle.
- [ ] The level worms turn freely at both ends of the rock, with no tight spot.
- [ ] No pivot screw, T-nut, crank arm or O-ring has moved after a 10 min session.
- [ ] The stack doesn't sway enough to rub or rattle.
- [ ] The worms and gears show no heavy wear after 5 hours.
- [ ] Tilt is about ±10° with a +3° caps-up bias, the same on every level.
- [ ] Rollers 2, 3 and 4 on every level turn the same way.
- [ ] A marked bottle turns about 20 times a minute.
- [ ] A session ends caps up with the motor off.
- [ ] AUTO.GCO starts its second session on time.
- [ ] Every bottle can be lifted out by hand without touching the level above.
- [ ] With 3 levels and 18 bottles, the motor doesn't skip at 40 RPM boost.
- [ ] Leak test: one bottle of water with a loose cap for one session leaves only the drip tray wet.

## v2 ideas

- Swappable roller pitch plates for 35 ml AK and Scale75 bottles and for wider bottles.
- A cam-profiled crank for a dwell at each end of the rock, as some lab rockers do.
- A clear acrylic dust cover over the stack.
- An injection-friendly redesign of the deck if you want to make several.
