# Paint Bottle Roller: design

Revision 7 · December 2026 · Scott Hancock

## Summary

The design is now a modular, lab-style roller-rocker. You start with a base plus 1 or 2 levels and can add up to **3 levels**. Each level holds 6 bottles lying lengthwise, and the levels are **90 mm apart, so you can reach in and load or grab bottles by hand**. **One motor in the base drives everything.** Through a worm it raises and lowers the two ends of every level in opposition, by ±19 mm (about ±10°), and through GT2 belts it spins every roller on every level. Every level hangs from the same four lifter bars, so every level gets exactly the same motion.

| Stack | Bottles | Height |
| --- | --- | --- |
| Base + 1 level | 6 | about 180 mm |
| Base + 2 levels | 12 | about 270 mm |
| Base + 3 levels (maximum) | 18 | about 360 mm |

Heights are to the top of the lid frame, and the rubber feet add 6 mm. The base is 250 × 160 mm. The drive boxes make it about 300 mm long, and the display and rear pulleys make it about 240 mm deep. The main (low-cost) build reuses your Ender 3 parts and costs about **$65 for 1 level, $80 for 2 and $96 for 3** (see BOM). Pictures of the current design are in the [main README](../README.md).

The design assumes a 26 × 92 mm bottle. The stop bars adjust for bottles 84 to 96 mm long, but measure one before printing the decks.

## Layout and dimensions

Each level module adds 90 mm of height. That leaves about 48 mm between the top of a bottle and the underside of the level above, enough to reach in, lift a bottle clear of the rollers and take it out. The stack is limited to 3 levels. The 32 mm of rocking room is needed only once below level 1 and once under the lid, because all the levels move together.

Axes: **X** is the bottle axis, with the caps toward +X (the loading end) and the drive at −X. **Y** is depth. **Z** is up.

| Part | Size | Contents |
| --- | --- | --- |
| Base (fixed) | 250 × 160 × 62 mm | The motor, jackshaft with worm, crankshaft with 2 cranks, lifter yokes, home switch, electronics, MIX button and the Ender 3 display cradle on the front |
| Rock clearance | 32 mm | Room for the −X end of level 1, which drops about 30 mm at the bottom of its stroke |
| Level module (rocks) | 244 × 115 mm deck (128 mm at the stop-bar posts), 90 mm pitch | 4 rollers, 6 bottles, drip tray floor with a low front lip, 4 lifter segments, 4 guide-rail segments, bevel gears and a cross shaft for the belt between levels |
| Lid | Frame on the 4 rails | Holds the rail tops square; open in the middle |

How the X length adds up: the deck is 244 mm long, with an 8 mm end plate at each end. Between them are two bottles end to end (184 mm), the O-ring drive zone and three domed stops. The lifters and rails sit at X = ±110 mm. The drive boxes hang off the −X end of the decks and reach about 45 mm past the base.

How the depth adds up: 4 rollers at 29 mm pitch span 103 mm, and the deck walls bring that to 115 mm. The lifter bars run from Y = ±58 to ±70 mm and the guide rails reach ±78 mm, which makes the base 160 mm deep. On level 1 the belt pulleys behind the back rails reach about 18 mm past the back of the base. The rails sit only at the four corners, so the front of every level is open.

## Loading and unloading by hand

The 90 mm level pitch replaces the pull-out drawers from the previous revision. It costs 40 mm of height per level but needs no slides, clutches or extra width, and it keeps the single motor driving straight up through the belts.

- **Open front:** each deck has a full-height back wall but only a 10 mm lip at the front, and the guide rails sit at the corners. Reach in from the front at any level.
- **Front valley:** lift the bottle straight up and out.
- **Middle and back valleys:** lift the bottle about 20 mm so it clears the rollers, then slide it forward over the front rollers. The 48 mm of hand room above the bottles allows for this.
- **Cap end:** the end plate comes up to about 3 mm below the top of the bottles, so lift the outer bottles about 25 mm to take them out over it.
- **Stop first:** press Stop (or hold the encoder) before reaching in. The stack parks caps up at about +13°, so bottles you drop in roll back against the drive-end stop.
- **Pinch points:** the lifters at the four corners move ±19 mm. Keep fingers out of the corners while it rocks. Also keep fingers away from the open belts behind level 1. The motor runs at low current, but treat it like any moving machine.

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

