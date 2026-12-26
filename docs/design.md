# Paint Bottle Roller: design

Revision 8 · December 2026 · Scott Hancock

## Summary

The design is now a modular, lab-style roller-rocker. You start with a base plus 1 or 2 levels and can add up to **3 levels**. Each level holds 6 bottles lying lengthwise, and the levels are **90 mm apart, so you can reach in and load or grab bottles by hand**. **One motor in the base drives everything through one upright shaft, with no belts.** A worm at the bottom of the shaft raises and lowers the two ends of every level in opposition, by ±19 mm (about ±10°), and a worm at each level spins its rollers. Every level hangs from the same four lifter bars, so every level gets exactly the same motion.

| Stack | Bottles | Height |
| --- | --- | --- |
| Base + 1 level | 6 | about 180 mm |
| Base + 2 levels | 12 | about 270 mm |
| Base + 3 levels (maximum) | 18 | about 360 mm |

Heights are to the top of the lid frame, and the rubber feet add 6 mm. The base is 250 × 160 mm. The display in front makes it about 220 mm deep. The main (low-cost) build reuses your Ender 3 parts and costs about **$57 for 1 level, $69 for 2 and $81 for 3** (see BOM). Pictures of the current design are in the [main README](../README.md).

The design assumes a 26 × 92 mm bottle. The stop bars adjust for bottles 84 to 96 mm long, but measure one before printing the decks.

## Layout and dimensions

Each level module adds 90 mm of height. That leaves about 48 mm between the top of a bottle and the underside of the level above, enough to reach in, lift a bottle clear of the rollers and take it out. The stack is limited to 3 levels. The 32 mm of rocking room is needed only once below level 1 and once under the lid, because all the levels move together.

Axes: **X** is the bottle axis, with the caps toward +X (the loading end) and the drive at −X. **Y** is depth. **Z** is up.

| Part | Size | Contents |
| --- | --- | --- |
| Base (fixed) | 250 × 160 × 62 mm | The motor, the foot of the drive shaft with its worm, crankshaft with 2 cranks, lifter yokes, home switch, electronics, MIX button and the Ender 3 display cradle on the front |
| Rock clearance | 32 mm | Room for the −X end of level 1, which drops about 30 mm at the bottom of its stroke |
| Level module (rocks) | 244 × 115 mm deck (134 mm at the stop-bar posts and the shaft tunnel), 90 mm pitch | 4 rollers, 6 bottles, drip tray floor with a low front lip, 4 lifter segments, 4 guide-rail segments, a worm on the drive shaft and two link gears |
| Lid | Frame on the 4 rails | Holds the rail tops square and the top bearing of the drive shaft; open in the middle |

How the X length adds up: the deck is 244 mm long, with an 8 mm end plate at each end. Between them are two bottles end to end (184 mm), the link gears at the drive end and three domed stops. The lifters and rails sit at X = ±110 mm. Nothing sticks out past the base.

How the depth adds up: 4 rollers at 29 mm pitch span 103 mm, and the deck walls bring that to 115 mm. The lifter bars run from Y = ±58 to ±70 mm and the guide rails reach ±78 mm, which makes the base 160 mm deep. The drive shaft runs between the back rails at Y = 56.75 mm, in a tunnel in the back wall of each deck. The rails sit only at the four corners, so the front of every level is open.

## Loading and unloading by hand

The 90 mm level pitch replaces the pull-out drawers from the previous revision. It costs 40 mm of height per level but needs no slides, clutches or extra width, and it leaves room for one straight shaft up the back.

- **Open front:** each deck has a full-height back wall but only a 10 mm lip at the front, and the guide rails sit at the corners. Reach in from the front at any level.
- **Front valley:** lift the bottle straight up and out.
- **Middle and back valleys:** lift the bottle about 20 mm so it clears the rollers, then slide it forward over the front rollers. The 48 mm of hand room above the bottles allows for this.
- **Cap end:** the end plate comes up to about 3 mm below the top of the bottles, so lift the outer bottles about 25 mm to take them out over it.
- **Stop first:** press Stop (or hold the encoder) before reaching in. The stack parks caps up at about +13°, so bottles you drop in roll back against the drive-end stop.
- **Pinch points:** the lifters at the four corners move ±19 mm. Keep fingers out of the corners while it rocks. Also keep fingers away from the turning shaft at the back and the gears at the drive end. The motor runs at low current, but treat it like any moving machine.

