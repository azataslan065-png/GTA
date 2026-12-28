# Oyun haritası: şehir planından çizilir. 2 px/m, sol üst = (-60,-60)
import json,math,cairocffi as cairo
P=json.load(open('/home/claude/gta/godot/veri/sehir.json'));K=2;X0,Z0=-60,-220;W,H=1260,1240
s=cairo.ImageSurface(cairo.FORMAT_RGB24,W*K,H*K);c=cairo.Context(s);c.scale(K,K);c.translate(-X0,-Z0)
R=lambda h:[int(h[i:i+2],16)/255 for i in(0,2,4)]
def d(x,z,w,b,h,r=0):
    c.set_source_rgb(*R(h))
    if r:
        c.new_path();
        for a,(px,pz) in enumerate([(x+w-r,z+r),(x+w-r,z+b-r),(x+r,z+b-r),(x+r,z+r)]):c.arc(px,pz,r,(a-1)*math.pi/2,a*math.pi/2)
        c.close_path()
    else:c.rectangle(x,z,w,b)
    c.fill()
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(min(1,max(0,(x-a)/(b-a))))
kum=lambda z:ss(-50,70,z)*(1-ss(536,554,z));ky=lambda z:976.5+kum(z)*(44+7*math.sin(z*.013+1)+4*math.sin(z*.041))
d(-60,-220,1300,1260,'dfe3d3')
for ek,h in((60,'8fc3d6'),(38,'9fcfdd'),(18,'b7dde4'),(0,None)):
    if h is None:continue
d(970,-220,400,1260,'7fb8cf')
for ek,h in((46,'93c6d8'),(24,'a9d5df'),(9,'c6e6e6')):
    c.move_to(965,-220);[c.line_to(ky(z)+ek*(.35+.65*kum(z)),z) for z in range(-220,1040,4)];c.line_to(965,1040);c.close_path();c.set_source_rgb(*R(h));c.fill()
c.move_to(967,-220);[c.line_to(ky(z),z) for z in range(-220,1040,3)];c.line_to(967,1040);c.close_path();c.set_source_rgb(*R('f1dfae'));c.fill()
c.rectangle(967,554,9.5,480);c.set_source_rgb(*R('cfcabb'));c.fill();c.rectangle(967,-220,9.5,250);c.fill();c.rectangle(967,-60,7,620);c.fill()
for z in(615,655,695,735):d(976,z-1.6,46,3.2,'b08a5b')
d(47,-199,920,192,'b9d79c');d(250,-72,380,56,'d5d2c8');d(105,-81,800,14,'c2c1bb');d(153,-118,14,52,'c2c1bb');d(843,-118,14,52,'c2c1bb');d(440.5,-20,15,22,'ffffff');d(90,-132,830,28,'8d9096');[d(100+i*40,-118.6,22,1.2,'ffffff') for i in range(20)];d(448,-52,44,24,'5b7690');d(540,-44,20,12,'c9bfad')
d(-7.5,-7.5,975,975,'ffffff')
for i in(7,15):d(i*64-7.5,-7.5,15,975,'ffe39a')
for j in(4,9):d(-7.5,j*64-7.5,975,15,'ffe39a')
for i in range(15):
    for j in range(15):d(i*64+7.5,j*64+7.5,49,49,'e9e6da',4.5)
for b in P['bahce']:
    if b['w']>2:d(b['x']-b['w']/2,b['z']-b['d']/2,b['w'],b['d'],'cfe0b4')
for p in P['park']:
    d(p['x']-24.5,p['z']-24.5,49,49,'a9d08a',4.5);c.set_source_rgb(*R('efe6cf'));c.set_line_width(3)
    for q in(1,-1):c.move_to(p['x']-21,p['z']-21*q);c.line_to(p['x']+21,p['z']+21*q);c.stroke()
    c.arc(p['x'],p['z'],7.5,0,7);c.fill()
for b in P['bina']:
    x,z,w,e=b['x']-b['w']/2,b['z']-b['d']/2,b['w'],b['d'];g=min(4,b['h']*.07);d(x+g*.6,z+g,w,e,'bdb8a8')
    d(x,z,w,e,'d98b62' if b['kirma'] else('9fabb8' if b['tip']==1 else'c9bfad'))
    c.set_source_rgba(0,0,0,.16);c.set_line_width(.5);c.rectangle(x,z,w,e);c.stroke()
for a in P['agac']:c.arc(a[0],a[1],1.9*a[2],0,7);c.set_source_rgba(.36,.56,.29,.75);c.fill()
for a in P['palm']:c.arc(a[0],a[1],1.6,0,7);c.set_source_rgba(.25,.55,.40,.9);c.fill()
RK={'hastane':'c9302c','karakol':'1f4fa3','okul':'c77716','itfaiye':'b3261e','benzinlik':'0a6f6c','cami':'3d7a53','market':'8a3fa0','banka':'2c6e49','galeri':'30343b','tamirci':'a86a12','belediye':'6a4a2c','helikopter':'1f8a8c'}
for k in P['kurum']:
    if k['ku']=='cami':
        d(k['x']-10,k['z']-14,20,20,'dcd7c8');c.arc(k['x'],k['z']-4,7.5,0,7);c.set_source_rgb(*R('8fa3ad'));c.fill()
s.write_to_png('/home/claude/gta/godot/doku/harita.png')
