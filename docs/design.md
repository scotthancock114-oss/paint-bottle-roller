# Paint Bottle Roller: design

Revision 9 · December 2026 · Scott Hancock

## Summary

A modular, lab-style roller-rocker for miniature paint. You start with a base plus 1 or 2 levels and can add up to **3 levels** of 6 bottles each. The levels are **90 mm apart, so you can reach in and load or grab bottles by hand**. **One motor in the base drives everything through one upright shaft, with no belts.** A worm at the bottom of the shaft raises and lowers the two ends of every level in opposition, by ±17 mm (about ±10°), and a worm at each level spins its rollers.

Revision 9 is designed around **the shortest possible shopping list**. The roller rods, crankshaft, pins, gears and frames are all printed. The motor, shaft, bearings, endstop, wiring and screws are parts Scott already has. That leaves about **$19** of parts to buy, the same for 1, 2 or 3 levels (see [BOM](#bom)).

| Stack | Bottles | Height | Printed parts |
| --- | --- | --- | --- |
| Base + 1 level | 6 | about 260 mm | 32 |
| Base + 2 levels | 12 | about 260 mm | 54 |
| Base + 3 levels (maximum) | 18 | about 350 mm | 80 |

Heights are to the top of the frames at the top of their stroke. The rubber feet add 6 mm. Pictures are in the [main README](../README.md).

The design assumes a 26 × 92 mm bottle. **The bottle stops are fixed, so measure one before printing the decks.**

## Layout and dimensions

Axes: **X** is the bottle axis, with the caps toward +X. **Y** is depth, with the shaft at the back. **Z** is up.

| Part | Size | Contents |
| --- | --- | --- |
| Base (fixed) | 224 × 164 × 62 mm, corner guides to 110 mm | The motor, the foot of the shaft with its worm, the crankshaft, home switch and electronics |
| Rock clearance | 30 mm | Room for the −X end of level 1 at the bottom of its stroke |
| Level (rocks) | 218 × 129 mm deck, 90 mm pitch | 4 rollers, 6 bottles, drip tray floor, bottle stops, link gears and a worm on the shaft |
| Frames (move up and down) | One U per end, at X = ±97 mm | Carry levels 1 and 2. Level 3 bolts on four lifters |

Each level leaves about 48 mm between the top of a bottle and the underside of the level above.

## Loading and unloading by hand

The 90 mm level pitch replaces the pull-out drawers from the previous revision. It costs 40 mm of height per level but needs no slides, clutches or extra width, and it leaves room for one straight shaft up the back.

- **Open front:** each deck has a full-height back wall but only a 10 mm lip at the front, and the frame legs sit at the corners. Reach in from the front at any level.
- **Front valley:** lift the bottle straight up and out.
- **Middle and back valleys:** lift the bottle about 20 mm so it clears the rollers, then slide it forward over the front rollers. The 48 mm of hand room above the bottles allows for this.
- **Cap end:** the end plate comes up to about 3 mm below the top of the bottles, so lift the outer bottles about 25 mm to take them out over it.
- **Stop first:** press Stop on the phone page (or the board's button) before reaching in. The stack parks caps up at about +13°, so bottles you drop in roll back against the drive-end stop.
- **Pinch points:** the frames at the four corners move ±17 mm. Keep fingers out of the corners while it rocks. Also keep fingers away from the turning shaft at the back and the gears in the middle of each level. The motor runs at low current, but treat it like any moving machine.

## Roller geometry

Each level has 4 rollers, 16 mm in diameter at 29 mm pitch, running the length of the deck. They form 3 valleys, and each valley holds 2 bottles end to end with both caps toward the loading end. Each bottle sits at a 43.7° contact angle with a 3 mm gap to its neighbours.

```latex
\sin\theta = \frac{p/2}{(D+d)/2} = \frac{14.5}{21} = 0.690 \;\Rightarrow\; \theta = 43.7^\circ \qquad h = \sqrt{21^2 - 14.5^2} = 15.2\ \text{mm}
```

Here D = 26 mm is the bottle, d = 16 mm is the roller (a 14 mm printed sleeve with 12 × 2 mm rings in grooves), p = 29 mm is the pitch, and h is the height of the bottle centre above the roller centres.

- **Gaps:** neighbouring bottles are p − D = 3 mm apart, so the labels never touch. The 13 mm gap between rollers is far too small for a bottle to fall through.
- **Other bottle sizes:** a 24 mm bottle sits at 46.5° with a 5 mm gap, and a 27 mm bottle at 42.4° with a 2 mm gap. Both work.
- **Stacking:** inside one 90 mm level there's a 3 mm floor, roller centres at 14 mm, bottle centres at 29.2 mm and bottle tops at 42.2 mm. That leaves about 48 mm under the next floor, enough to reach in and lift bottles out by hand.
- **End stops:** posts in the middle of the deck and the two end plates stop the bottles, with 0.5 mm of play at each end. Each stop has a small domed bumper on the bottle's axis, so the contact is at the centre of the cap or base, where nothing rubs. The posts are part of the deck, so the deck fits one bottle length.

**How a roller is built:** a printed 7.9 mm rod runs through two 608ZZ bearings in the end plates. It has a flat along one side, which lets it print lying down with its layers running lengthwise, and which keys two printed sleeves onto it. The sleeves are 14 mm across, so they do most of the stiffening. The left sleeve also carries the gears. All four rollers on a level are the same.

## Drive (one motor, one shaft, no belts)

The motor is **one spare Ender 3 NEMA 17** (up to 40 mm long), standing shaft down in the base. A 33 : 35 pair of printed gears turns **one 8 mm vertical shaft**, the Ender's lead screw, at X = −19, Y = 58. The shaft does both jobs:

- **Rocking:** a one-start worm in the base turns a 30-tooth wheel on the crankshaft, 30 : 1.
- **Rolling:** a three-start worm at each level turns a 12-tooth gear on roller 4 (the back roller), 4 : 1.

**Why the rocking doesn't upset the mesh:** a deck only moves along its length and height (X and Z), never in Y. So roller 4 keeps exactly the same distance from the shaft at every tilt. Only the angle between worm and gear changes, from −7° to +13°, and the worm's backlash allows for it. Because the shaft is 19 mm off the middle, the rolling speed rises and falls by a few percent over each rock. The bottles still always turn the same way.

**Inside a level:** a 14-tooth gear on each roller and two 15-tooth idlers link rollers 4, 3 and 2, so all three turn the same way at the same speed. Roller 1 (the front one) turns freely, and the front bottles are driven by roller 2.

**Fixed ratio:** one rock takes 7.5 roller turns, 30 shaft turns or 31.8 motor turns: 13.8 s at 20 RPM on the bottles, 28 s at 10 RPM and 7 s in 40 RPM boost. To change it, change the starts on the level worm (`lw_n`) or the teeth on the roller gear or crank wheel.

**Speed:** the target is 20 RPM at the bottle. That needs 32.5 RPM at the rollers, 130 RPM at the shaft and 138 RPM at the motor, or **7353 Hz** on STEP.

**Holding:** the base worm should not turn backwards, so the levels should stay where they stop with the power off. Check this on the first build, because grease lowers the friction.

**Shaft support:** two 608ZZ bearings, in the base floor and the lid. The back wall of each deck's tunnel steadies the shaft higher up.

## Rocking (end frames, like a lab roller-rocker)

There is no centre pin. Each deck hangs at its four corners from two U-shaped **frames**, one at each end, that slide in guides in the corners of the base. The ends move up and down in opposition, so the deck tilts about its own middle.

- **Crankshaft:** the same printed rod as the rollers, in two 608ZZ bearings, with two cranks set 180° apart, r = 17 mm. Each crank pin is an M5 bolt with a 625ZZ bearing in a slot in the frame (a Scotch yoke).
- **Deck pins:** printed, 6 mm. The −X pins sit in round holes and the +X pins in short slots, because the pin spacing changes as the deck tilts.
- **Caps-up bias:** the +X frame's pins sit about 10 mm higher than the −X ones, so the decks sit at +3° at mid-stroke.
- **Identical motion on every level:** all decks hang from the same two frames.
- **Home and park:** a flag on the +X crank arm trips the endstop with the caps at the top. After a session the motor turns slowly on until it trips.

Tilt at crank angle φ: h\_R = 5.1 + 17 sin φ, h\_L = −h\_R, tilt = atan((h\_R − h\_L) / 194 mm).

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
- **No label wear:** bottles ride on soft rings, all rollers turn at the same surface speed, and the link gears keep the driven rollers in step.
- **Is rocking needed?** Rolling alone keeps pigment suspended, but it leaves a ring of settled paint near the shoulder and the tip. A slow rock moves the agitator balls end to end and clears it. Rocking runs whenever the bottles roll.

## BOM

### To buy

The list doesn't grow with the number of levels.

| Part | Qty | Cost | Skip it if |
| --- | --- | --- | --- |
| ESP32 DevKitC | 1 | ~$5 | |
| TMC2209 driver module (this is what makes it quiet) | 1 | ~$5 | |
| 12 V, 2 A power supply | 1 | ~$6 | you have an old 12 to 24 V supply that gives 2 A |
| O-rings, 12 mm inside × 2 mm, bag of 50 (16 per level) | 1 | ~$2 | you print `grip_ring` in TPU |
| 100 µF, 35 V capacitor for the driver | 1 | ~$1 | you can salvage one |
| **Total** | | **~$19** | **~$11 with an old supply and TPU** |

Filament is extra: roughly 0.8, 1.0 or 1.3 kg of PETG for 1, 2 or 3 levels. Prices are estimates for the cheap end of the market.

### Already owned

| Part | Qty |
| --- | --- |
| Ender 3 NEMA 17 motor, lead screw, endstop and their wiring | 1 each |
| M3 and M5 screws, nuts and grub screws from the Ender 3 | see the [hardware list](../cad/README.md#hardware-the-printed-parts-need) |
| 608ZZ bearings | 12, 20 or 28 for 1, 2 or 3 levels |
| 625ZZ bearings | 2 |
| Bambu X1C rubber feet | 4 |
| USB phone charger and cable, for the ESP32 | 1 |

If you run short of 608ZZ bearings, `bushing` is a printed stand-in for the rollers.

### What was cut

| No longer bought | Why |
| --- | --- |
| Metal rods and M4 pins | Printed |
| Belts and pulleys | Printed gears |
| 5 V converter, fuse, diode | The ESP32 runs from a phone charger, and the supply limits its own current |
| Perfboard, plugs, resistors | Few enough wires for jumper leads. The endstop uses the ESP32's internal pull-up |
| Display, knob and button | A phone page and the ESP32's own button |
| Heat-set inserts | Screws thread straight into the plastic |

## Printed parts

The STLs, quantities and settings are in [cad/README.md](../cad/README.md#print-list): 10 parts once, 22 per level and 4 more for level 3. PETG throughout, no supports.

## Electronics, wiring and pinout

**Power:** the 12 to 24 V supply goes only to the driver's VM and GND, with the 100 µF capacitor right beside those pins. The ESP32 runs from a USB phone charger through the slot in the front of the base. **Join the two grounds** (driver GND to ESP32 GND). The driver's logic supply (VIO) comes from the ESP32's 3V3 pin. Use a sealed plug-in supply, not a bare mains one.

| Function | ESP32 | Goes to |
| --- | --- | --- |
| Motor STEP / DIR / EN | GPIO 25 / 26 / 27 | the same pins on the TMC2209 |
| Logic supply | 3V3, GND | VIO, MS1 and MS2; GND |
| Home switch | GPIO 32, GND | Ender endstop, S and GND. Pressed reads HIGH |
| Start / stop | GPIO 0 | already on the board: the BOOT button |
| Extra button (optional) | GPIO 4 | a push button to GND |
| Status light | GPIO 2 | on-board LED: on = running, blinking = fault |

**Driver:** tying MS1 and MS2 to VIO sets 16 microsteps. Set the motor current with the module's trim pot: start at about 0.8 A, using the formula in your module's guide. Never unplug the motor with the power on.

**Optional extras:** build with `USE_TMC_UART=1` to set the current from the phone page and detect jams. That needs GPIO 16 to PDN\_UART, GPIO 17 to PDN\_UART through a 1 kΩ resistor, and MS1 and MS2 to GND instead. Build with `DISPLAY_TYPE=1` for the Ender 3 display (it needs a 74HCT125 buffer) or `2` for a small OLED. The pins are at the top of the firmware. This CAD has no mount for a display.

## Firmware and controls

The firmware is in PaintRoller.ino and needs only the FastAccelStepper library in its default build. The run, pause, reverse, parking, button and fault logic was tested in a desktop simulation. **It has not been built with the real libraries yet**, so expect a small fix or two.

- **Cycle:** run forward, pause, run in reverse, pause, and repeat for the session. Then park caps up and wait for the next one (default 10 min every 6 h).
- **Phone page:** join the Wi-Fi network "PaintRoller" and open 192.168.4.1 to mix, boost, stop or change the settings. Change the password in the firmware before you flash it.
- **Button:** a short press starts a session, stops one, or clears a fault. A long press starts boost (40 RPM for 2 min).
- **Settings** survive power loss.
- **Parking:** the motor runs on at 10 RPM bottle speed until the home switch trips, which takes up to 28 s. It gives up after 60 s and reports a fault.
- **More levels need no change** to the firmware.

## Assembly and adding a level

**Base**

1. Press 608ZZ bearings into the two crank towers, the floor and the underside of the lid.
2. Fit `motor_pinion` to the motor, lower the motor onto its posts shaft down, and screw it from below with M3 × 20.
3. Stand `shaft_worm` on the floor bearing, in mesh with the pinion. Push `crank_shaft` through the towers and `crank_wheel`, with the wheel in mesh with the worm, and tighten the wheel's grub screw. Push on the crank arms. Grease the teeth.
4. Fit the home switch to its post, and check that the flag on the +X arm trips it when that crank is at the top.
5. Wire the electronics and check the voltages before you connect the motor. Then fit the lid.
6. Put a 625ZZ in each frame's slot, lower the frames into the corner guides, and push the M5 bolts through the crank arms into the bearings.
7. Push the lead screw down through the lid and `shaft_worm` into the floor bearing. Tighten both grub screws through the hole in the back of the base.

**Each level**

8. Press eight 608ZZ bearings into the deck from inside the tray. Fit the rings to the sleeves, hold each pair of sleeves in place and push the rod through.
9. Fit the two idlers on their pins.
10. For level 3 only, bolt four `lifter` parts to the tops of the frames.
11. Lower the deck over the shaft and push in the four deck pins.
12. Slide a level worm down the shaft, hub up, and turn it into mesh. With the deck near mid-stroke, tighten its grub screw through the hole in the tunnel. Grease the teeth.

**Shaft length:** 140 mm for 1 level, 230 mm for 2 and 320 mm for 3. If you expect to add levels, cut it to 320 mm at the start.

## Test checklist

- [ ] The supply voltage and 3V3 are correct, and the two grounds are joined.
- [ ] Home switch reads LOW when free and HIGH when pressed. If not, flip HOME\_TRIGGERED\_LEVEL.
- [ ] One finished roller turns freely in its bearings and doesn't wobble.
- [ ] The motor is warm, not hot, after 10 minutes.
- [ ] Turning the drive shaft by hand moves everything smoothly, and both ends move in opposition.
- [ ] With the power off and all bottles loaded, the levels stay where they are at any angle.
- [ ] The level worms turn freely at both ends of the rock, with no tight spot.
- [ ] No rod or pin has crept out after a 10 min session.
- [ ] The stack doesn't sway enough to rub or rattle.
- [ ] The worms and gears show no heavy wear after 5 hours.
- [ ] Tilt is about ±10° with a +3° caps-up bias, the same on every level.
- [ ] Rollers 2, 3 and 4 on every level turn the same way. If FWD is the wrong direction, set DIR\_INVERT.
- [ ] A marked bottle turns about 20 times a minute.
- [ ] Parking stops caps up within 40 s.
- [ ] The phone page loads at 192.168.4.1, its buttons work, and a changed setting survives a power cycle.
- [ ] Every bottle can be lifted out by hand without touching the level above.
- [ ] With 3 levels and 18 bottles, the motor doesn't skip at 40 RPM boost.
- [ ] Leak test: one bottle of water with a loose cap for one session leaves only the drip tray wet.

## v2 ideas

- Swappable roller pitch plates for 35 ml AK and Scale75 bottles and for wider bottles.
- A cam-profiled crank for a dwell at each end of the rock, as some lab rockers do.
- Pogo-pin or magnetic deck pins for tool-free deck removal and cleaning.
- A small app or Home Assistant integration over MQTT, with a schedule per paint set.
- Load cell or AS5600 trend logging, to warn before a roller O-ring wears.
- A clear acrylic dust cover over the stack.
- An injection-friendly redesign of the deck and lifters if you want to make several.
