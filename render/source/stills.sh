s(){ LEVELS=${3:-2} NAME=$1 node shoot.js $O ${4:-0} "$2" 1 | grep ERR; }
for l in 1 2 3; do s L$l "{\"clean\":1,\"png\":1,\"tau\":1,\"view\":[[0,0,150],32,18,960]}" $l & done; wait
s 2-level-roller '{"clean":1,"png":1,"tau":1.2,"view":[[0,0,114],30,20,770]}' &
s two-ends-up '{"clean":1,"png":1,"tau":3.46,"tilt":0,"fov":14,"view":[[0,0,130],0,4,1400]}' &
s two-ends-down '{"clean":1,"png":1,"tau":10.39,"tilt":0,"fov":14,"view":[[0,0,130],0,4,1400]}' & wait
s one-motor-drive '{"clean":1,"png":1,"tau":1,"ghost":0.13,"gbox":0.2,"hideBt":1,"view":[[0,0,108],156,16,720]}' &
s level-drive '{"clean":1,"png":1,"tau":13.2,"gbox":0.16,"hideBt":1,"view":[[-6,20,132],158,38,330]}' & wait
s inside-base '{"clean":1,"png":1,"tau":1,"ghost":0.13,"hideLv":1,"view":[[0,20,40],158,36,470]}' &
s uprights '{"clean":1,"png":1,"tau":2,"view":[[40,0,112],62,16,640]}' &
s roller-lift-out '{"clean":1,"png":1,"tau":0,"hideBt":1,"lift":48,"view":[[0,-10,125],14,34,470]}' 1 & wait
s with-display '{"clean":1,"png":1,"tau":1.2,"disp":1,"view":[[0,-40,104],30,24,820]}' &
s display-side '{"clean":1,"png":1,"tau":3.46,"disp":1,"view":[[0,-60,110],78,12,820]}' &
s display-close '{"clean":1,"png":1,"tau":3.46,"disp":1,"view":[[0,-130,40],24,32,430]}' & wait
for h in 1 0; do s S$h "{\"clean\":1,\"png\":1,\"tau\":0,\"tilt\":0,\"hideBt\":$h,\"view\":[[0,0,125],0,89.9,470]}" 1 & done; wait
