// Yalıkent'in yerleşimi: 15×15 ada, doğuda deniz. Her açılışta aynı şehir (tohumlu).
import {rng} from './sahne_ortak.js';
import {N} from './sehir.js';
export const CELL=64,ROAD=15,GRID=15,SEA_I=15,WORLD=GRID*CELL,KIYI=SEA_I*CELL+ROAD/2,X0=-28,Z0=-28;
const PI=Math.PI,cl=(x,a=0,b=1)=>Math.min(b,Math.max(a,x));
/* kıyı çizgisi: kuzeyde kumsal, ortada marina, güneyde yük limanı */
export const KUMSAL=[40,560],MARINA=[590,770],LIMAN=[790,966];
const ss=(a,b,x)=>{const t=cl((x-a)/(b-a));return t*t*(3-2*t)};
export const kumsalMi=z=>z>KUMSAL[0]-60&&z<KUMSAL[1];
export function denizX(z){/*suyun başladığı x*/const k=ss(KUMSAL[0]-90,KUMSAL[0]+30,z)*(1-ss(KUMSAL[1]-24,KUMSAL[1]-6,z));return KIYI+9+k*(44+7*Math.sin(z*.013+1)+4*Math.sin(z*.041))}
export const BLOK=(i,j)=>({x0:i*CELL+ROAD/2,z0:j*CELL+ROAD/2,x1:(i+1)*CELL-ROAD/2,z1:(j+1)*CELL-ROAD/2});
/* ada türleri: p park, m meydan, o ofis, k konut, e eski mahalle (kiremit çatı), s sanayi/liman, x kurum */
const PLAN=[
'kkkekkkkkpkkkkk',
'kekkpkkkkkkkekk',
'kkkkkkoookkkkkk',
'pkkkkoooookkpkk',
'kkkkooopoookkkk',
'kkkkoooooookkkk',
'kkpkkooopookkek',
'kkikkkooookkkkk',
'ekkkkkkoookkpkk',
'eekkpkkkkkkkkkk',
'eeekkkkkpkkkkeek'.slice(0,15),
'eepekkkkkkkkeep',
'eeeekkkpkkkkkss',
'keeekkkkkkkkpss',
'kkeekkkkkkkkkss'];
/* kurumlar: ada → tür (o adanın yola bakan yüzü) */
export const KURUMLAR=[['hastane',9,3],['karakol',4,7],['karakol',11,10],['okul',2,5],['okul',12,6],['itfaiye',6,10],
 ['benzinlik',3,11],['benzinlik',10,1],['benzinlik',13,8],['cami',5,8],['cami',12,12],['market',7,2],['market',3,2],['market',9,9],['market',13,4],
 ['banka',7,6],['galeri',10,6],['tamirci',1,8],['tamirci',11,13],['belediye',8,7],['helikopter',6,3]];
const AD={hastane:'HASTANE',karakol:'POLİS',okul:'İLKOKUL',itfaiye:'İTFAİYE',market:'MARKET',banka:'BANKA',galeri:'OTO GALERİ',tamirci:'OTO TAMİR',belediye:'BELEDİYE',helikopter:'HELİPORT'};
export const KURUM_AD=AD;
const DUVAR=[[.62,.57,.48],[.66,.63,.56],[.56,.50,.42],[.60,.46,.36],[.64,.55,.42],[.52,.54,.55],[.68,.66,.62],[.58,.40,.32],[.55,.60,.57],[.67,.58,.46],[.50,.46,.43]],
 OFIS=[[.30,.32,.35],[.52,.52,.50],[.20,.22,.25],[.44,.40,.36],[.58,.58,.57],[.26,.30,.32]],ESKI=[[.70,.66,.58],[.66,.50,.38],[.62,.56,.40],[.50,.56,.58],[.70,.58,.50],[.60,.38,.30],[.72,.70,.66]],
 KIREMIT=[[.30,.115,.065],[.34,.14,.08],[.26,.10,.06],[.31,.15,.10]];
