// Gökyüzü: dört gerçek HDRI (gündüz, akşam, gece, kapalı) saate ve havaya göre karışır; güneş yürür, görüntü aydınlatması gökle birlikte yenilenir.
import * as THREE from 'three';
import {OR} from './sehir.js';
const V3=THREE.Vector3,PI=Math.PI,cl=(x,a=0,b=1)=>Math.min(b,Math.max(a,x)),mix=(a,b,t)=>a+(b-a)*t,ss=(a,b,x)=>{const t=cl((x-a)/(b-a));return t*t*(3-2*t)};
export const kok=()=>window.SAHNE_KOK||'varlik/';
const AD=['gun','aksam','gece','kapali'];
const HAVA={gun:{poz:1.42,sis:.00036,ykS:170,doy:1.30,kon:1.34,lam:0,g:1.45,ge:0},aksam:{poz:1.35,sis:.00048,ykS:110,doy:1.34,kon:1.38,lam:.75,g:.62,ge:.75},gece:{poz:2.9,sis:.0007,ykS:110,doy:1.16,kon:1.26,lam:1.55,g:.12,ge:1},kapali:{poz:1.1,sis:.0011,ykS:150,doy:1.12,kon:1.30,lam:0,g:1,ge:0}};
const FULL='varying vec2 U;void main(){U=uv;gl_Position=vec4(position.xy,0.,1.);}';
const KAR=`precision highp float;varying vec2 U;uniform sampler2D a,b,c;uniform vec4 w;uniform vec4 don;
vec3 al(sampler2D t,float d){return textureLod(t,vec2(U.x-d,U.y),0.).rgb;}
void main(){gl_FragColor=vec4(al(a,don.x)*w.x+al(b,don.y)*w.y+al(c,don.z)*w.z,1.);}`;
const KUBE=`precision highp float;varying vec3 v;uniform sampler2D a,b,c;uniform vec4 w,don,egr;uniform vec3 n;uniform vec3 g,gr,ay;uniform sampler2D gT;uniform float yld,pus,zmn;
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
vec3 oku(sampler2D t,vec3 d,float dn,float k,float s){float el=asin(clamp(d.y,0.,1.))/1.5707963;el=pow(el,k);vec2 e=vec2(fract(atan(d.z,d.x)*.15915494+.5-dn),(.5-el*.5)/.53);e.y=min(e.y,.94);vec2 dx=dFdx(e),dy=dFdy(e);if(abs(dx.x)>.5)dx.x-=sign(dx.x);if(abs(dy.x)>.5)dy.x-=sign(dy.x);vec3 q=textureGrad(t,e,dx,dy).rgb*2.+textureGrad(t,e+vec2(.0009,0.),dx,dy).rgb+textureGrad(t,e-vec2(.0009,0.),dx,dy).rgb+textureGrad(t,e+vec2(0.,.0026),dx,dy).rgb+textureGrad(t,e-vec2(0.,.0026),dx,dy).rgb;float z=fract(52.98*fract(dot(gl_FragCoord.xy+5.588*mod(floor(zmn*60.),64.),vec2(.0671,.00584))))-.5;return(exp2(q/6.*7.5925+z*.03)-1.)/8.*s;}
void main(){vec3 d=normalize(v);vec3 c0=vec3(0.);
 if(w.x>.001)c0+=oku(a,d,don.x,egr.x,n.x)*w.x;if(w.y>.001)c0+=oku(b,d,don.y,egr.y,n.y)*w.y;if(w.z>.001)c0+=oku(c,d,don.z,egr.z,n.z)*w.z;
 float s=dot(d,g);
 if(yld>.01){vec3 A_=abs(d);vec3 q_=A_.y>max(A_.x,A_.z)?vec3(d.xz/A_.y,0.):A_.x>A_.z?vec3(d.zy/A_.x,d.x>0.?3.:5.):vec3(d.xy/A_.z,d.z>0.?7.:11.);float px_=max(fwidth(d.x)+fwidth(d.y)+fwidth(d.z),1e-4)*.5;vec2 hc=floor(q_.xy*62.)+q_.z*131.;vec3 h_=fract(sin(vec3(dot(hc,vec2(12.98,78.23)),dot(hc,vec2(39.34,11.13)),dot(hc,vec2(73.15,52.23))))*43758.5453);vec2 f_=(fract(q_.xy*62.)-(.2+.6*h_.xy))/62.;float w_=max(px_*.62,.0004);c0+=mix(vec3(.75,.85,1.),vec3(1.,.88,.72),h_.x)*pow(h_.z,14.)*.13*exp(-dot(f_,f_)/(w_*w_))*smoothstep(.06,.5,d.y)*yld;
  float ac=acos(clamp(dot(d,ay),-1.,1.));c0+=vec3(.55,.62,.75)*.020*(exp(-ac*26.)*.55+exp(-ac*7.)*.10)*yld;vec3 r1=normalize(cross(ay,vec3(0.,1.,0.)));vec2 mp=vec2(dot(d,r1),dot(d,cross(r1,ay)))*170.;float kt=.62+.38*smoothstep(.2,.8,h1(floor(mp*1.5))*.35+.5+.3*sin(mp.x*4.+sin(mp.y*5.)));c0=mix(c0,vec3(1.,.96,.88)*.7*kt,(1.-smoothstep(.0068,.0074,ac))*yld);}
 c0+=gr*(smoothstep(.99995,.99999,s)+.0016*pow(max(s,0.),900.)+.00012*pow(max(s,0.),40.));
 vec3 S=texture2D(gT,vec2(atan(d.z,d.x)*.15915494+.5,.5+max(d.y,.012)*.32+.02)).rgb;c0=mix(c0,S,pus*exp(-max(d.y,0.)*13.)+(1.-pus)*exp(-max(d.y,0.)*70.));gl_FragColor=vec4(c0,0.);}`;
