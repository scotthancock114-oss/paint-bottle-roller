# Paint Bottle Roller

A modular, 3D-printed roller-rocker that keeps miniature paint mixed. It works like a lab tube roller-rocker: dropper bottles (Vallejo-style 17 ml) lie lengthwise on rollers that spin them, while the two ends of every level rise and fall in turn to rock the paint end to end. There is no centre pivot.

![The 1, 2 and 3 level versions side by side](render/levels-1-2-3.jpg)

**Current design: revision 9, made to keep the shopping list as short as possible.** All parts are modelled and exported as STLs, but nothing has been test printed yet.

| Stack | Bottles | Height | Printed parts |
| --- | --- | --- | --- |
| Base + 1 level | 6 | 260 mm | 32 |
| Base + 2 levels | 12 | 260 mm | 54 |
| Base + 3 levels (maximum) | 18 | 350 mm | 80 |

The base is 224 × 164 mm. The two frames always reach level 2, so 1 and 2 levels stand equally tall. The rubber feet add 6 mm.

## What you need to buy

The list is the same for 1, 2 or 3 levels, about **$19** in total, or about **$11** with an old power supply and some TPU.

| Item | Cost | Skip it if |
| --- | --- | --- |
| ESP32 DevKitC board | ~$5 | |
| TMC2209 driver module | ~$5 | |
| 12 V, 2 A power supply | ~$6 | you have an old 12 to 24 V supply that gives 2 A |
| O-rings, 12 mm inside × 2 mm, bag of 50 | ~$2 | you can print the rings in TPU |
| 100 µF, 35 V capacitor | ~$1 | you can salvage one |

Prices are estimates. Filament is extra: roughly 0.8, 1.0 or 1.3 kg of PETG for 1, 2 or 3 levels.

**Reused from what you have:** one Ender 3 motor, its lead screw, endstop, wiring and screws, your 608ZZ and 625ZZ bearings, the Bambu X1C feet, and any USB phone charger to power the ESP32.

**Printed instead of bought:** every rod, the crankshaft, all gears and worms, the pins and the frames.

## How it works

![The 2-level version running, at 4x speed](render/2-level-spin.gif)

- **One motor does everything.** It sits in the base, so no cable flexes. There are no belts.
- **Rocking:** a worm turns two cranks set half a turn apart. They push the frames at each end up and down by 17 mm, so every level tilts about ±10° in step. A 3° caps-up bias keeps paint off the dropper tips.
- **Rolling:** a worm at each level turns the back roller, and small gears link it to the next two. The bottles always roll steadily one way, then the other way after each pause.
- **The two speeds are linked.** At 20 RPM on the bottles, one rock takes about 14 seconds.
- **Loading:** levels sit 90 mm apart, which leaves about 48 mm above the bottles to reach in from the open front.
- **Controls:** it runs by itself every 6 hours. To start, stop or change the settings, join its Wi-Fi network from a phone. The button on the ESP32 board also works.

### One motor, one shaft

![The drive from the back, with the base and decks see-through](render/one-motor-drive.jpg)

The base and decks are see-through in this picture. The lead screw stands behind the levels and carries every worm.

### Inside the base

![The motor, the shaft with its worm, and the printed crankshaft](render/inside-base.jpg)

Two gears link the motor to the shaft. The worm above them turns the wheel on the printed crankshaft. It should also hold the levels still when the power is off.

### At each level

![Printed rollers with their gears](render/level-drive.jpg)

Each roller is a printed rod with two printed sleeves keyed onto it. The deck only tilts front-on to the shaft, so the back roller never gets closer to it and the worm stays in mesh. The posts in the middle are the bottle stops.

## Build it

1. **Measure a bottle.** The stops are fixed for 26 × 92 mm bottles. Set `bottle_d` and `bottle_l` in [`paint_roller.scad`](cad/paint_roller.scad) if yours differ, then run `cad/export.sh`.
2. **Print the fit test.** Print [`fit_test.stl`](cad/stl/fit_test.stl) and check the rod, pin and bearing fits before the large parts.
3. **Print the parts.** They are PETG, need no supports and need a 256 × 256 mm bed. The [print list](cad/README.md#print-list) has quantities and settings.
4. **Assemble and wire it.** Follow the [assembly steps](docs/design.md#assembly-and-adding-a-level), the [CAD assembly notes](cad/README.md#assembly-notes) and the [wiring](docs/design.md#electronics-wiring-and-pinout).
5. **Flash the firmware.** With PlatformIO, run `cd firmware && pio run -t upload`. With the Arduino IDE, open `firmware/PaintRoller/PaintRoller.ino` and install FastAccelStepper. Change the Wi-Fi password at the top of the file first.

## What still needs checking

- **Printing:** no part has been test printed. The CAD was checked for clashes, and the gears for free mesh, through a full rock cycle with 3 levels.
- **Printed rods and gears:** their stiffness, wear and grip are estimates. Print one roller first, grease the gears, and check that the levels stay put when the power goes off.
- **Sway:** there are no guide rails above the base, so the stack may sway a little, most at 3 levels. Build 2 levels first.
- **Firmware:** the logic was tested in a desktop simulation, but it has not been built with the real libraries yet, so expect a small fix or two.

## What's in this repository

| Folder | Contents |
| --- | --- |
| [`docs/design.md`](docs/design.md) | Full design: dimensions, drive, rocking, torque, BOM, wiring, assembly and tests |
| [`cad/`](cad/README.md) | OpenSCAD source, STLs, print list and the changes in each revision |
| [`firmware/`](firmware/) | ESP32 firmware |
| [`render/`](render/) | Pictures of the current design, plus the out-of-date [early concept](render/early-concept/) |
