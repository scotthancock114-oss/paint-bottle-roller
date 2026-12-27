# Paint Bottle Roller: design

Revision 10 · December 2026 · Scott Hancock

## Summary

A modular, lab-style roller-rocker for miniature paint. You start with a base plus 1 or 2 levels and can add up to **3 levels** of 6 bottles each. The levels are **90 mm apart, so you can reach in and load or grab bottles by hand**. **One motor in the base drives everything through one upright shaft, with no belt drive.** A worm at the bottom of the shaft raises and lowers the two ends of every level in opposition, by ±17 mm (about ±10°), and a worm at each level spins its rollers.

Revision 10 is **built from Scott's three old Ender 3 style printers**. One of their control boards, a power supply and a display run it with the firmware they already have. Their extrusion makes the uprights, their belts become the rubber grips on the rollers, and they supply the motor, shaft, switch and screws. **The only things to buy are filament and glue** (see [BOM](#bom)).

| Stack | Bottles | Height | Printed parts |
| --- | --- | --- | --- |
| Base + 1 level | 6 | about 165 mm | 34 |
| Base + 2 levels | 12 | about 255 mm | 56 |
| Base + 3 levels (maximum) | 18 | about 345 mm | 78 |

Heights are at the top of the stroke with the uprights cut to length. With uncut uprights every version is about 390 mm tall. The rubber feet add 6 mm. Pictures are in the [main README](../README.md), and there is a [video](../render/paint-roller-2-level.mp4).

![The 2-level version](../render/2-level-roller.png)

The design assumes a 26 × 92 mm bottle. **The bottle stops are fixed, so measure one before printing the decks.**

## Layout and dimensions

Axes: **X** is the bottle axis, with the caps toward +X. **Y** is depth, with the shaft at the back. **Z** is up.

| Part | Size | Contents |
| --- | --- | --- |
| Base (fixed) | 232 × 180 × 62 mm, corner guides to 90 mm | The motor, the foot of the shaft with its worm, the crankshaft, home switch and an Ender control board |
| Rock clearance | 30 mm | Room for the −X end of level 1 at the bottom of its stroke |
| Level (rocks) | 218 × 129 mm deck, 90 mm pitch | 4 rollers, 6 bottles, drip tray floor, bottle stops, link gears and a worm on the shaft |
| Frames (move up and down) | One at each end, at X = ±97 mm | A printed beam with a socket at each end, holding two uprights of 2020 extrusion. The levels clamp to the uprights |

Each level leaves about 48 mm between the top of a bottle and the underside of the level above.

## Loading and unloading by hand

The 90 mm level pitch replaces the pull-out drawers from the previous revision. It costs 40 mm of height per level but needs no slides, clutches or extra width, and it leaves room for one straight shaft up the back.

- **Open front:** each deck has a full-height back wall but only a 10 mm lip at the front, and the uprights sit at the corners. Reach in from the front at any level.
- **Front valley:** lift the bottle straight up and out.
- **Middle and back valleys:** lift the bottle about 20 mm so it clears the rollers, then slide it forward over the front rollers. The 48 mm of hand room above the bottles allows for this.
- **Cap end:** the end plate comes up to about 3 mm below the top of the bottles, so lift the outer bottles about 25 mm to take them out over it.
- **Stop first:** let the file finish, or choose Stop print, before reaching in. A finished session parks caps up at about +13°, so bottles you drop in roll back against the drive-end stop.
- **Pinch points:** the frames at the four corners move ±17 mm. Keep fingers out of the corners while it rocks. Also keep fingers away from the turning shaft at the back and the gears in the middle of each level. The motor runs at low current, but treat it like any moving machine.

## Roller geometry

Each level has 4 rollers, 16 mm in diameter at 29 mm pitch, running the length of the deck. They form 3 valleys, and each valley holds 2 bottles end to end with both caps toward the loading end. Each bottle sits at a 43.7° contact angle with a 3 mm gap to its neighbours.

```latex
\sin\theta = \frac{p/2}{(D+d)/2} = \frac{14.5}{21} = 0.690 \;\Rightarrow\; \theta = 43.7^\circ \qquad h = \sqrt{21^2 - 14.5^2} = 15.2\ \text{mm}
```