## Roller geometry

Each level has 4 rollers, 16 mm in diameter at 29 mm pitch, running the length of the deck. They form 3 valleys, and each valley holds 2 bottles end to end with both caps toward the loading end. Each bottle sits at a 43.7° contact angle with a 3 mm gap to its neighbours.

```latex
\sin\theta = \frac{p/2}{(D+d)/2} = \frac{14.5}{21} = 0.690 \;\Rightarrow\; \theta = 43.7^\circ \qquad h = \sqrt{21^2 - 14.5^2} = 15.2\ \text{mm}
```

Here D = 26 mm is the bottle, d = 16 mm is the roller (a 12 mm core with 10 × 3 mm O-rings in grooves), p = 29 mm is the pitch, and h is the height of the bottle centre above the roller centres.

- **Gaps:** neighbouring bottles are p − D = 3 mm apart, so the labels never touch. The 13 mm gap between rollers is far too small for a bottle to fall through.
- **Other bottle sizes:** a 24 mm bottle sits at 46.5° with a 5 mm gap, and a 27 mm bottle at 42.4° with a 2 mm gap. Both work.
- **Stacking:** inside one 90 mm level there's a 3 mm floor, roller centres at 14 mm, bottle centres at 29.2 mm and bottle tops at 42.2 mm. That leaves about 48 mm under the next floor, enough to reach in and lift bottles out by hand.
- **End stops:** a sliding drive-end bar, a sliding centre bar and the cap-end plate stop the bottles. Each stop has a small domed bumper on the bottle's axis, so the contact is at the centre of the cap or base, where nothing rubs.

## Drive (one motor, one shaft, no belts)

The motor is **one of your spare Ender 3 NEMA 17s** (up to 40 mm long, about 0.4 Nm holding), standing upside down in the base. A 33 : 35 pair of printed gears turns **one 8 mm vertical shaft** behind the decks at X = −1, Y = 56.75. The Ender's lead screw is the right diameter and long enough for 3 levels. The shaft does both jobs:

- **Rocking:** a one-start worm in the base turns a 30-tooth wheel on the crankshaft, 30 : 1.
- **Rolling:** a three-start worm at each level turns a 10-tooth gear moulded onto roller 4 (the back roller) at mid-length, 10 : 3.

Both worms are module 1.25 with 25° flanks, so they print standing up without supports.

**Why the rocking doesn't upset the mesh:** a deck only moves in the plane of its length and height (X and Z). It never moves in Y, so roller 4 keeps exactly the same distance from the shaft at every tilt. Three things do change, and all are small:

| Change over one rock | Amount | How it is handled |
| --- | --- | --- |
| Angle between worm and gear | −7° to +13° | the gear's helix is set for the 3° average, and the worm has 1.1 mm of backlash |
| Contact point slides along the gear | about ±2.5 mm | the gear is 14 mm wide |
| Roller height at the shaft | 0.7 mm | the worm is 16 mm long; the roller gains and loses about 6° per rock, too little to see |

**Inside a level:** a 14-tooth gear is moulded onto the drive end of every roller. Two 15-tooth idlers on screws in the end plate link rollers 4 → 3 → 2, so all three turn the same way at the same speed. Roller 1 (the front one) turns freely, and the front bottles are driven by roller 2. There are no O-ring loops to stretch or replace.

**Between levels:** nothing but the shaft. Every level has the same worm at the same height on its rollers, so every bottle turns the same way at the same speed.

**Fixed ratio:** one rock takes 9 roller turns, 30 shaft turns or 31.8 motor turns. Rock time in seconds is about 332 / bottle RPM: 16.6 s at 20 RPM, 33 s at 10 RPM and 8 s in 40 RPM boost. Rocking can't be set or switched off on its own. To change the ratio, change the starts on the level worm (`lw_n`) or the teeth on the roller gear or crank wheel in the CAD.

**Holding:** the base worm's lead angle is 3.4°. Printed PETG on PETG has enough friction that the levels shouldn't turn it backwards, so they should stay where they stop with the power off. Check this on the first build, because grease lowers the friction.

**Shaft support:** three 608ZZ bearings (8 × 22 × 7 mm) hold the shaft: one in the base floor, one under the base lid and one in the lid frame at the top. The worm part sits between the two in the base, so they take its thrust.