## Drive (one motor for everything)

The motor is **one of your spare Ender 3 NEMA 17s** (40 mm body, about 0.4 Nm holding), fixed in the base. A 20T : 32T belt (GT2 150 mm) turns a **jackshaft**, and the jackshaft does both jobs:

- **Rocking:** a printed one-start worm on the jackshaft turns an 18-tooth wheel on the crankshaft, 18 : 1.
- **Rolling:** a 20T pulley on the back end of the jackshaft drives a 36T pulley on the level 1 deck (GT2 274 mm). A second belt (GT2 380 mm) runs along the back of the deck to the level 1 cross shaft, and its bevel gears turn roller 2.

**Why the rocking doesn't upset the belt:** a deck tilts about the middle of the line between its corner pins. The pulley on the deck sits at that point, so it moves only about 3 mm sideways and less than 1 mm up or down while the deck ends move ±19 mm. With the pulley 2 mm toward the cap end, the distance to the jackshaft stays within ±0.15 mm. The second belt rides on the deck, so its length never changes.

**Fixed ratio:** one rock takes 10 roller turns, or 28.8 motor turns. Rock time in seconds is about 369 / bottle RPM: 18.5 s at 20 RPM, 37 s at 10 RPM and 9 s in 40 RPM boost. Rocking can't be set or switched off on its own. To change the ratio, change `wheel_n` or the pulley sizes in the CAD.

**Holding:** the worm's lead angle is 5.3°. Printed PETG on PETG has enough friction that the levels shouldn't turn it backwards, so they should stay where they stop with the power off. Check this on the first build, because grease lowers the friction.

**Inside a level:** 28 × 3 mm NBR O-rings chain the rollers. Roller 2 drives roller 1, and roller 3 drives roller 4, on groove G1. Roller 2 drives roller 3 on groove G2. All four rollers turn the same way, so all six bottles turn the same way. The groove root is 14 mm, the belt path about 111 mm, and the stretch about 14 %. That grips well enough for this load without loading the bearings hard.

**Between levels:** at the −X end of every level, a 1 : 1 pair of printed bevel gears (16 teeth, module 1.5) links roller 2 to a short **cross shaft along Y**. The cross shaft runs in two 625ZZ bearings in a printed drive box and carries two GT2 20T pulleys, V1 (Y = −37.5) and V2 (Y = −46). A closed **GT2 6 mm × 220 mm** loop links the cross shaft of one level to the next. Its centre distance is C = (220 − 40) / 2 = **90 mm**, exactly the level pitch. Level 1→2 runs on V1 and 2→3 on V2, so no pulley carries two belts. Every level has the same gears, so every roller turns the same way at the same speed.

**Why the belts survive the rocking:** the decks tilt about Y but stack straight up. Pulleys on roller 2 itself (along X) would slide sideways past each other by 90 × sin(tilt), up to 20 mm, and throw the belt. The cross shafts lie along the tilt axis, so rocking only moves them within the belt's own plane. The belt stays vertical and in line, and the shafts stay exactly 90 mm apart.

**Tension:** each belt between levels needs a little take-up for print tolerance. The holes where each lifter segment bolts to the one below are slotted: slide it up, then clamp.

**Speed:** the target is 20 RPM at the bottle, which mixes without foaming. Bottle speed is 0.615 × roller speed, so the rollers run at 32.5 RPM and the motor at 32.5 × 2.88 = 93.6 RPM. At 200 steps × 16 microsteps that is 93.6 × 3200 / 60 = **4992 Hz** on STEP. Boost runs the bottles at 40 RPM for 2 minutes.

**Reversal:** the cycle is run, ramp down, pause, then run the other way. Reversing stops bottles creeping toward one end and evens out sediment. The rocking reverses too, which makes no difference to the bottles.

## Rocking (end lifters, like a lab roller-rocker)

There is no centre pin. Each deck is carried at its four corners by **vertical lifter bars** at X = ±110 mm, just outside the front and back of the deck. The −X and +X ends move up and down in opposition, so the deck tilts about its own middle without a physical pivot.

