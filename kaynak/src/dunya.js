// Şehrin görünen katmanı: gök, zemin, binalar, ağaçlar, kıyı ve görüntü hattı bir arada
import * as THREE from 'three';
import {zeminKur,kenarlar,bordur,cizgiler,binalar,parcalar,agacKur,agacDibi,direkler,sokakEk,cevreHarita,cimKur,secili,OR,KH,N,pbr,parsel} from './sehir.js';
import {haritaYap,CELL,ROAD,GRID,SEA_I,WORLD,KIYI} from './harita.js';
import {Gokyuzu} from './gokyuzu.js';
import {Deniz} from './deniz.js';
import {Hat} from './hat.js';
import {rng} from './sahne_ortak.js';
import {uzakKur} from './uzak.js';import {yapilar} from './yapi.js';
const V3=THREE.Vector3,PI=Math.PI;
export function bitkiYeri(h){const r=rng(91),ag=[],dir=[],palm=[],iz=new Map(),bos=(x,z,m)=>{const i=x/8|0,j=z/8|0,e=Math.ceil(m/8);for(let a=-e;a<=e;a++)for(let b=-e;b<=e;b++)for(const q of iz.get((i+a)*1000+j+b)||[])if((q[0]-x)**2+(q[1]-z)**2<m*m)return false;return true},koy=(x,z)=>{const k=(x/8|0)*1000+(z/8|0);(iz.get(k)||iz.set(k,[]).get(k)).push([x,z])},ton=()=>{const k=.75+r()*.4;return[k*(.92+r()*.2),k,k*(.85+r()*.2)]};
 const agac=(x,z,s=1)=>{ag.push({x,z,y:KH*.6,s:s*(.76+r()*.42),a:r()*6.28,t:r()<.7?0:1,r:ton()});koy(x,z)};
 /*direkler: kavşak köşeleri ve iki ara nokta, dönüşümlü*/
 const direk=(x,z,a)=>{if(h.sdf(x,z)<.5||h.engel(x,z,.6))return;dir.push({x,z,a,c:0,bas:[[x+Math.sin(a)*2,z+Math.cos(a)*2]]});koy(x,z)};
 for(let i=0;i<=SEA_I;i++)for(let j=0;j<GRID;j++)for(const[k,t]of[[0,13],[1,32],[2,51]]){const y=(i+j+k)%2?1:-1;direk(i*CELL+y*(ROAD/2+.7),j*CELL+t,y>0?-PI/2:PI/2)}
 for(let j=0;j<=GRID;j++)for(let i=0;i<SEA_I;i++)for(const[k,t]of[[0,13],[1,32],[2,51]]){const y=(i+j+k)%2?1:-1;direk(i*CELL+t,j*CELL+y*(ROAD/2+.7),y>0?PI:0)}
 const sira=(x,z,ku)=>{if(h.sdf(x,z)<.8||h.engel(x,z,1.7)||!bos(x,z,4.2)||ku||r()<.12)return;agac(x,z,.92)};
 for(let i=0;i<=SEA_I;i++)for(let j=0;j<GRID;j++){const pl=i===SEA_I||i===7;for(let t=11.5;t<54;t+=pl?8.4:9.8+r()*1.2)for(const y of[-1,1]){const x=i*CELL+y*(ROAD/2+1.25),z=j*CELL+t;if(pl){if(i===SEA_I&&y>0){palm.push({x:x+1.2,z,s:.85+r()*.3,a:r()*6.28});koy(x,z)}else if(!h.engel(x,z,1.2)&&h.sdf(x,z)>.8){palm.push({x,z,s:.8+r()*.3,a:r()*6.28});koy(x,z)}}else if((i*7+j*3+y)%5)sira(x,z)}}
 for(let j=0;j<=GRID;j++)for(let i=0;i<SEA_I;i++)if((i*3+j*5)%4)for(let t=11.5;t<54;t+=10+r()*1.4)for(const y of[-1,1])sira(i*CELL+t,j*CELL+y*(ROAD/2+1.25));
 for(const p of h.park)for(let q=0;q<26;q++){const x=p.x+(r()-.5)*40,z=p.z+(r()-.5)*40,k=h.hu(x,z);if(h.Y[k]<.6||h.sdf(x,z)<4||!bos(x,z,5.4))continue;agac(x,z,1.05+r()*.35)}
 for(const b of h.bahce)for(let q=0;q<Math.round(b.w*b.d/85);q++){const x=b.x+(r()-.5)*(b.w-3),z=b.z+(r()-.5)*(b.d-3);if(h.Y[h.hu(x,z)]<.45||h.engel(x,z,2.4)||!bos(x,z,4.6))continue;agac(x,z,.85+r()*.3)}
 return{ag,dir,palm}}
