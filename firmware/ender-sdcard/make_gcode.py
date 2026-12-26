#!/usr/bin/env python3
"""Write the motion files that an unmodified Ender 3 board plays from its SD card.

The roller's motor plugs into the X motor socket and the home switch into the X
endstop socket. The board thinks it is moving a print head along X. Changing the
steps per millimetre (M92) makes 0 to 220 mm of "travel" last for minutes.

    python3 make_gcode.py            writes MIX.GCO, BOOST.GCO and AUTO.GCO
    python3 make_gcode.py --help     shows the settings
"""
import argparse

STEPS_PER_REV = 200 * 16                      # 1.8 degree motor, 16 microsteps (Ender 3 default)
MOTOR_PER_ROLLER = 35 / 33 * 12 / 3           # gears: 33T to 35T, then a 3-start worm on a 12T gear
MOTOR_PER_ROCK = 30 * 35 / 33                 # one-start worm on a 30T wheel
BOTTLE_D, ROLLER_D = 26, 16                   # mm

HOME_STEPS_MM = 360     # homing gives up after 1.5 x the bed (330 mm), which must be more than one rock
HOME_MM_S = 20
RUN_STEPS_MM = 4000     # 220 mm = 880000 steps, about 2 minutes at 20 rpm
MAX_X = 215             # stay inside the smallest Ender 3 bed (220 mm)
DWELL_S = 30            # waits are cut into short pieces so that Stop answers quickly


def steps_per_s(rpm):
    return rpm * BOTTLE_D / ROLLER_D * MOTOR_PER_ROLLER * STEPS_PER_REV / 60


def session(rpm, leg_s, cycles, pause_s):
    speed = steps_per_s(rpm) / RUN_STEPS_MM                  # mm/s
    leg = speed * leg_s
    if leg > MAX_X:
        raise SystemExit(f"{leg_s} s at {rpm} rpm is too long: the most is {int(MAX_X / speed)} s")
    out = [
        "M220 S100",                      # speed knob back to 100 %
        f"M92 X{HOME_STEPS_MM}", f"M201 X{round(4000 / HOME_STEPS_MM)}", f"M203 X{HOME_MM_S}",
        "G28 X",                          # turn until the switch trips: caps up
        f"M92 X{RUN_STEPS_MM}", "M201 X1", "M203 X4", "M205 X0.3",
        "G90",
    ]
    for _ in range(cycles):
        out += [f"G1 X{leg:.3f} F{speed * 60:.2f}", f"G4 S{pause_s}", f"G1 X0 F{speed * 60:.2f}", f"G4 S{pause_s}"]
    return out + ["M400", "M18"]          # back at X0 = caps up, motor off


def program(name, body):
    start = [f"; {name}. Made by make_gcode.py", "M413 S0", "M104 S0", "M140 S0", "M107", "M84 S0", f"M117 {name}"]
    # The last lines restore the printer's usual X settings. Nothing is saved to the board.
    return "\n".join(start + body + ["M92 X80", "M201 X500", "M203 X500", "M205 X10", "M117 Done, caps up"]) + "\n"


def main():
    p = argparse.ArgumentParser(description="Write MIX.GCO, BOOST.GCO and AUTO.GCO")
    p.add_argument("--rpm", type=float, default=20, help="bottle speed")
    p.add_argument("--boost-rpm", type=float, default=40)
    p.add_argument("--leg", type=float, default=100, help="seconds in one direction")
    p.add_argument("--cycles", type=int, default=3, help="there-and-back runs in a session")
    p.add_argument("--pause", type=int, default=3, help="seconds between directions")
    p.add_argument("--every", type=float, default=6, help="hours between sessions in AUTO")
    p.add_argument("--days", type=int, default=30, help="how long AUTO lasts")
    a = p.parse_args()

    mix = session(a.rpm, a.leg, a.cycles, a.pause)
    boost = session(a.boost_rpm, min(a.leg, 55), 2, a.pause)
    gap = [f"G4 S{DWELL_S}"] * round(a.every * 3600 / DWELL_S)
    auto = []
    for _ in range(max(1, round(a.days * 24 / a.every))):
        auto += ["M117 Mixing"] + mix + ["M117 Waiting"] + gap
    for name, body in ("MIX", mix), ("BOOST", boost), ("AUTO", auto):
        with open(f"{name}.GCO", "w", newline="\n") as f:
            f.write(program(name, body))


if __name__ == "__main__":
    main()