- **Lifters:** one printed lifter segment per level (90 mm), bolted end to end. Each lifter slides in a **fixed corner guide rail**, also one segment per level. The level 1 lifters are part of the yokes.
- **Deck pins:** each deck has a boss at each corner of its end plates, 32 mm above the deck floor, for an M4 pin. The −X pins sit in round holes. The +X pins ride in a short slot, which absorbs the \~3.3 mm change in horizontal length as the deck tilts.
- **Crankshaft:** one 5 mm shaft in the 62 mm base carries two cranks set 180° apart, r = 19 mm. Each crank pin runs in a slot in a yoke (a Scotch yoke) that carries the lifter pair at that end, so each end moves **±19 mm**, about **±10°** of tilt.
- **Caps-up bias:** the +X (cap) end lifters are 11.5 mm longer than the −X ones, so the decks sit at +3° at mid-stroke. Paint is kept off the dropper tip most of the cycle.
- **Drive:** the worm on the jackshaft turns the crankshaft, 18 : 1.
- **Identical motion on every level:** all decks hang from the same lifters, so level 1 and level 3 tilt by exactly the same angle at the same instant.
- **Gravity balance:** the two ends move in opposition, so most of the weight cancels at the crankshaft. The motor mainly fights friction and any imbalance.
- **Home and park:** a flag on the crankshaft trips the Ender endstop at top dead centre of the cap end. At the end of a session the motor turns slowly on until the switch trips, so the levels park caps up. The bottles roll a little while it does.

Tilt at crank angle φ: h\_R = 5.8 + 19 sin φ, h\_L = −h\_R, tilt = asin((h\_R − h\_L) / 220 mm).

At the default 20 RPM on the bottles, one rock takes 18.5 s, which is 3.25 RPM at the crank.

## Torque

**Rolling (worst case, 3 levels)**

| Load | Per level | 3 levels |
| --- | --- | --- |
| 8 × 625ZZ bearing drag (\~0.5 mNm each) | 4 mNm | 12 mNm |
| 3 O-rings, hysteresis (\~2 mNm each) | 6 mNm | 18 mNm |
| Rolling resistance, 6 bottles on NBR O-rings | \~3 mNm | 9 mNm |
| GT2 loops between levels and along the deck (\~3 mNm each) |  | 9 mNm |
| Bevel gears and cross-shaft bearings (\~3 mNm per level, estimated) | 3 mNm | 9 mNm |
| **Total at roller 2** |  | **\~57 mNm** |

Through 1.8 : 1 that is about 32 mNm at the jackshaft.

**Rocking**

- A deck plus 6 full bottles is about 250 g, so 3 levels is about 0.75 kg on the lifters.
- The ends move in opposition, so the deck weight mostly cancels. Allow about 1.5 N of imbalance plus the level 1 drive parts at the −X end, about 50 mNm in all, plus about 40 mNm of guide and yoke friction. That is about 90 mNm at the crankshaft.
- A dry printed worm at this lead angle is only about 25 % efficient, so through 18 : 1 that is about 20 mNm at the jackshaft.

**Motor:** about 52 mNm at the jackshaft is **about 35 mNm at the motor** after the 1.6 : 1 belt. The Ender 3 NEMA 17 at 800 mA in StealthChop gives roughly 0.2 Nm at 94 RPM, so there is about 5× margin at 3 levels. The friction figures are estimates, so check that it doesn't skip in 40 RPM boost.

## Paint handling

- **Agitator balls:** 2 × 6 mm **316 stainless** balls per bottle. They do the real mixing as the bottle rolls and rocks. Avoid 52100 chrome steel, which rusts in water-based paint.
- **Leaks:** all caps point to +X and the deck is biased +3° caps up, so paint sits away from the dropper tip. Close caps firmly. Parking always ends caps up.
- **Drip trays:** each deck floor is a shallow tray under the rollers, so a leak stays on its own level and wipes out.
- **No walking off:** bottles touch axis-centred bumpers at both ends of each valley. Reversing direction each cycle also cancels creep.
- **No label wear:** bottles ride on soft NBR O-rings, all rollers turn at the same surface speed, and the O-ring chain means nothing slips against the label.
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

All bearings come from your own stock, so the BOM buys none. It also reuses one of the Ender 3's steppers, two of its GT2 20T motor pulleys, the Z endstop and its M3/M4/M5 screws. Prices are AliExpress prices, rounded.

**Base kit**

