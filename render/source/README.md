# How the pictures and animation are made

`scene.js` loads the STLs from `cad/stl/` and moves them as the gears would. The bottles, motor, bearings and extrusion are simple stand-ins.

```sh
npm install
ln -s ../../cad/stl stl
O=stills PX=2560 bash stills.sh      # PNG pictures
for i in 0-140-4 140-280-4 280-416-4; do PX=960 node shoot.js gif $i; done   # frames for the GIF
node shoot.js out 0-2336             # every animation frame, 30 a second, if you want a video
```

`levels-1-2-3.png` joins `L1`, `L2` and `L3`. `rocking.png` joins `two-ends-up` and `two-ends-down`. `bottle-spaces.png` joins two views from above. `python3 render/source/join.py stills` makes all three.
