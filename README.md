# Paint Bottle Roller

A modular, 3D-printed roller-rocker that keeps miniature paint mixed. It works like a lab tube roller-rocker: dropper bottles (Vallejo-style 17 ml) lie lengthwise on rollers that spin them, while the two ends of every level rise and fall in turn to rock the paint end to end. There is no centre pivot.

![The 1, 2 and 3 level versions side by side](render/levels-1-2-3.png)

**Current design: revision 11, the simplified version, built from old Ender 3 printers.** It has fewer than half the printed parts of revision 10 and moves the same way. All parts are modelled and exported as STLs, but nothing has been test printed yet.

| Stack | Bottles | Height | Printed parts |
| --- | --- | --- | --- |
| Base + 1 level | 6 | 165 mm | 17 |
| Base + 2 levels | 12 | 255 mm | 25 |
| Base + 3 levels (maximum) | 18 | 345 mm | 33 |

The base is 241 × 187 mm, and the rubber feet add 6 mm to the height. The Ender's control board (in its own case), power supply and display stand beside it.

## What you need to buy

| Buy | For 1 / 2 / 3 levels |
| --- | --- |
| PETG filament | roughly 1.2 / 1.5 / 1.9 kg |
| #111 nitrile O-rings, 7/16" × 5/8" × 3/32" (or 11 × 2.5 mm) | 24 / 48 / 72 |
| M5 T-nuts for 2020 extrusion, if the Enders don't have enough | 4 / 8 / 12 |
| M5 × 12 button-head screws, or longer Ender ones cut down | 4 / 8 / 12 |

No glue is needed.

| Salvaged from the Enders | Becomes |
| --- | --- |
| Control board, power supply and display | The controller, with its firmware unchanged |
| One motor and one lead screw | The drive |
| 2020 extrusion | Four uprights that carry the levels |
| Endstop, cables, screws, wheel bearings | The same jobs as before |

Two printers cover a 3-level machine. The rest is your 608ZZ bearings and Bambu X1C feet. The [BOM](docs/design.md#bom) has the lengths and quantities.

## How it works

![The 2-level version running, at 4x speed](render/2-level-spin.gif)

- **One motor does everything.** It sits in the base, so no cable flexes. Printed gears drive everything.
- **Rocking:** a worm turns two cranks set half a turn apart. They push the uprights at each end up and down by 17 mm, so every level tilts about ±10° in step. A 3° caps-up bias keeps paint off the dropper tips.
- **Rolling:** a worm at each level turns the back roller, and small gears link it to the next two. The bottles always roll steadily one way, then the other way after each pause.
- **The two speeds are linked.** At 20 RPM on the bottles, one rock takes about 14 seconds.
- **Loading:** levels sit 90 mm apart, which leaves about 48 mm above the bottles to reach in from the open front.
- **Controls:** pick a file from the Ender's own display: one session, a fast boost, or a session every 6 hours. The knob changes the speed.

### The two ends rise and fall

![Caps up on the left and caps down on the right](render/rocking.png)

The levels tilt from 12° caps up to 7° caps down, always together.

### One motor, one shaft

![The drive from the back, with the base and decks see-through](render/one-motor-drive.png)

The base and decks are see-through in this picture, and the bottles are left out. The lead screw stands behind the levels and carries every worm.

### Inside the base

![The crankshaft, its wheel and the motor in the base](render/inside-base.png)

Two gears link the motor to the shaft. The worm above them turns the wheel on the crankshaft, and should also hold the levels still when the power is off. The crankshaft is put together on the bench and drops into two open towers. The lid holds it down.

### At each level

![One roller lifted out of the deck](render/roller-lift-out.png)

The rollers snap in from above, so you can lift one out for cleaning.

![Both bottle spaces are 97 mm long, with the gear in the middle](render/bottle-spaces.png)

Both halves of each roller match, and each bottle has the same space.

![Printed rollers with their middle gears](render/level-drive.png)

The deck is see-through here and the bottles are left out. Each roller is one printed part with its gear in the exact middle, so both bottle spaces are the same size. Three O-rings sit under each bottle. The deck only tilts front-on to the shaft, so the back roller never gets closer to it and the worm stays in mesh.

### Ender extrusion uprights

![The cap end, with the decks bolted to the uprights](render/uprights.png)

The orange printed frames hold the extrusion. Each deck corner turns on a bolt and a wheel bearing, held by a T-nut in the extrusion.

### Option: the Ender 3 screen on the front

![The 2-level version with the Ender 3 screen on the front](render/with-display.png)

If you have a stock Ender 3 screen, print one extra part, [`display_stand`](cad/stl/display_stand.stl). It holds the bare screen board and its knob, so the Ender's metal bracket is not used. Four M3 screws hold the board, and the holder hangs on two screw heads on the front of the base. It adds 105 mm at the front and about 90 g of filament. Every base has the two screw holes for it, so you can add it later. Without it, the display just sits beside the machine.

## Build it

1. **Measure a bottle before you print anything but the fit test.** The stops are fixed for 26 × 92 mm bottles, and the length also sets the size of the base, lid, crankshaft, rollers and decks. Set `bottle_d` and `bottle_l` in [`paint_roller.scad`](cad/paint_roller.scad) if yours differ, then run `cad/export.sh`.
2. **Print the fit test.** Print [`fit_test.stl`](cad/stl/fit_test.stl) and check the bearing, extrusion, O-ring and snap fits. Then print one `roller` and check it for wobble before the rest.
3. **Print the parts.** They are PETG, need no supports and need a 256 × 256 mm bed. The [print list](cad/README.md#print-list) has quantities and settings.
4. **Assemble and wire it.** Follow the [assembly steps](docs/design.md#assembly-and-adding-a-level), the [CAD assembly notes](cad/README.md#assembly-notes) and the [wiring](docs/design.md#electronics-wiring-and-pinout).
5. **Copy the motion files.** Put the files from [`firmware/ender-sdcard/`](firmware/ender-sdcard/README.md) on the printer's SD card. There is nothing to flash.

## What still needs checking

- **Printing:** no part has been test printed. The CAD was checked for clashes, and the gears for free mesh, through a full rock cycle with 3 levels.
- **Rollers and gears:** a 225 mm roller printed standing up may wobble, and the stiffness, wear and grip are estimates. Print one roller first, grease the gears, and check that the levels stay put when the power goes off.
- **Sway:** nothing guides the uprights above the base, so the stack may sway a little, most at 3 levels.
- **Control board:** the motion files were checked in a simulation, not on a real board. The three boards still have to be identified.
- **Extrusion:** lengths are for a standard Ender 3. Measure yours before you cut.

## What's in this repository

| Folder | Contents |
| --- | --- |
| [`docs/design.md`](docs/design.md) | Full design: dimensions, drive, rocking, torque, BOM, wiring, assembly and tests |
| [`cad/`](cad/README.md) | OpenSCAD source, STLs, print list and the changes in each revision |
| [`firmware/`](firmware/) | Motion files for an Ender board, and an ESP32 version as plan B |
| [`render/`](render/) | Pictures of the current design, [how they are made](render/source/README.md), and the out-of-date [early concept](render/early-concept/) |
| [`tools/`](tools/clash_check.py) | The script that checks the CAD for clashes and gear mesh |