export class Gokyuzu{
 static async kur(R,S){const g=new Gokyuzu();Object.assign(g,{R,S,D:{},son:-1,rt:null});const J=await(await fetch(kok()+'gok/gok.json')).json();
  await Promise.all(AD.map(async ad=>{const j=J[ad],k=HAVA[ad],b=new Uint16Array(await(await fetch(kok()+'gok/'+ad+'.bin')).arrayBuffer()),W=256,H=128,HD=THREE.DataUtils.fromHalfFloat,HF=THREE.DataUtils.toHalfFloat,d=new Uint16Array(W*H*4),kk=ad==='gece'?.12:ad==='aksam'?.62:1;
   const gE=new V3(...j.gunesE).multiplyScalar(k.g),sE=new V3(...j.gokE).multiplyScalar(kk),yon=new V3(...j.yon).normalize(),zem=[0,1,2].map(i=>(sE.getComponent(i)+gE.getComponent(i)*Math.max(0,yon.y))/PI*[.165,.155,.145][i]);
   for(let y=0;y<H;y++)for(let x=0;x<W;x++){const i=y*W+x,o=(H-1-y)*W+x,a=(.5-(y+.5)/H)*PI;for(let c=0;c<3;c++){let v=HD(b[i*3+c])*kk;if(a<0)v=mix(HD(b[((H/2-2)*W+x)*3+c])*kk*.75,zem[c],ss(0,-.22,a));d[o*4+c]=HF(Math.min(v,900))}d[o*4+3]=HF(1)}
   const t=this._t(d,W,H);
   const w=32,h=16,q=new Uint16Array(w*h*4);for(let y=0;y<h;y++)for(let x=0;x<w;x++){const s=[0,0,0];let n=0;for(let j2=-1;j2<9;j2++)for(let i2=-12;i2<20;i2++){const yy=Math.min(H/2-2,Math.max(0,(h-1-y)*8+j2)),xx=((x*8+i2)%W+W)%W;for(let c=0;c<3;c++)s[c]+=Math.min(HD(b[(yy*W+xx)*3+c]),6)*kk;n++}for(let c=0;c<3;c++)q[(y*w+x)*4+c]=HF(s[c]/n+(ad==='gece'?[.050,.036,.026][c]*Math.exp(-Math.max(0,y-8)*.55):0));q[(y*w+x)*4+3]=HF(1)}
   const gT=this._t(q,w,h),im=await createImageBitmap(await(await fetch(kok()+'gok/'+ad+'.webp')).blob(),{colorSpaceConversion:'none'}),bg=new THREE.Texture(im);bg.flipY=false;bg.wrapS=THREE.RepeatWrapping;bg.generateMipmaps=true;bg.minFilter=THREE.LinearMipmapLinearFilter;bg.needsUpdate=true;
   g.D[ad]={t,gT,bg,yon,az:Math.atan2(yon.z,yon.x)/(2*PI),el:Math.asin(yon.y)/(PI/2),gE,sE,n:j.olcu*kk*(ad==='gece'?.42:1),k}}));
  const D=g.D;D.aksam.gE.set(2.6,1.35,.62);D.aksam.yon.y=.211;const U=g.U={a:{value:null},b:{value:null},c:{value:null},w:{value:new THREE.Vector4()},don:{value:new THREE.Vector4()},egr:{value:new THREE.Vector4(1,1,1,1)},n:{value:new V3()},g:{value:new V3()},gr:{value:new V3()},ay:{value:new V3(.45,.52,-.72).normalize()},gT:{value:null},yld:{value:0},pus:{value:.3},zmn:OR.zmn};
  g.kub=new THREE.Mesh(new THREE.SphereGeometry(1,48,24),new THREE.ShaderMaterial({side:THREE.BackSide,depthWrite:false,uniforms:U,vertexShader:'varying vec3 v;void main(){v=position;vec4 p=projectionMatrix*vec4(mat3(modelViewMatrix)*position,1.);gl_Position=vec4(p.xy,p.w*.9999999,p.w);}',fragmentShader:KUBE,toneMapped:false}));g.kub.frustumCulled=false;g.kub.renderOrder=-100;S.add(g.kub);
  g.km=new THREE.ShaderMaterial({vertexShader:FULL,fragmentShader:KAR,uniforms:{a:{value:null},b:{value:null},c:{value:null},w:{value:new THREE.Vector4()},don:{value:new THREE.Vector4()}},depthTest:false,depthWrite:false,toneMapped:false});g.q=new THREE.Mesh(new THREE.PlaneGeometry(2,2),g.km);g.q.frustumCulled=false;g.sc=new THREE.Scene();g.sc.add(g.q);g.oc=new THREE.Camera();
  const rt=(w,h)=>{const t=new THREE.WebGLRenderTarget(w,h,{type:THREE.HalfFloatType,depthBuffer:false,wrapS:THREE.RepeatWrapping});t.texture.colorSpace=THREE.LinearSRGBColorSpace;return t};g.eT=rt(256,128);g.eT.texture.mapping=THREE.EquirectangularReflectionMapping;g.sT=rt(32,16);U.gT.value=g.sT.texture;g.pm=new THREE.PMREMGenerator(R);
  const gu=g.gunes=new THREE.DirectionalLight('#fff',1);gu.castShadow=true;S.add(gu,gu.target);g.yon=new V3(0,1,0);g.gE=new V3();g.ay={poz:1,sis:.0004,ykS:150,doy:1.2,kon:1.2};return g}
 static _t(d,w,h){const t=new THREE.DataTexture(d,w,h,THREE.RGBAFormat,THREE.HalfFloatType);t.minFilter=t.magFilter=THREE.LinearFilter;t.wrapS=THREE.RepeatWrapping;t.colorSpace=THREE.LinearSRGBColorSpace;t.needsUpdate=true;return t}
 /* saat 0–24, yag 0–1 (kapalılık). Dönüş: gökteki değişime göre ışık ve hava */
 ayarla(saat,yag,zorla){const f=saat,k=f<4.3||f>=20.9?[2,2,0]:f<5.7?[2,1,ss(4.3,5.7,f)]:f<6.3?[1,1,0]:f<7.8?[1,0,ss(6.3,7.8,f)]:f<17.3?[0,0,0]:f<18.9?[0,1,ss(17.3,18.9,f)]:f<19.4?[1,1,0]:[1,2,ss(19.4,20.9,f)];
  const A=this.D[AD[k[0]]],B=this.D[AD[k[1]]],C=this.D.kapali,t=k[2],lerpK=n=>mix(A.k[n],B.k[n],t),gec=lerpK('ge');
  /* güneş yolu: denizden doğar, karada batar */const el=Math.sin(cl((f-5.6)/(19.2-5.6))*PI)*56*PI/180,az=mix(-.35,-PI+.35,cl((f-5.6)/13.6));const gunduz=f>5.6&&f<19.2,gY=new V3(Math.cos(el)*Math.cos(az),Math.sin(el),-Math.cos(el)*Math.sin(az));
  const isikEl=Math.max(el,13*PI/180);const iy=new V3(Math.cos(isikEl)*Math.cos(az),Math.sin(isikEl),-Math.cos(isikEl)*Math.sin(az)),azU=Math.atan2(gY.z,gY.x)/(2*PI);const don=X=>X===this.D.gece?.0+f*.006:azU-X.az+(X===C?f*.01:0),egr=X=>X===this.D.gece||X===C?1:cl(Math.log(X.el)/Math.log(cl(el/(PI/2),.04,.95)),.45,1.7);
  const ck=mix(1,.16,ss(.1,.75,gec))*mix(1,.10,ss(.7,1,gec)),wc=yag*.94,U=this.U,w=new THREE.Vector4((1-t)*(1-wc),t*(1-wc),wc*ck,0);
  U.a.value=A.bg;U.b.value=B.bg;U.c.value=C.bg;U.w.value.copy(w);U.don.value.set(don(A),don(B),don(C),0);U.egr.value.set(egr(A),egr(B),1,1);U.n.value.set(A.n,B.n,C.n);U.yld.value=ss(.8,1,gec)*(1-yag);U.pus.value=mix(.26,.45,yag);
  const gE=A.gE.clone().lerp(B.gE,t);const ufk=gunduz?ss(0,.10,Math.sin(el)):0,ay=ss(.93,1,gec);
  if(ay>0){gE.copy(this.D.gece.gE).multiplyScalar(ay);this.yon.copy(U.ay.value)}else{gE.multiplyScalar(ufk);this.yon.copy(iy);if(el<.35){const s=1-el/.35;gE.multiply(new V3(1,mix(1,.72,s),mix(1,.46,s)))}}gE.multiplyScalar(1-.93*yag);this.gE.copy(gE);
  U.g.value.copy(gY);U.gr.value.copy(gE).multiplyScalar(gunduz&&ay<=0?mix(260,120,gec)*(1-yag):0);
  const I=Math.max(gE.x,gE.y,gE.z),gu=this.gunes;gu.color.setRGB(...(I>1e-4?gE.toArray().map(v=>v/I):[1,1,1]));gu.intensity=I;gu.castShadow=this.golgeAc!==false&&I>.012;
  OR.gyn.value.copy(I>1e-3?this.yon:new V3(0,0,0));OR.gE.value.copy(gE);OR.gece.value=gec;OR.lamG.value=Math.max(lerpK('lam'),yag*.0);this.lamba=gec>.25;
  const y=this.ay;for(const n of['poz','sis','ykS','doy','kon'])y[n]=mix(lerpK(n),n==='poz'?lerpK(n)*1.06:n==='sis'?Math.max(C.k.sis,lerpK(n)*1.6):C.k[n],yag);this.gec=gec;this.yag=yag;
  const im=f*3+yag*6+(k[2]>0?f*18:0);if(zorla||Math.abs(im-this.son)>.12){this.son=im;this._ibl(A,B,C,w)}}
 _ibl(A,B,C,w){const R=this.R,u=this.km.uniforms,o=R.getRenderTarget(),tm=R.toneMapping,ac=R.autoClear;R.toneMapping=THREE.NoToneMapping;R.autoClear=true;u.w.value.copy(w);u.don.value.copy(this.U.don.value);for(const[n,h]of[['t',this.eT],['gT',this.sT]]){u.a.value=A[n];u.b.value=B[n];u.c.value=C[n];R.setRenderTarget(h);R.render(this.sc,this.oc)}R.setRenderTarget(o);const e=this.pm.fromEquirectangular(this.eT.texture,this.rt||undefined);this.rt=e;this.S.environment=e.texture;R.toneMapping=tm;R.autoClear=ac}
 /* gölge alanı kamerayı doku adımıyla izler: kenarlar yüzmez */
 golge(p,f,R=50){const g=this.gunes,c=p.clone().addScaledVector(f,R*.55);c.y=Math.min(p.y,20)*.3;const y=this.yon,q=2*R/g.shadow.mapSize.x,rt=new V3().crossVectors(new V3(0,1,0),y).normalize(),up=new V3().crossVectors(y,rt),a=Math.round(c.dot(rt)/q)*q,b=Math.round(c.dot(up)/q)*q,d=c.dot(y);c.copy(rt).multiplyScalar(a).addScaledVector(up,b).addScaledVector(y,d);g.target.position.copy(c);g.position.copy(c).addScaledVector(y,170);g.target.updateMatrixWorld();g.updateMatrixWorld();const k=g.shadow.camera;if(k.right!==R){k.left=k.bottom=-R;k.right=k.top=R;k.near=1;k.far=340;k.updateProjectionMatrix()}}
}
