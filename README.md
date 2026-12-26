# Paint Bottle Roller

A modular, 3D-printed roller-rocker that keeps miniature paint mixed. It works like a lab tube roller-rocker: dropper bottles (Vallejo-style 17 ml) lie lengthwise on rollers that spin them, while the two ends of every level rise and fall in turn to rock the paint end to end. There is no centre pivot.

![The 1, 2 and 3 level versions side by side](render/levels-1-2-3.jpg)

**Current design: revision 7.** All parts are modelled and exported as STLs, but nothing has been test printed yet.

| Stack | Bottles | Height | Printed parts | Approx. cost |
| --- | --- | --- | --- | --- |
| Base + 1 level | 6 | 180 mm | 32 | ~$65 |
| Base + 2 levels | 12 | 270 mm | 54 | ~$80 |
| Base + 3 levels (maximum) | 18 | 360 mm | 76 | ~$96 |

The rubber feet add 6 mm to each height. The base is 250 × 160 mm. Allow about 300 mm of length for the drive boxes and about 240 mm of depth for the display in front and the belt pulleys behind.

## How it works

![The 2-level version running, at 4x speed](render/2-level-spin.gif)

- **Add levels when you need them.** Each level holds 6 bottles: 3 rows of 2, caps toward the same end. Levels sit 90 mm apart, which leaves about 48 mm above the bottles to reach in from the open front.
- **One motor does everything.** An Ender 3 stepper in the base rocks the levels and spins every bottle. Nothing electrical is on the moving levels, so no cable flexes.
- **Rocking:** a printed worm turns two cranks set half a turn apart. They push the lifter bars at each end up and down by 19 mm, so every level tilts about ±10° in step. A 3° caps-up bias keeps paint off the dropper tips.
- **Rolling:** a belt runs up to level 1 and turns one roller, and O-rings link the other rollers on that level.
- **The two speeds are linked.** The gears give one rock for every 10 roller turns: at 20 RPM on the bottles, one rock takes about 18 seconds.
- **It fits different bottles.** The stop bars slide to suit bottles 84 to 96 mm long. Rubber O-rings on the rollers grip the bottles.
- **It reuses parts you may have.** The design uses one of an Ender 3's steppers, its 12864 display and knob, endstop, pulleys and screws, plus 625ZZ bearings from stock and four Bambu X1C rubber feet. An ESP32 and one TMC2209 driver run it quietly from 12 V.

### One motor for both motions

![The drive from the back, with the base and covers see-through](render/one-motor-drive.jpg)

Each level tilts around its own middle, so that point hardly moves. The belt from the base runs to a pulley there and keeps its length to within 0.15 mm as the level rocks. A second belt runs along the back of the deck to the drive box.

### Inside the base

![The motor, the jackshaft with its worm, and the crankshaft](render/inside-base.jpg)

The motor turns a jackshaft. Its worm drives the wheel on the crankshaft, and its pulley drives the belt up to level 1. The worm should hold the levels still when the power is off. The base is see-through in this picture.

### Drive between levels

![Drive end of the 3-level version with the covers see-through](render/drive-end.jpg)

Printed bevel gears link each level's rollers to a short cross shaft, and a GT2 belt links each cross shaft to the next. The cross shafts lie along the tilt axis, so the belts stay in line while the levels rock. The covers are see-through in this picture.

## Build it

1. **Print the fit test first.** Print [`fit_test.stl`](cad/stl/fit_test.stl), then `crank_wheel`, `jack_worm`, `roller_gear` and `belt_gear`, and check the fits before you print the large parts.
2. **Measure your Ender 3 display case.** The 100 × 62 × 26 mm cradle size is a guess. Set `disp_w`, `disp_h` and `disp_d` in [`paint_roller.scad`](cad/paint_roller.scad) and run `cad/export.sh`.
3. **Print the parts.** They are PETG, need no supports and need a 256 × 256 mm bed. The [print list](cad/README.md#print-list) has quantities and settings.
4. **Buy the rest.** See the [BOM](docs/design.md#bom) and the [hardware list](cad/README.md#hardware-the-printed-parts-need).
5. **Assemble and wire it.** Follow the [assembly steps](docs/design.md#assembly-and-adding-a-level), the [CAD assembly notes](cad/README.md#assembly-notes) and the [wiring and pinout](docs/design.md#electronics-wiring-and-pinout).
6. **Flash the firmware.** With PlatformIO, run `cd firmware && pio run -t upload`. With the Arduino IDE, open `firmware/PaintRoller/PaintRoller.ino` and install FastAccelStepper, TMCStepper and U8g2 from the Library Manager. Build with `-D ENABLE_WIFI=0` to drop the Wi-Fi settings page.

## What still needs checking

- **Printing:** no part has been test printed. The CAD was checked for clashes through a full rock cycle.
- **Firmware:** the run, reverse and parking logic was tested in a desktop simulation, but it has not been built with the real libraries yet, so expect a small fix or two on the first build.
- **Worm gear:** wear and grip of a printed PETG pair are estimates. Grease it, and check that the levels stay put when the power goes off.
- **Bottle size:** 26 × 92 mm is assumed. Measure one of yours before printing the decks.

## What's in this repository

| Folder | Contents |
| --- | --- |
| [`docs/design.md`](docs/design.md) | Full design: dimensions, drive, rocking, torque, BOM, wiring, assembly and tests |
| [`cad/`](cad/README.md) | OpenSCAD source, STLs, print list and the changes in each revision |
| [`firmware/`](firmware/) | ESP32 firmware |
| [`render/`](render/) | Pictures of the current design, plus the out-of-date [early concept](render/early-concept/) |
