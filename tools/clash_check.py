# Clash and gear mesh check for revision 11: full rock cycle, 3 levels. Usage: STL=<folder with the STLs>/ python3 tools/clash_check.py [mesh|fit]
import trimesh,numpy as np,math,manifold3d as m3,os
from concurrent.futures import ProcessPoolExecutor
from trimesh.transformations import rotation_matrix as R, translation_matrix as T
S=os.environ.get('STL','cad/stl/'); r=math.radians
def man(n,M=np.eye(4)):
    t=trimesh.load(S+n+'.stl'); assert t.is_watertight,n; t.apply_transform(M)
    q=m3.Manifold(m3.Mesh(np.asarray(t.vertices,np.float32),np.asarray(t.faces,np.uint32))); assert q.volume()>0,n
    return q
Rx=lambda a:R(r(a),[1,0,0]); Ry=lambda a:R(r(a),[0,1,0]); Rz=lambda a:R(r(a),[0,0,1]); I=np.eye(4); LX=101.5; CR=17; bias=LX*math.tan(r(3))
ap=lambda m,M:m.transform(np.asarray(M)[:3,:4])
cyl=lambda x0,x1,y,z,d:ap(m3.Manifold.cylinder(x1-x0,d/2,d/2,32),T([x0,y,z])@Ry(90))
ycl=lambda x,y0,y1,z,d:ap(m3.Manifold.cylinder(y1-y0,d/2,d/2,32),T([x,y0,z])@Rx(-90))
zcl=lambda x,y,z0,z1,d:m3.Manifold.cylinder(z1-z0,d/2,d/2,32).translate([x,y,z0])
bx=lambda a,b:m3.Manifold.cube([b[i]-a[i] for i in range(3)]).translate(a)
SX,SY=0,58; MX,MY=SX+34,58; CY=28.75; YS=(-43.5,-14.5,14.5,43.5)
SW=T([SX,SY,8.4]); PN=T([MX,MY,17.5])@Rx(180); LW=T([0,0,-22]); CW=T([SX-5,CY,35])
h=lambda e,s:e*(bias+CR*s)
def deckM(n,ph):
    s=math.sin(r(ph)); th=math.atan((h(1,s)-h(-1,s))/(2*LX))
    return T([-LX,0,124+90*(n-1)+h(-1,s)])@R(-th,[0,1,0])@T([LX,0,-32]),math.degrees(th)
WZ=[np.mean([ (deckM(n,p)[0]@[SX,0,14,1])[2] for p in range(0,360,5)]) for n in(1,2,3)]
def window(free,step):     # longest run of clear angles (cyclic), degrees
    n=len(free); best=c=0
    for f in list(free)*2: c=c+1 if f else 0; best=max(best,min(c,n))
    return best*step
ROLL=T([-112.5,43.5,14])@Ry(90)
def lmesh(a):   # level worm on roller 4: is there a clear roller angle at every crank and shaft angle?
    ph,sub=a; M,th=deckM(1,ph); w=ap(man('level_worm',LW),T([SX,SY,WZ[0]])@Rz(sub)); g=G['geared']; f=[]
    for k in range(20): f.append((ap(g,M@ROLL@Rz(k*1.5))^w).volume()<.002)
    return window(f,1.5),ph,round(th,1),sub
def bmesh(sub):
    w=ap(man('shaft_worm'),SW@Rz(sub)); f=[(ap(G['wheel'],CW@Rx(k*.25)@Ry(90))^w).volume()<.002 for k in range(48)]; return window(f,.25)
G={}
def ginit():
    G['geared']=man('roller')^bx([-12,-12,101],[12,12,124]); G['wheel']=man('crank_wheel')
def pairs():
    id_=man('link_idler'); rd=man('roller')^bx([-12,-12,101],[12,12,124]); sw=man('shaft_worm'); pn=man('motor_pinion'); A=[]; B=[]
    for a in np.arange(0,30,7.5):
        q=ap(rd,T([-112.5,14.5,14])@Ry(90)@Rz(a)); B.append(window([(ap(id_,T([4,29,14])@Ry(-90)@T([0,0,8])@Rx(180)@Rz(k*.5))^q).volume()<.002 for k in range(66)],.5))
    for a in np.arange(0,360/35,360/35/4):
        t=ap(sw,SW@Rz(a)); A.append(window([(ap(pn,T([MX,MY,17.5])@Rx(180)@Rz(k*.25))^t).volume()<.002 for k in range(44)],.25))
    return min(A),min(B)
