import * as THREE from 'three';
import {STLLoader} from 'three/addons/loaders/STLLoader.js';
import {mergeVertices,toCreasedNormals,mergeGeometries} from 'three/addons/utils/BufferGeometryUtils.js';
import {RoomEnvironment} from 'three/addons/environments/RoomEnvironment.js';
import {RoundedBoxGeometry} from 'three/addons/geometries/RoundedBoxGeometry.js';
const Q0=new URLSearchParams(location.search),W=+(Q0.get('w')||1920),H=W*9/16,PI=Math.PI,D=PI/180;
const R=new THREE.WebGLRenderer({antialias:true,alpha:true,preserveDrawingBuffer:true});
R.setSize(W,H,false);R.shadowMap.enabled=true;R.shadowMap.type=THREE.PCFSoftShadowMap;
R.toneMapping=THREE.NeutralToneMapping;R.toneMappingExposure=1.0;
const scene=new THREE.Scene();
scene.environment=new THREE.PMREMGenerator(R).fromScene(new RoomEnvironment(),.04).texture;scene.environmentIntensity=.55;
const cam=new THREE.PerspectiveCamera(28,W/H,20,6000);cam.up.set(0,0,1);
const key=new THREE.DirectionalLight(0xfff4e6,2.3);key.position.set(260,-420,620);key.target.position.set(-20,0,110);
key.castShadow=true;key.shadow.mapSize.set(2048,2048);Object.assign(key.shadow.camera,{left:-300,right:300,top:300,bottom:-300,near:100,far:1400});
key.shadow.bias=-.0004;key.shadow.normalBias=.5;key.shadow.radius=4;scene.add(key,key.target);
const fill=new THREE.DirectionalLight(0xdfeaff,.7);fill.position.set(-500,300,350);scene.add(fill);
const M=(c,o={})=>new THREE.MeshStandardMaterial({color:c,roughness:.55,metalness:0,...o});
const m={base:M(0x2f3a40),lid:M(0x3c4a52),rail:M(0x8d999e),deck:M(0x4f86a6),box:M(0x3c6f8d),stop:M(0xf0a13a),lift:M(0xe0633a),crank:M(0xf2b632),
 roller:M(0xe9e6dc),rubber:M(0x17191a,{roughness:.8}),belt:M(0x202325,{roughness:.75}),rod:M(0xf2ead2),steel:M(0xc4c9cc,{metalness:.85,roughness:.3}),
 motor:M(0x1d2023,{roughness:.45,metalness:.3}),alu:M(0xb5babd,{metalness:.7,roughness:.4}),pul:M(0xf2b632),pcb:M(0x1e6b41),chip:M(0x15181a),
 cradle:M(0x3c4a52),cap:M(0xf7f7f4,{roughness:.35}),btn:M(0xd33f2f)};
const ghost=[m.base,m.lid,m.cradle];
// ---- helpers
const I=()=>new THREE.Matrix4(),T=(x,y,z)=>I().makeTranslation(x,y,z),RX=a=>I().makeRotationX(a*D),RY=a=>I().makeRotationY(a*D),RZ=a=>I().makeRotationZ(a*D);
const mul=(...a)=>a.reduce((p,q)=>p.multiply(q),I());
const G={};const ld=new STLLoader();
async function stl(n,mat=I()){const g=ld.parse(await (await fetch('stl/'+n+'.stl')).arrayBuffer());g.deleteAttribute('normal');g.applyMatrix4(mat);
 return mergeVertices(toCreasedNormals(mergeVertices(g,1e-3),32*D),1e-4);}