export class Dunya{
 static async kur(R,{is=()=>{},golge=2048}={}){const d=new Dunya();d.R=R;const S=d.S=new THREE.Scene();secili.sil();is('gökyüzü',.05);d.gok=await Gokyuzu.kur(R,S);d.gok.gunes.shadow.mapSize.set(golge,golge);d.gok.gunes.shadow.bias=-.0002;d.gok.gunes.shadow.normalBias=.035;d.gok.gunes.shadow.radius=2.2;
  is('yerleşim',.12);const h=d.h=haritaYap();is('yollar',.18);const zem=d.zem=await zeminKur(S,h);bordur(S,h,kenarlar(h),zem);cizgiler(S,h,zem);
  is('binalar',.35);const gor=h.B.map((b,i)=>[b,h.renk[i]]).filter(([b])=>!b.cami),hb={...h,B:gor.map(a=>a[0])};const bn=await binalar(S,hb,gor.map(a=>a[1]));d.bn=bn;parcalar(S,bn,zem);
  is('kıyı',.5);d.deniz=await Deniz.kur(S);await uzakKur(S,h,zem);d.yapi=await yapilar(S,h);
  is('ağaçlar',.58);const by=d.by=bitkiYeri(h);d.agac=await agacKur(R,S,by.ag);agacDibi(S,by.ag,h);h.dkl=[...by.ag,...by.dir];direkler(S,by.dir,0);await sokakEk(S,h,hb.B,zem,0);const ce=cevreHarita(h,by.ag,by.dir,h.dukkan);OR.ceT.value=ce.ce;OR.yuT.value=ce.yu;OR.mrk.value.set(h.mx,h.mz,N,0);
  is('çimen',.7);d.cim=await cimKur(S,h);d.gok.ayarla(12,0,true);return d}
 hatKur(cam){this.H=new Hat(this.R,this.S,cam);this.H.ayar.sisU=1;return this.H}
 saat(s,y,z){this.gok.ayarla(s,y,z);const l=this.gok.lamba;if(l!==this._l){this._l=l;this.S.traverse(o=>{if(o.name==='GezLamba')o.material.emissiveIntensity=l?26:0})}
  const H=this.H;if(H){const a=this.gok.ay,o=H.ayar;Object.assign(o,{poz:a.poz,sis:a.sis,ykS:a.ykS,doy:a.doy,kon:a.kon,gT:this.gok.sT.texture,bloom:.04+.045*this.gok.gec});o.gy.copy(this.gok.yon);o.gr.copy(this.gok.gE).multiplyScalar(.10)}}
 kare(dt,cam,ek={}){OR.zmn.value+=dt;const p=cam.getWorldPosition(this._p||=new V3()),f=cam.getWorldDirection(this._f||=new V3());f.y=0;f.normalize();this.cim.guncel(p);secili.guncel(p);this.agac.guncel(p,ek.agacR||56);this.gok.golge(p,f,ek.golgeR||50);OR.gzR.value=ek.golgeR||50;this.deniz.kare(p,ek.tekneler)}
}
