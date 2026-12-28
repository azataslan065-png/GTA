import json,base64,numpy as np
L=json.load(open('/home/claude/gta/kaynak/cikti/ayrinti.json'));O='/home/claude/gta/godot/esya/';I=[]
for e in L:
    if 'ek' in e: json.dump(e['ek'],open(O+'ek.json','w'));continue
    ad=e['ad'];n=e['n']
    if n==1 or ad in['GezEsya%d'%i for i in range(8,15)]:continue
    open(O+ad+'.glb','wb').write(base64.b64decode(e['gl']));r={'ad':ad,'n':n}
    if n:
        m=np.frombuffer(base64.b64decode(e['im']),np.float32).reshape(-1,16);c=np.frombuffer(base64.b64decode(e['ic']),np.float32).reshape(-1,3) if e['ic'] else np.ones((n,3),np.float32);ek=np.zeros(n,np.float32)
        for k,(sz,v) in e['uz'].items():
            a=np.frombuffer(base64.b64decode(v),np.float32).reshape(-1,sz)
            if k in('iS','iJ') and len(a)>=n: ek=a[:n,0] if k=='iS' else (a[:n,0]+a[:n,1])%2+a[:n,2]*2
        o=np.concatenate([m[:,[0,1,2,4,5,6,8,9,10,12,13,14]],c[:n],ek[:,None]],1).astype(np.float32);o=o[np.abs(o[:,:3]).sum(1)>1e-4]
        cx=np.floor(o[:,9]/96).astype(int);cz=np.floor(o[:,11]/96).astype(int);k=np.lexsort((cz,cx));o=o[k];cx=cx[k];cz=cz[k];p=[];b=0
        for i in range(1,len(o)+1):
            if i==len(o) or cx[i]!=cx[b] or cz[i]!=cz[b]:p.append([int(cx[b]),int(cz[b]),b,i-b]);b=i
        mb=np.array([[(a+.5)*96,(d+.5)*96] for a,d,_,_ in p for _ in range(_)],np.float32) if 0 else None
        for a,d,s0,cn in p:o[s0:s0+cn,9]-=(a+.5)*96;o[s0:s0+cn,11]-=(d+.5)*96
        # Godot MultiMesh tamponu: satır düzeni 3x4 + renk (4) + özel (4)
        q=np.zeros((len(o),20),np.float32);q[:,[0,4,8]]=o[:,0:3];q[:,[1,5,9]]=o[:,3:6];q[:,[2,6,10]]=o[:,6:9];q[:,[3,7,11]]=o[:,9:12];q[:,12:15]=o[:,12:15];q[:,15]=1;q[:,16]=o[:,15];q.tofile(O+ad+'.bin');r['n']=len(o);r['p']=p
    I.append(r)
json.dump(I,open(O+'liste.json','w'));print([(r['ad'],r['n']) for r in I])
# sokak tabelası atlası + ağaç kartları
from PIL import Image,ImageDraw,ImageFont
KE=['MARKET','MANAV','FIRIN','PASTANE','ECZANE','ECZANE','KAFE','LOKANTA','BERBER','KUAFÖR','EMLAK','SİGORTA','TEKSTİL','TERZİ','KIRTASİYE','HIRDAVAT'];RK=[['#a3261c','#fff'],['#1d6b45','#fff'],['#c98a1b','#2a1c08'],['#5b2a35','#f4e8e0'],['#f0f1ee','#b01818'],['#e9efe9','#0d6b3a'],['#23262b','#e8c26a'],['#7a1f16','#fff2dc'],['#1f3a5f','#fff'],['#3a2438','#f0dfe8'],['#16457a','#fff'],['#e9e4d8','#22384f'],['#2c2f35','#f2f2f0'],['#d8d2c4','#3a2a20'],['#0f5b78','#fff'],['#b5471b','#fff']]
im=Image.new('RGB',(1024,1024));d=ImageDraw.Draw(im)
for i,k in enumerate(KE):
    X,Y=(i%2)*512,(i>>1)*128;d.rectangle((X,Y,X+511,Y+127),fill=RK[i][0]);F=ImageFont.truetype('/tmp/b700.ttf',84);E=ImageFont.truetype('/tmp/bx700.ttf',84);w=sum((E if c in'ıİğĞşŞ' else F).getlength(c) for c in k);x=X+256-w/2
    for c in k:
        f=E if c in'ıİğĞşŞ' else F;d.text((x,Y+92),c,font=f,fill=RK[i][1],anchor='ls');x+=f.getlength(c)
im.save('/home/claude/gta/godot/doku/tabela.webp',quality=92)
for i in(0,1):Image.open(f'/home/claude/gta/kaynak/cikti/kart{i}.png').crop((0,0,960,320)).save(f'/tmp/kart{i}.png')