def init():
    global W; d={'deck':man('deck')}
    bot=m3.Manifold(); ax=m3.Manifold(); ro=m3.Manifold(); idl=m3.Manifold(); ring=m3.Manifold(); brg=m3.Manifold()
    lathe=lambda x:cyl(x,x+64,0,29.2,26)+cyl(x+64,x+67,0,29.2,21)+cyl(x+67,x+79,0,29.2,17.2)+cyl(x+79,x+92,0,29.2,10)
    for y in(-29,0,29):
        for x in(-103,11): bot+=lathe(x).translate([0,y,0])
    M0=man('roller',T([-112.5,0,14])@Ry(90))
    for y in YS:
        ro+=M0.translate([0,y,0])
        for x in(-89,-65,-49,25,49,65): ring+=ap(m3.Manifold.revolve(m3.CrossSection([[(6.81+1.31*math.cos(t),1.31*math.sin(t)) for t in np.linspace(0,2*math.pi,17)[:-1]]]),48),T([x,y,14])@Ry(90))
        for e in(1,-1): brg+=cyl(105.5 if e>0 else -112.5,112.5 if e>0 else -105.5,y,14,21.9)-cyl(-115,115,y,14,12)
    for y in(0,29): idl+=man('link_idler',T([4,y,14])@Ry(-90)@T([0,0,8])@Rx(180)); ax+=cyl(-8.5,7.5,y,14,3.4)+cyl(-12.4,-8.55,y,14,7)
    d.update(bottles=bot,sleeves=ro,idlers=idl,rings=ring,axles=ax,brgs=brg)
    f={'base':man('base'),'lid':man('base_lid',T([0,0,62])@Rx(180))}
    mc=ap(m3.Manifold.cube([53,53,80],True),T([MX,MY,40])@Rz(45))
    f['motor']=bx([MX-21.15,MY-21.15,19],[MX+21.15,MY+21.15,59])^mc
    f['mshaft']=zcl(MX,MY,-5,19,5); f['shaft']=zcl(SX,SY,1.3,330,8)
    f['brg']=zcl(SX,SY,1.2,8.2,22)+zcl(SX,SY,52.5,59.5,22); f['sworm']=man('shaft_worm',SW)
    f['pinion']=man('motor_pinion',T([MX,MY,17.5])@Rx(180))
    for n in range(3): f[f'lworm{n+1}']=ap(man('level_worm',LW),T([SX,SY,WZ[n]]))
    f['endstop']=bx([79.5,CY-44,28],[88.5,CY-30.1,48])
    DF=T([0,-131.5,38])@Rx(70)                          # optional: the bare Ender 3 screen on the front, sizes from Creality's lcd.step
    f['stand']=man('display_stand',DF@Rx(180)@T([0,0,-15]))
    f['display']=ap(bx([-46.5,-43.5,0],[46.5,43.5,1.5])+bx([-46.5,-26.5,4.5],[46.5,43.5,5.95])+bx([-39.2,-17,5.95],[38.8,34,14.6])+bx([-16.5,28.5,-20],[31.5,38.5,0])
                    +bx([2,-41,-10],[15,-28,0])+zcl(31.1,-33.5,1.5,16.5,7)+zcl(31.1,-33.5,16.5,29.5,25),DF)
    W=(d,None,f,{1:man('frame_cap',T([0,0,35])@Ry(-90)@T([0,0,-114.85])),-1:man('frame_drive',T([0,0,35])@Ry(90)@T([0,0,-114.85]))},
      None,{-1:man('crank_arm',Ry(90)@T([0,0,-92.5]))},man('crank_wheel',Ry(90)))
    W[2]['cbrg']=cyl(72.4,79.4,CY,35,21.9)-cyl(64,84,CY,35,12)+(cyl(-79.4,-72.4,CY,35,21.9)-cyl(-84,-64,CY,35,12))
_c=[None]
def CROD():      # the crankshaft with its +X arm
    if _c[0] is None: _c[0]=man('crank_shaft',T([0,0,-3.95*math.cos(math.pi/4)]))
    return _c[0]
