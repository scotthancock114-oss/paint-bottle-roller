# How the pictures and animation are made

`scene.js` loads the STLs from `cad/stl/` and moves them as the gears would. The bottles, motor, bearings, board and extrusion are simple stand-ins.

```sh
npm install
ln -s ../../cad/stl stl
O=stills PX=2560 bash stills.sh      # PNG pictures
node shoot.js out 0-2216             # animation frames, 30 a second
ffmpeg -framerate 30 -i out/%05d.jpg -pix_fmt yuv420p -crf 19 paint-roller-2-level.mp4
ffmpeg -i paint-roller-2-level.mp4 -c copy paint-roller-2-level.mov
```

`levels-1-2-3.png` joins `L1`, `L2` and `L3`. `rocking.png` joins `two-ends-up` and `two-ends-down`.