**Speed:** the target is 20 RPM at the bottle, which mixes without foaming. Bottle speed is 0.615 × roller speed, so the rollers run at 32.5 RPM, the shaft at 108 RPM and the motor at 115 RPM. At 200 steps × 16 microsteps that is **6127 Hz** on STEP. Boost runs the bottles at 40 RPM for 2 minutes.

**Reversal:** the cycle is run, ramp down, pause, then run the other way. Reversing stops bottles creeping toward one end and evens out sediment. The rocking reverses too, which makes no difference to the bottles.

## Rocking (end lifters, like a lab roller-rocker)

There is no centre pin. Each deck is carried at its four corners by **vertical lifter bars** at X = ±110 mm, just outside the front and back of the deck. The −X and +X ends move up and down in opposition, so the deck tilts about its own middle without a physical pivot.

- **Lifters:** one printed lifter segment per level (90 mm), bolted end to end. Each lifter slides in a **fixed corner guide rail**, also one segment per level. The level 1 lifters are part of the yokes.
- **Deck pins:** each deck has a boss at each corner of its end plates, 32 mm above the deck floor, for an M4 pin. The −X pins sit in round holes. The +X pins ride in a short slot, which absorbs the \~3.3 mm change in horizontal length as the deck tilts.
- **Crankshaft:** one 5 mm shaft in the 62 mm base carries two cranks set 180° apart, r = 19 mm. Each crank pin runs in a slot in a yoke (a Scotch yoke) that carries the lifter pair at that end, so each end moves **±19 mm**, about **±10°** of tilt.
- **Caps-up bias:** the +X (cap) end lifters are 11.5 mm longer than the −X ones, so the decks sit at +3° at mid-stroke. Paint is kept off the dropper tip most of the cycle.
- **Drive:** the worm on the vertical shaft turns the crankshaft, 30 : 1. The crankshaft sits 27.5 mm behind the middle of the base, beside the worm.
- **Identical motion on every level:** all decks hang from the same lifters, so level 1 and level 3 tilt by exactly the same angle at the same instant.
- **Gravity balance:** the two ends move in opposition, so most of the weight cancels at the crankshaft. The motor mainly fights friction and any imbalance.
- **Home and park:** a flag on the crankshaft trips the Ender endstop at top dead centre of the cap end. At the end of a session the motor turns slowly on until the switch trips, so the levels park caps up. The bottles roll a little while it does.

Tilt at crank angle φ: h\_R = 5.8 + 19 sin φ, h\_L = −h\_R, tilt = asin((h\_R − h\_L) / 220 mm).

At the default 20 RPM on the bottles, one rock takes 16.6 s, which is 3.6 RPM at the crank.

## Torque

**Rolling (worst case, 3 levels)**

| Load | Per level | 3 levels |
| --- | --- | --- |
| 8 × 625ZZ bearing drag (\~0.5 mNm each) | 4 mNm | 12 mNm |
| Link gears and idlers (\~2 mNm per idler) | 4 mNm | 12 mNm |
| Rolling resistance, 6 bottles on NBR O-rings | \~3 mNm | 9 mNm |
| **Total at the rollers** | **\~11 mNm** | **\~33 mNm** |

A dry printed worm at the level worm's 15° lead angle is about 45 % efficient, so through 10 : 3 that is about 22 mNm at the shaft.

**Rocking**

- A deck plus 6 full bottles is about 250 g, so 3 levels is about 0.75 kg on the lifters.
- The ends move in opposition, so the deck weight mostly cancels. Allow about 90 mNm at the crankshaft for imbalance and for guide and yoke friction.
- The base worm is only about 17 % efficient, so through 30 : 1 that is about 17 mNm at the shaft.

**Motor:** with a few mNm for the shaft bearings, that is about **45 mNm at the motor**. The Ender 3 NEMA 17 at 800 mA in StealthChop gives roughly 0.2 Nm at 115 RPM, so there is about 4× margin at 3 levels. The friction figures are estimates, so check that it doesn't skip in 40 RPM boost.

## Paint handling