export function haritaYap(){const r=rng(4021),B=[],renk=[],kapi=[],kutu=[],park=[],kurum=[],sahaBen=[],bahce=[];let insaat=null;
 const ekle=(x,z,w,d,h,q,ek={})=>{const b={x,z,w,d,h,t:0,c:1,n:0,s:null,...ek};B.push(b);renk.push(q);if(!ek.hayalet)kutu.push({x:x-w/2,z:z-d/2,w,d,h});return b};
 const kapiKoy=(b,ry,tip,kr)=>{const e=(Math.abs(Math.sin(ry))>.5?b.w:b.d)/2+.9;kapi.push({x:b.x+Math.sin(ry)*e,z:b.z+Math.cos(ry)*e,ry,tip,kurum:kr||null,b})};
 const tur=(i,j)=>PLAN[j][i],K=new Map(KURUMLAR.map(k=>[k[1]*100+k[2],k[0]]));
 for(let i=0;i<GRID;i++)for(let j=0;j<GRID;j++){const q=BLOK(i,j),t=tur(i,j),ku=K.get(i*100+j),PAD=3.7;
  if(ku){kurumAda(ku,i,j,q);continue}
  if(t==='p'){park.push({i,j,x:(q.x0+q.x1)/2,z:(q.z0+q.z1)/2});continue}
  if(t==='s'){liman(i,j,q);continue}
  if(t==='i'){insaat={i,j,x:(q.x0+q.x1)/2,z:(q.z0+q.z1)/2};kutu.push({x:insaat.x-15,z:insaat.z-12,w:24,d:20,h:20});kutu.push({x:insaat.x+15,z:insaat.z+10,w:5,d:5,h:40});continue}
  cevre(i,j,q,t,PAD)}
 function boy(t,m){return t==='o'?Math.round((22+Math.pow(r(),1.6)*46)*m):t==='e'?6.2+Math.floor(r()*2.4)*3.05:9.7+Math.floor(Math.pow(r(),1.1)*6)*3.05}
 function renkSec(t){if(t==='o'){const d=OFIS[r()*OFIS.length|0];return{d,c:[.19,.185,.18],tip:r()<.72?1:0,kirma:false,b:d}}if(t==='e'){const d=ESKI[r()*ESKI.length|0].map(v=>v*(.9+r()*.15));return{d,c:KIREMIT[r()*4|0],tip:3,kirma:true,b:d}}const d=DUVAR[r()*DUVAR.length|0].map(v=>v*(.9+r()*.16)),k=r()<.22;return{d,c:k?KIREMIT[r()*4|0]:[.24+r()*.1,.225+r()*.08,.21+r()*.07],tip:0,kirma:k,b:r()<.5?d.map(v=>v*.92):[.62,.61,.58]}}
 // çevre yapılaşma: dört kenar boyunca bitişik/ayrık binalar, ortada avlu
 function cevre(i,j,q,t,PAD){const W=q.x1-q.x0,der=t==='o'?18:t==='e'?10.5:13,x0=q.x0+PAD,z0=q.z0+PAD,x1=q.x1-PAD,z1=q.z1-PAD,L=x1-x0;
  if(t==='o'&&r()<.45){/*tek kule + alçak taban*/const w=24+r()*9,d=22+r()*9,b=ekle((x0+x1)/2,(z0+z1)/2,w,d,boy(t,1.25),renkSec(t));kapiKoy(b,[0,PI/2,PI,-PI/2][r()*4|0],'daire');bahce.push({x:(x0+x1)/2,z:(z0+z1)/2,w:L,d:L,yes:.35});return}
  const ek=(kx,kz,uz,yat)=>{let u=0;const n=t==='o'?1+(r()*1.6|0):t==='e'?3+(r()*1.5|0):2+(r()*1.7|0),wL=[...Array(n)].map(()=>.75+r()*.5),s=wL.reduce((a,b)=>a+b,0);for(let k=0;k<n;k++){const g=wL[k]/s*uz,ara=t==='e'?.5+r()*2:r()<.4?0:1.2+r()*2.6,w=g-ara,dd=der*(.86+r()*.2);if(w<6){u+=g;continue}if(r()<(t==='e'?.12:.06)){u+=g;continue}const o=u+g/2;u+=g;const h=boy(t,1);let b,ry;if(yat===0){b=ekle(kx+o,kz+dd/2,w,dd,h,renkSec(t));ry=PI}else if(yat===2){b=ekle(kx+o,kz-dd/2,w,dd,h,renkSec(t));ry=0}else if(yat===1){b=ekle(kx-dd/2,kz+o,dd,w,h,renkSec(t));ry=PI/2}else{b=ekle(kx+dd/2,kz+o,dd,w,h,renkSec(t));ry=-PI/2}kapiKoy(b,ry,r()<.3?'dukkan':'daire')}};
  ek(x0,z0,L,0);ek(x0,z1,L,2);const ic=der*1.06+1.5;ek(x1,z0+ic,L-2*ic,1);ek(x0,z0+ic,L-2*ic,3);bahce.push({x:(x0+x1)/2,z:(z0+z1)/2,w:L-2*ic,d:L-2*ic,yes:t==='o'?.1:.8})}
 function kurumAda(ku,i,j,q){const cx=(q.x0+q.x1)/2,cz=(q.z0+q.z1)/2,on=q.z1-3.7;let b;const S=(d,c,tip,kirma=false)=>({d,c:c||[.3,.29,.28],tip,kirma,b:d});const k={ku,i,j,x:cx,z:cz};
  if(ku==='hastane'){b=ekle(cx,cz-7,40,20,20.4,S([.70,.72,.72],0,1));ekle(cx-14,cz+9,12,12,7.2,S([.60,.64,.66],0,1));kapiKoy(b,0,'kurum',ku)}
  else if(ku==='karakol'){b=ekle(cx,cz-6,30,18,13.2,S([.50,.56,.64],0,0));kapiKoy(b,0,'kurum',ku)}
  else if(ku==='okul'){b=ekle(cx,cz-13,40,14,13.2,S([.68,.52,.36],KIREMIT[0],0,true));kapiKoy(b,0,'kurum',ku)}
  else if(ku==='itfaiye'){b=ekle(cx,cz-8,34,18,9.7,S([.46,.13,.10],0,1));ekle(cx-14,cz-22,6,6,19,S([.50,.16,.12],0,0));kapiKoy(b,0,'kurum',ku)}
  else if(ku==='benzinlik'){b=ekle(cx,cz-15,18,9,4.4,S([.66,.66,.64],0,1));kapiKoy(b,0,'dukkan',ku)}
  else if(ku==='cami'){b=ekle(cx,cz-4,20,20,8.5,S([.60,.57,.50],0,0),{hayalet:1,cami:1});kutu.push({x:cx-10,z:cz-14,w:20,d:20,h:12});kapiKoy({...b,w:20,d:20},0,'kurum',ku)}
  else if(ku==='market'){b=ekle(cx,cz-9,34,22,6.8,S([.62,.60,.56],0,1));kapiKoy(b,0,'dukkan',ku)}
  else if(ku==='banka'){b=ekle(cx,cz-5,28,24,30,S([.30,.31,.33],0,1));kapiKoy(b,0,'kurum',ku)}
  else if(ku==='galeri'){b=ekle(cx,cz-9,34,18,7.4,S([.22,.24,.27],0,1));kapiKoy(b,0,'kurum',ku)}
  else if(ku==='tamirci'){b=ekle(cx,cz-12,30,14,6.4,S([.42,.40,.36],0,1));kapiKoy(b,0,'kurum',ku)}
  else if(ku==='belediye'){b=ekle(cx,cz-7,36,18,17,S([.64,.58,.46],KIREMIT[1],0,true));kapiKoy(b,0,'kurum',ku)}
  else{b=ekle(cx-14,cz-15,14,9,4.6,S([.60,.62,.63],0,1));kapiKoy(b,0,'kurum',ku)}
  k.b=b;kurum.push(k);if(ku!=='cami'&&ku!=='benzinlik'&&ku!=='helikopter')bahce.push({x:cx,z:cz-20,w:40,d:7,yes:1});sahaBen.push({x:cx,z:cz+12,w:44,d:24})}
 function liman(i,j,q){if(i===13){const h=9.5,b=ekle((q.x0+q.x1)/2,(q.z0+q.z1)/2,38,34,h,{d:[.46,.50,.52],c:[.36,.36,.35],tip:1,kirma:false,b:[.5,.5,.5]},{hangar:1});kapiKoy(b,PI/2,'kurum','depo')}sahaBen.push({x:(q.x0+q.x1)/2,z:(q.z0+q.z1)/2,w:49,d:49})}
 // yollar
 const yol=[];for(let i=0;i<=SEA_I;i++)yol.push({P:[[i*CELL,Z0+15],[i*CELL,WORLD+8]],g:ROAD,yat:0,i});for(let j=0;j<=GRID;j++)yol.push({P:[[X0+15,j*CELL],[KIYI-7.5,j*CELL]],g:ROAD,yat:1,i:j});
 const yedi=yol.map(y=>({...y,P:(([a,b])=>{const o=[],n=Math.round(Math.hypot(b[0]-a[0],b[1]-a[1])/8);for(let k=0;k<=n;k++)o.push([a[0]+(b[0]-a[0])*k/n,a[1]+(b[1]-a[1])*k/n]);return o})(y.P)}));
 // alanlar
 const S=new Float32Array(N*N),D2=new Float32Array(N*N).fill(60),Y=new Float32Array(N*N),Kk=new Float32Array(N*N*3),Yu=new Float32Array(N*N),dolu=new Uint8Array(N*N).fill(1),R=4.5;
 for(let b=0;b<N;b++)for(let a=0;a<N;a++){const x=X0+a+.5,z=Z0+b+.5,k=b*N+a,i=Math.floor(x/CELL),j=Math.floor(z/CELL);const lx=x-(i+.5)*CELL,lz=z-(j+.5)*CELL,H=(CELL-ROAD)/2;let qx=Math.abs(lx)-(H-R),qz=Math.abs(lz)-(H-R);
  if(x>KIYI-9)qx=(lx>0?-1:1)*20>0&&x>KIYI?-20:qx;if(x>KIYI){S[k]=Math.min(x-KIYI,30);}else S[k]=-(Math.hypot(Math.max(qx,0),Math.max(qz,0))+Math.min(Math.max(qx,qz),0)-R);
  Y[k]=0;Kk.set([.20,.195,.185],k*3)}
 const boya=(x,z,w,d,f)=>{for(let b=Math.max(0,z-d/2-Z0|0);b<Math.min(N,z+d/2-Z0);b++)for(let a=Math.max(0,x-w/2-X0|0);a<Math.min(N,x+w/2-X0);a++)f(b*N+a,X0+a+.5,Z0+b+.5)};
 for(const p of park)boya(p.x,p.z,43,43,(k,x,z)=>{/*yürüyüş yolları ve ortada meydan*/const u=x-p.x,v=z-p.z,d=Math.hypot(u,v),yl=Math.min(Math.abs(u-v)*.707,Math.abs(u+v)*.707);Y[k]=d<7.5||yl<1.6?0:1;Kk.set(Y[k]?[.075,.10,.035]:[.24,.215,.18],k*3)});
 for(const g of bahce)if(g.w>2)boya(g.x,g.z,g.w,g.d,(k,x,z)=>{Y[k]=g.yes*(.7+.6*Math.abs(Math.sin(x*.35+z*.21)));if(Y[k]>.5)Kk.set([.08,.095,.04],k*3)});
 for(const b of B)boya(b.x,b.z,b.w,b.d,k=>{Yu[k]=Math.max(Yu[k],b.h)});
 const seg=(x,z,y)=>y.yat?Math.max(Math.abs(z-y.i*CELL),0):Math.abs(x-y.i*CELL);
 const h={B,yol:yedi,S,D2,Y,Yu,K:Kk,dolu,gri:[1,1,1],al2:(a,b,c)=>[a,b,c],x0:X0,z0:Z0,mx:X0+N/2,mz:Z0+N/2,y:{yolYon:0},seg,kapi,kutu,park,kurum,bahce,tur,insaat,
  hu:(x,z)=>{const i=x-X0|0,j=z-Z0|0;return i<0||j<0||i>=N||j>=N?-1:j*N+i},
  sdf(X,Z){const a=X-X0-.5,b=Z-Z0-.5,i=Math.floor(a),j=Math.floor(b);if(i<0||j<0||i>=N-1||j>=N-1)return 60;const u=a-i,w=b-j,k=j*N+i,m=(p,q,t)=>p+(q-p)*t;return m(m(S[k],S[k+1],u),m(S[k+N],S[k+N+1],u),w)}};
 const iz=new Map();for(const b of kutu)for(let i=Math.floor(b.x/16);i<=Math.floor((b.x+b.w)/16);i++)for(let j=Math.floor(b.z/16);j<=Math.floor((b.z+b.d)/16);j++){const k=i*1000+j;(iz.get(k)||iz.set(k,[]).get(k)).push(b)}
 h.engel=(x,z,m=0)=>{for(let i=Math.floor((x-m)/16);i<=Math.floor((x+m)/16);i++)for(let j=Math.floor((z-m)/16);j<=Math.floor((z+m)/16);j++)for(const b of iz.get(i*1000+j)||[])if(x>b.x-m&&x<b.x+b.w+m&&z>b.z-m&&z<b.z+b.d+m)return b;return null};
 h.renk=renk;return h}

