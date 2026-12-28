// Şehir planını Godot için dışa aktarır
import {writeFileSync} from 'fs';import {haritaYap,CADDE,SOKAK,KURUM_AD} from './harita.js';
globalThis.window=globalThis;const h=haritaYap();const {bitkiYeri}=await import('./dunya.js');const by=bitkiYeri(h);const y=v=>typeof v==='number'?Math.round(v*1000)/1000:Array.isArray(v)?v.map(y):v&&typeof v==='object'?Object.fromEntries(Object.entries(v).filter(([k])=>k!=='b'||Array.isArray(v[k])).map(([k,a])=>[k,y(a)])):v;
const o={bina:h.B.map((b,i)=>y({x:b.x,z:b.z,w:b.w,d:b.d,h:b.h,cami:b.cami,hangar:b.hangar,d_:h.renk[i].d,c_:h.renk[i].c,b_:h.renk[i].b,tip:h.renk[i].tip,kirma:h.renk[i].kirma})).filter(b=>!b.cami),kapi:y(h.kapi),kutu:y(h.kutu),park:y(h.park),kurum:y(h.kurum.map(k=>({ku:k.ku,i:k.i,j:k.j,x:k.x,z:k.z,bx:k.b.x,bz:k.b.z,bw:k.b.w,bd:k.b.d,bh:k.b.h}))),bahce:y(h.bahce),insaat:y(h.insaat),agac:by.ag.map(a=>y([a.x,a.z,a.s,a.a,a.t,...a.r])),direk:by.dir.map(a=>y([a.x,a.z,a.a])),palm:by.palm.map(a=>y([a.x,a.z,a.s,a.a])),cadde:CADDE,sokak:SOKAK,kurumAd:KURUM_AD};
writeFileSync(process.argv[2],JSON.stringify(o));
/*zemin sınıfı: R yeşil, G yürüyüş taşı*/const N=1024,d=new Uint8Array(N*N*2);for(let i=0;i<N*N;i++){d[i*2]=Math.min(255,h.Y[i]*255);d[i*2+1]=h.S[i]>0?255:0}writeFileSync(process.argv[3],d);
console.log(o.bina.length,'bina',o.agac.length,'ağaç',o.kapi.length,'kapı',o.direk.length,'direk');