- **Agitator balls:** 2 × 6 mm **316 stainless** balls per bottle. They do the real mixing as the bottle rolls and rocks. Avoid 52100 chrome steel, which rusts in water-based paint.
- **Leaks:** all caps point to +X and the deck is biased +3° caps up, so paint sits away from the dropper tip. Close caps firmly. Parking always ends caps up.
- **Drip trays:** each deck floor is a shallow tray under the rollers, so a leak stays on its own level and wipes out.
- **No walking off:** bottles touch axis-centred bumpers at both ends of each valley. Reversing direction each cycle also cancels creep.
- **No label wear:** bottles ride on soft NBR O-rings, all rollers turn at the same surface speed, and the link gears keep the driven rollers in step.
- **Is rocking needed?** Rolling alone keeps pigment suspended, but it leaves a ring of settled paint near the shoulder and the tip. A slow rock moves the agitator balls end to end and clears it. Rocking runs whenever the bottles roll.

## BOM

**The main build is now the low-cost one.** It reuses your Ender 3 parts, buys from AliExpress and prints everything it can. The new precision parts and upgrades from the earlier BOM are listed after it as optional upgrades. Both use the same printed parts and the same firmware.

**Where the old money went:** the plastic itself is only about $8 for the base and $6 per level. The rest is parts a printer can't make well:

| Premium cost | Base kit | Per level |
| --- | --- | --- |
| Electronics (ESP32, 2 × TMC2209, USB-C PD, OLED, encoder, jam sensor, wiring) | \~$65 | none |
| Motors and metal motion parts (new roll motor, aluminium pulleys, shafts, bearings, dampers) | \~$41 | \~$33 (ground shafts, MR105ZZ bearings, pulleys, pins) |
| Silicone sleeves, O-rings, balls | none | \~$14 |
| Screws, inserts, feet, filament | \~$23 | \~$10 |

That earlier BOM priced everything at single-unit Amazon prices and included upgrades you don't strictly need: a jam sensor, motor dampers, USB-C power, aluminium pulleys, ground shafts, new bearings and a new roll motor. The main build drops them, reuses your Ender 3 motor, bearings, pulleys, endstop and screws, and keeps only what a printer can't make.

### Main build (low cost)

All bearings come from your own stock, so the BOM buys none. It also reuses one of the Ender 3's steppers, its Z lead screw, the Z endstop and its M3/M4/M5 screws. Prices are AliExpress prices, rounded.

**Base kit**

| Part | Qty | Cost |
| --- | --- | --- |
| ESP32 DevKitC | 1 | $5 |
| TMC2209 driver module (keep this: it is what makes it quiet) | 1 | $5 |
| Motor: Ender 3 NEMA 17 | 1 | $0 (owned) |
| Drive shaft: the Ender 3's 8 mm lead screw, cut to length, or an 8 mm rod for about $3 | 1 | $0 (owned) |
| Three 608ZZ bearings (skate bearings) for the drive shaft, from your stock | 3 | $0 (owned) |
| Crankshaft: 5 mm steel rod in 625ZZ bearings; crank pins are M5 bolts in 625ZZ (bearings from your stock) | 1 set | $1 |
| 12 V 2 A wall adapter + DC jack (or any old 12 V brick) | 1 | $6 |
| MP1584 buck, SS54 diode, fuse | 1 set | $3 |
| Display: your Ender 3 12864 display and knob (owned), 74HCT125 buffer, push button | 1 each | $1 |
| Ender endstop (home switch) | 1 | $0 (owned) |
| Perfboard, JST plugs, wire, resistors | 1 lot | $5 |
| M3 heat-set inserts (screws from the Ender) | 1 lot | $4 |
| Rubber feet: the four Bambu X1C feet you have | 4 | $0 (owned) |
| 316 stainless 6 mm balls, pack of 100 (covers 3 levels) | 1 | $6 |
| PETG for base, rails and lid (\~400 g) |  | $8 |
| **Base kit total** |  | **\~$45** |

**Per-level kit**

| Part | Qty | Cost |
| --- | --- | --- |
| 5 mm bright steel rod (hardware store or AliExpress), cut into 240 mm roller shafts | 4 | $4 |
| 625ZZ (or MR105ZZ) bearings from your stock, in the end plates | 8 | $0 (owned) |
| NBR O-rings 10 × 3 mm, bag of 50 (covers 3 levels) | 16 per level | $1 |
| M4 bolts as corner pins and idler axles, screws from the Ender | 1 lot | $1 |
| PETG for deck, lifter and rail segments, rollers and gears (\~300 g) |  | $6 |
| **Per-level total** |  | **\~$12** |

