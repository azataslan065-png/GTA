import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
from fontTools.ttLib import TTFont
for n in('700','800'):
    f=TTFont(f'/tmp/bf/package/files/barlow-condensed-latin-{n}-normal.woff2');f.flavor=None;f.save(f'/tmp/b{n}.ttf')
    f=TTFont(f'/tmp/bf/package/files/barlow-condensed-latin-ext-{n}-normal.woff2');f.flavor=None;f.save(f'/tmp/bx{n}.ttf')
im=Image.open('/tmp/k_k1.jpg').convert('RGB');W,H=im.size;a=np.asarray(im).astype(np.float32)/255
# gök maskesi: parlak ve düşük doygun, ufkun üstünde
l=a.min(2);yy,xx=np.mgrid[0:H,0:W].astype(np.float32);m=np.clip((l-.60)/.10,0,1)*np.clip((668-yy)/14,0,1)
m=np.asarray(Image.fromarray((m*255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(.7))).astype(np.float32)/255
kn=np.array([[yy_,*c] for yy_,c in((0,(.13,.17,.38)),(230,(.42,.30,.50)),(430,(.90,.46,.40)),(590,(1.,.66,.36)),(680,(1.,.82,.52)))],np.float32)
g=np.stack([np.interp(yy[:,0],kn[:,0],kn[:,i+1]) for i in range(3)],1)[:,None,:]
gd=np.exp(-(((xx-1130)/560)**2+((yy-650)/210)**2))[...,None];g=g+gd*np.array([.30,.20,.05]);d=(a/np.clip(a.mean(2,keepdims=True),.01,1))**.6
sk=np.clip(g*d*(1+(l[...,None]-.86)*.9),0,1);a=a*(1-m[...,None])+sk*m[...,None]
v=np.array([1.06,.97,.92]);a=a*(1-(1-m[...,None])*(1-v));a+=gd*np.array([.16,.08,.02])*(1-m[...,None])
a*=(1-.32*(((xx-W/2)/(W/2))**2*.5+((yy-H/2)/(H/2))**2*.5))[...,None];a=np.clip(a,0,1);a=a*.86+.14*(a*a*(3-2*a));o=Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8))
def yaz(d,x,y,t,b,n,r,ar=0):
    F=ImageFont.truetype(f'/tmp/b{n}.ttf',b);X=ImageFont.truetype(f'/tmp/bx{n}.ttf',b)
    for c in t:
        f=X if c in'ıİğĞşŞ' else F;d.text((x,y),c,font=f,fill=r,anchor='ls');x+=f.getlength(c)+ar
    return x
def gen(t,b,n,ar=0):
    im_=ImageDraw.Draw(Image.new('L',(8,8)));return yaz(im_,0,0,t,b,n,0,ar)-ar
# emaye sokak levhası
T='YALIKENT';b=236;w=gen(T,b,'800',4);x0,y0=88,86;pw=int(w+110);ph=262;L=Image.new('RGBA',(W,H));q=ImageDraw.Draw(L)
g_=Image.new('RGBA',(W,H));ImageDraw.Draw(g_).rounded_rectangle((x0+6,y0+16,x0+pw+6,y0+ph+16),26,fill=(8,10,25,150));o=Image.alpha_composite(o.convert('RGBA'),g_.filter(ImageFilter.GaussianBlur(18)))
q.rounded_rectangle((x0,y0,x0+pw,y0+ph),24,fill=(243,239,228,255));q.rounded_rectangle((x0+9,y0+9,x0+pw-9,y0+ph-9),17,fill=(14,42,71,255));q.rounded_rectangle((x0+17,y0+17,x0+pw-17,y0+ph-17),12,outline=(243,239,228,255),width=4)
yaz(q,x0+55,y0+ph-47,T,b,'800',(243,239,228,255),4)
for px in(x0+36,x0+pw-36):q.ellipse((px-7,y0+ph/2-7,px+7,y0+ph/2+7),fill=(200,196,184,255),outline=(90,95,100,255),width=2)
pa=np.zeros((H,W,4),np.uint8);k=np.clip((yy-y0)/ph,0,1);pa[...,:3]=255;pa[...,3]=(np.clip(1-k*2.4,0,1)*26*((xx>x0+9)&(xx<x0+pw-9)&(yy>y0+9)&(yy<y0+ph-9))).astype(np.uint8);L=Image.alpha_composite(L,Image.fromarray(pa));o=Image.alpha_composite(o,L).convert('RGB')
o.save('/tmp/yalikent-kapak.png');o.save('/tmp/kapak.jpg',quality=93)
