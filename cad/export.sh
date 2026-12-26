#!/bin/sh
# Export every printed part to stl/ (needs OpenSCAD on the PATH).
cd "$(dirname "$0")"
mkdir -p stl
# Each part gets the 0.4 mm bed relief from bed_chamfer() in paint_roller.scad.
for p in base base_lid crank_shaft crank_arm_cap crank_arm_drive crank_wheel shaft_worm motor_pinion \
         frame_cap frame_drive deck level_worm roller_rod roller_left roller_right link_idler pin collar \
         gauge board_plate bushing fit_test; do
  echo "== $p"
  openscad -q -D "part=\"$p\"" -o "stl/$p.stl" paint_roller.scad
done