| Stack | Budget | Premium |
| --- | --- | --- |
| 1 level (6 bottles) | **\~$57** | \~$128 |
| 2 levels (12 bottles) | **\~$69** | \~$165 |
| 3 levels (18 bottles) | **\~$81** | \~$202 |

**Tradeoffs compared with the premium parts**

- **Shipping:** AliExpress parts take 2 to 4 weeks. Buying the same parts on Amazon roughly doubles the electronics cost.
- **Shafts:** plain steel rod is less straight and round than ground shaft, so the rollers may run slightly less smoothly. Roll each rod on a sheet of glass and keep the straightest four for each level.
- **Bearings:** all from your own stock, so nothing to buy. The design uses 5 mm bore bearings: 8 per level for the rollers and 4 more for the crankshaft and crank pins. The drive shaft needs three 608ZZ (8 mm bore), the size used in skateboard wheels; I assumed you have these, and they cost about $1 each if not. 625ZZ (16 mm OD) is the default and makes the roller end plates 1 mm thicker; if you have MR105ZZ (10 mm OD), use those and print the matching end plates. Spin each one and throw out any that feel gritty.
- **Printed gears and worms:** the loads are light, but wear is the unknown. Print them in PETG at 0.12 mm layers, grease them, and look at the teeth after the first few hours.
- **Dropped upgrades:** no AS5600 jam sensor (StallGuard still detects jams), no motor damper (print a TPU pad if you have TPU), the Ender 3 display instead of a new OLED, and a 12 V brick instead of USB-C power.
- **Kept on purpose:** the TMC2209 driver and the ESP32. A cheaper A4988 driver would save about $3 but whine audibly, and quiet running was one of your requirements.
- **Ender 3 display (now the default):** your Ender 3's 12864 LCD and knob replace the OLED and encoder, which saves about $4 after buying a $0.50 buffer chip. To use the OLED instead, build the firmware with `DISPLAY_ENDER3=0` and set `display = "oled"` in the CAD.

### Optional upgrades (the earlier premium build)