Here D = 26 mm is the bottle, d = 16 mm is the roller (a 14 mm printed sleeve with strips of belt on it), p = 29 mm is the pitch, and h is the height of the bottle centre above the roller centres.

- **Gaps:** neighbouring bottles are p − D = 3 mm apart, so the labels never touch. The 13 mm gap between rollers is far too small for a bottle to fall through.
- **Other bottle sizes:** a 24 mm bottle sits at 46.5° with a 5 mm gap, and a 27 mm bottle at 42.4° with a 2 mm gap. Both work.
- **Stacking:** inside one 90 mm level there's a 3 mm floor, roller centres at 14 mm, bottle centres at 29.2 mm and bottle tops at 42.2 mm. That leaves about 48 mm under the next floor, enough to reach in and lift bottles out by hand.
- **End stops:** posts in the middle of the deck and the two end plates stop the bottles, with 0.5 mm of play at each end. Each stop has a small domed bumper on the bottle's axis, so the contact is at the centre of the cap or base, where nothing rubs. The posts are part of the deck, so the deck fits one bottle length.

**How a roller is built:** a printed 7.9 mm rod runs through two 608ZZ bearings in the end plates. It has a flat along one side, which lets it print lying down with its layers running lengthwise, and which keys two printed sleeves onto it. The sleeves are 14 mm across, so they do most of the stiffening. The left sleeve also carries the gears. All four rollers on a level are the same.

**Grips:** each roller has four 48 mm strips of the Ender's 6 mm GT2 belt, glued on teeth inward. The sleeve has a 24-tooth pulley shape where each strip sits, so 24 belt teeth go exactly once round and the smooth rubber back ends up at 16 mm. A level needs 16 strips, or 770 mm of belt. One printer's two belts come to about 1480 mm, so two printers cover 3 levels.

## Drive (one motor, one shaft, no belts)

The motor is **one spare Ender 3 NEMA 17** (up to 40 mm long), standing shaft down in the base. A 33 : 35 pair of printed gears turns **one 8 mm vertical shaft**, the Ender's lead screw, at X = −19, Y = 58. The shaft does both jobs:

- **Rocking:** a one-start worm in the base turns a 30-tooth wheel on the crankshaft, 30 : 1.
- **Rolling:** a three-start worm at each level turns a 12-tooth gear on roller 4 (the back roller), 4 : 1.

**Why the rocking doesn't upset the mesh:** a deck only moves along its length and height (X and Z), never in Y. So roller 4 keeps exactly the same distance from the shaft at every tilt. Only the angle between worm and gear changes, from −7° to +13°, and the worm's backlash allows for it. Because the shaft is 19 mm off the middle, the rolling speed rises and falls by a few percent over each rock. The bottles still always turn the same way.

**Inside a level:** a 14-tooth gear on each roller and two 15-tooth idlers link rollers 4, 3 and 2, so all three turn the same way at the same speed. Roller 1 (the front one) turns freely, and the front bottles are driven by roller 2.

**Fixed ratio:** one rock takes 7.5 roller turns, 30 shaft turns or 31.8 motor turns: 13.8 s at 20 RPM on the bottles, 28 s at 10 RPM and 7 s in 40 RPM boost. To change it, change the starts on the level worm (`lw_n`) or the teeth on the roller gear or crank wheel.

**Speed:** the target is 20 RPM at the bottle. That needs 32.5 RPM at the rollers, 130 RPM at the shaft and 138 RPM at the motor, or 7353 steps a second.

**Holding:** the base worm should not turn backwards, so the levels should stay where they stop with the power off. Check this on the first build, because grease lowers the friction.

**Shaft support:** two 608ZZ bearings, in the base floor and the lid. The back wall of each deck's tunnel steadies the shaft higher up.

## Rocking (end frames, like a lab roller-rocker)

There is no centre pin. Each deck hangs at its four corners from four **uprights of 2020 extrusion**, two at each end. A printed frame joins each pair and slides in guides in the corners of the base. The ends move up and down in opposition, so the deck tilts about its own middle.