export const CADDE=['Batı Çevre Yolu','Zeytinlik Cad.','Değirmen Cad.','Mimoza Cad.','İstasyon Cad.','Pazar Cad.','Hükümet Cad.','Palmiye Bulvarı','Çınar Cad.','Terzi Sok.','Liman Cad.','Balıkçı Cad.','Fener Cad.','Yelken Cad.','Martı Cad.','Kordon Boyu'];
export const SOKAK=['Kuzey Çevre Yolu','Plaj Sok.','Kumsal Sok.','Begonvil Sok.','Hastane Cad.','Okul Sok.','Banka Sok.','Belediye Cad.','Cami Sok.','Marina Cad.','Kiremit Sok.','Çeşme Sok.','Taş Sok.','Tersane Cad.','Gümrük Cad.','Güney Çevre Yolu'];
export function mahalle(x,z){if(x>KIYI)return z<KUMSAL[1]?'Plaj':z<MARINA[1]+10?'Marina':'Liman';const i=Math.min(14,Math.max(0,x/CELL|0)),j=Math.min(14,Math.max(0,z/CELL|0));if(i>=13&&j>=12)return'Liman';if(i>=5&&i<=9&&j>=2&&j<=8)return'Merkez';if(j>=9&&i<=4)return'Eski Yalı';if(i>=12)return j<9?'Kordon':'Tersane';return j<5?'Kuzey Mahallesi':j>10?'Güney Mahallesi':'Bahçelievler'}