Buy any of these in place of the matching main-build part if you want the extra smoothness or features. The full premium build is listed for reference. It was priced before the parts were modelled, so take shaft and belt sizes from the [hardware list](../cad/README.md#hardware-the-printed-parts-need) instead: the crankshaft is now 5 mm. The lines that later revisions made unnecessary (second motor and driver, belts, pulleys, coupler, second damper) are taken out.

**Premium base kit**

| Part | Qty | Cost |
| --- | --- | --- |
| ESP32 DevKitC (WROOM-32) | 1 | $8 |
| TMC2209 driver module (UART) | 1 | $7 |
| Motor: Ender 3 NEMA 17 | 1 | $0 (owned) |
| 8 mm ground rod 150 mm (crankshaft); bearings from your stock | 1 | $3 |
| M5 shoulder bolts for crank pins and conrods (bearings from your stock) | 4 | $4 |
| USB-C PD trigger board (12 V) | 1 | $12 |
| MP1584 5 V buck, SS54 diode, 2 A fuse and holder | 1 set | $5 |
| 1.3" SH1106 I²C OLED | 1 | $7 |
| KY-040 encoder + 12 mm MIX button | 1 each | $4 |
| Ender endstop (home switch) | 1 | $0 (owned) |
| AS5600 board + diametric magnet (jam sensor) | 1 | $5 |
| NEMA 17 vibration damper | 1 | $3 |
| Wire, JST-XH, perfboard, 10 k and 1 k resistors | 1 lot | $10 |
| M3 heat-set inserts, M3 and M4 screws | 1 lot | $12 |
| Rubber feet | 4 | $3 |
| PETG for base, rails and lid (\~350 g) |  | $8 |
| **Premium base kit total** |  | **\~$91** |

**Premium per-level kit**

| Part | Qty | Cost |
| --- | --- | --- |
| 5 mm ground shaft, 230 mm (rotating roller shafts) | 4 | $12 |
| MR105ZZ bearings (from your stock) | 8 | $0 |
| Silicone tube 12 ID × 16 OD (roller sleeves) | 1 m | $8 |
| M4 shoulder pins (deck corners) | 4 | $4 |
| 6 mm 316 stainless balls | 12 | $3 |
| Screws and inserts | 1 lot | $4 |
| PETG for deck, lifter and rail segments (\~250 g) |  | $6 |
| **Premium per-level total** |  | **\~$37** |

**Premium totals** (bearings from your stock): 1 level about $128, 2 levels about $165, 3 levels about $202.

Optional: a FYSETC E4 board (ESP32 with 4 TMC2208/2209 drivers onboard, \~$30) can replace the DevKit, the driver module and the perfboard. The firmware pins would change. See Electronics.

## Printed parts

Default settings for the X1C: PETG, 0.4 mm nozzle, 0.2 mm layers, 4 walls, 25 % gyroid infill. Bearing seats are printed 0.1 mm undersize and pressed in.

The STLs and the full print list (with orientations and the hardware each part needs) are in [cad/README.md](../cad/README.md). A build is 29 printed parts for base + 1 level, 51 for 2 levels and 73 for 3, including the display cradle. Revision 3 merged parts to suit the 256 mm X1C bed. Revision 4 adds 45° chamfers to the outer edges and a 0.4 mm elephant-foot relief on every bed face, without touching any fit, sliding or bearing face. Revision 5 adds slotted stop bars (bottles 84 to 96 mm), O-ring rollers, ribbed rail channels, a tunable yoke slot, pockets for the Bambu X1C feet and a cradle for the Ender 3 display. Revision 6 replaces the belt drive between levels with bevel gears and cross shafts, and moves the drive stop bar's front screw clear of the corner rail. Revision 7 drives the rocking and the rolling with one motor in the base. Revision 8 replaces all the belts with one upright shaft.

| Part | Qty | Orientation | Notes |
| --- | --- | --- | --- |
| Base shell | 1 | floor down | crank towers, shaft bearing seat, motor posts, electronics bay; the display ribbon slot and MIX button hole are in its front wall |
| Display cradle | 1 | on its mounting plate | holds the Ender 3 display; measure your case first |
| Base lid | 1 | flat | holds the 4 guide rails and the middle shaft bearing |
| Crank arms | 2 (cap, drive) | flat | 100 % infill; the cap arm carries the home flag |
| Yoke + level 1 lifters | 2 (cap, drive) | flat on the outer face | one U-shaped part per end; the cap pair is 11.5 mm longer for the 3° caps-up bias |
| Crank wheel | 1 | gear side down | 30T worm wheel on the crankshaft; 0.12 mm layers, 100 % infill |
| Shaft worm | 1 | standing on its gear | 35T gear and base worm in one part; 0.12 mm layers, 100 % infill |
| Motor pinion | 1 | teeth down | 33T gear on the motor shaft |
| Guide-rail segment | 4 per level | standing upright | 104 mm at level 1, 90 mm above; tongue joint with one M3 × 30 cross bolt |
| Lifter segment | 4 per added level | lying flat | 90 mm, slotted lap joint |
| Deck with end plates | 1 per level | tray side down | 244 × 134 mm; shaft tunnel, bearing seats, deck-pin bosses and cap-end bumpers in one part |
| Stop bars | 2 per level | flat | separate so they can be reprinted for another bottle length |
| Roller halves | 8 per level (3 drive, 1 geared drive, 4 cap) | standing on end | 12 mm core; every drive half has a link gear, and roller 4's also has the worm gear |
| Level worm | 1 per level | standing on its hub | three-start worm on the drive shaft; 0.12 mm layers, 100 % infill |
| Link idler | 2 per level | flat | 15T gear on an M4 screw |
| Top lid frame | 1 | flat | sits on the top rail tongues and holds the top shaft bearing |

Print time is roughly 9 h for the base kit and 7 h per level.

## Electronics, wiring and pinout

**Power:** a 12 V 2 A brick (or a USB-C PD trigger as an upgrade) → 2 A fuse → SS54 reverse diode → 12 V bus for the TMC2209 VM pin, with a 100 µF capacitor next to it. The MP1584 buck makes 5 V for the ESP32 VIN. The driver VIO and the optional AS5600 run from the ESP32 3V3. The Ender 3 display runs from 5 V (EXP1-10). Its ST7920 needs 5 V logic, so SCK, MOSI, CS and the beeper go through a 74HCT125 powered from 5 V. Before wiring the knob lines (EXP1-2, 3 and 5) straight to the ESP32, power the display alone and measure them. If they sit at 5 V, the board pulls them up to 5 V, so add a 10 k / 20 k divider on each.

**Ender 3 EXP1 pinout** (Marlin `CR10_STOCKDISPLAY`): 1 beeper, 2 knob click, 3 encoder A, 4 not used, 5 encoder B, 6 LCD SCK, 7 LCD CS, 8 LCD MOSI, 9 GND, 10 5 V.

**Driver:** the TMC2209's UART uses one line. ESP32 TX goes through a 1 k resistor to PDN\_UART, and RX connects directly. The address is 0 (MS1 and MS2 to GND). R\_sense is 0.11 Ω. It runs in StealthChop.

**Cables:** the motor, home switch and electronics are all in the base. Nothing electrical is on the moving levels.

| Function | ESP32 GPIO | Goes to |
| --- | --- | --- |
| Motor STEP / DIR / EN | 25 / 26 / 27 | TMC2209 (EN active low) |
| TMC UART RX / TX | 16 / 17 | PDN\_UART (TX via 1 k) |
| LCD SCK / MOSI / CS | 18 / 23 / 5 | via 74HCT125 to EXP1-6 / EXP1-8 / EXP1-7 (ST7920 over SPI) |
| Beeper | 14 | via 74HCT125 to EXP1-1 |
| Encoder A / B / click | 19 / 21 / 22 | EXP1-3 / EXP1-5 / EXP1-2 |
| Display power | 5 V / GND | EXP1-10 / EXP1-9 |
| MIX button | 4 | momentary to GND |
| Home switch | 34 | Ender endstop, 10 k pull-up to 3V3; NC, so pressed reads HIGH |
| Running LED | 2 | onboard LED |

With a FYSETC E4 instead, use its onboard X driver and its fixed pins, and change only the pin block at the top of the firmware.

## Firmware and controls

The firmware is in PaintRoller.ino, with a platformio.ini. It uses FastAccelStepper, TMCStepper, U8g2, Preferences and WebServer. The run, pause, reverse, parking and fault logic was tested in a desktop simulation. **It has not been built with the real libraries yet**, so expect a small fix or two on the first build.

- **One motor drives every level**, so the firmware does not change when you add a level. Only the motor current might: 800 mA by default for the Ender 3 motor. The display is the stock Ender 3 12864 (ST7920, U8g2 hardware SPI at 600 kHz), and the buzzer beeps on each click. Build with `DISPLAY_ENDER3=0` for the 0.96" SSD1306 OLED and KY-040.
- **Rocking:** geared to the rollers, so it has no settings. The status screen shows the time for one rock at the current speed.
- **Cycle:** run forward, ramp, pause, run reverse, ramp, pause, repeat for the session length. Then park caps up and wait for the next interval (default 10 min every 6 h).
- **Controls:** turn the encoder to scroll and click to edit. On the status screen, a long press starts a session when idle and stops one that is running. The MIX button starts a session, and a long press on MIX starts boost (40 RPM for 2 min).
- **Settings** survive power loss in NVS. The menu covers speed, run and pause times, session, interval, boost, motor current and jam detection. Settings saved by older firmware are reset to the defaults once.
- **Wi-Fi (optional):** the access point "PaintRoller" serves a page with the same settings and Mix / Boost / Stop buttons. Build with ENABLE\_WIFI=0 to drop it.
- **Jam detection (optional):** StallGuard on the driver. A jam in the rollers or the rocking stops the motor and shows FAULT. The load rises and falls once per rock, so set the threshold over a full rock.
- **Parking:** after a session the motor runs on at 10 RPM bottle speed until the crankshaft home switch trips, so bottles always end caps up. That takes up to 33 s. It gives up after 60 s and shows a fault.

## Assembly and adding a level

**Base**

1. Press the 625ZZ bearings into the crank towers, a 608ZZ into the floor and a 608ZZ into the underside of the lid.
2. Fix `motor_pinion` to the motor, lower the motor onto its four posts shaft down, and screw it from below with M3 × 20.
3. Stand `shaft_worm` on the floor bearing, in mesh with the pinion. Push the 5 mm crankshaft through the towers and `crank_wheel`, with the wheel in mesh with the worm, and fit both crank arms exactly 180° apart. Grease the teeth.
4. Fit the home switch to the outer face of its post, and check that the home flag on the +X crank arm trips it at top dead centre. The yokes go in after the lid, in step 6.
5. Wire the electronics bay to the pinout above. Power up with no motor connected and check 12 V, 5 V and 3V3.
6. Fit the base lid. Drop the two yokes in through its slots, with a bearing in each yoke slot, and push the M5 crank pins through the crank arms. Then fit the first four guide-rail segments.
7. Push the drive shaft down through the lid and `shaft_worm` into the floor bearing. Tighten both grub screws through the hole in the back of the base.

**Each level (the same for levels 1, 2 and 3)**

8. Press the 625ZZ bearings into the deck's end plates from inside the tray. Roll four 10 × 3 O-rings into the grooves of each roller (two per half), lay the halves in with `roller_drive_geared` at the back, and push each rod through from outside.
9. Screw the two link idlers to the drive-end plate with M4 × 16 screws. Leave them just loose enough to spin. Then fit the stop bars, slide them against a bottle and tighten.
10. For level 2 or 3, lift off the lid frame, stack four more 90 mm rail segments with an M3 × 30 cross bolt through each joint, and bolt four lifter segments onto the ones below. The level 1 lifters are part of the yokes.
11. Lower the deck over the shaft, so the shaft passes through the tunnel, and pin it to the lifters.
12. Slide a level worm down the shaft, hub up, and turn it into mesh with the back roller. With the deck near mid-stroke, line its grub screw up with the hole in the tunnel wall and tighten it through that hole. Grease the teeth.
13. Put the lid frame on, with its 608ZZ bearing over the top of the shaft. No wiring is needed. Stop at 3 levels.

**Shaft length:** 175 mm for 1 level, 265 mm for 2 and 355 mm for 3. If you expect to add levels, start with the 355 mm shaft and let it stand up through the lid frame. To change it later, loosen the grub screws and pull it out of the top.

## Test checklist

- [ ] 12 V, 5 V and 3V3 are correct, and the fuse is fitted.
- [ ] The driver answers on UART at boot (the serial log says OK).
- [ ] Home switch reads LOW when free and HIGH when pressed. If not, flip HOME\_TRIGGERED\_LEVEL.
- [ ] Turning the drive shaft by hand with the power off moves everything smoothly, and both ends move in opposition.
- [ ] With the power off and all bottles loaded, the levels stay where they are at any angle.
- [ ] The level worms turn freely at both ends of the rock, with no tight spot.
- [ ] The worm and gear teeth show no heavy wear after 5 hours.
- [ ] Measured tilt is about ±10° with a +3° caps-up bias, the same on every level (phone inclinometer on each deck).
- [ ] Parking stops caps up within 40 s.
- [ ] All driven rollers (2, 3 and 4 on every level) turn the same direction. FWD is the direction you expect; if not, set DIR\_INVERT.
- [ ] Rollers at 32.5 RPM give bottles about 20 RPM (count a marked bottle for 30 s).
- [ ] No gear skips over a full rock cycle with all bottles loaded.
- [ ] Bottles stay in their valleys and do not walk into the bumpers over a 10 min session.
- [ ] Noise is acceptable at 1 m (StealthChop).
- [ ] A setting changed in the menu survives a power cycle.
- [ ] Holding a roller by hand triggers a jam fault, if jam detection is on.
- [ ] The Wi-Fi page loads at 192.168.4.1 and its buttons work, if Wi-Fi is on.
- [ ] Leak test: one bottle of water with a loose cap for one session leaves only the drip tray wet.

* [ ] With the stack parked, every bottle on every level can be lifted out by hand without touching the level above.
* [ ] With 3 levels and all 18 bottles loaded, the motor doesn't skip at 40 RPM boost.

## v2 ideas

- Swappable roller pitch plates for 35 ml AK and Scale75 bottles and for wider bottles.
- A cam-profiled crank for a dwell at each end of the rock, as some lab rockers do.
- Pogo-pin or magnetic deck pins for tool-free deck removal and cleaning.
- A small app or Home Assistant integration over MQTT, with a schedule per paint set.
- Load cell or AS5600 trend logging, to warn before a roller O-ring wears.
- A clear acrylic dust cover over the stack.
- An injection-friendly redesign of the deck and lifters if you want to make several.