function add(p,g,mat,x=0,y=0,z=0){const k=new THREE.Mesh(g,mat);k.position.set(x,y,z);k.castShadow=k.receiveShadow=true;p.add(k);return k;}
const cg={};
function xc(p,x0,x1,y,z,d,mat,seg=32){const g=new THREE.CylinderGeometry(d/2,d/2,Math.abs(x1-x0),seg).rotateZ(-PI/2);return add(p,g,mat,(x0+x1)/2,y,z);}
function yc(p,x,y0,y1,z,d,mat,seg=24){return add(p,new THREE.CylinderGeometry(d/2,d/2,Math.abs(y1-y0),seg),mat,x,(y0+y1)/2,z);}
function zc(p,x,y,z0,z1,d,mat,seg=32){return add(p,new THREE.CylinderGeometry(d/2,d/2,z1-z0,seg).rotateX(PI/2),mat,x,y,(z0+z1)/2);}
function bx(p,a,b,mat,r=0){const s=[0,1,2].map(i=>b[i]-a[i]);const g=r?new RoundedBoxGeometry(...s,3,r):new THREE.BoxGeometry(...s);return add(p,g,mat,...[0,1,2].map(i=>(a[i]+b[i])/2));}
function bearing(p,x,y,z){ // 625ZZ along X centred at x
 const pts=[[2.5,-2.5],[7.7,-2.5],[8,-2.2],[8,2.2],[7.7,2.5],[2.5,2.5]].map(q=>new THREE.Vector2(...q));
 const g=new THREE.Group();g.position.set(x,y,z);p.add(g);
 add(g,toCreasedNormals(new THREE.LatheGeometry(pts,40).rotateZ(-PI/2),30*D),m.steel);
 xc(g,-2.56,2.56,0,0,12.6,m.alu,32);xc(g,-2.62,2.62,0,0,7.6,m.steel,32);return g;}
function b608(p,x,y,z){xc(p,x-3.5,x+3.5,y,z,22,m.steel,40);xc(p,x-3.55,x+3.55,y,z,18,m.alu,32);xc(p,x-3.6,x+3.6,y,z,11.5,m.steel,32);}
function extr(p,x,y,z0,z1){const q=[];const P=[[10,10],[10,4.6],[8.2,3.1],[8.2,5.5],[6.6,5.5],[3.9,2.8]];const sh=new THREE.Shape();const pts=[];
 const half=[[3.9,2.8],[6.6,5.5],[8.2,5.5],[8.2,3.1],[10,4.6],[10,10]];for(let k=0;k<4;k++){const c=[1,0,-1,0][k],s=[0,1,0,-1][k];const L=[...half.map(([a,b])=>[a,-b]).reverse(),...half];
  for(const [a,b] of L)pts.push([a*c-b*s,a*s+b*c]);}
 // order each side from its -b corner to its +b corner
 pts.forEach((a,i)=>sh[i?'lineTo':'moveTo'](...a));const h=new THREE.Path();h.absarc(0,0,2.1,0,2*PI,true);sh.holes.push(h);
 return add(p,toCreasedNormals(new THREE.ExtrudeGeometry(sh,{depth:z1-z0,bevelEnabled:false}),20*D),m.alu,x,y,z0);}
// open belt round two pulleys, counter-clockwise about +X. returns pts [y,z,ny,nz], cumulative length
function loop(c1,r1,c2,r2,n=40,via=null){const dy=c2[0]-c1[0],dz=c2[1]-c1[1],d=Math.hypot(dy,dz),b=Math.atan2(dz,dy),a=Math.acos((r1-r2)/d),P=[];
 const arc=(c,r,a0,a1)=>{for(let i=0;i<=n;i++){const t=a0+(a1-a0)*i/n;P.push([c[0]+r*Math.cos(t),c[1]+r*Math.sin(t),Math.cos(t),Math.sin(t)]);}};
 const line=()=>{const p=P[P.length-1];return p;};
 arc(c2,r2,b-a,b+a);if(via)P.push(...via);arc(c1,r1,b+a,b+2*PI-a);P.push(P[0].slice());
 // subdivide the straight spans
 const Q=[P[0]];for(let i=1;i<P.length;i++){const p=P[i-1],q=P[i],l=Math.hypot(q[0]-p[0],q[1]-p[1]);const k=Math.max(1,Math.ceil(l/4));for(let j=1;j<=k;j++)Q.push(p.map((v,e)=>v+(q[e]-v)*j/k));}
 let L=[0];for(let i=1;i<Q.length;i++)L.push(L[i-1]+Math.hypot(Q[i][0]-Q[i-1][0],Q[i][1]-Q[i-1][1]));return{Q,L,len:L[L.length-1]};}
