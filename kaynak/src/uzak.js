// Ufuk: çevre mahalleler ve tepeler
import * as THREE from 'three';
import {pbr,binalar,parcalar} from './sehir.js';
import {KIYI,WORLD} from './harita.js';
import {rng,fbm} from './sahne_ortak.js';
const cl=(x,a=0,b=1)=>Math.min(b,Math.max(a,x)),ss=(a,b,x)=>{const t=cl((x-a)/(b-a));return t*t*(3-2*t)};
export function tepeY(x,z){const dx=Math.max(-x-60,0),dz=Math.max(-z-60,z-WORLD-60,0),u=Math.hypot(dx,dz),d=ss(120,1500,u);if(d<=0)return 0;const kiyi=ss(KIYI+40,KIYI-420,x+fbm(z*.0021,3)*160);const n=fbm(x*.00115+3,z*.00115-7,5);return d*kiyi*Math.max(0,(.42+n*1.25)*330+fbm(x*.008,z*.008,3)*22)}
export async function uzakKur(G,h,zem){const r=rng(5),ek=[],er=[],D=[[.60,.56,.49],[.64,.60,.54],[.56,.50,.43],[.52,.50,.47],[.62,.54,.44]],K=[[.30,.115,.065],[.26,.10,.06],[.25,.24,.22]];
 for(let i=-14;i<16;i++)for(let j=-14;j<30;j++){const x=(i+.5)*56-60+(i>=0?0:0),z=(j+.5)*56-300+560*0;const X=x,Z=z;if(X>-14&&Z>-14&&Z<WORLD+14)continue;if(X>KIYI-40)continue;const u=Math.max(-X,-Z,Z-WORLD);if(r()>.86-u*.0007)continue;for(let q=0;q<4;q++){if(r()<.2)continue;const w=11+r()*9,d=10+r()*7,px=X+(q&1?13:-13)+r()*4,pz=Z+(q>>1?13:-13)+r()*4,y=tepeY(px,pz);if(y>60||px>KIYI-20||(px>-16&&pz>-16&&pz<WORLD+16))continue;const ki=r()<.55,hh=ki?6.2+(r()*3|0)*3.05:9.7+(r()*5|0)*3.05;const b={x:px,z:pz,w,d,h:hh+y,t:r()<.5?0:.12*(r()-.5)};b.c=Math.cos(b.t);b.n=Math.sin(b.t);b.dy=y;ek.push(b);er.push({d:D[r()*D.length|0].map(v=>v*(.88+r()*.2)),c:ki?K[r()*2|0]:K[2],tip:ki?3:0,kirma:ki,b:[.6,.6,.58]})}}
 if(typeof window!=='undefined')window.UZAK=ek.map((b,i)=>({x:b.x,z:b.z,w:b.w,d:b.d,h:b.h,d_:er[i].d,c_:er[i].c,b_:er[i].b,tip:er[i].tip,kirma:er[i].kirma,uzak:1}));
 const b2=await binalar(G,{B:ek},er,0);parcalar(G,b2,zem);
 // tepeler
 const n=150,P=[],I=[],R=5200;for(let j=0;j<=n;j++)for(let i=0;i<=n;i++){const f=t=>{const a=t*2-1;return Math.sign(a)*Math.pow(Math.abs(a),1.5)*R};const x=480+f(i/n),z=480+f(j/n);P.push(x,tepeY(x,z)-(tepeY(x,z)<1?3:0),z)}for(let j=0;j<n;j++)for(let i=0;i<n;i++){const a=j*(n+1)+i;if(Math.max(P[a*3+1],P[a*3+4],P[(a+n+1)*3+1],P[(a+n+2)*3+1])<-1)continue;I.push(a,a+n+1,a+1,a+1,a+n+1,a+n+2)}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setIndex(I);g.computeVertexNormals();
 const m=pbr(new THREE.MeshStandardMaterial({color:'#fff',roughness:1}),{ad:'tepe',renk:`{vec3 n_=normalize(cross(dFdx(vW),dFdy(vW)));float a=fb(vW.xz*.004),b=fb(vW.xz*.021+3.),c=fb(vW.xz*.09);float or_=smoothstep(.38,.56,a*.55+b*.45);vec3 or2=mix(vec3(.030,.044,.018),vec3(.062,.078,.030),c);vec3 ot=mix(vec3(.17,.145,.075),vec3(.115,.115,.05),b);vec3 ky=vec3(.24,.21,.175)*(.7+.6*c);diffuseColor.rgb=mix(ot,or2,or_*.92);diffuseColor.rgb=mix(diffuseColor.rgb,ky,smoothstep(.80,.62,abs(n_.y))*.7);}`,normal:`{float e=2.2;vec2 q=vW.xz*.05;float h0=fb(q),hx=fb(q+vec2(.05*e,0.)),hz=fb(q+vec2(0.,.05*e));normal=normalize(normal+(viewMatrix*vec4(vec3(h0-hx,0.,h0-hz)*2.2,0.)).xyz);}`,yansi:'0.'});
 const o=new THREE.Mesh(g,m);o.name='Tepe';o.frustumCulled=false;o.receiveShadow=false;G.add(o)}
