# Paint Bottle Roller

A modular, 3D-printed roller-rocker that keeps miniature paint mixed. It works like a lab tube roller-rocker: dropper bottles (Vallejo-style 17 ml) lie lengthwise on rollers that spin them, while the two ends of every level rise and fall in turn to rock the paint end to end. There is no centre pivot.

![The 1, 2 and 3 level versions side by side](render/levels-1-2-3.png)

**Current design: revision 10, built from old Ender 3 printers.** All parts are modelled and exported as STLs, but nothing has been test printed yet.

| Stack | Bottles | Height | Printed parts |
| --- | --- | --- | --- |
| Base + 1 level | 6 | 165 mm | 34 |
| Base + 2 levels | 12 | 255 mm | 56 |
| Base + 3 levels (maximum) | 18 | 345 mm | 78 |

The base is 232 × 180 mm, and the rubber feet add 6 mm to the height. The Ender's power supply and display stand beside it.

## What you need to buy

**Filament and superglue.** It takes roughly 0.8, 1.0 or 1.2 kg of PETG for 1, 2 or 3 levels.

| Salvaged from the Enders | Becomes |
| --- | --- |
| Control board, power supply and display | The controller, with its firmware unchanged |
| One motor and one lead screw | The drive |
| 2020 extrusion | Four uprights that carry the levels |
| X and Y belts | Rubber grips on the rollers |
| Endstop, cables, screws, wheel bearings | The same jobs as before |

Two printers cover a 3-level machine. The rest is your 608ZZ bearings and Bambu X1C feet. The [BOM](docs/design.md#bom) has the lengths and quantities.

## How it works

![The 2-level version running, at 4x speed](render/2-level-spin.gif)

The [74-second video](render/paint-roller-2-level.mp4) also shows the drive, the rollers and the control board close up.

- **One motor does everything.** It sits in the base, so no cable flexes. Printed gears drive everything.
- **Rocking:** a worm turns two cranks set half a turn apart. They push the uprights at each end up and down by 17 mm, so every level tilts about ±10° in step. A 3° caps-up bias keeps paint off the dropper tips.
- **Rolling:** a worm at each level turns the back roller, and small gears link it to the next two. The bottles always roll steadily one way, then the other way after each pause.
- **The two speeds are linked.** At 20 RPM on the bottles, one rock takes about 14 seconds.
- **Loading:** levels sit 90 mm apart, which leaves about 48 mm above the bottles to reach in from the open front.
- **Controls:** pick a file from the Ender's own display: one session, a fast boost, or a session every 6 hours. The knob changes the speed.

### The two ends rise and fall

![Caps up on the left and caps down on the right](render/rocking.png)

The levels tilt from 13° caps up to 7° caps down, always together.

### One motor, one shaft

![The drive from the back, with the base and decks see-through](render/one-motor-drive.png)

The base and decks are see-through in this picture, and the bottles are left out. The lead screw stands behind the levels and carries every worm.

### Inside the base

![The Ender board in its bay, with the crankshaft and motor behind it](render/inside-base.png)

The control board sits on a small printed plate at the front, so a different board needs only a new plate. Behind it, two gears link the motor to the shaft. The worm above them turns the wheel on the printed crankshaft. It should also hold the levels still when the power is off.

### At each level

![Printed rollers with their gears](render/level-drive.png)

The deck is see-through here and the bottles are left out. Each roller is a printed rod with two printed sleeves keyed onto it. The black bands are strips of printer belt. The deck only tilts front-on to the shaft, so the back roller never gets closer to it and the worm stays in mesh.

### Ender extrusion uprights

![The cap end, with yellow collars clamped to the uprights](render/uprights.png)

The orange printed frames hold the extrusion. Yellow collars clamp each level to it.

## Build it

1. **Measure a bottle.** The stops are fixed for 26 × 92 mm bottles. Set `bottle_d` and `bottle_l` in [`paint_roller.scad`](cad/paint_roller.scad) if yours differ, then run `cad/export.sh`.
2. **Print the fit test.** Print [`fit_test.stl`](cad/stl/fit_test.stl) and check the rod, bearing, extrusion and belt fits before the large parts.
3. **Print the parts.** They are PETG, need no supports and need a 256 × 256 mm bed. The [print list](cad/README.md#print-list) has quantities and settings.
4. **Assemble and wire it.** Follow the [assembly steps](docs/design.md#assembly-and-adding-a-level), the [CAD assembly notes](cad/README.md#assembly-notes) and the [wiring](docs/design.md#electronics-wiring-and-pinout).
5. **Copy the motion files.** Put the files from [`firmware/ender-sdcard/`](firmware/ender-sdcard/README.md) on the printer's SD card. There is nothing to flash.

## What still needs checking

- **Printing:** no part has been test printed. The CAD was checked for clashes, and the gears for free mesh, through a full rock cycle with 3 levels.
- **Printed rods and gears:** their stiffness, wear and grip are estimates. Print one roller first, grease the gears, and check that the levels stay put when the power goes off.
- **Sway:** nothing guides the uprights above the base, so the stack may sway a little, most at 3 levels.
- **Control board:** the motion files were checked in a simulation, not on a real board. The three boards still have to be identified and measured.
- **Extrusion:** lengths are for a standard Ender 3. Measure yours before you cut.

## What's in this repository

| Folder | Contents |
| --- | --- |
| [`docs/design.md`](docs/design.md) | Full design: dimensions, drive, rocking, torque, BOM, wiring, assembly and tests |
| [`cad/`](cad/README.md) | OpenSCAD source, STLs, print list and the changes in each revision |
| [`firmware/`](firmware/) | Motion files for an Ender board, and an ESP32 version as plan B |
| [`render/`](render/) | Pictures and video of the current design, [how they are made](render/source/README.md), and the out-of-date [early concept](render/early-concept/) |