function sweep(lp,sec,xf,smooth){ // sec: [n offset, x offset]; xf(y,z)->x
 const pos=[],idx=[],k=sec.length;for(const q of lp.Q)for(const s of sec)pos.push(xf(q[0],q[1])+s[1],q[0]+q[2]*s[0],q[1]+q[3]*s[0]);
 for(let i=0;i<lp.Q.length-1;i++)for(let j=0;j<k;j++){const a=i*k+j,b=i*k+(j+1)%k;idx.push(a,b,a+k,b,b+k,a+k);}
 let g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setIndex(idx);
 if(smooth){g.computeVertexNormals();return g;}return toCreasedNormals(g,35*D);}
const beltSec=[[0,-3],[0,3],[.75,3],[.75,-3]],ringSec=[...Array(10)].map((_,i)=>[1.5*Math.cos(i*PI/5),-1.5*Math.sin(i*PI/5)]);
const toothG=new THREE.BoxGeometry(6,1.0,.8);
m.belt.side=THREE.DoubleSide;m.rubber.side=THREE.DoubleSide;
class Belt{constructor(p,c1,r1,c2,r2,xf){this.p=p;this.mesh=add(p,new THREE.BufferGeometry(),m.belt);this.t=new THREE.InstancedMesh(toothG,m.belt,200);this.t.castShadow=true;this.t.frustumCulled=false;p.add(this.t);this.set(c1,r1,c2,r2,xf);}
 set(c1,r1,c2,r2,xf,via){this.lp=loop(c1,r1,c2,r2,40,via);this.xf=xf;this.mesh.geometry.dispose();this.mesh.geometry=sweep(this.lp,beltSec,xf,false);}
 move(s){const{Q,L,len}=this.lp,n=Math.round(len/2),pt=len/n;let i=0;s=((s%pt)+pt)%pt;const X=new THREE.Vector3(),mt=I();
  for(let k=0;k<n;k++){const u=s+k*pt;while(i<L.length-2&&L[i+1]<u)i++;const f=Math.min(1,(u-L[i])/(L[i+1]-L[i]||1)),a=Q[i],b=Q[i+1],q=a.map((v,e)=>v+(b[e]-v)*f);
   const ang=Math.atan2(q[3],q[2]);mt.makeRotationX(ang-PI/2);mt.setPosition(this.xf(q[0],q[1]),q[0]-q[2]*.38,q[1]-q[3]*.38);this.t.setMatrixAt(k,mt);}
  this.t.count=n;this.t.instanceMatrix.needsUpdate=true;}}
function nema(p,face,dir,y,z){ // body extends from face in direction dir
 const g=new THREE.Group();g.position.set(face,y,z);p.add(g);const e=(a,b,mt,h,r)=>bx(g,[Math.min(a*dir,b*dir),-h,-h],[Math.max(a*dir,b*dir),h,h],mt,r);
 e(0,9,m.alu,21.1,2);e(9,31,m.motor,21,2.5);e(31,40,m.alu,21.1,2);xc(g,0,-2*dir,0,0,22,m.alu,48);
 for(const a of[-15.5,15.5])for(const b of[-15.5,15.5])xc(g,-6*dir,-8.8*dir,a,b,5.5,m.steel,20);
 const s=new THREE.Group();g.add(s);xc(s,-24*dir,0,0,0,5,m.steel,24);g.userData.shaft=s;return g;}
function pulley20(p,x0,x1){ // bought aluminium 20T
 const a=Math.min(x0,x1),b=Math.max(x0,x1);const sh=new THREE.Shape();const n=20;for(let i=0;i<n*4;i++){const t=i/(n*4)*2*PI,r=(i%4<2)?6.11:5.4;sh[i?'lineTo':'moveTo'](r*Math.cos(t),r*Math.sin(t));}
 const g=new THREE.ExtrudeGeometry(sh,{depth:b-a,bevelEnabled:false}).rotateY(PI/2);add(p,toCreasedNormals(g,30*D),m.alu,a,0,0);xc(p,a-1,a,0,0,16,m.alu,40);xc(p,b,b+1,0,0,16,m.alu,40);}
// ---- bottles
const COL=[['#b3202c','Crimson'],['#1f5fae','Deep blue'],['#2f8a4a','Forest'],['#e6b422','Sun yellow'],['#7a3f9c','Violet'],['#d9661f','Orange fire'],
 ['#1a9aa3','Turquoise'],['#7b4a2d','Leather'],['#c23b78','Magenta'],['#8fa83a','Olive'],['#5a6b7c','Steel grey'],['#e4d3ac','Bone']];