FL=np.diag([1.,1,-1,1])@Rx(200)
GEARS=[{'pinion','sworm'},{'wheel','sworm'},{'shaft','base'}]
W_crod=man('crank_shaft',R(math.pi,[1,0,0])@np.diag([1,1,1,1])@Rx(0)) if 0 else None
def step(ph):
    d,sd,f,yk,lf,ca,cw=W; s=math.sin(r(ph)); mov={}; gap={}
    for n in(1,2,3):
        M,_=deckM(n,ph)
        for k,v in d.items(): mov[f'L{n}.{k}']=ap(v,M)
    for e in(1,-1):
        q=yk[e].translate([0,0,e*CR*s]); up=m3.Manifold(); pv=m3.Manifold()
        for b in(1,-1):
            up+=bx([e*LX-10,b*74.85-10,25.8+e*CR*s],[e*LX+10,b*74.85+10,370+e*CR*s])
            for n in(1,2,3):
                z=124+90*(n-1)+h(e,s); yy=lambda p,q:(min(b*p,b*q),max(b*p,b*q))
                pv+=ycl(e*LX,*yy(58.85,63.85),z,15.95)+ycl(e*LX,*yy(57.85,64.85),z,9.8)+ycl(e*LX,*yy(55.1,57.85),z,9.5)
        mov[f'lift{e}']=q; mov[f'up{e}']=up; mov[f'piv{e}']=pv
    mov['arm-1']=ap(ca[-1],T([0,CY,35])@Rx(ph+90))
    mov['crod']=ap(CROD(),T([0,CY,35])@Rx(ph)@FL); mov['wheel']=ap(cw,CW@Rx(ph+180)); A=list(mov.items())+list(f.items()); bad=[]
    for i in range(len(A)):
        if i>=len(mov) and ph: break
        for j in range(i+1,len(A)):
            a,b=A[i][0],A[j][0]
            if a[0]=='L' and a[:2]==b[:2] and (ph or n!=3 and 0): continue
            if {a,b} in GEARS or ('sleeves' in a and (('lworm' in b and a[1]==b[-1]) or 'idlers' in b)): continue
            if {a,b}<= {'pinion','shaft','brg','sworm','lworm1','lworm2','lworm3','mshaft','pinion','motor'}: continue
            if False: continue
            q=A[i][1]^A[j][1]; v=q.volume()
            if v>.05: bad.append((a,b,ph,round(v,2),np.round(q.bounding_box(),1).tolist()))
    g={**mov,**f}
    for a,b in(('L1.deck','lworm1'),('L1.deck','shaft'),('L1.deck','base'),('L1.deck','lift1'),('L1.deck','lift-1'),('L1.deck','up1'),('L1.deck','up-1'),('L1.deck','piv1'),('L1.deck','piv-1'),('L3.deck','piv1'),('L1.bottles','piv1'),('L1.brgs','piv1'),('L1.brgs','piv-1'),('L1.sleeves','piv1'),('L1.sleeves','L1.deck'),('L1.rings','L1.deck'),('L1.sleeves','L1.bottles'),('L1.rings','L1.bottles'),('L1.axles','L1.sleeves'),('L1.axles','L1.bottles'),('L1.idlers','L1.bottles'),('L1.idlers','L1.deck'),('L1.bottles','lworm1'),('L1.deck','lid'),('L1.bottles','L2.deck'),
      ('wheel','lid'),('wheel','motor'),('wheel','base'),('crod','motor'),('crod','endstop'),('crod','base'),('crod','lid'),('arm-1','base'),('arm-1','lid'),('crod','lift1'),('arm-1','lift-1'),('lift1','base'),('lift-1','base'),('lift1','lid'),('lift1','motor'),('lift1','endstop'),('cbrg','lid'),('cbrg','base'),('pinion','base'),('sworm','base'),('motor','base'),('motor','lid'),('lid','base'),('stand','base'),('display','stand'),('display','base'),('L1.deck','display'),('L1.bottles','display')):
        if ph%30==0: gap[a+'/'+b]=g[a].min_gap(g[b],20)
    return bad,gap
def lift(_):    # can each roller, with its bearings and O-rings, be lifted straight out? Worst overlap with the deck, pivots, idler screws and stops
    out={}
    for ph in(0,90,270):
        M,_t=deckM(1,ph); s=math.sin(r(ph)); piv=m3.Manifold()
        for e in(1,-1):
            for b in(1,-1):
                z=124+h(e,s); yy=lambda p,q:(min(b*p,b*q),max(b*p,b*q))
                piv+=ycl(e*LX,*yy(58.85,63.85),z,15.95)+ycl(e*LX,*yy(55.1,64.85),z,9.8)
        fix=ap(W[0]['deck']+W[0]['axles'],M)+piv; ls=ap(man('level_worm',LW)^bx([-9,-9,-60],[9,9,-11.2]),T([SX,SY,WZ[0]]))+zcl(SX,SY,60,330,8)
        for y in YS:
            for dz in range(1,45,2):
                box=bx([-120,y-11.3,-10],[120,y+11.3,60]); q=(W[0]['sleeves']+W[0]['rings']+W[0]['brgs'])^box
                v=(ap(q.translate([0,0,dz]),M)^(fix+ls)).volume(); out[y]=max(out.get(y,(0,)),(round(v,2),ph,dz))
    return out
import sys
if __name__=='__main__':
    MESH='fit' not in sys.argv
    if MESH:
     with ProcessPoolExecutor(4,initializer=ginit) as ex:
        x=ex.submit(pairs); L=ex.map(lmesh,[(p,s) for p in range(0,360,30) for s in range(0,120,24)],chunksize=5); B=ex.map(bmesh,range(0,360,30))
        L=sorted(L); print('level worm: smallest clear roller window (deg, crank, tilt, shaft)',L[:3]); print('base worm: smallest clear wheel window',min(B)); print('link window',x.result())
    if 'mesh' in sys.argv: sys.exit()
    with ProcessPoolExecutor(1,initializer=init) as ex: print('lifting rollers out: worst overlap mm3 (snap lip), crank, height',ex.submit(lift,0).result())
    with ProcessPoolExecutor(4,initializer=init) as ex: res=list(ex.map(step,range(0,360,15)))
    D={};Gm={}
    for b,g in res:
        for a,c,ph,v,bb in b: D.setdefault((a,c),[]).append((v,ph,bb))
        for k,v in g.items(): Gm[k]=min(Gm.get(k,99),v)
    for k,v in D.items(): print('CLASH',k,len(v),max(v))
    print('gaps',{k:round(v,2) for k,v in Gm.items()})