- **Crankshaft:** the same printed rod as the rollers, in two 608ZZ bearings, with two cranks set 180° apart, r = 17 mm. Each crank pin is an M5 bolt with a 625ZZ bearing in a slot in the frame (a Scotch yoke).
- **Collars:** four printed collars carry each level. Each one slides over an upright, is clamped by an M4 screw in the extrusion's slot, and has a 7 mm pivot that fits a hole in the deck. The holes at the cap end are slots, because the pivots move up to 5 mm further apart as the deck tilts. No drilling is needed.
- **Caps-up bias:** the +X frame's sockets are about 10 mm taller than the −X ones, and the lowest collars rest on them, so the decks sit at +3° at mid-stroke.
- **Identical motion on every level:** all decks hang from the same four uprights.
- **Home and park:** a flag on the +X crank arm trips the endstop with the caps at the top. After a session the motor turns slowly on until it trips.

Tilt at crank angle φ: h\_R = 5.1 + 17 sin φ, h\_L = −h\_R, tilt = atan((h\_R − h\_L) / 194 mm).

![Caps up at 13° and caps down at 7°](../render/rocking.png)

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
- **No label wear:** bottles ride on belt strips, all rollers turn at the same surface speed, and the link gears keep the driven rollers in step.
- **Is rocking needed?** Rolling alone keeps pigment suspended, but it leaves a ring of settled paint near the shoulder and the tip. A slow rock moves the agitator balls end to end and clears it. Rocking runs whenever the bottles roll.

## BOM

### To buy

| Part | Cost |
| --- | --- |
| PETG filament, roughly 1.3, 1.6 or 2.0 kg for 1, 2 or 3 levels | what you have, or ~$15 a kg |
| Superglue for the belt strips | ~$2 |

That is the whole list, provided one of the three control boards works with the motion files.

### From the Enders

Lengths are for a standard Ender 3, so check yours.