| Part | Qty | Cost |
| --- | --- | --- |
| ESP32 DevKitC | 1 | $5 |
| TMC2209 driver module (keep this: it is what makes it quiet) | 1 | $5 |
| Motor: Ender 3 NEMA 17 | 1 | $0 (owned) |
| GT2 closed loops: 150, 274 and 380 mm; use two Ender GT2 20T pulleys | 1 each | $3 |
| Two M5 × 40 hex bolts and locknuts, 95 mm of 5 mm rod (jackshaft) | 1 set | $1 |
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
| **Base kit total** |  | **\~$49** |

**Per-level kit**

| Part | Qty | Cost |
| --- | --- | --- |
| 5 mm bright steel rod (hardware store or AliExpress), cut as roller shafts: three 240 mm, one 266 mm (roller 2) | 4 | $4 |
| 625ZZ (or MR105ZZ) bearings from your stock: 8 in the end plates, 2 on the cross shaft | 10 | $0 (owned) |
| NBR O-rings 10 × 3 mm, bag of 100 (covers 3 levels + spares) | 24 per level | $1.50 |
| NBR O-rings 28 × 3 mm (from an assortment box) | 3 | $1 |
| GT2 20T pulleys: printed as part of the two bevel gears | 2 | $0 |
| 5 mm rod for the cross shaft (offcut): 153 mm on level 1, 65 mm above | 1 | $0.50 |
| GT2 6 mm 220 mm closed loop | 1 | $1 |
| M4 bolts as corner pins, screws from the Ender | 1 lot | $1 |
| PETG for deck, lifter and rail segments, gears and drive box (\~320 g) |  | $6.50 |
| **Per-level total** |  | **\~$15.50** |

| Stack | Budget | Premium |
| --- | --- | --- |
| 1 level (6 bottles) | **\~$65** | \~$141 |
| 2 levels (12 bottles) | **\~$80** | \~$188 |
| 3 levels (18 bottles) | **\~$96** | \~$235 |

**Tradeoffs compared with the premium parts**

- **Shipping:** AliExpress parts take 2 to 4 weeks. Buying the same parts on Amazon roughly doubles the electronics cost.
- **Shafts:** plain steel rod is less straight and round than ground shaft, so the rollers may run slightly less smoothly. Roll each rod on a sheet of glass and keep the straightest four for each level.
- **Bearings:** all from your own stock, so nothing to buy. The design uses 5 mm bore bearings: 8 per level for the rollers, 2 per level for the cross shaft, and 10 more for the base and the level 1 drive. 625ZZ (16 mm OD) is the default and makes the roller end plates 1 mm thicker; if you have MR105ZZ (10 mm OD), use those and print the matching end plates. Spin each one and throw out any that feel gritty.
- **Printed worm, wheel and pulleys:** the loads are light, but wear is the unknown. Print them in PETG at 0.12 mm layers, grease the worm, and look at the teeth after the first few hours.
- **Dropped upgrades:** no AS5600 jam sensor (StallGuard still detects jams), no motor damper (print a TPU pad if you have TPU), the Ender 3 display instead of a new OLED, and a 12 V brick instead of USB-C power.
- **Kept on purpose:** the TMC2209 driver and the ESP32. A cheaper A4988 driver would save about $3 but whine audibly, and quiet running was one of your requirements.
- **Ender 3 display (now the default):** your Ender 3's 12864 LCD and knob replace the OLED and encoder, which saves about $4 after buying a $0.50 buffer chip. To use the OLED instead, build the firmware with `DISPLAY_ENDER3=0` and set `display = "oled"` in the CAD.

### Optional upgrades (the earlier premium build)