function label(c,n){const k=document.createElement('canvas');k.width=1024;k.height=512;const x=k.getContext('2d');x.fillStyle='#f6f3ea';x.fillRect(0,0,1024,512);
 for(let i=0;i<2;i++){x.save();x.translate(i*512,0);x.fillStyle=c;x.fillRect(0,0,512,120);x.fillRect(0,470,512,42);x.fillStyle='#22282b';x.font='700 64px Inter';x.fillText(n,36,215,440);x.font='500 38px Inter';x.fillStyle='#5b6468';x.fillText('acrylic  17 ml',36,275);
  x.fillStyle=c;x.beginPath();x.arc(90,375,52,0,7);x.fill();x.fillStyle='#22282b';for(let j=0;j<26;j++)x.fillRect(200+j*10,335,(j*7%5)+2,85);x.restore();}
 const t=new THREE.CanvasTexture(k);t.colorSpace=THREE.SRGBColorSpace;t.anisotropy=8;t.wrapS=THREE.RepeatWrapping;return t;}
const lathe=(a)=>toCreasedNormals(new THREE.LatheGeometry(a.map(q=>new THREE.Vector2(...q)),56).rotateZ(-PI/2),30*D);
const bodyG=lathe([[0,0],[12,0],[12.7,.4],[13,1.2],[13,60],[12.4,63.5],[10.5,66],[8,67],[0,67]]);
const capG=lathe([[0,66.5],[8.6,66.5],[8.6,77],[8.1,78],[5.2,79],[4.2,83],[2.7,91],[2,92],[0,92]]);
const ribs=mergeGeometries([...Array(24)].map((_,i)=>new THREE.BoxGeometry(9,.9,.7).translate(72,0,8.7).rotateX(i*PI/12)));
const lblG=new THREE.CylinderGeometry(13.06,13.06,46,56,1,true).rotateZ(-PI/2).translate(33,0,0);
function bottle(p,i){const g=new THREE.Group();p.add(g);const[c,n]=COL[i%12];add(g,bodyG,M(new THREE.Color(c),{roughness:.25}));add(g,capG,m.cap);add(g,ribs,m.cap);
 const l=add(g,lblG,M(0xffffff,{map:label(c,n),roughness:.5}));return g;}
// the stock Ender 3 screen board without its metal bracket (sizes from Creality's lcd.step). Local x, v up the slope, w out of the face
function enderDisplay(p,knob=1){const f=new THREE.Group();p.add(f);
 const k=document.createElement('canvas');k.width=1024;k.height=668;const c=k.getContext('2d');c.fillStyle='#14181b';c.fillRect(0,0,1024,668);c.fillStyle='#1746c8';c.fillRect(36,60,952,520);c.fillStyle='#e9f1ff';c.textBaseline='middle';
 c.font='600 88px Inter';c.fillText('MIX.GCO',80,150);c.font='500 60px Inter';c.fillText('Speed 100%',80,275);c.fillText('00:04',770,275);c.strokeStyle='#e9f1ff';c.lineWidth=8;c.strokeRect(80,350,864,64);c.fillRect(92,362,340,40);c.fillText('Printing...',80,500);
 const t=new THREE.CanvasTexture(k);t.colorSpace=THREE.SRGBColorSpace;t.anisotropy=8;
 bx(f,[-39.2,-17,6],[38.8,34,14.5],M(0x14181b,{roughness:.5}));const s=add(f,new THREE.PlaneGeometry(78,51),new THREE.MeshStandardMaterial({map:t,roughness:.3,emissive:0xffffff,emissiveMap:t,emissiveIntensity:.35}),-.2,8.5,14.6);s.castShadow=false;
 const hole=(y0)=>{const q=new THREE.Shape();q.moveTo(-46.5,y0);q.lineTo(46.5,y0);q.lineTo(46.5,43.5);q.lineTo(-46.5,43.5);for(const x of[-43.95,43.95])for(const y of[-23.95,40.95]){const h=new THREE.Path();h.absarc(x,y,1.55,0,2*PI,true);q.holes.push(h);}return new THREE.ExtrudeGeometry(q,{depth:1.5,bevelEnabled:false,curveSegments:24});};
 add(f,hole(-43.5),m.pcb);add(f,hole(-26.5),m.pcb,0,0,4.5);bx(f,[-16.5,28.5,-20],[4.5,38.5,0],m.chip);bx(f,[10.5,28.5,-20],[31.5,38.5,0],m.chip);zc(f,8.5,-34.5,-10,0,13,m.chip);
 bx(f,[25,-39.5,1.5],[37,-27.5,8],m.steel);zc(f,31.1,-33.5,8,13,7,m.steel);zc(f,31.1,-33.5,13,25.5,6,m.steel);
 const n=new THREE.Shape();for(let i=0;i<96;i++){const a=i/96*2*PI,r=i%2?11.7:11.2;n[i?'lineTo':'moveTo'](r*Math.cos(a),r*Math.sin(a));}const kg=new THREE.Group();f.add(kg);f.userData.knob=kg;kg.visible=!!knob;add(kg,new THREE.ExtrudeGeometry(n,{depth:11,bevelEnabled:true,bevelSize:.8,bevelThickness:1,bevelSegments:3}),M(0x17191a,{roughness:.6}),31.1,-33.5,17.5);
 return f;}