| Part | Needed for 3 levels | One printer has |
| --- | --- | --- |
| Control board, 24 V power supply, display and cables | 1 set | 1 set |
| NEMA 17 motor | 1 | 4 |
| 8 mm lead screw, cut to 140 / 230 / 320 mm | 1 | 1, about 400 mm |
| 2020 extrusion for the uprights, 120 / 210 / 300 mm | 4 | 2: the X beam (345 mm) and the top bar (330 mm) |
| GT2 belt, 6 mm wide | 2.3 m | about 1.48 m |
| Endstop switch | 1 | 3 |
| M5 × 25 to 30 bolts and lock nuts, and thin shims from the wheels | 2 of each | plenty |
| M4 × 16 screws | 16 | some |
| M3 screws and grub screws | see the [hardware list](../cad/README.md#hardware-the-printed-parts-need) | plenty |
| 625ZZ bearings, from the wheels | 2 | plenty |

So strip **two printers** for a 2 or 3 level machine. One gives enough for 1 level, except for two uprights.

### From your bearings and spares

- 608ZZ bearings: 12, 20 or 28 for 1, 2 or 3 levels. If you run short, `bushing` is a printed stand-in for the rollers.
- Four Bambu X1C rubber feet.

### Not used, and why

- **Belt drive and pulleys:** the printed gears do the job without belt tension to set.
- **Wheels and more extrusion:** a full extrusion frame would need more cutting and more parts, and would be larger than the printed base.
- **Hotends, heated beds and their fans:** leave them unplugged.

## Printed parts

The STLs, quantities and settings are in [cad/README.md](../cad/README.md#print-list): 12 parts once and 22 per level. PETG throughout, no supports.

## Electronics, wiring and pinout

Everything plugs into an Ender board with its own cables. Nothing is soldered.

| Socket on the board | Plug in |
| --- | --- |
| X motor | The roller's motor |
| X endstop | The home switch in the base |
| Display ribbon | The Ender display |
| Power in | The 24 V supply's lead, through the slot in the back of the base |
| Y and Z motors and endstops, extruder, heaters | Leave empty |

- **Leave the Y endstop socket empty.** Newer firmware also homes Y after you press Stop. An empty socket reads as "already home", so nothing happens.
- **Power supply:** keep it in its original metal case with its cover and switch on, and stand it beside or behind the machine. It has live mains terminals inside. Never run it with the terminals bare. Check that the voltage switch on its side is set for your country.
- **Which board:** any of the three should do, since the files use only standard commands. Use the quietest one.
- **Mounting:** the bay is 122 × 87 mm and has four fixed posts. The board screws to `board_plate`, a small part that prints in minutes. Until the boards are measured, it is a plain grid of holes. Set `board_hole_dx` and `board_hole_dy` to give it proper posts. The base does not change.
![The board in its bay at the front of the base](../render/control-board.png)

- **Display:** it stays in its own case, in front of the machine, on its ribbon cable. A holder can be added once it is measured.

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

**Base**

1. Press a 608ZZ into the floor seat and one into the +X crank tower, from its outer side. Leave the −X tower empty, because the crankshaft can't go in once both bearings are fitted. Fit the home switch to its post, screws loose.
2. Stand `shaft_worm` on the floor bearing. Slide `crank_wheel` onto `crank_shaft`, hub toward +X and grub screw loose. Hold the shaft at a slant, push its lower end out through the empty tower and lower the other end. Then slide it into the +X bearing, slide the wheel into mesh with the worm, and press the last 608ZZ in over the −X end.
3. Fit `motor_pinion` to the motor, lower the motor onto its posts shaft down, and screw it from below with M3 × 20. Grease the teeth.

**End frames**

4. Push an upright into each frame socket, right to the bottom, and clamp it with an M4 screw.
5. Push an M5 bolt through each crank arm from its inner side, head in the flat seat. Add a thin shim, a 625ZZ and a lock nut. Put the bearing in the frame's slot.
6. Turn `shaft_worm` by hand until the crankshaft's flat faces the back, then slide the crankshaft 13 mm toward −X. Lower the +X frame and its arm together, arm level and bolt toward the back, and slide the shaft into the arm. Slide the shaft 13 mm toward +X, lower the −X frame with its bolt toward the front, and slide the shaft back to the middle. The bolts can't be reached once the frames are in, so frame and arm have to go in as one.
7. Centre the wheel on the worm and tighten its grub screw. Turn the worm through a whole rock (30 turns). With the +X end at the top, slide the home switch until the flag trips it, and tighten its screws.

**Electronics, lid and shaft**

8. Screw the control board to `board_plate` and the plate to its posts. Plug in the motor, switch, display and supply lead.
9. Press a 608ZZ into the underside of the lid and fit the lid.
10. Push the lead screw down through the lid and `shaft_worm` into the floor bearing. Tighten both grub screws through the hole in the back of the base.

**Each level**

11. Glue the belt strips to the sleeves. Press eight 608ZZ bearings into the deck from inside the tray, hold each pair of sleeves in place and push the rod through. Lower the sleeves of the front and back rollers about 2 mm nearer the middle, to clear the corner bosses.
12. Fit the two idlers on their pins.
13. Hang four collars on the deck by their pivots, screws outward, and lower the whole level over the uprights and the shaft.
14. Level 1's collars rest on the frame sockets. For each level above, set the gap to the collars below with `gauge` at all four corners. Tighten the M4 screws.
15. Slide a level worm down the shaft, hub up, and turn it into mesh. With the deck near mid-stroke, tighten its grub screw through the hole in the tunnel. Grease the teeth. Do this before adding the next level.

**Lengths:** the shaft is 140, 230 or 320 mm for 1, 2 or 3 levels, and the uprights are 120, 210 or 300 mm. If you expect to add levels, cut for 3 at the start. The uprights can also stay uncut, as long as the two at each end match.

## Test checklist

- [ ] The board starts and shows its normal screen with only the motor, switch and display plugged in, and no temperature error.
- [ ] `M119` or a trial Home X shows that the switch works. The motor should stop with the caps up.
- [ ] One finished roller turns freely in its bearings and doesn't wobble.
- [ ] The motor is warm, not hot, after 10 minutes.
- [ ] Turning the drive shaft by hand moves everything smoothly, and both ends move in opposition.
- [ ] With the power off and all bottles loaded, the levels stay where they are at any angle.
- [ ] The level worms turn freely at both ends of the rock, with no tight spot.
- [ ] No rod, pin, collar or belt strip has moved after a 10 min session. The crankshaft is held lengthwise only by friction, so if it has crept, centre it and put a drop of superglue where it enters each arm.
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