Buy any of these in place of the matching main-build part if you want the extra smoothness or features. The full premium build is listed for reference. It was priced before the parts were modelled, so take shaft and belt sizes from the [hardware list](../cad/README.md#hardware-the-printed-parts-need) instead: the crankshaft is now 5 mm. The lines that revision 7 made unnecessary (second motor and driver, coupler, 60T pulley, second damper) are taken out.

**Premium base kit**

| Part | Qty | Cost |
| --- | --- | --- |
| ESP32 DevKitC (WROOM-32) | 1 | $8 |
| TMC2209 driver module (UART) | 1 | $7 |
| Motor: Ender 3 NEMA 17 | 1 | $0 (owned) |
| GT2 closed loops: 150, 274 and 380 mm | 1 each | $3 |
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
| **Premium base kit total** |  | **\~$94** |

**Premium per-level kit**

| Part | Qty | Cost |
| --- | --- | --- |
| 5 mm ground shaft, 230 mm (rotating roller shafts) | 4 | $12 |
| MR105ZZ bearings (from your stock) | 8 | $0 |
| Silicone tube 12 ID × 16 OD (roller sleeves) | 1 m | $8 |
| NBR O-ring 28 × 3 mm | 3 (+ spares) | $3 |
| GT2 20T aluminium pulley, 5 mm bore | 2 | $5 |
| GT2 6 mm 220 mm closed loop (to the level below) | 1 | $2 |
| M4 shoulder pins (deck corners) | 4 | $4 |
| 6 mm 316 stainless balls | 12 | $3 |
| Screws and inserts | 1 lot | $4 |
| PETG for deck, lifter and rail segments (\~250 g) |  | $6 |
| **Premium per-level total** |  | **\~$47** |

**Premium totals** (bearings from your stock): 1 level about $141, 2 levels about $188, 3 levels about $235.

Optional: a FYSETC E4 board (ESP32 with 4 TMC2208/2209 drivers onboard, \~$30) can replace the DevKit, the driver module and the perfboard. The firmware pins would change. See Electronics.

## Printed parts

Default settings for the X1C: PETG, 0.4 mm nozzle, 0.2 mm layers, 4 walls, 25 % gyroid infill. Bearing seats are printed 0.1 mm undersize and pressed in.

The STLs and the full print list (with orientations and the hardware each part needs) are in [cad/README.md](../cad/README.md). A build is 32 printed parts for base + 1 level, 54 for 2 levels and 76 for 3, including the display cradle. Revision 3 merged parts to suit the 256 mm X1C bed. Revision 4 adds 45° chamfers to the outer edges and a 0.4 mm elephant-foot relief on every bed face, without touching any fit, sliding or bearing face. Revision 5 adds slotted stop bars (bottles 84 to 96 mm), O-ring rollers, ribbed rail channels, a tunable yoke slot, pockets for the Bambu X1C feet and a cradle for the Ender 3 display. Revision 6 replaces the belt drive between levels with bevel gears and cross shafts, and moves the drive stop bar's front screw clear of the corner rail. Revision 7 drives the rocking and the rolling with one motor in the base.

| Part | Qty | Orientation | Notes |
| --- | --- | --- | --- |
| Base shell | 1 | floor down | crank towers, jackshaft posts, motor plate, electronics bay; the display ribbon slot and MIX button hole are in its front wall |
| Display cradle | 1 | on its mounting plate | holds the Ender 3 display; measure your case first |
| Base lid | 1 | flat | holds the 4 guide rails |
| Crank arms | 2 (cap, drive) | flat | 100 % infill; the cap arm carries the home flag |
| Yoke + level 1 lifters | 2 (cap, drive) | flat on the outer face | one U-shaped part per end; the cap pair is 11.5 mm longer for the 3° caps-up bias |
| Crank wheel | 1 | gear side down | 18T worm wheel on the crankshaft; 0.12 mm layers, 100 % infill |
| Jackshaft worm | 1 | standing on its hub | worm and 32T pulley in one part; 0.12 mm layers, 100 % infill |
| Tilt pulley, 36T pulley | 1 each | standing on end | level 1 only; carry the drive from the base to the cross shaft |
| Spacers | 2 (one STL) | standing on end | for the tilt pulley and belt tensioner bolts |
| Guide-rail segment | 4 per level | standing upright | 104 mm at level 1, 90 mm above; tongue joint with one M3 × 30 cross bolt |
| Lifter segment | 4 per added level | lying flat | 90 mm, slotted lap joint for belt tension |
| Deck with end plates | 1 per level | tray side down | 244 × 128 mm; bearing seats, deck-pin bosses and cap-end bumpers in one part |
| Stop bars | 2 per level | flat | separate so they can be reprinted for another bottle length |
| Roller halves | 8 per level (4 drive, 4 cap) | standing on end | 12 mm core; the drive half carries the O-ring groove collar |
| Roller gear | 1 per level | standing on its hub | roller 2: bevel gear |
| Belt gear | 1 per level | standing on the pulley end | cross shaft: bevel gear, V1 and V2 pulleys |
| Drive box | 1 per level | roof down | holds the cross shaft and covers the gears; level 1 has its own longer version |
| Top lid frame | 1 | flat | sits on the top rail tongues |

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
- **Parking:** after a session the motor runs on at 10 RPM bottle speed until the crankshaft home switch trips, so bottles always end caps up. That takes up to 37 s. It gives up after 60 s and shows a fault.

## Assembly and adding a level

**Base**

1. Press the 625ZZ bearings into the crank towers and the two jackshaft posts. Fit the jackshaft: loop the 150 mm belt round the `jack_worm` pulley, hold it between the posts, and push the 95 mm rod in from the back, through an Ender 20T pulley with the 274 mm belt already on it.
2. Mount the motor with its 20T pulley and slide it to tension the 150 mm belt. Fit the 5 mm crankshaft with `crank_wheel` over the worm and both crank arms, set exactly 180° apart. Grease the worm.
3. Check that the home flag on the +X crank arm trips the endstop at top dead centre. The yokes go in after the lid, in step 5.
4. Wire the electronics bay to the pinout above. Power up with no motor connected and check 12 V, 5 V and 3V3.
5. Fit the base lid, feeding the 274 mm belt up through its slot. Drop the two yokes in through its slots, with a bearing in each yoke slot, and push the M5 crank pins through the crank arms. Then fit the first four guide-rail segments.

**Level 1**

6. Press the 625ZZ bearings into the deck's end plates from inside the tray. Roll six 10 × 3 O-rings into the grooves of each roller (three per half), lay the halves in, and push each rod through from outside. Then fit the stop bars, slide them against a bottle and tighten.
7. Fit the three O-rings: 2→1 and 3→4 on G1, 2→3 on G2.
8. Fit the roller gear to roller 2, then the level 1 drive box, belt gear, cross shaft and 36T pulley. Bolt the tilt pulley and the belt tensioner to the back of the deck and fit the 380 mm belt. If you are adding level 2, loop its belt on first (see the [CAD assembly notes](../cad/README.md#assembly-notes)).
9. The level 1 lifters are part of the two yoke parts (the +X one is longer for the caps-up bias). Pin the deck to them.
10. Hang the 274 mm belt from the base on the tilt pulley's front ring. Lift the pulley's bolt in its slot until the belt is snug, then tighten.

**Adding a level (the same for levels 2 and 3)**

11. Lift off the top lid frame. Stack four more 90 mm rail segments onto the tongues, with an M3 × 30 cross bolt through each joint.
12. Bolt four lifter segments onto the tops of the ones below, leaving the screws loose in their slots.
13. Pin the new deck into the lifters. Loop a GT2 220 belt over the cross shaft of the level below and the cross shaft of the new deck, on the free plane (V1 for level 2, V2 for level 3).
14. Slide the new lifter segments up until the belt is snug (it should deflect about 4 mm with a light finger), then tighten.
15. Check that the bevel gears turn freely and put the lid back on. No wiring is needed. Stop at 3 levels.

## Test checklist

- [ ] 12 V, 5 V and 3V3 are correct, and the fuse is fitted.
- [ ] The driver answers on UART at boot (the serial log says OK).
- [ ] Home switch reads LOW when free and HIGH when pressed. If not, flip HOME\_TRIGGERED\_LEVEL.
- [ ] Turning the jackshaft by hand with the power off moves everything smoothly, and both ends move in opposition.
- [ ] With the power off and all bottles loaded, the levels stay where they are at any angle.
- [ ] The belt from the base stays snug through a full rock.
- [ ] The worm and wheel teeth show no heavy wear after 5 hours.
- [ ] Measured tilt is about ±10° with a +3° caps-up bias, the same on every level (phone inclinometer on each deck).
- [ ] Parking stops caps up within 40 s.
- [ ] All 12 rollers on 2 levels turn the same direction. FWD is the direction you expect; if not, set DIR\_INVERT.
- [ ] Rollers at 32.5 RPM give bottles about 20 RPM (count a marked bottle for 30 s).
- [ ] No belt skipping or O-ring slip over a full rock cycle with all bottles loaded.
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
- Spring-loaded belt idlers, so adding a level needs no tension adjustment.
- Pogo-pin or magnetic deck pins for tool-free deck removal and cleaning.
- A small app or Home Assistant integration over MQTT, with a schedule per paint set.
- Load cell or AS5600 trend logging, to warn before a roller O-ring wears.
- A clear acrylic dust cover over the stack.
- An injection-friendly redesign of the deck and lifters if you want to make several.
