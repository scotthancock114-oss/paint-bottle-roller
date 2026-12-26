# Paint Bottle Roller

A modular, 3D-printed roller-rocker that keeps miniature paint mixed. It works like a lab tube roller-rocker: dropper bottles (Vallejo-style 17 ml) lie lengthwise on rollers that spin them, while the two ends of every level rise and fall in turn to rock the paint end to end. There is no centre pivot.

![The 1, 2 and 3 level versions side by side](render/levels-1-2-3.jpg)

**Current design: revision 6.** All parts are modelled and exported as STLs, but nothing has been test printed yet.

| Stack | Bottles | Height | Printed parts | Approx. cost |
| --- | --- | --- | --- | --- |
| Base + 1 level | 6 | 180 mm | 26 | ~$68 |
| Base + 2 levels | 12 | 270 mm | 50 | ~$83 |
| Base + 3 levels (maximum) | 18 | 360 mm | 72 | ~$99 |

The rubber feet add 6 mm to each height. The base is 250 × 160 mm. Allow about 320 mm of length for the roll motor and about 220 mm of depth for the display.

## How it works

![The 2-level version running, at 4x speed](render/2-level-spin.gif)

- **Add levels when you need them.** Each level holds 6 bottles: 3 rows of 2, caps toward the same end. Levels sit 90 mm apart, which leaves about 48 mm above the bottles to reach in from the open front.
- **One roll motor spins every bottle.** An Ender 3 stepper on level 1 drives one roller through a short belt, and O-rings link the other rollers on that level.
- **One rock motor moves every level.** An Ender 3 stepper in the base turns two cranks set half a turn apart. They push the lifter bars at each end up and down by 19 mm, so every level tilts about ±10° in step. A 3° caps-up bias keeps paint off the dropper tips.
- **It fits different bottles.** The stop bars slide to suit bottles 84 to 96 mm long. Rubber O-rings on the rollers grip the bottles.
- **It reuses parts you may have.** The design uses an Ender 3's two steppers, 12864 display and knob, endstop, pulleys and screws, plus 625ZZ bearings from stock and four Bambu X1C rubber feet. An ESP32 and two TMC2209 drivers run it quietly from 12 V.

### Drive between levels

![Drive end of the 3-level version with the covers see-through](render/drive-end.jpg)

Printed bevel gears turn the drive onto a short cross shaft on each level, and a GT2 belt links each cross shaft to the next. The cross shafts lie along the tilt axis, so the belts stay in line while the levels rock. The covers are see-through in this picture.

### Inside the base

![Inside the base: rock motor, crankshaft, lifters and electronics](render/inside-base.jpg)

The rock motor turns the crankshaft through a printed 60-tooth pulley. The orange yokes slide up through the lid and carry all the levels. The base is see-through and the display is hidden in this picture.

## Build it

1. **Print the fit test first.** Print [`fit_test.stl`](cad/stl/fit_test.stl), then `roller_gear` and `belt_gear`, and check the fits before you print the large parts.
2. **Measure your Ender 3 display case.** The 100 × 62 × 26 mm cradle size is a guess. Set `disp_w`, `disp_h` and `disp_d` in [`paint_roller.scad`](cad/paint_roller.scad) and run `cad/export.sh`.
3. **Print the parts.** They are PETG, need no supports and need a 256 × 256 mm bed. The [print list](cad/README.md#print-list) has quantities and settings.
4. **Buy the rest.** See the [BOM](docs/design.md#bom) and the [hardware list](cad/README.md#hardware-the-printed-parts-need).
5. **Assemble and wire it.** Follow the [assembly steps](docs/design.md#assembly-and-adding-a-level), the [CAD assembly notes](cad/README.md#assembly-notes) and the [wiring and pinout](docs/design.md#electronics-wiring-and-pinout).
6. **Flash the firmware.** With PlatformIO, run `cd firmware && pio run -t upload`. With the Arduino IDE, open `firmware/PaintRoller/PaintRoller.ino` and install FastAccelStepper, TMCStepper and U8g2 from the Library Manager. Build with `-D ENABLE_WIFI=0` to drop the Wi-Fi settings page.

## What still needs checking

- **Printing:** no part has been test printed. The CAD was checked for clashes through a full rock cycle.
- **Firmware:** it has not been compiled yet, so expect a small fix or two on the first build.
- **Bottle size:** 26 × 92 mm is assumed. Measure one of yours before printing the decks.

## What's in this repository

| Folder | Contents |
| --- | --- |
| [`docs/design.md`](docs/design.md) | Full design: dimensions, drive, rocking, torque, BOM, wiring, assembly and tests |
| [`cad/`](cad/README.md) | OpenSCAD source, STLs, print list and the changes in each revision |
| [`firmware/`](firmware/) | ESP32 firmware |
| [`render/`](render/) | Pictures of the current design, plus the out-of-date [early concept](render/early-concept/) |