const atFace=(g,w=0)=>{g.rotation.x=40*D;g.position.set(0,-151.5-w*Math.sin(40*D),31+w*Math.cos(40*D));return g;};
// ---- build
const oring=new THREE.TorusGeometry(6.81,1.31,20,72).rotateY(PI/2);
const bias=101.5*Math.tan(3*D),LV=+(new URLSearchParams(location.search).get('levels')||2),RY_=[-43.5,-14.5,14.5,43.5];
const LVG=[],decks=[],rollers=[],bottles=[],lifts={1:[],'-1':[]},yk={},cr={},xgears=[],xbelts=[];let wheel,motorS,sh8,beltO;const idl=[];
const SX=0,SY=58,CY=28.75,MX=34,MY=58;
const yplane=(p,y)=>{const g=new THREE.Group();g.rotation.z=-PI/2;g.position.y=y;p.add(g);return g;}; // belts in an XZ plane: local y = x
async function build(){
 const FL=I().set(1,0,0,0, 0,1,0,0, 0,0,-1,0, 0,0,0,1); // mirror, undone by the crankshaft's print turn
 const names={base:I(),base_lid:mul(T(0,0,62),RX(180)),deck:I(),roller:mul(T(-112.5,0,0),RY(90)),crank_shaft:mul(RX(90),FL,RX(200),T(0,0,-2.793)),motor_pinion:mul(T(0,0,17.5),RX(180)),shaft_worm:T(0,0,8.4),level_worm:T(0,0,-22),link_idler:mul(T(4,0,0),RY(-90),T(0,0,8),RX(180)),
  frame_cap:mul(T(0,0,35),RY(-90),T(0,0,-114.85)),frame_drive:mul(T(0,0,35),RY(90),T(0,0,-114.85)),crank_arm:mul(RY(90),T(0,0,-92.5)),crank_wheel:mul(RX(180),RY(90)),display_stand:mul(T(0,-151.5,31),RX(40),RX(180),T(0,0,-15))};
 await Promise.all(Object.entries(names).map(async([k,v])=>G[k]=await stl(k,v)));
 const W0=new THREE.Group();scene.add(W0);
 add(W0,G.base,m.base);add(W0,G.base_lid,m.lid);
 for(const a of[-72,72])for(const b of[-60,60]){const f=add(W0,new THREE.CylinderGeometry(14,14,9,40).rotateX(PI/2),m.rubber,a,b,-1.5);}
 window.disp=new THREE.Group();W0.add(disp);add(disp,G.display_stand,m.deck);atFace(enderDisplay(disp));
 // crankshaft
 const sh=new THREE.Group();sh.position.set(0,CY,35);W0.add(sh);wheel=new THREE.Group();sh.add(wheel);add(wheel,G.crank_wheel,m.pul,SX-5,0,0);
 for(const s of[1,-1]){b608(W0,s*75.95,CY,35);const c=new THREE.Group();sh.add(c);cr[s]=c;add(c,s>0?G.crank_shaft:G.crank_arm,m.crank);
  xc(c,s*77.5,s*105.5,0,17,5,m.steel);xc(c,s*75,s*78.5,0,17,8.5,m.steel);bearing(c,s*98,0,17);xc(c,s*101.5,s*105.5,0,17,8,m.steel,6);
  const y=new THREE.Group();W0.add(y);yk[s]=y;add(y,s>0?G.frame_cap:G.frame_drive,m.lift);for(const b of[1,-1])extr(y,s*101.5,b*74.85,25.8,25.8+[120,210,300][LV-1]);
  for(let n=0;n<LV;n++){const g=new THREE.Group();W0.add(g);g.userData.z=124+90*n;lifts[s].push(g);LVG.push(g);
   for(const b of[1,-1]){yc(g,s*101.5,b*58.85,b*63.85,0,16,m.steel,40);yc(g,s*101.5,b*58.8,b*63.9,0,12.6,m.alu,40);yc(g,s*101.5,b*57.85,b*66,0,8.4,m.steel);yc(g,s*101.5,b*55.1,b*57.85,0,9.5,m.steel);yc(g,s*101.5,b*55.05,b*56,0,3.4,m.motor,6);}}}
 // the one motor, shaft down, and the vertical shaft it drives
 {const g=new THREE.Group();g.position.set(MX,MY,19);g.rotation.y=-PI/2;W0.add(g);nema(g,0,1,0,0).userData.shaft.visible=false;}
 motorS=new THREE.Group();motorS.position.set(MX,MY,0);W0.add(motorS);add(motorS,G.motor_pinion,m.pul);zc(motorS,0,0,-4,19,5,m.steel);
 sh8=new THREE.Group();sh8.position.set(SX,SY,0);W0.add(sh8);const top=140+90*(LV-1);{const k=document.createElement('canvas');k.width=k.height=128;const c=k.getContext('2d');c.fillStyle='#fff';c.fillRect(0,0,128,128);c.strokeStyle='#4a4f52';c.lineWidth=36;for(let i=-1;i<3;i++){c.beginPath();c.moveTo(-32,i*128+160);c.lineTo(160,i*128-32);c.stroke();}const t=new THREE.CanvasTexture(k);t.colorSpace=THREE.SRGBColorSpace;t.wrapS=t.wrapT=THREE.RepeatWrapping;t.anisotropy=16;t.repeat.set(4,(top-1.3)/2);zc(sh8,0,0,1.3,top,8,M(0xc4c9cc,{metalness:.7,roughness:.35,map:t}));}add(sh8,G.shaft_worm,m.pul);
 for(let n=0;n<LV;n++)add(sh8,G.level_worm,m.pul,0,0,106+90*n);
 for(const z of[1.2,52.5]){zc(W0,SX,SY,z,z+7,22,m.steel);zc(W0,SX,SY,z-.05,z+7.05,18,m.alu);}
 // electronics
 bx(W0,[79.7,CY-43,30],[87.5,CY-31.5,48],m.chip);
 // levels
 for(let n=0;n<LV;n++){const o=new THREE.Group();W0.add(o);const d=new THREE.Group();d.position.set(101.5,0,-32);o.add(d);o.userData.z=124+90*n;decks.push(o);LVG.push(o);o.userData.d=d;
  add(d,G.deck,m.deck);
  RY_.forEach((y,k)=>{const g=new THREE.Group();g.position.set(0,y,14);d.add(g);rollers.push(g);add(g,G.roller,m.roller);
   for(const x of[-89,-65,-49,25,49,65])add(g,oring,m.rubber,x,0,0);
   for(const s of[1,-1])b608(g,s*109,0,0);});
  for(const y of[0,29]){const g=new THREE.Group();g.position.set(0,y,14);d.add(g);idl.push(g);add(g,G.link_idler,m.pul);xc(d,-8.5,7.5,y,14,4,m.steel);xc(d,-12.4,-8.5,y,14,7,m.steel);xc(d,-12.5,-11,y,14,3.4,m.motor,6);}
  let i=0;for(const y of[-29,0,29])for(const x of[-103,11]){const b=bottle(d,(n*6+i*(n?5:1)+n)%12);b.position.set(x,y,29.2);b.userData.o=i*1.1+n;bottles.push(b);i++;}
 }
 const gr=new THREE.Mesh(new THREE.PlaneGeometry(4000,4000),new THREE.ShadowMaterial({opacity:.28}));gr.position.z=-6;gr.receiveShadow=true;scene.add(gr);window.ground=gr;
}
// ---- motion: tau = machine seconds
const ROCK=13.85,ROLLS=7.5,RATIO=26/16;let tilt=0; // roller turns per rock are fixed by the gears
function pose(tau){const phi=tau/ROCK*2*PI,s=Math.sin(phi),h=e=>e*(bias+17*s),th=Math.atan((h(1)-h(-1))/203);tilt=th/D;
 for(const o of decks){o.position.set(-101.5,0,o.userData.z+h(-1));o.rotation.y=-th;}
 for(const e of[1,-1]){yk[e].position.z=e*17*s;cr[e].rotation.x=phi-PI/2+(e<0?PI:0);for(const g of lifts[e])g.position.z=g.userData.z+h(e);}
 wheel.rotation.x=phi;const w=-30*phi,r=7.5*phi;sh8.rotation.z=w;motorS.rotation.z=-35/33*w+PI/33;
 const b=r/RATIO;for(const g of rollers)g.rotation.x=r;for(const g of idl)g.rotation.x=-r*12/11;for(const g of bottles)g.rotation.x=-b+g.userData.o;}
