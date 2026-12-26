# Motion files for an Ender board

These run the roller from an Ender 3 control board with the firmware it already has.

1. Copy `MIX.GCO`, `BOOST.GCO` and `AUTO.GCO` to the printer's SD card.
2. Plug the roller's motor into the **X motor** socket and the home switch into the **X endstop** socket. Leave Y, Z, the extruder and the heaters unplugged.
3. Power up, choose Print, and pick a file.

To change the speed, times or schedule, run `python3 make_gcode.py --help`. For example, `python3 make_gcode.py --rpm 15 --every 12` writes slower files with a session every 12 hours.

**How it works:** the board thinks it is moving a print head along X. The files change the steps per millimetre, so that 0 to 184 mm of "travel" is 100 seconds of rolling. No heater is ever switched on, and nothing is saved to the board. If you stop a file early, switch the power off and on before you use that board as a printer again.

**Not tested on a real board yet.** For the first run, take the bottles out and keep a hand near the power switch.
