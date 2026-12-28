from PIL import Image,ImageDraw,ImageFont
import subprocess
import sys
S=sys.argv[1]   # folder with the stills
R=sys.argv[2] if len(sys.argv)>2 else './'   # where the joined pictures go
def F(s,b=1):
    return ImageFont.truetype(subprocess.run(['fc-match','-f','%{file}','Inter:bold' if b else 'Inter'],capture_output=True,text=True).stdout,s)
op=lambda n:Image.open(f'{S}/{n}.png').convert('RGB')
# bottle spaces
k=1360/1485;W,H=1360,1410
c=lambda n:op(n).crop((550,385,2035,1050)).resize((1360,round(665*k)),3)
im=Image.new('RGB',(W,H),(245,247,248));d=ImageDraw.Draw(im);im.paste(c('S1'),(0,70));im.paste(c('S0'),(0,780))
t=lambda x,y,s,f,col=(28,37,43):d.text((x,y),s,font=f,fill=col,anchor='mm')
t(680,36,'Both halves of every roller match',F(34));red=(214,60,38)
s=2.29*2.56*k;cx=(500*2.56-550)*k
for sg in(-1,1):
    a,b=cx+sg*8.5*s,cx+sg*105.5*s;d.line((a,700,b,700),fill=red,width=5)
    for x in(a,b):d.line((x,686,x,714),fill=red,width=5)
    t((a+b)/2,727,'97 mm',F(28),red)
t(680,763,'Same space for each bottle, gear in the exact middle',F(24),(70,80,88))
t(680,1399,'0.5 mm of play at each end of a 26 × 92 mm bottle',F(20),(70,80,88))
im.save(R+'bottle-spaces.png')
# joins
a=[op(f'L{i}').crop((780,130,1780,1430)) for i in(1,2,3)]
im=Image.new('RGB',(3000,1300));[im.paste(x,(i*1000,0)) for i,x in enumerate(a)];im.save(R+'levels-1-2-3.png')
im=Image.new('RGB',(2560,1300));[im.paste(op(n).crop((640,140,1920,1440)),(i*1280,0)) for i,n in enumerate(('two-ends-up','two-ends-down'))];im.save(R+'rocking.png')