// ---- shots (30 fps; sp = playback speed, 1 = real time)
const V=(...a)=>new THREE.Vector3(...a),sm=t=>t*t*(3-2*t);
const sph=(t,az,el,d)=>[t[0]+d*Math.cos(el*D)*Math.sin(az*D),t[1]-d*Math.cos(el*D)*Math.cos(az*D),t[2]+d*Math.sin(el*D)];
const lerp=(a,b,t)=>Array.isArray(a)?a.map((v,i)=>v+(b[i]-v)*t):a+(b-a)*t;
const mv=(a,b)=>t=>{t=sm(t);const T0=lerp(a[0],b[0],t);return[sph(T0,lerp(a[1],b[1],t),lerp(a[2],b[2],t),lerp(a[3],b[3],t)),T0];};
export const shots=[
 {n:416,sp:2,fov:28,cam:t=>[sph([0,0,112],32+360*t,20+7*Math.sin(2*PI*t),900),[0,0,112]],ti:'2-level paint roller',tx:'12 bottles, one motor, built from old Ender 3 parts'},
 {n:300,sp:2,fov:14,cam:mv([[0,0,118],0,4,1560],[[0,0,118],8,7,1560]),ti:'The two ends rise and fall in turn',tx:'No centre pivot. Both levels always move together.',tilt:1},
 {n:330,sp:1,fov:28,ghost:.13,cam:mv([[0,0,30],26,24,540],[[0,0,30],-26,30,540]),ti:'Inside the base',tx:'A worm on the upright shaft turns two cranks, set half a turn apart'},
 {n:210,sp:.15,fov:28,ghost:.1,hideLv:1,cam:mv([[17,48,20],150,34,290],[[17,48,20],196,30,270]),ti:'One motor drives everything',tx:'Two printed gears turn the upright shaft. The shaft is an Ender lead screw.'},
 {n:300,sp:1,fov:28,gbox:.16,hideBt:1,cam:mv([[0,25,112],150,34,250],[[0,25,112],200,40,230]),ti:'At each level',tx:'A worm on the shaft turns one roller, and small gears pass it to two more (bottles removed)'},
 {n:240,sp:2,fov:28,cam:mv([[60,0,112],48,12,620],[[60,0,112],80,16,560]),ti:'Ender extrusion uprights',tx:'Each level pivots on four bolts and bearings, held by T-nuts at the height you want'},
 {n:240,sp:1,fov:28,cam:mv([[-20,-25,112],-10,36,360],[[35,-25,112],20,32,330]),ti:'Rollers',tx:'Each roller prints in one piece. Three O-rings grip each bottle, and the rollers lift out for cleaning'},
 {n:300,sp:2,fov:28,disp:1,cam:mv([[-45,-70,55],34,24,800],[[-55,-130,8],14,34,480]),ti:'Optional: the Ender 3 screen',tx:'One printed holder takes the bare screen and knob, without the metal housing'}];
let f0=0;let t0=0;for(const s of shots){s.f0=f0;s.t0=t0;f0+=s.n;t0+=s.n/30*s.sp;}
const out=document.createElement('canvas');out.width=W;out.height=H;const x=out.getContext('2d');const bg=document.createElement('canvas');bg.width=W;bg.height=H;
{const c=bg.getContext('2d'),g=c.createLinearGradient(0,0,0,H);g.addColorStop(0,'#dfe4e6');g.addColorStop(.55,'#eef0ef');g.addColorStop(1,'#d9dddd');c.fillStyle=g;c.fillRect(0,0,W,H);}
window.total=f0;window.shotsInfo=shots.map(s=>[s.f0,s.n]);
window.frame=(f,over={})=>{const i=shots.findIndex(s=>f<s.f0+s.n),s={...shots[i],...over,...(over.view?{cam:()=>[sph(...over.view),over.view[0]]}:{})},t=(f-s.f0)/(i?s.n-1:s.n);pose(over.tau??s.t0+(f-s.f0)/30*s.sp);for(const o of LVG)o.visible=!s.hideLv;rollers[1].position.z=14+(over.lift||0);for(const o of bottles)o.visible=!s.hideBt;
 m.deck.transparent=!!s.gbox;m.deck.opacity=s.gbox??1;m.deck.depthWrite=!s.gbox;if(m.deck._t!==m.deck.transparent){m.deck._t=m.deck.transparent;m.deck.needsUpdate=true;}
 for(const g of ghost){const o=s.ghost??1;if(g.transparent!==(o<1)){g.transparent=o<1;g.needsUpdate=true;}g.opacity=o;g.depthWrite=o==1;}
 scene.traverse(k=>{if(k.isMesh&&ghost.includes(k.material))k.castShadow=!s.ghost;});
 disp.visible=!!s.disp;const[c,l]=s.cam(t);cam.fov=s.fov;cam.position.set(...c);cam.lookAt(...l);{const q=Math.hypot(...c.map((v,i)=>v-l[i]));cam.near=Math.max(20,q-420);cam.far=q+2600;}cam.updateProjectionMatrix();R.render(scene,cam);
 x.drawImage(bg,0,0);x.drawImage(R.domElement,0,0);const clean=(i==0||over.clean)?(over.png?out.toDataURL('image/png'):out.toDataURL('image/jpeg',.94)):null;
 const a=Math.min(1,(f-s.f0)/12,(s.f0+s.n-1-f)/12+.0);x.globalAlpha=f==0?1:Math.max(0,a);
 x.font='700 46px Inter';const w1=x.measureText(s.ti).width;x.font='400 30px Inter';const w2=x.measureText(s.tx).width;
 x.fillStyle='rgba(255,255,255,.86)';x.beginPath();x.roundRect(60,H-192,Math.max(w1,w2)+64,136,14);x.fill();
 x.fillStyle='#1d2528';x.font='700 46px Inter';x.fillText(s.ti,92,H-130);x.fillStyle='#4c585d';x.font='400 30px Inter';x.fillText(s.tx,92,H-84);x.globalAlpha=1;
 if(s.tilt){x.fillStyle='rgba(255,255,255,.86)';x.beginPath();x.roundRect(W-460,60,400,120,14);x.fill();x.fillStyle='#4c585d';x.font='400 28px Inter';x.fillText('Tilt, both levels',W-430,104);x.fillStyle='#1d2528';x.font='700 42px Inter';x.fillText(Math.abs(tilt).toFixed(1)+'° caps '+(tilt>=0?'up':'down'),W-430,154);}
 {const q=s.sp==1?'Real speed':s.sp<1?'Slow motion':s.sp+'× speed';x.font='500 28px Inter';const w=x.measureText(q).width;x.fillStyle='rgba(255,255,255,.86)';x.beginPath();x.roundRect(W-60-w-40,H-116,w+40,60,12);x.fill();x.fillStyle='#4c585d';x.fillText(q,W-60-w-20,H-76);}
 return[out.toDataURL('image/jpeg',.94),clean];};
await document.fonts.ready;await build();window.ready=true;
