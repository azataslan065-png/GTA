if(!window.THREE){ document.getElementById("load").textContent="three.js yüklenemedi"; return; }
/* Bir istisna olursa oyun "ŞEHİR KURULUYOR" ekranında askıda kalıyordu ve
   sebebi telefonda görünmüyordu. Artık hatayı ekrana yazıyor. */
function hataGoster(baslik,ayrinti){
  const el=document.getElementById("load");
  if(!el) return;
  el.classList.remove("hide");
  el.style.display="flex"; el.style.flexDirection="column"; el.style.padding="20px";
  el.style.fontSize="11px"; el.style.letterSpacing="0"; el.style.lineHeight="1.6";
  el.style.textAlign="left"; el.style.whiteSpace="pre-wrap"; el.style.color="#ff8a7a";
  el.style.overflow="auto";
  el.textContent="HATA — "+baslik+"\n\n"+(ayrinti||"");
}
addEventListener("error",e=>hataGoster(e.message||"bilinmeyen hata",
  (e.filename||"")+" satır "+(e.lineno||"?")+":"+(e.colno||"?")+
  (e.error&&e.error.stack?"\n\n"+e.error.stack.split("\n").slice(0,6).join("\n"):"")));
addEventListener("unhandledrejection",e=>hataGoster("işlenmemis promise",
  (e.reason&&(e.reason.stack||e.reason.message))||String(e.reason)));
/* aşamaları işaretle: nerede takıldığı hatasız durumda bile anlaşılsın */
let ASAMA="başlangıç";
const asama=a=>{ ASAMA=a;
  const el=document.getElementById("load");
  if(el&&!el.classList.contains("hide")) el.textContent="ŞEHİR KURULUYOR · "+a; };

/* ═════════════════ sabitler ═════════════════ */
const CELL=64, ROAD=15, GRID=16, LANE=3.8, WORLD=GRID*CELL, SEA_I=GRID-1;
const MOBILE=matchMedia("(pointer:coarse)").matches;
const rnd=(a,b)=>a+Math.random()*(b-a), ri=(a,b)=>Math.floor(rnd(a,b+1));
const pick=a=>a[Math.floor(Math.random()*a.length)];
const clamp=(v,a,b)=>v<a?a:v>b?b:v, lerp=(a,b,t)=>a+(b-a)*t;
const TAU=Math.PI*2, dist2=(ax,az,bx,bz)=>(ax-bx)*(ax-bx)+(az-bz)*(az-bz);
const TMP={x:0,z:0};   /* her karede yeni nesne üretmemek için ortak tampon */
/* rıhtım duvarının dış yüzü: bunun ötesi deniz */
const DENIZ_X=SEA_I*CELL+ROAD/2;
let yuzT=0, nefesUyari=false;   /* suda geçen süre ve nefes uyarısı */
const VERSION="2026-11-30-A";
let quality=MOBILE?"mid":"high";
/* budget = ekrana çizilecek azami piksel sayısı (projeksiyon/4K için kritik) */
const QSET={low:{px:1,shadow:false,rain:600,ped:12,dog:2,cat:2,bird:12,car:14,fog:1.35,budget:900000},
            mid:{px:1.5,shadow:true,rain:1200,ped:20,dog:3,cat:2,bird:18,car:22,fog:1.15,budget:1600000},
            high:{px:2,shadow:true,rain:2400,ped:34,dog:5,cat:3,bird:30,car:34,fog:1,budget:2600000}};
let Q=Object.assign({},QSET[quality]);   /* kopya: preset'i bozmasın */
let playerName="";

/* ═════════════════ kayıt ═════════════════ */
const store={
  async get(k){
    try{ if(window.storage){const r=await window.storage.get(k); if(r) return JSON.parse(r.value);} }catch(e){}
    try{ const s=localStorage.getItem(k); if(s) return JSON.parse(s); }catch(e){}
    return null; },
  async set(k,v){
    const s=JSON.stringify(v);
    try{ if(window.storage) await window.storage.set(k,s); }catch(e){}
    try{ localStorage.setItem(k,s); }catch(e){} },
  async del(k){
    try{ if(window.storage) await window.storage.delete(k); }catch(e){}
    try{ localStorage.removeItem(k); }catch(e){} }
};

/* ═════════════════ girdi ═════════════════ */
const ACTIONS=[
  ["fwd","İleri","KeyW",12],["back","Geri","KeyS",13],
  ["left","Sol","KeyA",14],["right","Sağ","KeyD",15],
  ["sprint","Koş / Gaz","ShiftLeft",7],["brake","Fren / geri vites","Space",6],
  ["hand","El freni / zıpla","ControlLeft",-1],
  ["use","Araca bin / in","KeyF",0],["horn","Korna","KeyE",1],
  ["job","İş al / bırak","KeyJ",4],["cam","Kamera modu","KeyV",5],
  ["cine","Sinematik bant","KeyC",3],["time","Zamanı hızlandır","KeyT",2],
  ["look","Kamerayı ortala","KeyR",10],["mute","Sesi kıs","KeyM",8],["menu","Menü","Escape",9],
  ["shot","Fotoğraf çek","KeyP",11],
];
const DEF={}; ACTIONS.forEach(a=>DEF[a[0]]={key:a[2],pad:a[3]});
let bind=JSON.parse(JSON.stringify(DEF));
const down={}, pressed={};
let listening=null, deadzone=.18, sens=1, invY=false, wantFS=true;

addEventListener("keydown",e=>{
  if(listening){ bind[listening].key=e.code; listening=null; drawBinds(); saveCfg(); e.preventDefault(); return; }
  if(!down[e.code]) pressed[e.code]=true;
  down[e.code]=true;
  if(["Space","ArrowUp","ArrowDown","ArrowLeft","ArrowRight","Tab"].includes(e.code))e.preventDefault();
});
addEventListener("keyup",e=>down[e.code]=false);
addEventListener("blur",()=>{for(const k in down)down[k]=false;});

let pad=null; const padPrev=[], padBtn={}, padAxes={mx:0,my:0,lx:0,ly:0};
const padDpad={u:false,d:false,l:false,r:false};
let padCal=[], padCalDone=false, padId="", padOn=false;
let axisMode="auto";                       /* auto | a23 | a34 | a25 */
const AXPAIR={a23:[2,3],a34:[3,4],a25:[2,5]};
let lookPair=[2,3], lookLocked=false; const axPeak=[], axMin=[];

addEventListener("gamepadconnected",e=>{ pad=e.gamepad.index; padId=e.gamepad.id||"";
  padCalDone=false; lookLocked=false; axPeak.length=0; axMin.length=0;
  feed("Oyun kolu bağlandı","kol"); });
addEventListener("gamepaddisconnected",()=>{ pad=null; padCalDone=false; padOn=false;
  document.getElementById("padstat").textContent="Kol bağlantısı kesildi."; });

function gp(){ if(!navigator.getGamepads) return null;
  let l; try{ l=navigator.getGamepads(); }catch(e){ return null; }
  if(!l) return null;
  if(pad!==null&&l[pad]&&l[pad].connected) return l[pad];
  for(let i=0;i<l.length;i++) if(l[i]&&l[i].connected){
    pad=i; padId=l[i].id||""; padCalDone=false; return l[i]; }
  return null; }

/* çubuk merkezini yakala: ucuz kollardaki sürüklenmeyi (drift) siler */
function calibratePad(){ const g=gp(); if(!g) return false;
  padCal=[]; for(let i=0;i<g.axes.length;i++) padCal[i]=g.axes[i]||0;
  padCalDone=true; return true; }

const rawAxis=(g,i)=>{ if(i==null||g.axes[i]===undefined) return 0;
  return clamp((g.axes[i]||0)-(padCal[i]||0),-1,1); };

/* dairesel ölü bölge + yumuşak tepki eğrisi — köşegen ve titreme sorunlarını çözer */
const STK1={x:0,y:0}, STK2={x:0,y:0};
function stick(x,y,out){
  const m=Math.hypot(x,y);
  if(m<=deadzone){ out.x=0; out.y=0; return out; }
  const n=Math.min(1,(m-deadzone)/Math.max(.15,1-deadzone-.03));
  const c=n*n*.62+n*.38;
  out.x=x/m*c; out.y=y/m*c; return out;
}
function readDpad(g){
  padDpad.u=padDpad.d=padDpad.l=padDpad.r=false;
  const NM=["u","d","l","r"];
  for(let k=0;k<4;k++){ const b=g.buttons[12+k];
    if(b&&(b.pressed||b.value>.5)) padDpad[NM[k]]=true; }
  const a=g.axes;
  /* Bluetooth/Android kollarının çoğu D-pad'i buton değil "şapka ekseni" olarak bildirir */
  if(g.mapping!=="standard"&&a.length>9){
    const h=a[9];
    if(h>=-1.05&&h<=1.05&&Math.abs(h)>.02){
      const seg=((Math.round((h+1)*3.5)%8)+8)%8;
      const MAP=[["u"],["u","r"],["r"],["d","r"],["d"],["d","l"],["l"],["u","l"]];
      (MAP[seg]||[]).forEach(k=>padDpad[k]=true);
    }
    if(a.length>=8){
      const h6=rawAxis(g,6), h7=rawAxis(g,7);
      if(Math.abs(h6)>.85){ if(h6>0) padDpad.r=true; else padDpad.l=true; }
      if(Math.abs(h7)>.85){ if(h7>0) padDpad.d=true; else padDpad.u=true; }
    }
  }
}
/* sağ çubuğun hangi eksende olduğunu kendi bulur (2·3, 3·4 veya 2·5) */
function pickLookPair(g){
  if(axisMode!=="auto"){ lookPair=AXPAIR[axisMode]||[2,3]; return; }
  if(lookLocked) return;
  /* Tetikler (çoğu kolda eksen 2 ve 5) durağanda bir uçta bekler ve yalnız
     tek yöne gider; analog çubuk ortada durur, iki yöne de savrulur.
     Eskiden tek yönlü bir sıçrama da ekseni KALICI kilitliyordu: kullanıcı
     yanlışlıkla tetiğe dokunursa sağ çubuk ömür boyu tetiğe bağlı kalıyordu.
     Artık bir eksen ancak iki yöne de gittiyse çubuk sayılıyor. */
  for(let i=2;i<Math.min(g.axes.length,6);i++){
    const v=rawAxis(g,i);
    if(!(axPeak[i]>=0)) axPeak[i]=0;
    if(!(axMin[i]<=0)) axMin[i]=0;
    if(v>axPeak[i]) axPeak[i]=v;
    if(v<axMin[i]) axMin[i]=v;
  }
  const cubuk=i=>(axPeak[i]||0)>.4&&(axMin[i]||0)<-.4;
  if(cubuk(2)&&cubuk(3)) { lookPair=[2,3]; lookLocked=true; }
  else if(cubuk(3)&&cubuk(4)) { lookPair=[3,4]; lookLocked=true; feed("Bakış ekseni: 3·4","kol"); }
  else if(cubuk(2)&&cubuk(5)) { lookPair=[2,5]; lookLocked=true; feed("Bakış ekseni: 2·5","kol"); }
}
function pollPad(){
  const g=gp();
  padAxes.mx=padAxes.my=padAxes.lx=padAxes.ly=0;
  padDpad.u=padDpad.d=padDpad.l=padDpad.r=false;
  if(!g){ padOn=false; return; }
  padOn=true;
  if(!padCalDone) calibratePad();
  pickLookPair(g); readDpad(g);
  const L=stick(rawAxis(g,0),rawAxis(g,1),STK1);
  padAxes.mx=L.x; padAxes.my=L.y;
  const R=stick(rawAxis(g,lookPair[0]),rawAxis(g,lookPair[1]),STK2);
  padAxes.lx=R.x; padAxes.ly=R.y;
  const edge=(i,now)=>{
    if(now&&!padPrev[i]){
      if(listening){ bind[listening].pad=i; listening=null; drawBinds(); saveCfg(); }
      padBtn[i]=2;
    } else padBtn[i]=now?1:0;
    padPrev[i]=now;
  };
  for(let i=0;i<g.buttons.length;i++){
    if(i>=12&&i<=15) continue;
    const b=g.buttons[i]; edge(i,!!(b&&(b.pressed||b.value>.35)));
  }
  edge(12,padDpad.u); edge(13,padDpad.d); edge(14,padDpad.l); edge(15,padDpad.r);
}
function padStatus(){
  const el=document.getElementById("padstat");
  const g=gp();
  if(!g){ el.textContent="Kol aranıyor… bağlayıp bir tuşa bas."; return; }
  const f=v=>(v>=0?" ":"")+v.toFixed(2);
  el.innerHTML="Bağlı: "+padId.slice(0,26)+"<br>sol "+f(padAxes.mx)+" / "+f(padAxes.my)+
    " · bakış "+f(padAxes.lx)+" / "+f(padAxes.ly)+
    "<br>eksen "+lookPair[0]+"·"+lookPair[1]+
    " · D-pad "+(padDpad.u?"↑":"")+(padDpad.d?"↓":"")+(padDpad.l?"←":"")+(padDpad.r?"→":"")+
    (padDpad.u||padDpad.d||padDpad.l||padDpad.r?"":"—");
}
function rumble(s,d){ const g=gp();
  if(g&&g.vibrationActuator) g.vibrationActuator.playEffect("dual-rumble",
    {duration:d,strongMagnitude:s,weakMagnitude:s*.6}).catch(()=>{});
  else if(navigator.vibrate) navigator.vibrate(Math.min(d,120)); }

const held=a=>!!down[bind[a].key]||padBtn[bind[a].pad]>0||!!touchBtn[a];
function hit(a){ let k=false;
  if(pressed[bind[a].key]){k=true;pressed[bind[a].key]=false;}
  if(padBtn[bind[a].pad]===2){k=true;padBtn[bind[a].pad]=1;}
  if(tapBtn[a]){k=true;tapBtn[a]=false;}
  return k; }
function trig(a){ const g=gp();
  if(g&&g.buttons[bind[a].pad]){ const b=g.buttons[bind[a].pad];
    const v=b.value||(b.pressed?1:0); if(v>Math.max(.1,deadzone*.6)) return v; }
  return (down[bind[a].key]||touchBtn[a])?1:0; }

let yaw=Math.PI*.25, pitch=.26, mouseLock=false, smooth=.45;
const lookF={x:0,y:0}, moveF={x:0,y:0};
addEventListener("mousemove",e=>{ if(!mouseLock)return;
  yaw-=e.movementX*.0022*sens; pitch=clamp(pitch+(invY?-1:1)*e.movementY*.0018*sens,-.4,1.05); });
document.addEventListener("pointerlockchange",()=>mouseLock=document.pointerLockElement!==null);

/* dokunmatik */
const touch={mx:0,my:0}, touchBtn={}, tapBtn={};
if(MOBILE){
  document.getElementById("pads").classList.add("on");
  const st=document.getElementById("stick"), ring=document.getElementById("ring"), knob=document.getElementById("knob");
  let base={x:0,y:0}, sid=null;
  const upd=(t,start)=>{ const r=st.getBoundingClientRect();
    if(start){ base={x:t.clientX-r.left,y:t.clientY-r.top};
      ring.style.left=knob.style.left=base.x+"px"; ring.style.top=knob.style.top=base.y+"px";
      ring.style.opacity=knob.style.opacity=1; }
    let dx=(t.clientX-r.left)-base.x, dy=(t.clientY-r.top)-base.y;
    const d=Math.hypot(dx,dy)||1, m=Math.min(d,52); dx=dx/d*m; dy=dy/d*m;
    knob.style.left=(base.x+dx)+"px"; knob.style.top=(base.y+dy)+"px";
    touch.mx=dx/52; touch.my=dy/52; };
  st.addEventListener("touchstart",e=>{e.preventDefault();const t=e.changedTouches[0];sid=t.identifier;upd(t,true);},{passive:false});
  st.addEventListener("touchmove",e=>{e.preventDefault();
    for(const t of e.changedTouches) if(t.identifier===sid) upd(t,false);},{passive:false});
  const send=e=>{e.preventDefault();touch.mx=touch.my=0;sid=null;
    ring.style.opacity=knob.style.opacity=0;};
  st.addEventListener("touchend",send,{passive:false}); st.addEventListener("touchcancel",send,{passive:false});
  /* bakış alanı tek parmağa kilitlenir: ikinci parmak değince kamera sıçramaz */
  const lk=document.getElementById("look"); let lid=null; const lastP={x:0,y:0};
  /* Parmak bir butonun kenarına denk gelirse bakış alanı devralmasın:
     dokunuş noktası görünür bir butonun içindeyse yok sayılır. */
  const butonlar=["tUse","tGas","tBrk","tHorn","tCam","tJob","tHand","tMenu"]
    .map(i=>document.getElementById(i)).filter(Boolean);
  const butonaMi=(x,y)=>butonlar.some(b=>{
    if(b.classList.contains("yok")) return false;
    const r=b.getBoundingClientRect();
    return x>=r.left-10&&x<=r.right+10&&y>=r.top-10&&y<=r.bottom+10; });
  lk.addEventListener("touchstart",e=>{e.preventDefault();
    if(lid!==null) return; const t=e.changedTouches[0];
    if(butonaMi(t.clientX,t.clientY)) return;
    lid=t.identifier; lastP.x=t.clientX; lastP.y=t.clientY;},{passive:false});
  lk.addEventListener("touchmove",e=>{e.preventDefault();
    if(lid===null) return;
    for(const t of e.changedTouches){ if(t.identifier!==lid) continue;
      yaw-=(t.clientX-lastP.x)*.0065*sens;
      pitch=clamp(pitch+(invY?-1:1)*(t.clientY-lastP.y)*.0045*sens,-.4,1.05);
      lastP.x=t.clientX; lastP.y=t.clientY; }},{passive:false});
  const lend=e=>{e.preventDefault();
    for(const t of e.changedTouches) if(t.identifier===lid) lid=null;};
  lk.addEventListener("touchend",lend,{passive:false}); lk.addEventListener("touchcancel",lend,{passive:false});
  const holdBtn=(id,act)=>{ const el=document.getElementById(id);
    el.addEventListener("touchstart",e=>{e.preventDefault();touchBtn[act]=true;},{passive:false});
    const off=e=>{e.preventDefault();touchBtn[act]=false;};
    el.addEventListener("touchend",off,{passive:false}); el.addEventListener("touchcancel",off,{passive:false}); };
  const tapB=(id,act)=>{ const el=document.getElementById(id);
    el.addEventListener("touchstart",e=>{e.preventDefault();tapBtn[act]=true;},{passive:false}); };
  holdBtn("tGas","sprint"); holdBtn("tBrk","brake"); holdBtn("tHand","hand");
  tapB("tUse","use"); tapB("tHorn","horn"); tapB("tCam","cam"); tapB("tJob","job"); tapB("tMenu","menu");
}

/* ═════════════════ ses (Web Audio, dosyasız) ═════════════════ */
const A={ctx:null,on:false,vol:.7,muted:false};
function initAudio(){
  if(A.ctx) { if(A.ctx.state==="suspended") A.ctx.resume(); return; }
  const AC=window.AudioContext||window.webkitAudioContext; if(!AC) return;
  A.ctx=new AC();
  A.master=A.ctx.createGain(); A.master.gain.value=A.vol; A.master.connect(A.ctx.destination);
  // gürültü tamponu
  const len=A.ctx.sampleRate*2, buf=A.ctx.createBuffer(1,len,A.ctx.sampleRate), d=buf.getChannelData(0);
  for(let i=0;i<len;i++) d[i]=Math.random()*2-1;
  A.noiseBuf=buf;
  // motor
  A.eng={}; 
  A.eng.o1=A.ctx.createOscillator(); A.eng.o1.type="sawtooth";
  A.eng.o2=A.ctx.createOscillator(); A.eng.o2.type="square";
  A.eng.f=A.ctx.createBiquadFilter(); A.eng.f.type="lowpass"; A.eng.f.frequency.value=700;
  A.eng.g=A.ctx.createGain(); A.eng.g.gain.value=0;
  A.eng.o1.connect(A.eng.f); A.eng.o2.connect(A.eng.f); A.eng.f.connect(A.eng.g); A.eng.g.connect(A.master);
  A.eng.o1.frequency.value=60; A.eng.o2.frequency.value=30;
  A.eng.o1.start(); A.eng.o2.start();
  // yağmur / rüzgâr
  const mk=(freq,gain)=>{ const s=A.ctx.createBufferSource(); s.buffer=A.noiseBuf; s.loop=true;
    const f=A.ctx.createBiquadFilter(); f.type="lowpass"; f.frequency.value=freq;
    const g=A.ctx.createGain(); g.gain.value=0; s.connect(f); f.connect(g); g.connect(A.master); s.start();
    return {g,f}; };
  A.rain=mk(2600); A.wind=mk(420);
  A.wind.g.gain.value=.03;
  // siren
  A.sir={}; A.sir.o=A.ctx.createOscillator(); A.sir.o.type="square"; A.sir.o.frequency.value=700;
  A.sir.g=A.ctx.createGain(); A.sir.g.gain.value=0; A.sir.o.connect(A.sir.g); A.sir.g.connect(A.master);
  A.sir.o.start();
  A.on=true;
}
function beep(f1,f2,dur,type,vol){
  if(!A.on||A.muted) return;
  const t=A.ctx.currentTime, o=A.ctx.createOscillator(), g=A.ctx.createGain();
  o.type=type||"square"; o.frequency.setValueAtTime(f1,t);
  if(f2) o.frequency.exponentialRampToValueAtTime(Math.max(f2,20),t+dur);
  g.gain.setValueAtTime(0,t); g.gain.linearRampToValueAtTime((vol||.2),t+.012);
  g.gain.exponentialRampToValueAtTime(.001,t+dur);
  o.connect(g); g.connect(A.master); o.start(t); o.stop(t+dur+.05);
}
function noiseHit(dur,freq,vol){
  if(!A.on||A.muted) return;
  const t=A.ctx.currentTime, s=A.ctx.createBufferSource(); s.buffer=A.noiseBuf;
  const f=A.ctx.createBiquadFilter(); f.type="lowpass"; f.frequency.setValueAtTime(freq,t);
  f.frequency.exponentialRampToValueAtTime(90,t+dur);
  const g=A.ctx.createGain(); g.gain.setValueAtTime(vol||.5,t);
  g.gain.exponentialRampToValueAtTime(.001,t+dur);
  s.connect(f); f.connect(g); g.connect(A.master); s.start(t); s.stop(t+dur+.05);
}
const sfx={
  horn(){ beep(420,null,.45,"square",.16); beep(316,null,.45,"square",.12); },
  crash(v){ noiseHit(.36,1600,clamp(v/34,.15,.8)); beep(90,40,.3,"triangle",.2); },
  cash(){ beep(880,null,.09,"triangle",.16); setTimeout(()=>beep(1320,null,.14,"triangle",.14),90); },
  ok(){ beep(660,990,.16,"triangle",.14); },
  fail(){ beep(300,120,.4,"sawtooth",.16); },
  bark(){ beep(240,140,.13,"square",.09); },
  gull(){ beep(1500,900,.18,"triangle",.05); },
  door(){ noiseHit(.12,900,.18); },
  tick(){ beep(1200,null,.04,"square",.06); },
  /* lastik ve fren sesleri (2. not §8) */
  lastik(v){ noiseHit(.26,2600,clamp(v/40,.05,.20)); },
  fren(v){ noiseHit(.2,3400,clamp(v/50,.04,.14)); },
  su(){ noiseHit(.3,700,.16); },
};
function audioFrame(dt){
  if(!A.on) return;
  const tgt=A.muted?0:(started?A.vol:A.vol*.25);   /* menüdeyken kıs */
  A.master.gain.value+= (tgt-A.master.gain.value)*Math.min(1,6*dt);
  // motor
  let rpm=0, load=0;
  if(inCar){ const v=Math.abs(inCar.v);
    /* devir artık gaz pedalına da bağlı: boşta düşük, gaza basınca yükselir */
    const ped=inCar.pedal||0;
    rpm=40+ (v%12)*11 + Math.min(v,34)*3.4 + ped*54;
    load=clamp(.05+v/34*.16+ped*.05,0,.26);
    if(inCar.vites===-1) rpm*=.82;
    if(inCar.dead) load*=.2; }
  A.eng.o1.frequency.value=lerp(A.eng.o1.frequency.value, 45+rpm, Math.min(1,10*dt));
  A.eng.o2.frequency.value=A.eng.o1.frequency.value*.5;
  A.eng.f.frequency.value=500+rpm*4;
  A.eng.g.gain.value=lerp(A.eng.g.gain.value,load,Math.min(1,5*dt));
  // yağmur
  A.rain.g.gain.value=lerp(A.rain.g.gain.value, weather==="rain"?.09:0, Math.min(1,1.5*dt));
  A.wind.g.gain.value=lerp(A.wind.g.gain.value, .015+ (inCar?Math.abs(inCar.v)/34*.05:0), Math.min(1,3*dt));
  // siren
  let near=999;
  for(const c of cars) if(c.on&&c.cop&&!c.dead) near=Math.min(near,Math.hypot(c.x-player.x,c.z-player.z));
  const sv=wanted>0&&near<160?clamp(.09*(1-near/160),0,.09):0;
  A.sir.g.gain.value=lerp(A.sir.g.gain.value,sv,Math.min(1,4*dt));
  A.sir.o.frequency.value= 620+ (Math.sin(performance.now()/260)>0?260:0);
}

/* ═════════════════ renderer ═════════════════ */
const renderer=new THREE.WebGLRenderer({antialias:false,powerPreference:"high-performance",
  stencil:false,depth:true});
renderer.setSize(innerWidth,innerHeight);
renderer.outputEncoding=THREE.sRGBEncoding;
renderer.toneMapping=THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure=1.05;
renderer.shadowMap.enabled=Q.shadow; renderer.shadowMap.type=THREE.PCFSoftShadowMap;
/* gölgeler her karede yeniden çizilmesin — büyük ekranda en pahalı işlerden biri */
renderer.shadowMap.autoUpdate=false;

/* ── dinamik çözünürlük: projeksiyon / 4K ekranda kasmanın asıl çaresi ──
   ekran ne kadar büyük olursa olsun çizilen piksel sayısı bütçeyle sınırlanır,
   FPS düşerse ölçek otomatik iner, toparlayınca geri çıkar. */
let dynScale=1, autoRes=true, fxOn=true, showFps=true, refreshMax=60, fpsCap=60;
/* gölge veren tüm mesh'ler burada tutulur; kalite değişince toplu güncellenir */
const shadowCasters=[];
function castsShadow(m){ m.castShadow=Q.shadow; shadowCasters.push(m); return m; }
function setShadows(on){
  Q.shadow=!!on; renderer.shadowMap.enabled=!!on; sun.castShadow=!!on;
  for(const m of shadowCasters) m.castShadow=!!on;
  if(on) renderer.shadowMap.needsUpdate=true;
}
function applyScale(){
  const area=Math.max(1,innerWidth*innerHeight);
  const base=Math.min(devicePixelRatio||1,Q.px);
  let px=base*dynScale;
  const budget=(QSET[quality]||QSET.mid).budget;
  if(area*px*px>budget) px=Math.sqrt(budget/area);
  renderer.setPixelRatio(clamp(px,.4,3));
}
function applyFx(){ document.body.classList.toggle("lite",!fxOn||quality==="low"); }
applyScale(); applyFx();
document.body.insertBefore(renderer.domElement,document.body.firstChild);
renderer.domElement.addEventListener("click",()=>{
  if(!MOBILE && menuEl.classList.contains("hide")) kilitIste();
});

const scene=new THREE.Scene();
/* Fare kilidi istenirken tarayıcı reddederse (ör. kullanıcı dokunuşu yoksa) oyun hata ekranına düşmesin */
function kilitIste(){ try{ const r=renderer.domElement.requestPointerLock(); if(r&&r.catch) r.catch(()=>{}); }catch(e){} }
const camera=new THREE.PerspectiveCamera(56,innerWidth/innerHeight,.35,1500);
scene.fog=new THREE.FogExp2(0x223047,.0042);
const hemi=new THREE.HemisphereLight(0x9fbede,0x2a2a33,.55); scene.add(hemi);
const amb=new THREE.AmbientLight(0xffffff,.25); scene.add(amb);
const sun=new THREE.DirectionalLight(0xffd9a8,1.1);
sun.castShadow=Q.shadow;
sun.shadow.mapSize.set(MOBILE?1024:2048,MOBILE?1024:2048);
sun.shadow.camera.near=1; sun.shadow.camera.far=440;
const SH=MOBILE?55:85;
sun.shadow.camera.left=-SH; sun.shadow.camera.right=SH; sun.shadow.camera.top=SH; sun.shadow.camera.bottom=-SH;
sun.shadow.bias=-.0009; sun.shadow.normalBias=.03;
scene.add(sun); scene.add(sun.target);
const headL=new THREE.SpotLight(0xffe6bd,0,64,.52,.45,1.4);
headL.position.set(0,1.2,0); scene.add(headL); scene.add(headL.target);

const skyCv=document.createElement("canvas"); skyCv.width=4; skyCv.height=256;
const skyCtx=skyCv.getContext("2d"); const skyTex=new THREE.CanvasTexture(skyCv);
const sky=new THREE.Mesh(new THREE.SphereGeometry(760,24,16),
  new THREE.MeshBasicMaterial({map:skyTex,side:THREE.BackSide,fog:false,depthWrite:false}));
scene.add(sky);

/* ═════════════════ dokular ═════════════════ */
function facadeTex(rep){
  const c=document.createElement("canvas"); c.width=c.height=128; const g=c.getContext("2d");
  g.fillStyle="#3a3f55"; g.fillRect(0,0,128,128);
  for(let i=0;i<500;i++){ g.fillStyle="rgba(0,0,0,"+(Math.random()*.09)+")";
    g.fillRect(Math.random()*128,Math.random()*128,3,3); }
  g.fillStyle="#1e2236";
  for(let y=8;y<128;y+=32) for(let x=10;x<128;x+=28) g.fillRect(x,y,16,18);
  const t=new THREE.CanvasTexture(c); t.wrapS=t.wrapT=THREE.RepeatWrapping;
  t.repeat.set(2,rep); t.encoding=THREE.sRGBEncoding; return t;
}
function windowTex(rep){
  const c=document.createElement("canvas"); c.width=c.height=128; const g=c.getContext("2d");
  g.fillStyle="#000"; g.fillRect(0,0,128,128);
  for(let y=8;y<128;y+=32) for(let x=10;x<128;x+=28)
    if(Math.random()<.44){ g.fillStyle=pick(["#ffd9a0","#ffc06a","#cfe6ff","#ffe9c4"]); g.fillRect(x,y,16,18); }
  const t=new THREE.CanvasTexture(c); t.wrapS=t.wrapT=THREE.RepeatWrapping;
  t.repeat.set(2,rep); t.encoding=THREE.sRGBEncoding; return t;
}
function roadTex(){
  const c=document.createElement("canvas"); c.width=c.height=256; const g=c.getContext("2d");
  g.fillStyle="#22252f"; g.fillRect(0,0,256,256);
  for(let i=0;i<2400;i++){ g.fillStyle="rgba(255,255,255,"+(Math.random()*.035)+")";
    g.fillRect(Math.random()*256,Math.random()*256,2,2); }
  const t=new THREE.CanvasTexture(c); t.wrapS=t.wrapT=THREE.RepeatWrapping;
  t.repeat.set(170,170); t.encoding=THREE.sRGBEncoding; return t;
}
function waterTex(){
  const c=document.createElement("canvas"); c.width=c.height=256; const g=c.getContext("2d");
  g.fillStyle="#16394f"; g.fillRect(0,0,256,256);
  for(let i=0;i<900;i++){ g.strokeStyle="rgba(180,220,240,"+(Math.random()*.15)+")"; g.lineWidth=1;
    const x=Math.random()*256,y=Math.random()*256; g.beginPath(); g.moveTo(x,y); g.lineTo(x+rnd(6,22),y); g.stroke(); }
  const t=new THREE.CanvasTexture(c); t.wrapS=t.wrapT=THREE.RepeatWrapping;
  t.repeat.set(24,24); t.encoding=THREE.sRGBEncoding; return t;
}

/* ═════════════════ şehir ═════════════════ */
const rectGrid=[]; for(let i=0;i<GRID;i++){ rectGrid.push([]); for(let j=0;j<GRID;j++) rectGrid[i].push([]); }
function addRect(r){
  const i0=clamp(Math.floor(r.x/CELL),0,GRID-1), i1=clamp(Math.floor((r.x+r.w)/CELL),0,GRID-1);
  const j0=clamp(Math.floor(r.z/CELL),0,GRID-1), j1=clamp(Math.floor((r.z+r.d)/CELL),0,GRID-1);
  for(let i=i0;i<=i1;i++)for(let j=j0;j<=j1;j++) rectGrid[i][j].push(r);
}
/* İçerideyken şehrin ızgara tablosu geçerli değil: iç mekân harita dışında
   duruyor ve kendi duvar listesi var. */
let iceride=null, inBoat=null;
const nearRects=(x,z)=> iceride ? icRect[iceride.tip]
  : rectGrid[clamp(Math.floor(x/CELL),0,GRID-1)][clamp(Math.floor(z/CELL),0,GRID-1)];
/* Blok içleri kaldırım seviyesinde. Araç ve yayalar bu yüksekliğe oturmalı,
   yoksa kaldırıma çıkan aracın tekerlekleri zemine yarıya kadar gömülüyor. */
const parkHucre=new Set();
function zeminY(x,z){
  if(x<0||z<0||x>=WORLD||z>=WORLD) return 0;
  const i=Math.floor(x/CELL), j=Math.floor(z/CELL);
  if(i===SEA_I||i>=GRID||j>=GRID||i<0||j<0) return 0;
  const lx=x-i*CELL, lz=z-j*CELL, m=ROAD/2;
  if(lx<=m||lx>=CELL-m||lz<=m||lz>=CELL-m) return 0;
  return parkHucre.has(i*GRID+j)?.30:.34;
}

/* serbest=true: rıhtım duvarı ve harita sınırı uygulanmaz.
   Yaya oyuncu denize ve haritanın dışına çıkabilsin diye. */
function pushOut(p,r,serbest){
  let hit=false;
  for(const b of nearRects(p.x,p.z)){
    if(serbest&&b.rihtim) continue;
    const nx=clamp(p.x,b.x,b.x+b.w), nz=clamp(p.z,b.z,b.z+b.d);
    let dx=p.x-nx, dz=p.z-nz, d2=dx*dx+dz*dz;
    if(d2>r*r) continue; hit=true;
    if(d2>1e-6){ const d=Math.sqrt(d2); p.x+=dx/d*(r-d); p.z+=dz/d*(r-d); }
    else{ const L=p.x-b.x,R=b.x+b.w-p.x,T=p.z-b.z,B=b.z+b.d-p.z, m=Math.min(L,R,T,B);
      if(m===L)p.x=b.x-r; else if(m===R)p.x=b.x+b.w+r; else if(m===T)p.z=b.z-r; else p.z=b.z+b.d+r; }
  }
  if(!serbest){ p.x=clamp(p.x,4,SEA_I*CELL+2); p.z=clamp(p.z,4,WORLD-4); }
  else { p.x=clamp(p.x,-WORLD*.4,WORLD*1.4); p.z=clamp(p.z,-WORLD*.4,WORLD*1.4); }
  return hit;
}
const CLASSES=[{h:9,rep:3},{h:17,rep:5},{h:27,rep:8},{h:41,rep:12}];
const winMats=[]; let lampMat=null, poolMat=null, waterMat=null, groundMat=null;
const parkList=[], roadNodes=[];
/* ═════════════════ KURUM YAPILARI ═════════════════
   Eczane, hastane, karakol, cami, okul, market, benzinlik, kahvehane,
   dükkân sırası. Otuz binayı ayrı mesh olarak eklemek çizim çağrısını
   üçe katlardı; bunun yerine tüm parçalar malzemeye göre havuzlanıp
   sonunda birleştiriliyor. Şehirdeki bütün eczane tabelaları tek mesh. */
const KOVA=new Map();
function kova(anahtar,yap,renkli,uvli){
  let k=KOVA.get(anahtar);
  if(!k){ k={mat:yap(),parts:[],renkli:!!renkli,uvli:!!uvli}; KOVA.set(anahtar,k); }
  return k;
}
let YTABAN=new THREE.Matrix4();
const YLOK=new THREE.Matrix4();
function yp(k,geo,x,y,z,rx,ry,rz,renk,uv){
  trs(YLOK,x,y,z,rx,ry,rz);
  k.parts.push({geo,m:new THREE.Matrix4().multiplyMatrices(YTABAN,YLOK),renk,uv});
}
function kovalariBirlestir(){
  for(const [ad,k] of KOVA){
    if(!k.parts.length) continue;
    const g=birlestir(k.parts,k.renkli,!!k.uvli);
    const me=new THREE.Mesh(g,k.mat);
    castsShadow(me); me.receiveShadow=true; scene.add(me);
    k.parts.length=0;
  }
}
const K_RENK=()=>kova("renkli",()=>new THREE.MeshStandardMaterial({vertexColors:true,
  roughness:.9,metalness:.03}),true);
const K_CAM=()=>kova("cam",()=>new THREE.MeshStandardMaterial({color:0x1d3440,
  roughness:.10,metalness:.5}),false);
const K_KROM=()=>kova("krom",()=>new THREE.MeshStandardMaterial({color:0xb9bec6,
  roughness:.3,metalness:.75}),false);
const K_ISIK=(ad,renk)=>kova("isik:"+ad,()=>new THREE.MeshStandardMaterial({color:renk,
  emissive:new THREE.Color(renk),emissiveIntensity:1.5,roughness:.4}),false);

/* tabela dokusu: kurum yapılarını birbirinden ayıran asıl şey */
const TABELA=new Map();
function tabelaKova(yazi,zemin,murekkep,ikon){
  const anahtar="tab:"+yazi+zemin+murekkep+(ikon||"");
  return kova(anahtar,()=>{
    const c=document.createElement("canvas"); c.width=512; c.height=128;
    const g=c.getContext("2d");
    g.fillStyle=zemin; g.fillRect(0,0,512,128);
    g.fillStyle="rgba(0,0,0,.16)"; g.fillRect(0,110,512,18);
    let x0=24;
    if(ikon){
      g.save(); g.translate(60,64);
      if(ikon==="arti"){ g.fillStyle=murekkep; g.fillRect(-28,-9,56,18); g.fillRect(-9,-28,18,56); }
      else if(ikon==="hilal"){ g.fillStyle=murekkep;
        g.beginPath(); g.arc(0,0,28,0,Math.PI*2); g.fill();
        g.fillStyle=zemin; g.beginPath(); g.arc(9,0,23,0,Math.PI*2); g.fill(); }
      else if(ikon==="yildiz"){ g.fillStyle=murekkep; g.beginPath();
        for(let i=0;i<10;i++){ const a=i*Math.PI/5-Math.PI/2, rr=(i%2)?11:28;
          if(i) g.lineTo(Math.cos(a)*rr,Math.sin(a)*rr); else g.moveTo(Math.cos(a)*rr,Math.sin(a)*rr); }
        g.closePath(); g.fill(); }
      else if(ikon==="fincan"){ g.fillStyle=murekkep;
        g.beginPath(); g.moveTo(-18,-16); g.lineTo(18,-16); g.lineTo(10,20); g.lineTo(-10,20);
        g.closePath(); g.fill(); g.fillRect(-24,22,48,6); }
      g.restore(); x0=104;
    }
    g.fillStyle=murekkep; g.font="700 62px 'Saira Condensed', sans-serif";
    g.textBaseline="middle"; g.fillText(yazi,x0,66);
    const t=new THREE.CanvasTexture(c); t.encoding=THREE.sRGBEncoding;
    return new THREE.MeshStandardMaterial({map:t,emissiveMap:t,
      emissive:new THREE.Color(0xffffff),emissiveIntensity:.45,roughness:.7});
  },false,true);   /* dokulu malzeme: birleştirilmiş geometride UV şart */
}
function tabela(en,y,z,yazi,zemin,murekkep,ikon,oran){
  const w=en*(oran||.6);
  yp(tabelaKova(yazi,zemin,murekkep,ikon),new THREE.BoxGeometry(w,w/4,.18),0,y,z);
}
/* kurum cephesi: kat hizasına oturan pencere sırası */
function kurumCephe(ad,govde,seri,dogr,pencere,kat){
  return kova("cephe:"+ad+kat,()=>{
    const c=document.createElement("canvas"); c.width=256; c.height=256;
    const g=c.getContext("2d");
    g.fillStyle=govde; g.fillRect(0,0,256,256);
    for(let i=0;i<700;i++){ g.fillStyle="rgba(0,0,0,"+(Math.random()*.05)+")";
      g.fillRect(Math.random()*256,Math.random()*256,3,3); }
    g.fillStyle=seri; g.fillRect(0,0,256,14); g.fillRect(0,242,256,14);
    const bo=256/pencere, gen=bo*.46;
    for(let i=0;i<pencere;i++){
      const px=i*bo+(bo-gen)/2;
      g.fillStyle=dogr; g.fillRect(px-4,72,gen+8,120);
      const gr=g.createLinearGradient(px,76,px,188);
      gr.addColorStop(0,"#39485c"); gr.addColorStop(.55,"#1d2530"); gr.addColorStop(1,"#2b3340");
      g.fillStyle=gr; g.fillRect(px,76,gen,112);
      g.fillStyle=dogr; g.fillRect(px+gen/2-2,76,4,112);
    }
    const t=new THREE.CanvasTexture(c);
    t.wrapS=t.wrapT=THREE.RepeatWrapping; t.encoding=THREE.sRGBEncoding;
    const c2=document.createElement("canvas"); c2.width=256; c2.height=256;
    const g2=c2.getContext("2d"); g2.fillStyle="#000"; g2.fillRect(0,0,256,256);
    for(let i=0;i<pencere;i++){ if(Math.random()<.45) continue;
      g2.fillStyle=pick(["#ffd9a0","#ffc06a","#cfe6ff","#ffe9c4"]);
      g2.fillRect(i*bo+(bo-gen)/2,76,gen,112); }
    const t2=new THREE.CanvasTexture(c2);
    t2.wrapS=t2.wrapT=THREE.RepeatWrapping;
    const m=new THREE.MeshStandardMaterial({map:t,emissiveMap:t2,
      emissive:new THREE.Color(0xffd9a0),emissiveIntensity:0,roughness:.88});
    winMats.push(m); return m;
  },false,true);
}

const kutuG=(w,h,d)=>new THREE.BoxGeometry(w,h,d);
const silG=(rt,rb,h,n)=>new THREE.CylinderGeometry(rt,rb,h,n);
const ol=(a,b,limit)=>Math.min(rnd(a,b),limit);
/* Her dükkân adının tabela rengi sabit: ad ile renk serbest eşleşseydi
   her kombinasyon ayrı doku ve ayrı mesh açıyordu. */
const DUKKAN=[["Manav","#3c5a46"],["Fırın","#b4593a"],["Kuaför","#2f4a6b"],
  ["Kırtasiye","#c9a23c"],["Bakkal","#7a2f34"],["Lokanta","#2b6b6b"],
  ["Kasap","#8a2f2f"],["Nalbur","#4a4f5c"]];
const TENTE_R=[0xb4593a,0x2b6b6b,0xc9a23c,0x7a2f34,0x3c5a46,0xd9d3c6];

function yKaldirim(en,boy){ yp(K_RENK(),kutuG(en+4,.16,boy+4),0,.08,0,0,0,0,0x8e9199); }
function yBayrak(x,z,yuk){
  yp(K_KROM(),silG(.07,.09,yuk,8),x,yuk/2,z);
  yp(K_RENK(),kutuG(1.5,1.0,.04),x+.78,yuk-.75,z,0,0,0,0xc8102e);
  yp(K_RENK(),kutuG(.34,.34,.05),x+.72,yuk-.75,z+.01,0,0,0,0xf2efe6);
}

function yEczane(W,D){
  const en=ol(8,11,W), boy=ol(8,10,D), kat=ri(1,2), katY=3.4, yuk=kat*katY;
  yKaldirim(en,boy);
  yp(K_RENK(),kutuG(en,yuk,boy),0,yuk/2,0,0,0,0,0xeceae2);
  yp(K_RENK(),kutuG(en+.4,.35,boy+.4),0,yuk+.18,0,0,0,0,0x2f7d55);
  yp(K_CAM(),kutuG(en*.74,2.5,.3),0,1.55,boy/2+.06);
  yp(K_RENK(),kutuG(1.0,2.3,.18),en*.32,1.45,boy/2+.1,0,0,0,0x2f7d55);
  tabela(en,yuk*.88,boy/2+.12,"ECZANE","#f2efe6","#2f7d55","arti",.66);
  const H=K_ISIK("yesil",0x3fbe74);
  yp(K_KROM(),silG(.08,.08,1.4,8),-en/2+.5,yuk*.62,boy/2+.7);
  yp(H,kutuG(1.1,.34,.18),-en/2+.5,yuk*.62+.7,boy/2+.7);
  yp(H,kutuG(.34,1.1,.18),-en/2+.5,yuk*.62+.7,boy/2+.7);
  if(kat===2) yp(K_CAM(),kutuG(en*.8,1.3,.16),0,katY+1.6,boy/2+.06);
}
function yKahvehane(W,D){
  const en=ol(8,11,W), boy=ol(7,9,D), yuk=rnd(3.6,4.2);
  yKaldirim(en,boy);
  const gov=pick([0xd9d3c6,0xcbb894,0xb3bf9b,0xa98d74]);
  yp(K_RENK(),kutuG(en,yuk,boy),0,yuk/2,0,0,0,0,gov);
  yp(K_RENK(),kutuG(en+.4,.35,boy+.4),0,yuk+.18,0,0,0,0,0x8a7059);
  yp(K_CAM(),kutuG(en*.7,2.2,.3),0,1.45,boy/2+.06);
  tabela(en,yuk*.86,boy/2+.12,"KIRAATHANE","#2b4a3f","#e8c98a","fincan",.82);
  const tr=pick(TENTE_R);
  yp(K_RENK(),prizma(en*.96,2.6,en*.96,.3,.12),0,yuk*.74,boy/2+1.3,-.26,0,0,tr);
  for(let i=0;i<ri(2,4);i++){
    const mx=rnd(-en*.3,en*.3), mz=boy/2+rnd(1.8,3.0);
    yp(K_RENK(),silG(.42,.42,.06,12),mx,.72,mz,0,0,0,0xf2efe6);
    yp(K_KROM(),silG(.06,.08,.72,6),mx,.36,mz);
    for(let k=0;k<3;k++){ const a=k/3*TAU+rnd(0,1);
      yp(K_RENK(),silG(.19,.19,.06,8),mx+Math.cos(a)*.85,.46,mz+Math.sin(a)*.85,0,0,0,tr);
      yp(K_KROM(),silG(.05,.05,.46,6),mx+Math.cos(a)*.85,.23,mz+Math.sin(a)*.85); }
  }
}
function yDukkanlar(W,D){
  const birim=rnd(4.6,5.4);
  const adet=Math.max(2,Math.min(5,Math.floor(W/birim)));
  const en=adet*birim, boy=ol(7,9,D), yuk=rnd(4.2,5.0);
  yKaldirim(en,boy);
  const gov=pick([0xd9d3c6,0xcbb894,0x9aa0a8,0xa55a48,0x9db6c4]);
  yp(K_RENK(),kutuG(en,yuk,boy),0,yuk/2,0,0,0,0,gov);
  yp(K_RENK(),kutuG(en+.5,.4,boy+.5),0,yuk+.2,0,0,0,0,0x8a7059);
  for(let i=0;i<adet;i++){
    const cx=(i-(adet-1)/2)*birim;
    yp(K_CAM(),kutuG(birim*.84,2.3,.3),cx,1.5,boy/2+.06);
    yp(K_RENK(),kutuG(.9,2.1,.16),cx+birim*.36,1.35,boy/2+.1,0,0,0,0x4a3f2c);
    const dk=pick(DUKKAN);
    const t=tabelaKova(dk[0],dk[1],"#f2efe6",null);
    yp(t,kutuG(birim*.9,.72,.14),cx,3.15,boy/2+.12);
    yp(K_RENK(),prizma(birim*.88,1.8,birim*.88,.3,.1),cx,2.75,boy/2+.9,-.3,0,0,pick(TENTE_R));
  }
}
function yMarket(W,D){
  const en=ol(20,26,W), boy=ol(14,18,D), yuk=rnd(5.2,6.2);
  yKaldirim(en,boy);
  const marka=pick([["#d9463c","#f7f4ec"],["#1f6b3a","#f7f4ec"],
                    ["#f0a500","#22252c"],["#1f4e8c","#f7f4ec"]]);
  const mh=parseInt(marka[0].slice(1),16);
  yp(K_RENK(),kutuG(en,yuk,boy),0,yuk/2,0,0,0,0,0xe8e6de);
  yp(K_RENK(),kutuG(en+.6,1.5,boy+.6),0,yuk+.5,0,0,0,0,mh);
  tabela(en,yuk+.5,boy/2+.4,"MARKET",marka[0],marka[1],null,.52);
  yp(K_CAM(),kutuG(en*.82,3.2,.3),0,1.9,boy/2+.06);
  for(let i=0;i<5;i++) yp(K_KROM(),kutuG(.22,3.2,.32),(i-2)*en*.17,1.9,boy/2+.09);
  yp(K_RENK(),kutuG(en*.5,.3,3.2),0,3.9,boy/2+1.6,0,0,0,mh);
  for(let i=0;i<3;i++){ const cx=-en*.34+i*.5;
    yp(K_KROM(),kutuG(.55,.5,.8),cx,.55,boy/2+2.4);
    yp(K_KROM(),kutuG(.06,.55,.06),cx,.85,boy/2+2.05); }
  for(let i=0;i<4;i++) yp(K_RENK(),kutuG(2.2,1.0,1.8),
    (i-1.5)*en*.2,yuk+1.6,rnd(-.25,.25)*boy,0,0,0,0x9aa0a4);
}
function yKarakol(W,D){
  const en=ol(13,17,W), boy=ol(10,13,D), katY=3.4, yuk=2*katY;
  yKaldirim(en,boy);
  yp(K_RENK(),kutuG(en,yuk,boy),0,yuk/2,0,0,0,0,0xd6d2c6);
  yp(K_RENK(),kutuG(en+.16,.9,boy+.16),0,katY-.3,0,0,0,0,0x1f4e8c);
  yp(K_RENK(),kutuG(en+.5,.4,boy+.5),0,yuk+.2,0,0,0,0,0x8e9199);
  yp(K_RENK(),kutuG(3.2,2.7,.3),0,1.35,boy/2+.06,0,0,0,0x2b333a);
  [-1,1].forEach(s=>yp(K_CAM(),kutuG(en*.22,1.9,.2),s*en*.28,1.9,boy/2+.06));
  tabela(en,yuk*.86,boy/2+.12,"KARAKOL","#1f4e8c","#f2efe6","yildiz",.60);
  yBayrak(-en/2+1.2,boy/2+1.6,7.5);
  yp(K_RENK(),kutuG(4.6,.22,1.6),0,.22,boy/2+.9,0,0,0,0xb9b2a2);
  yp(K_RENK(),kutuG(4.6,.22,1.0),0,.44,boy/2+.55,0,0,0,0xb9b2a2);
  yp(K_KROM(),silG(.14,.16,1.1,8),en*.28,.55,boy/2+2.6);
  yp(K_RENK(),kutuG(5.0,.16,.16),en*.28+2.4,1.05,boy/2+2.6,0,0,0,0xd94c4c);
  yp(K_ISIK("mavi",0x2a7cff),kutuG(.6,.26,.6),-en*.3,yuk+.6,0);
  yp(K_KROM(),silG(.05,.06,3.2,6),en*.3,yuk+1.8,0);
}
function yHastane(W,D){
  const en=ol(22,30,W), boy=ol(14,18,D), kat=ri(4,6), katY=3.5, yuk=kat*katY;
  yKaldirim(en,boy);
  yp(kurumCephe("hastane","#e4e6e4","#b9c0c2","#2b333a",6,kat),
     kutuG(en,yuk,boy),0,yuk/2,0,0,0,0,undefined,[Math.max(2,Math.round(en/7)),kat]);
  yp(K_RENK(),kutuG(en*.5,4.4,4.5),0,2.2,boy/2+2.2,0,0,0,0xd8dcdc);
  yp(K_CAM(),kutuG(en*.42,2.6,.3),0,1.6,boy/2+4.5);
  yp(K_RENK(),kutuG(en*.36,.35,4.2),-en*.22,4.2,boy/2+3.4,0,0,0,0xc23b3b);
  [-1,1].forEach(s=>yp(K_KROM(),silG(.16,.18,4.0,8),-en*.22+s*en*.15,2.0,boy/2+5.2));
  tabela(en,5.3,boy/2+4.7,"HASTANE","#ffffff","#c23b3b","hilal",.40);
  yp(K_RENK(),kutuG(en,.3,boy),0,yuk+.15,0,0,0,0,0x9aa0a4);
  for(let i=0;i<3;i++) yp(K_RENK(),kutuG(2.6,1.3,2.6),
    (i-1)*en*.25,yuk+.8,rnd(-.2,.2)*boy,0,0,0,0x8c9398);
  yp(K_RENK(),silG(4.2,4.2,.12,20),en*.25,yuk+.35,-boy*.2,0,0,0,0x6f767c);
  yp(K_RENK(),kutuG(2.6,.14,.7),en*.25,yuk+.42,-boy*.2,0,0,0,0xf2efe6);
  yp(K_RENK(),kutuG(.7,.14,3.4),en*.25-.95,yuk+.42,-boy*.2,0,0,0,0xf2efe6);
  yp(K_RENK(),kutuG(.7,.14,3.4),en*.25+.95,yuk+.42,-boy*.2,0,0,0,0xf2efe6);
}
function yOkul(W,D){
  const en=ol(26,34,W), boy=ol(11,14,D), kat=3, katY=3.5, yuk=kat*katY;
  yKaldirim(en,boy);
  yp(kurumCephe("okul","#e4c46a","#c49f45","#3a2f1c",7,kat),kutuG(en,yuk,boy),0,yuk/2,0,
     0,0,0,undefined,[Math.max(2,Math.round(en/7)),kat]);
  yp(K_RENK(),kutuG(en+.7,.5,boy+.7),0,yuk+.25,0,0,0,0,0xc23b3b);
  yp(K_RENK(),kutuG(7.5,yuk+1.2,1.6),0,(yuk+1.2)/2,boy/2+.8,0,0,0,0xf0ece2);
  yp(K_RENK(),kutuG(3.0,2.8,.3),0,1.4,boy/2+1.62,0,0,0,0x6b4a32);
  tabela(en,yuk*.78,boy/2+1.66,"OKUL","#c23b3b","#f7f4ec",null,.20);
  yBayrak(-en*.3,boy/2+3.6,9);
  yp(K_RENK(),kutuG(en+4,1.2,.3),0,.6,boy/2+3.2,0,0,0,0xcfcabb);
  yp(K_KROM(),silG(.1,.12,3.0,8),en*.3,1.5,boy/2+4.5);
  yp(K_RENK(),kutuG(1.5,1.0,.1),en*.3,3.2,boy/2+4.6,0,0,0,0xf2efe6);
}
function yCami(W,D){
  const en=ol(15,19,W), boy=ol(15,19,D), gY=rnd(6.5,8);
  yKaldirim(en,boy);
  const TAS=0xd8d2c2, KURSUN=0x6f8f96, ALTIN=0xc9a23c;
  yp(K_RENK(),kutuG(en,gY,boy),0,gY/2,0,0,0,0,TAS);
  yp(K_RENK(),kutuG(en+.6,.45,boy+.6),0,gY+.22,0,0,0,0,0x8a8377);
  const kr=Math.min(en,boy)*.36;
  yp(K_RENK(),silG(kr*1.06,kr*1.06,.9,18),0,gY+.9,0,0,0,0,TAS);
  yp(K_RENK(),new THREE.SphereGeometry(kr,18,10,0,TAU,0,Math.PI/2),0,gY+1.35,0,0,0,0,KURSUN);
  yp(K_RENK(),silG(.09,.11,1.5,8),0,gY+1.35+kr+.7,0,0,0,0,ALTIN);
  [[1,1],[1,-1],[-1,1],[-1,-1]].forEach(q=>
    yp(K_RENK(),new THREE.SphereGeometry(kr*.36,12,8,0,TAU,0,Math.PI/2),
       q[0]*en*.34,gY+.45,q[1]*boy*.34,0,0,0,KURSUN));
  const minY=gY*2.3, mx=-en/2-1.2, mz=boy/2+1.2;
  yp(K_RENK(),silG(.55,.75,minY,10),mx,minY/2,mz,0,0,0,TAS);
  yp(K_RENK(),silG(.95,.95,.5,10),mx,minY*.62,mz,0,0,0,0xc4bdac);
  yp(K_RENK(),silG(.42,.55,minY*.22,10),mx,minY+minY*.11,mz,0,0,0,TAS);
  yp(K_RENK(),new THREE.ConeGeometry(.55,1.8,10),mx,minY+minY*.22+.9,mz,0,0,0,KURSUN);
  yp(K_RENK(),silG(.06,.07,.9,6),mx,minY+minY*.22+2.2,mz,0,0,0,ALTIN);
  for(let i=-2;i<=2;i++) yp(K_RENK(),silG(.3,.34,3.4,8),i*en*.19,1.7,boy/2+1.6,0,0,0,TAS);
  yp(K_RENK(),kutuG(en*.92,.5,3.4),0,3.6,boy/2+1.6,0,0,0,TAS);
  yp(K_RENK(),kutuG(2.2,2.6,.25),0,1.3,boy/2+.1,0,0,0,0x6b4a32);
}
function yBenzinlik(W,D){
  const en=ol(15,19,W-6), boy=ol(12,15,D-6);
  yp(K_RENK(),kutuG(en+6,.14,boy+6),0,.07,0,0,0,0,0x53575e);
  const marka=pick([["#d9463c","#f7f4ec"],["#1f6b3a","#f7f4ec"],["#f0a500","#22252c"]]);
  const mh=parseInt(marka[0].slice(1),16);
  yp(K_RENK(),kutuG(en*.5,4.2,boy*.42),-en*.24,2.1,-boy*.28,0,0,0,0xe8e6de);
  yp(K_CAM(),kutuG(en*.36,2.4,.3),-en*.24,1.5,-boy*.07);
  yp(K_RENK(),kutuG(en*.52,.9,boy*.44),-en*.24,4.5,-boy*.28,0,0,0,mh);
  const kanY=5.4;
  yp(K_RENK(),kutuG(en,.7,boy*.62),en*.15,kanY,boy*.12,0,0,0,0xf2efe6);
  yp(K_RENK(),kutuG(en+.3,.35,boy*.64),en*.15,kanY-.5,boy*.12,0,0,0,mh);
  [[-1,-1],[-1,1],[1,-1],[1,1]].forEach(q=>
    yp(K_RENK(),kutuG(.7,kanY-.35,.7),en*.15+q[0]*en*.4,(kanY-.35)/2,boy*.12+q[1]*boy*.22,
       0,0,0,0xdedad0));
  for(let i=0;i<2;i++){
    const px=en*.15+(i?1:-1)*en*.18;
    yp(K_RENK(),kutuG(.5,.3,3.4),px,.15,boy*.12,0,0,0,0x6f767c);
    yp(K_RENK(),kutuG(1.0,1.9,.9),px,1.25,boy*.12,0,0,0,0xf2efe6);
    yp(K_ISIK("turkuaz",0x3fe0c0),kutuG(.75,.55,.06),px,1.75,boy*.12+.48);
    yp(K_RENK(),kutuG(1.1,.2,1.0),px,2.3,boy*.12,0,0,0,mh);
  }
  yp(K_KROM(),silG(.2,.24,5.5,8),en*.55,2.75,-boy*.4);
  yp(tabelaKova("BENZİN",marka[0],marka[1],null),kutuG(2.6,2.0,.2),en*.55,6.0,-boy*.4);
}
/* ════ APARTMAN PROTOTİPLERİ ════
   Genel kutu bloklar kalktı. Şehrin geri kalanı bu prototiplerin klonu:
   her biri iki mesh'e birleştiriliyor (cephe dokulu gövde + renkli detay),
   sonra InstancedMesh ile yüzlerce parsele dağıtılıyor. UV, birleştirme
   sırasında kat sayısına göre ölçeklendiği için tek doku hepsine yetiyor. */
const APT_PALET=[
  {kolon:0x6f5a4c,seri:0xb9b2a2,zemin:0x2a2f3c},
  {kolon:0x7b4a32,seri:0xa8916c,zemin:0x33291f},
  {kolon:0x3f4652,seri:0x7b828c,zemin:0x20242e},
  {kolon:0x5c2f26,seri:0x8a4335,zemin:0x241a18},
  {kolon:0x3a4c58,seri:0x7b96a6,zemin:0x1e2730},
  {kolon:0x4d5940,seri:0x93a07c,zemin:0x232a1e}
];
const KORKULUK_R=0x2b3038, BALKON_R=0xe4e0d6;
function apartmanProto(en,boy,kat){
  const CB=[], CD=[];
  const p=pick(APT_PALET), katY=3.05, zY=katY*1.05, gY=kat*katY, tepe=zY+gY;
  const pen=en>18?5:(en>12?4:3);
  /* gövde: UV dikeyde kat sayısı kadar tekrar eder, pencereler kat hizasına oturur */
  CB.push({geo:new THREE.BoxGeometry(en,gY,boy),
           m:trs(new THREE.Matrix4(),0,zY+gY/2,0),uv:[Math.max(2,Math.round(en/6)),kat]});
  const D=(geo,x,y,z,renk,rx,ry,rz)=>
    CD.push({geo,m:trs(new THREE.Matrix4(),x,y,z,rx,ry,rz),renk});
  /* zemin kat ve köşe kolonları */
  D(new THREE.BoxGeometry(en*.98,zY,boy*.98),0,zY/2,0,p.zemin);
  const kg=rnd(.9,1.4);
  [[-1,-1],[1,-1],[-1,1],[1,1]].forEach(q=>
    D(new THREE.BoxGeometry(kg,tepe,kg),q[0]*(en/2-kg/2),tepe/2,q[1]*(boy/2-kg/2),p.kolon));
  /* vitrin ve tente */
  D(new THREE.BoxGeometry(en*.66,zY*.6,.22),0,zY*.52,boy/2+.05,0x1d3440);
  D(prizma(en*.7,1.9,en*.7,.3,.1),0,zY*.9,boy/2+.9,pick(TENTE_R),-.28,0,0);
  /* balkonlar */
  const duzen=ri(0,3);
  if(duzen<3){
    const derin=rnd(1.5,2.0), gen=en*rnd(.44,.58);
    for(let k=0;k<kat;k++){
      if(duzen===1&&k%2===1) continue;
      const by=zY+k*katY+.06;
      D(new THREE.BoxGeometry(gen,.2,derin),0,by,boy/2+derin/2,BALKON_R);
      D(new THREE.BoxGeometry(gen,1.0,.09),0,by+.6,boy/2+derin,KORKULUK_R);
      D(new THREE.BoxGeometry(.09,1.0,derin),gen/2,by+.6,boy/2+derin/2,KORKULUK_R);
      D(new THREE.BoxGeometry(.09,1.0,derin),-gen/2,by+.6,boy/2+derin/2,KORKULUK_R);
      if(duzen===2){
        const gd=boy*rnd(.4,.52);
        D(new THREE.BoxGeometry(derin,.2,gd),en/2+derin/2,by,0,BALKON_R);
        D(new THREE.BoxGeometry(.09,1.0,gd),en/2+derin,by+.6,0,KORKULUK_R);
      }
    }
  }
  /* çatı: saçak, merdiven kulesi, su deposu */
  D(new THREE.BoxGeometry(en+1.5,.42,boy+1.5),0,tepe+.21,0,p.seri);
  D(new THREE.BoxGeometry(en+.9,.2,boy+.9),0,tepe+.5,0,0x2a2f3a);
  const mk=rnd(2.2,3.0);
  D(new THREE.BoxGeometry(mk,1.8,mk),rnd(-.2,.2)*en,tepe+1.3,rnd(-.2,.2)*boy,p.zemin);
  for(let i=0;i<ri(1,3);i++)
    D(new THREE.CylinderGeometry(.5,.5,1.0,10),rnd(-.3,.3)*en,tepe+1.0,rnd(-.3,.3)*boy,
      0xcfd3d8,0,0,Math.PI/2);
  return {cephe:birlestir(CB,false,true),detay:birlestir(CD,true,false),
          en,boy,yuk:tepe+2.6};
}
let APT_PROTO=null, aptCepheMat=null, aptDetayMat=null;
function apartmanHazirla(){
  const c=document.createElement("canvas"); c.width=256; c.height=256;
  const g=c.getContext("2d");
  g.fillStyle="#d7d2c6"; g.fillRect(0,0,256,256);
  for(let i=0;i<800;i++){ g.fillStyle="rgba(0,0,0,"+(Math.random()*.05)+")";
    g.fillRect(Math.random()*256,Math.random()*256,3,3); }
  g.fillStyle="#b6b0a2"; g.fillRect(0,0,256,12); g.fillRect(0,244,256,12);
  const n=3, bo=256/n, gen=bo*.5;
  for(let i=0;i<n;i++){
    const px=i*bo+(bo-gen)/2;
    g.fillStyle="#2a2f3c"; g.fillRect(px-4,70,gen+8,120);
    const gr=g.createLinearGradient(px,74,px,186);
    gr.addColorStop(0,"#3b4a5e"); gr.addColorStop(.55,"#1d2530"); gr.addColorStop(1,"#2c3441");
    g.fillStyle=gr; g.fillRect(px,74,gen,112);
    g.fillStyle="#2a2f3c"; g.fillRect(px+gen/2-2,74,4,112);
  }
  const t=new THREE.CanvasTexture(c);
  t.wrapS=t.wrapT=THREE.RepeatWrapping; t.encoding=THREE.sRGBEncoding; t.anisotropy=4;
  const c2=document.createElement("canvas"); c2.width=256; c2.height=256;
  const g2=c2.getContext("2d"); g2.fillStyle="#000"; g2.fillRect(0,0,256,256);
  for(let i=0;i<n;i++){ if(Math.random()<.45) continue;
    g2.fillStyle=pick(["#ffd9a0","#ffc06a","#cfe6ff","#ffe9c4"]);
    g2.fillRect(i*bo+(bo-gen)/2,74,gen,112); }
  const t2=new THREE.CanvasTexture(c2);
  t2.wrapS=t2.wrapT=THREE.RepeatWrapping;
  aptCepheMat=new THREE.MeshStandardMaterial({map:t,emissiveMap:t2,
    emissive:new THREE.Color(0xffd9a0),emissiveIntensity:0,roughness:.88,metalness:.04});
  winMats.push(aptCepheMat);
  aptDetayMat=new THREE.MeshStandardMaterial({vertexColors:true,roughness:.9,metalness:.03});
  APT_PROTO=[];
  const olcu=[[10,10],[13,11],[16,13],[20,15],[26,18],[34,22]];
  for(const o of olcu){ for(let v=0;v<2;v++) APT_PROTO.push(apartmanProto(o[0],o[1],ri(3,7))); }
}
/* parsele sığan en büyük prototipi seç */
function aptSec(en,boy){
  let iyi=-1, iyiAlan=-1;
  for(let i=0;i<APT_PROTO.length;i++){
    const pr=APT_PROTO[i];
    if(pr.en>en*.98||pr.boy>boy*.98) continue;
    const alan=pr.en*pr.boy;
    if(alan>iyiAlan||(alan===iyiAlan&&Math.random()<.5)){ iyiAlan=alan; iyi=i; }
  }
  return iyi;
}

const KURUM={eczane:yEczane,kahvehane:yKahvehane,dukkanlar:yDukkanlar,market:yMarket,
  karakol:yKarakol,hastane:yHastane,okul:yOkul,cami:yCami,benzinlik:yBenzinlik};
/* en küçük parsel ölçüsü (yerel en × derinlik) */
const KURUM_MIN={cami:[24,24],hastane:[30,20],okul:[32,16],benzinlik:[24,20],
  karakol:[18,14],market:[24,18],dukkanlar:[20,12],eczane:[12,12],kahvehane:[11,11]};
const KURUM_PLAN=[["cami",2],["hastane",1],["karakol",2],["okul",2],["benzinlik",2],
  ["market",3],["dukkanlar",5],["eczane",5],["kahvehane",6]];

const kurumSayac={}; let aptSayisi=0;

/* ═════════════════ İÇ MEKÂNLAR ═════════════════
   Her binaya ayrı iç mekân modellemek 470 bina için imkânsız. Bunun yerine
   üç iç mekân tipi haritanın dışında bir kez kuruluyor; kapıdan girildiğinde
   oyuncu oraya taşınıyor. Duvar çarpışması için ayrı bir dikdörtgen listesi
   var, çünkü şehrin ızgara tablosu harita dışını kapsamıyor. */
const IC_X=-300, IC_Z=420, IC_ARA=70;
const icRect={daire:[],dukkan:[],kurum:[]};
const icGiris={}, icKapi={};
const kapilar=[];
/* Dikkat: yp yerel koordinatı YTABAN ile dünyaya taşıyor. Çarpışma
   dikdörtgenleri de aynı kaydırmayı almalı; önce yerel bırakılmışlardı ve
   duvarlar görüntüde bir yerde, çarpışmada başka yerdeydi. */
function icDunya(x,z,w,d,tip){
  const e=YTABAN.elements;
  icRect[tip].push({x:e[12]+x-w/2,z:e[14]+z-d/2,w:w,d:d});
}
function icDuvar(tip,x,y,z,w,h,d,renk){
  yp(K_RENK(),kutuG(w,h,d),x,y+h/2,z,0,0,0,renk);
  icDunya(x,z,w,d,tip);
}
function icEsya(x,y,z,w,h,d,renk,carpisma,tip){
  yp(K_RENK(),kutuG(w,h,d),x,y+h/2,z,0,0,0,renk);
  if(carpisma) icDunya(x,z,w,d,tip);
}
/* boşluklu duvar: kapı ve geçişler için */
function icDuvarBoslukX(tip,x0,x1,z,bosMerkez,bosGen,h,kal,renk){
  const sol=bosMerkez-bosGen/2, sag=bosMerkez+bosGen/2;
  if(sol>x0) icDuvar(tip,(x0+sol)/2,0,z,sol-x0,h,kal,renk);
  if(x1>sag) icDuvar(tip,(sag+x1)/2,0,z,x1-sag,h,kal,renk);
}
function icDuvarBoslukZ(tip,z0,z1,x,bosMerkez,bosGen,h,kal,renk){
  const alt=bosMerkez-bosGen/2, ust=bosMerkez+bosGen/2;
  if(alt>z0) icDuvar(tip,x,0,(z0+alt)/2,kal,h,alt-z0,renk);
  if(z1>ust) icDuvar(tip,x,0,(ust+z1)/2,kal,h,z1-ust,renk);
}
function icMekanKur(){
  const H=2.9, KAL=.28, DUVAR=0xe6e1d4, ZEMIN=0x8a7355, KAPI=0x6b4a32;
  /* ── daire: hol + iki oda + mutfak ── */
  (()=>{
    const tip="daire", W=15, D=11, ox=IC_X, oz=IC_Z;
    trs(YTABAN,ox,0,oz,0,0,0);
    yp(K_RENK(),kutuG(W,.2,D),0,-.1,0,0,0,0,ZEMIN);
    icDuvar(tip,0,0,D/2,W,H,KAL,DUVAR);   /* giriş cephesi kapalı: çıkış tuşla */
    icDuvar(tip,0,0,-D/2,W,H,KAL,DUVAR);
    icDuvar(tip,-W/2,0,0,KAL,H,D,DUVAR);
    icDuvar(tip, W/2,0,0,KAL,H,D,DUVAR);
    icDuvarBoslukX(tip,-W/2,W/2,0,-W*.28,1.3,H,KAL,DUVAR);   /* hol ayrımı */
    icDuvarBoslukZ(tip,-D/2,0,0,-D*.28,1.3,H,KAL,DUVAR);     /* iki oda arası */
    /* eşya */
    icEsya(-W*.3,0,-D*.3,2.0,.5,1.5,0x8f5a4a,true,tip);       /* yatak */
    icEsya(-W*.3,.5,-D*.42,1.9,.28,.35,0xf2efe6,false,tip);   /* yastık */
    icEsya(-W*.42,0,-D*.05,.6,2.0,1.4,0x6b4a32,true,tip);     /* dolap */
    icEsya(W*.22,0,-D*.28,1.6,.75,.9,0x4a5a6b,true,tip);      /* masa */
    icEsya(W*.22,0,-D*.06,.5,.9,.5,0x7a5a3c,true,tip);        /* sandalye */
    icEsya(W*.3,0,D*.25,2.6,.7,.9,0x3c5a46,true,tip);         /* kanepe */
    icEsya(-W*.32,0,D*.28,2.4,.9,.7,0xbfb5a2,true,tip);       /* mutfak tezgâhı */
    icEsya(-W*.32,.9,D*.28,.5,.6,.5,0xa9aeb6,false,tip);
    yp(K_RENK(),kutuG(1.5,2.2,.1),0,1.1,D/2,0,0,0,KAPI);      /* kapı kanadı */
    icGiris[tip]={x:ox,z:oz+D/2-1.4};
    icKapi[tip]={x:ox,z:oz+D/2-.6};
  })();
  /* ── dükkân: satış alanı + tezgâh + depo ── */
  (()=>{
    const tip="dukkan", W=13, D=10, ox=IC_X, oz=IC_Z+IC_ARA;
    trs(YTABAN,ox,0,oz,0,0,0);
    yp(K_RENK(),kutuG(W,.2,D),0,-.1,0,0,0,0,0xbfb5a2);
    icDuvar(tip,0,0,D/2,W,H,KAL,DUVAR);
    icDuvar(tip,0,0,-D/2,W,H,KAL,DUVAR);
    icDuvar(tip,-W/2,0,0,KAL,H,D,DUVAR);
    icDuvar(tip, W/2,0,0,KAL,H,D,DUVAR);
    icDuvarBoslukX(tip,-W/2,W/2,-D*.20,W*.3,1.9,H,KAL,DUVAR); /* depo: derin ve geniş kapı */
    icEsya(0,0,D*.05,6.0,1.0,.8,0x6b4a32,true,tip);            /* tezgâh */
    icEsya(0,1.0,D*.05,5.6,.12,.9,0xd8d2c4,false,tip);
    /* Raflar görsel olarak ayrı ama çarpışmada tek blok: aralarında
       insanın sığmadığı ve erişilemeyen cepler kalıyordu. */
    for(const yan of [-1,1]){
      for(let i=0;i<3;i++)
        icEsya(yan*W*.36,0,-D*.05+i*1.6,.7,2.1,1.2,0x9aa0a8,false,tip);
      icDunya(yan*W*.36,-D*.05+1.6,.7,4.4,tip);
    }
    /* Koliler arka duvara dayıyor: ortada dursaydı arkasında insanın
       sığmadığı bir cep kalıyordu. */
    icEsya(-W*.2,0,-D/2+KAL/2+.32,1.4,1.2,.62,0x7a5a3c,true,tip);
    yp(K_RENK(),kutuG(1.8,2.3,.1),0,1.15,D/2,0,0,0,0x1d3440);
    icGiris[tip]={x:ox,z:oz+D/2-1.5};
    icKapi[tip]={x:ox,z:oz+D/2-.6};
  })();
  /* ── kurum: giriş holu + banko + bekleme ── */
  (()=>{
    const tip="kurum", W=18, D=13, ox=IC_X, oz=IC_Z+IC_ARA*2;
    trs(YTABAN,ox,0,oz,0,0,0);
    yp(K_RENK(),kutuG(W,.2,D),0,-.1,0,0,0,0,0xd8dcdc);
    icDuvar(tip,0,0,D/2,W,H,KAL,DUVAR);
    icDuvar(tip,0,0,-D/2,W,H,KAL,DUVAR);
    icDuvar(tip,-W/2,0,0,KAL,H,D,DUVAR);
    icDuvar(tip, W/2,0,0,KAL,H,D,DUVAR);
    icDuvarBoslukZ(tip,-D/2,D/2,W*.22,-D*.2,1.4,H,KAL,DUVAR);  /* koridor */
    icEsya(-W*.18,0,-D*.28,5.0,1.1,1.0,0x4a5a6b,true,tip);      /* banko */
    icEsya(-W*.18,1.1,-D*.28,5.2,.12,1.2,0xe6e1d4,false,tip);
    for(let i=0;i<4;i++)
      icEsya(-W*.3+i*2.2,0,D*.22,1.8,.5,.6,0x3c5a46,true,tip);  /* bekleme sıraları */
    icEsya(W*.36,0,0,.8,2.2,2.6,0x9aa0a8,true,tip);             /* dolap duvarı */
    yp(K_RENK(),kutuG(2.2,2.4,.1),0,1.2,D/2,0,0,0,KAPI);
    icGiris[tip]={x:ox,z:oz+D/2-1.7};
    icKapi[tip]={x:ox,z:oz+D/2-.7};
  })();
  trs(YTABAN,0,0,0,0,0,0);
  /* içerisi için sıcak ışık */
  for(const tip in icGiris){
    const l=new THREE.PointLight(0xffdca8,1.5,26,1.6);
    l.position.set(icGiris[tip].x,2.6,icGiris[tip].z-3);
    scene.add(l);
  }
}
/* bina kapısı kaydet: yerel +Z cepheye bakıyor.
   kurum alanı hangi KURUM olduğunu söyler ("hastane", "karakol"…); tip ise
   hangi iç mekâna açıldığını ("kurum", "dukkan", "daire"). Eskiden yalnız
   tip saklanıyordu ve haritadaki hastaneyi bulmanın yolu yoktu. */
function kapiEkle(tip,cx,cz,ry,derinlik,kurum){
  kapilar.push({x:cx+Math.sin(ry)*derinlik,z:cz+Math.cos(ry)*derinlik,tip,ry,
                kurum:kurum||null});
}
function kurumYerlestir(tip,L){
  kurumSayac[tip]=(kurumSayac[tip]||0)+1;
  const cx=L.x+L.w/2, cz=L.z+L.d/2;
  const bi=Math.floor(cx/CELL), bj=Math.floor(cz/CELL);
  /* giriş en yakın yola dönsün: yerel +Z cepheyi gösterir */
  let ry=0, en=L.w, boy=L.d, m=(bj+1)*CELL-cz;
  const dK=cz-bj*CELL, dD=(bi+1)*CELL-cx, dB=cx-bi*CELL;
  if(dK<m){ m=dK; ry=Math.PI; }
  if(dD<m){ m=dD; ry=Math.PI/2; }
  if(dB<m){ m=dB; ry=-Math.PI/2; }
  if(ry===Math.PI/2||ry===-Math.PI/2){ en=L.d; boy=L.w; }
  trs(YTABAN,cx,0,cz,0,ry,0);
  KURUM[tip](en*.92,boy*.92);
  kapiEkle(tip==="dukkanlar"||tip==="market"||tip==="eczane"||tip==="kahvehane"?"dukkan":"kurum",
           cx,cz,ry,boy/2+.9,tip);
}

function buildCity(){
  groundMat=new THREE.MeshStandardMaterial({map:roadTex(),roughness:.92,metalness:.02,color:0x9aa0b0});
  const ground=new THREE.Mesh(new THREE.PlaneGeometry(WORLD*1.4,WORLD*1.4),groundMat);
  ground.rotation.x=-Math.PI/2; ground.position.set(WORLD/2,0,WORLD/2);
  ground.receiveShadow=true; scene.add(ground);

  // deniz
  waterMat=new THREE.MeshStandardMaterial({map:waterTex(),color:0x9ec8dd,roughness:.22,metalness:.5,
    transparent:true,opacity:.95});
  const water=new THREE.Mesh(new THREE.PlaneGeometry(900,WORLD*1.4),waterMat);
  water.rotation.x=-Math.PI/2;
  water.position.set(SEA_I*CELL+ROAD/2+450,-.35,WORLD/2);
  scene.add(water);
  // rıhtım duvarı (araç denize düşmesin)
  /* Duvar 6 m idi: yüksek hızda araç içine saplanıp sıkışabiliyordu.
     Kalınlaştırıldı ve çarpışmada sert geri tepiyor. */
  addRect({x:SEA_I*CELL+ROAD/2,z:0,w:11,d:WORLD,rihtim:true,sert:true});
  const quay=new THREE.Mesh(new THREE.BoxGeometry(6,1.6,WORLD),
    new THREE.MeshStandardMaterial({color:0x6d6a62,roughness:.95}));
  quay.position.set(SEA_I*CELL+ROAD/2+3,.4,WORLD/2); quay.receiveShadow=true; castsShadow(quay);
  scene.add(quay);
  /* Liman. Her tekne kendi içinde tek mesh'e birleştiriliyor (sallanması için
     ayrı nesne olmak zorunda), iskele ve şamandıralar ise şehrin ortak
     kovalarına giriyor — böylece 16 tekne toplam 16 çizim çağrısı tutuyor. */
  /* DENIZ_X artık üstte, tek yerde tanımlı */
  const tekneMat=new THREE.MeshStandardMaterial({vertexColors:true,roughness:.65,metalness:.05});
  const TEKNE=[
    {uz:9, en:3.2,yuk:1.6,kab:[3,1.6,2.4],  ek:0},
    {uz:22,en:6.5,yuk:2.6,kab:[9,3.2,5],    ek:1},
    {uz:34,en:9,  yuk:3.4,kab:[8,3.6,7],    ek:1},
    {uz:8, en:2.6,yuk:1.2,kab:[2,.9,1.8],   ek:2}
  ];
  for(let k=0;k<16;k++){
    const t=pick(TEKNE), par=[];
    const govdeR=pick([0xd8d2c4,0x2f5f8f,0xb8452f,0x35604a,0x2a2f3c]);
    ekle(par,prizma(t.uz,t.en,t.uz*.82,t.en*.55,t.yuk),0,0,0,0,0,0,govdeR);
    ekle(par,new THREE.BoxGeometry(t.kab[0],t.kab[1],t.kab[2]),
      -t.uz*.12,t.yuk+t.kab[1]/2,0,0,0,0,0xece7d8);
    if(t.ek===1)
      ekle(par,new THREE.CylinderGeometry(.5,.6,2.4,10),
        -t.uz*.2,t.yuk+t.kab[1]+1.2,0,0,0,0,0xb8452f);
    else if(t.ek===2){
      ekle(par,new THREE.CylinderGeometry(.09,.11,8,8),0,t.yuk+4,0,0,0,0,0xd8cdb4);
      ekle(par,prizma(4.4,.12,.5,.12,6),1.8,t.yuk+.4,0,0,0,0,0xf2efe6);
    }
    const b=new THREE.Mesh(birlestir(par,true),tekneMat);
    b.position.set(DENIZ_X+rnd(14,150),0,rnd(30,WORLD-30));
    /* Araçlarla aynı yön kuralı: ileri = (cos ang, sin ang), rotation.y = -ang */
    b.userData={ph:rnd(0,9),ang:rnd(0,TAU),v:0,gemi:true,
      ad:t.uz>28?"Yük gemisi":(t.uz>18?"Vapur":(t.ek===2?"Yelkenli":"Balıkçı teknesi")),
      uz:t.uz,top:t.uz>28?9:(t.uz>18?12:15),guverte:t.yuk+.4};
    b.rotation.y=-b.userData.ang;
    castsShadow(b); boats.push(b); scene.add(b);
  }
  /* iskeleler ve şamandıralar: hareketsiz, ortak kovaya */
  trs(YTABAN,0,0,0,0,0,0);
  for(let k=0;k<3;k++){
    const z=WORLD*(.25+k*.25), uzunluk=rnd(26,40);
    yp(K_RENK(),new THREE.BoxGeometry(uzunluk,.5,5),
      DENIZ_X+uzunluk/2+3,.55,z,0,0,0,0x8a7355);
    for(let i=0;i<Math.floor(uzunluk/6);i++){
      yp(K_RENK(),new THREE.CylinderGeometry(.22,.26,2.2,8),
        DENIZ_X+4+i*6,-.3,z+2,0,0,0,0x6b5a43);
      yp(K_RENK(),new THREE.CylinderGeometry(.22,.26,2.2,8),
        DENIZ_X+4+i*6,-.3,z-2,0,0,0,0x6b5a43);
    }
  }
  for(let k=0;k<10;k++)
    yp(K_RENK(),new THREE.SphereGeometry(.55,10,8),
      DENIZ_X+rnd(20,180),.1,rnd(20,WORLD-20),0,0,0,pick([0xd94c4c,0xf0a500]));

  const slabs=[], parks=[], lots=[[],[],[],[]];
  for(let i=0;i<GRID;i++)for(let j=0;j<GRID;j++){
    if(i===SEA_I) continue;
    const x0=i*CELL+ROAD/2, z0=j*CELL+ROAD/2, w=CELL-ROAD, d=CELL-ROAD;
    const isPark=Math.random()<.14;
    if(isPark) parkHucre.add(i*GRID+j);
    (isPark?parks:slabs).push({x:x0,z:z0,w,d});
    if(isPark){ parkList.push({x:x0+w/2,z:z0+d/2}); continue; }
    const cols=ri(1,2), rows=ri(1,2), pad=3.2;
    const lw=(w-pad*2)/cols, ld=(d-pad*2)/rows;
    for(let a=0;a<cols;a++)for(let b=0;b<rows;b++){
      const gap=rnd(1.4,3.4);
      const bx=x0+pad+a*lw+gap/2, bz=z0+pad+b*ld+gap/2, bw=lw-gap, bd=ld-gap;
      const ci=Math.random()<.16?3:ri(0,2);
      lots[ci].push({x:bx,z:bz,w:bw,d:bd,h:CLASSES[ci].h*rnd(.85,1.25)});
      addRect({x:bx,z:bz,w:bw,d:bd});
    }
  }
  /* Kurum yapıları için parsel ayır: seçilenler genel blok listesinden çıkarılır,
     yerlerine eczane, hastane, karakol, cami … kurulur. */
  asama("apartman prototipleri"); apartmanHazirla();
  const tumLot=[];
  lots.forEach(arr=>arr.forEach(L=>tumLot.push(L)));
  for(let i=tumLot.length-1;i>0;i--){ const j=ri(0,i);
    const t=tumLot[i]; tumLot[i]=tumLot[j]; tumLot[j]=t; }
  for(const plan of KURUM_PLAN){
    const tip=plan[0], enAz=KURUM_MIN[tip];
    let kalan=plan[1];
    for(const L of tumLot){
      if(!kalan) break;
      if(L.ozel) continue;
      const buyuk=Math.max(L.w,L.d), kucuk=Math.min(L.w,L.d);
      if(buyuk<enAz[0]||kucuk<enAz[1]) continue;
      L.ozel=tip; kalan--;
    }
  }
  for(let ci=0;ci<lots.length;ci++) lots[ci]=lots[ci].filter(L=>!L.ozel);
  icMekanKur();
  asama("kurum yapıları");
  for(const L of tumLot) if(L.ozel) kurumYerlestir(L.ozel,L);
  kovalariBirlestir();

  for(let i=1;i<SEA_I;i++)for(let j=1;j<GRID;j++) roadNodes.push({x:i*CELL,z:j*CELL});

  const box=new THREE.BoxGeometry(1,1,1), o=new THREE.Object3D();
  const mk=(arr,color,h,y)=>{ if(!arr.length)return;
    const m=new THREE.InstancedMesh(box,new THREE.MeshStandardMaterial({color,roughness:.95}),arr.length);
    m.receiveShadow=true;
    arr.forEach((s,k)=>{ o.position.set(s.x+s.w/2,y,s.z+s.d/2); o.scale.set(s.w,h,s.d);
      o.rotation.set(0,0,0); o.updateMatrix(); m.setMatrixAt(k,o.matrix); });
    m.instanceMatrix.needsUpdate=true; scene.add(m); };
  mk(slabs,0x6a6f7d,.34,.17); mk(parks,0x3f6b46,.30,.15);

  /* Artık genel kutu blok yok: her parsele tasarlanmış apartmanın bir klonu
     düşüyor. Önce hangi parsele hangi prototip diye atanıyor, sonra prototip
     başına tek InstancedMesh kuruluyor. */
  const atama=[];
  for(let ci=0;ci<lots.length;ci++) for(const L of lots[ci]){
    const cx=L.x+L.w/2, cz=L.z+L.d/2;
    const bi=Math.floor(cx/CELL), bj=Math.floor(cz/CELL);
    let ry=0, m2=(bj+1)*CELL-cz;
    const dK=cz-bj*CELL, dD=(bi+1)*CELL-cx, dB=cx-bi*CELL;
    if(dK<m2){ m2=dK; ry=Math.PI; }
    if(dD<m2){ m2=dD; ry=Math.PI/2; }
    if(dB<m2){ m2=dB; ry=-Math.PI/2; }
    const dik=(ry===Math.PI/2||ry===-Math.PI/2);
    const pi=aptSec(dik?L.d:L.w, dik?L.w:L.d);
    if(pi<0) continue;
    atama.push({pi,cx,cz,ry});
    /* Kapı tetikleyicisi parselin çarpışma dikdörtgeninin dışında olmalı,
       aksi hâlde oyuncu ona hiç yaklaşlamıyor. */
    kapiEkle("daire",cx,cz,ry,(dik?L.w:L.d)/2+.9);
  }
  const renkT=new THREE.Color();
  APT_PROTO.forEach((pr,pi)=>{
    const liste=atama.filter(a=>a.pi===pi);
    if(!liste.length) return;
    const mc=new THREE.InstancedMesh(pr.cephe,aptCepheMat,liste.length);
    const md=new THREE.InstancedMesh(pr.detay,aptDetayMat,liste.length);
    castsShadow(mc); mc.receiveShadow=true;
    castsShadow(md); md.receiveShadow=true;
    liste.forEach((a,k)=>{
      o.position.set(a.cx,0,a.cz); o.rotation.set(0,a.ry,0); o.scale.set(1,1,1);
      o.updateMatrix();
      mc.setMatrixAt(k,o.matrix); md.setMatrixAt(k,o.matrix);
      renkT.setHSL(rnd(.04,.62),rnd(.04,.14),rnd(.56,.78));
      mc.setColorAt(k,renkT);
    });
    mc.instanceMatrix.needsUpdate=true; md.instanceMatrix.needsUpdate=true;
    if(mc.instanceColor) mc.instanceColor.needsUpdate=true;
    scene.add(mc); scene.add(md);
  });
  aptSayisi=atama.length;

  const dashes=[];
  for(let i=0;i<=SEA_I;i++) for(let j=0;j<GRID;j++) for(let k=0;k<8;k++){
    dashes.push({x:i*CELL,z:j*CELL+k*8+2,w:.34,d:3.2});
    if(j<=SEA_I) dashes.push({x:j*CELL+k*8+2,z:i*CELL,w:3.2,d:.34});
  }
  const dm=new THREE.InstancedMesh(new THREE.PlaneGeometry(1,1),
    new THREE.MeshBasicMaterial({color:0xd9c48d,transparent:true,opacity:.4}),dashes.length);
  dashes.forEach((s,k)=>{ o.position.set(s.x,.06,s.z); o.rotation.set(-Math.PI/2,0,0);
    o.scale.set(s.w,s.d,1); o.updateMatrix(); dm.setMatrixAt(k,o.matrix); });
  dm.instanceMatrix.needsUpdate=true; scene.add(dm);
  o.rotation.set(0,0,0);

  const pts=[];
  for(let i=1;i<=SEA_I;i++)for(let j=1;j<GRID;j++) pts.push({x:i*CELL-ROAD/2-1,z:j*CELL-ROAD/2-1});
  const pm=new THREE.InstancedMesh(new THREE.CylinderGeometry(.12,.16,6,6),
    new THREE.MeshStandardMaterial({color:0x3a4050,roughness:.7}),pts.length);
  castsShadow(pm);
  pts.forEach((p,k)=>{o.position.set(p.x,3,p.z);o.scale.set(1,1,1);o.updateMatrix();pm.setMatrixAt(k,o.matrix);});
  pm.instanceMatrix.needsUpdate=true; scene.add(pm);
  lampMat=new THREE.MeshStandardMaterial({color:0x1a1c26,emissive:new THREE.Color(0xffc07a),emissiveIntensity:0});
  const hm=new THREE.InstancedMesh(new THREE.SphereGeometry(.34,8,6),lampMat,pts.length);
  pts.forEach((p,k)=>{o.position.set(p.x,6.1,p.z);o.updateMatrix();hm.setMatrixAt(k,o.matrix);});
  hm.instanceMatrix.needsUpdate=true; scene.add(hm);
  poolMat=new THREE.MeshBasicMaterial({color:0xffb45e,transparent:true,opacity:0,depthWrite:false});
  const gm=new THREE.InstancedMesh(new THREE.CircleGeometry(4.6,14),poolMat,pts.length);
  pts.forEach((p,k)=>{o.position.set(p.x,.09,p.z);o.rotation.set(-Math.PI/2,0,0);o.updateMatrix();gm.setMatrixAt(k,o.matrix);});
  gm.instanceMatrix.needsUpdate=true; scene.add(gm); o.rotation.set(0,0,0);

  const trunks=[],crowns=[];
  parks.forEach(p=>{ for(let k=0;k<7;k++){ const x=p.x+rnd(4,p.w-4), z=p.z+rnd(4,p.d-4);
    trunks.push({x,z}); crowns.push({x,z,s:rnd(1.6,2.7)}); }});
  if(trunks.length){
    const tm=new THREE.InstancedMesh(new THREE.CylinderGeometry(.22,.3,3,5),
      new THREE.MeshStandardMaterial({color:0x4a3a2c,roughness:1}),trunks.length);
    trunks.forEach((p,k)=>{o.position.set(p.x,1.5,p.z);o.scale.set(1,1,1);o.updateMatrix();tm.setMatrixAt(k,o.matrix);});
    tm.instanceMatrix.needsUpdate=true; castsShadow(tm); scene.add(tm);
    const cm=new THREE.InstancedMesh(new THREE.IcosahedronGeometry(1,0),
      new THREE.MeshStandardMaterial({color:0x3d6b45,roughness:.95,flatShading:true}),crowns.length);
    crowns.forEach((p,k)=>{o.position.set(p.x,3.6,p.z);o.scale.set(p.s,p.s*.9,p.s);
      o.rotation.set(rnd(0,3),rnd(0,3),0);o.updateMatrix();cm.setMatrixAt(k,o.matrix);});
    cm.instanceMatrix.needsUpdate=true; castsShadow(cm); scene.add(cm);
  }
}

/* ═════════════════ modeller ═════════════════ */
const M=(c,r=.8)=>new THREE.MeshStandardMaterial({color:c,roughness:r,metalness:.02});

/* Alt yüzü bw×bd, üst yüzü tw×td olan kesik prizma. Araç camlığı ve
   insan gövdesi bununla çıkıyor; kutu yığını görüntüsünden kurtaran tek şey. */
function prizma(bw,bd,tw,td,h,kx,kz){
  kx=kx||0; kz=kz||0;
  const bx=bw/2,bz=bd/2,tx=tw/2,tz=td/2;
  const v=[-bx,0,-bz, bx,0,-bz, bx,0,bz, -bx,0,bz,
           kx-tx,h,kz-tz, kx+tx,h,kz-tz, kx+tx,h,kz+tz, kx-tx,h,kz+tz];
  const g=new THREE.BufferGeometry();
  g.setAttribute("position",new THREE.Float32BufferAttribute(v,3));
  g.setIndex([0,1,2, 0,2,3, 4,6,5, 4,7,6, 0,4,5, 0,5,1,
              1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0]);
  g.computeVertexNormals(); return g;
}

/* Geçici düğüm: parça matrisini hesaplamak için. */
const GQ=new THREE.Quaternion(), GE=new THREE.Euler(),
      GT=new THREE.Vector3(), GS=new THREE.Vector3();
function trs(out,x,y,z,rx,ry,rz,sx,sy,sz){
  GT.set(x,y,z); GE.set(rx||0,ry||0,rz||0); GQ.setFromEuler(GE);
  GS.set(sx===undefined?1:sx,sy===undefined?1:sy,sz===undefined?1:sz);
  return out.compose(GT,GQ,GS);
}

/* Geometri birleştirici. r128 çekirdeğinde BufferGeometryUtils yok.
   Bir aracın on parçasını tek mesh'e indirmenin tek yolu bu: siluet
   zenginleşirken çizim çağrısı artmıyor. */
function birlestir(parcalar,renkli,uvli){
  let n=0;
  const hazir=parcalar.map(p=>{
    let g=p.geo;
    if(g.index) g=g.toNonIndexed();
    if(!g.attributes.normal) g.computeVertexNormals();
    n+=g.attributes.position.count;
    return {g,m:p.m,renk:p.renk,uv:p.uv};
  });
  const pos=new Float32Array(n*3), nor=new Float32Array(n*3);
  const col=renkli?new Float32Array(n*3):null;
  const uvd=uvli?new Float32Array(n*2):null;
  const v=new THREE.Vector3(), nm=new THREE.Matrix3(), c=new THREE.Color();
  let o=0;
  for(const h of hazir){
    const A=h.g.attributes.position, B=h.g.attributes.normal;
    nm.getNormalMatrix(h.m);
    if(renkli) c.setHex(h.renk===undefined?0xffffff:h.renk);
    for(let i=0;i<A.count;i++){
      v.fromBufferAttribute(A,i).applyMatrix4(h.m);
      pos[o*3]=v.x; pos[o*3+1]=v.y; pos[o*3+2]=v.z;
      v.fromBufferAttribute(B,i).applyMatrix3(nm).normalize();
      nor[o*3]=v.x; nor[o*3+1]=v.y; nor[o*3+2]=v.z;
      if(renkli){ col[o*3]=c.r; col[o*3+1]=c.g; col[o*3+2]=c.b; }
      if(uvli){ const U=h.g.attributes.uv, tx=h.uv?h.uv[0]:1, ty=h.uv?h.uv[1]:1;
        uvd[o*2]=U?U.array[i*2]*tx:0; uvd[o*2+1]=U?U.array[i*2+1]*ty:0; }
      o++;
    }
  }
  const g=new THREE.BufferGeometry();
  g.setAttribute("position",new THREE.BufferAttribute(pos,3));
  g.setAttribute("normal",new THREE.BufferAttribute(nor,3));
  if(renkli) g.setAttribute("color",new THREE.BufferAttribute(col,3));
  if(uvli) g.setAttribute("uv",new THREE.BufferAttribute(uvd,2));
  return g;
}
/* birleştirme listesine parça ekle */
function ekle(liste,geo,x,y,z,rx,ry,rz,renk){
  liste.push({geo,m:trs(new THREE.Matrix4(),x,y,z,rx,ry,rz),renk});
}

function tuval2(w,h){ const c=document.createElement("canvas"); c.width=w; c.height=h;
  return {c,x:c.getContext("2d")}; }

/* ── yüz dokusu ──
   Yüz geometri değil doku: yayalar tek InstancedMesh'te çizildiği için
   göz-kaş-ağız ayrı mesh olsaydı kişi başına on çizim daha gelirdi.
   Taban beyaz: örnek rengi ten rengini veriyor. */
function yuzDoku(sakal){
  const {c,x:g}=tuval2(128,128);
  g.fillStyle="#ffffff"; g.fillRect(0,0,128,128);
  const mx=32, my=128-Math.round(.63*128);
  if(sakal){
    g.fillStyle="rgba(58,42,30,.55)";
    g.beginPath(); g.ellipse(mx,my+17,15,13,0,0,Math.PI*2); g.fill();
    g.fillStyle="#ffffff";
    g.beginPath(); g.ellipse(mx,my+10,8.5,5.5,0,0,Math.PI*2); g.fill();
  }
  [-7.5,7.5].forEach(dx=>{
    g.fillStyle="#f4efe6";
    g.beginPath(); g.ellipse(mx+dx,my,4.3,2.5,0,0,Math.PI*2); g.fill();
    g.fillStyle="#22303c"; g.beginPath(); g.arc(mx+dx,my,2.1,0,Math.PI*2); g.fill();
    g.fillStyle="#0c1116"; g.beginPath(); g.arc(mx+dx,my,1,0,Math.PI*2); g.fill();
  });
  g.strokeStyle="#3a2a1c"; g.lineWidth=1.7; g.lineCap="round";
  [-7.5,7.5].forEach(dx=>{ g.beginPath();
    g.moveTo(mx+dx-4.5,my-5.5); g.lineTo(mx+dx+4.5,my-5); g.stroke(); });
  g.strokeStyle="rgba(120,85,60,.42)"; g.lineWidth=1.3;
  g.beginPath(); g.moveTo(mx,my+1.5); g.lineTo(mx-1.3,my+7.5); g.lineTo(mx+1.5,my+8); g.stroke();
  g.strokeStyle="#7a4038"; g.lineWidth=1.4;
  g.beginPath(); g.moveTo(mx-4,my+12.5); g.lineTo(mx+4,my+12.5); g.stroke();
  const t=new THREE.CanvasTexture(c); t.encoding=THREE.sRGBEncoding; return t;
}
const YUZ=[yuzDoku(false),yuzDoku(true)];

/* lastik dişi ve jant kolu: düz silindir dönerken dönüyormuş gibi durmuyordu */
const LASTIK_DOKU=(()=>{ const {c,x:g}=tuval2(64,32);
  g.fillStyle="#181a1f"; g.fillRect(0,0,64,32);
  g.fillStyle="#0b0d10"; for(let i=0;i<8;i++) g.fillRect(i*8,0,4,32);
  g.fillStyle="#262a31"; g.fillRect(0,0,64,2); g.fillRect(0,30,64,2);
  const t=new THREE.CanvasTexture(c); t.wrapS=t.wrapT=THREE.RepeatWrapping;
  t.repeat.set(8,1); t.encoding=THREE.sRGBEncoding; return t; })();
const JANT_DOKU=(()=>{ const {c,x:g}=tuval2(128,128);
  g.fillStyle="#14161b"; g.fillRect(0,0,128,128);
  g.fillStyle="#b9bec6"; g.beginPath(); g.arc(64,64,58,0,Math.PI*2); g.fill();
  g.fillStyle="#2b3038";
  for(let i=0;i<6;i++){ const a=i/6*Math.PI*2;
    g.save(); g.translate(64,64); g.rotate(a);
    g.beginPath(); g.moveTo(-7,-14); g.lineTo(7,-14); g.lineTo(12,-54); g.lineTo(-12,-54);
    g.closePath(); g.fill(); g.restore(); }
  g.fillStyle="#d2d6dc"; g.beginPath(); g.arc(64,64,15,0,Math.PI*2); g.fill();
  g.fillStyle="#7d838c"; g.beginPath(); g.arc(64,64,7,0,Math.PI*2); g.fill();
  const t=new THREE.CanvasTexture(c); t.encoding=THREE.sRGBEncoding; return t; })();

/* ═════════════════ instanced altyapı ═════════════════ */
const RIG={root:new THREE.Object3D(),part:new THREE.Object3D(),m:new THREE.Matrix4(),
           col:new THREE.Color()};
const HIDDEN=new THREE.Matrix4().makeTranslation(0,-9999,0);
function rigMesh(geo,mat,count){
  const m=new THREE.InstancedMesh(geo,mat,count);
  m.frustumCulled=false; castsShadow(m); scene.add(m); return m;
}
function rigRoot(x,y,z,ry,rz){
  const R=RIG.root; R.position.set(x,y,z); R.rotation.set(0,ry,rz||0);
  R.scale.set(1,1,1); R.updateMatrix(); return R.matrix;
}
function rigPart(mesh,k,rootM,px,py,pz,rx,ry,rz,sx,sy,sz){
  const P=RIG.part;
  P.position.set(px,py,pz); P.rotation.set(rx||0,ry||0,rz||0);
  P.scale.set(sx===undefined?1:sx,sy===undefined?1:sy,sz===undefined?1:sz);
  P.updateMatrix();
  RIG.m.multiplyMatrices(rootM,P.matrix); mesh.setMatrixAt(k,RIG.m);
}
const rigHide=(mesh,k)=>mesh.setMatrixAt(k,HIDDEN);
function rigFlush(set){ for(const n in set){ const m=set[n];
  if(m&&m.isInstancedMesh) m.instanceMatrix.needsUpdate=true; } }
function rigColorFlush(set){ for(const n in set){ const m=set[n];
  if(m&&m.isInstancedMesh&&m.instanceColor) m.instanceColor.needsUpdate=true; } }

/* ═════════════════ YAYALAR ═════════════════
   İskelet: kalça → uyluk → baldır → ayak, gövde → üst kol → ön kol.
   Diz ve dirsek olmadan hiçbir yürüyüş insana benzemiyor. Yerel +Z ileri. */
const OLC={ayak:.10,baldir:.35,uyluk:.45,kalca:.90,govde:.50,ustKol:.28,onKol:.26};
const PEDN=Q.ped+2;          /* +1 taksi müşterisi, +1 oyuncu */
const PED_OYUNCU=PEDN-1, PED_MUSTERI=PEDN-2;

function pedGeoYap(){
  const kalca=prizma(.40,.26,.36,.24,.20); kalca.translate(0,-.16,0);
  const uyluk=prizma(.19,.20,.16,.17,OLC.uyluk); uyluk.translate(0,-OLC.uyluk,0);
  const baldir=prizma(.16,.17,.13,.14,OLC.baldir); baldir.translate(0,-OLC.baldir,0);
  const ayak=prizma(.17,.26,.15,.20,OLC.ayak,0,.03); ayak.translate(0,-OLC.ayak,.05);
  const govde=prizma(.38,.24,.45,.27,OLC.govde);
  const omuz=prizma(.45,.27,.42,.25,.09); omuz.translate(0,OLC.govde,0);
  const kafa=new THREE.SphereGeometry(.115,16,12); kafa.translate(0,.10,0);
  const sac=new THREE.SphereGeometry(.121,12,10); sac.scale(1,.78,1.03); sac.translate(0,.115,-.012);
  const ustKol=prizma(.135,.145,.12,.13,OLC.ustKol); ustKol.translate(0,-OLC.ustKol,0);
  const onKol=prizma(.12,.13,.105,.115,OLC.onKol); onKol.translate(0,-OLC.onKol,0);
  const el=new THREE.SphereGeometry(.055,8,6); el.scale(.85,1.1,.7); el.translate(0,-.295,0);
  return {kalca,uyluk,baldir,ayak,govde,omuz,kafa,sac,ustKol,onKol,el};
}
const PG=pedGeoYap();
const pedMesh={
  kalca :rigMesh(PG.kalca ,M(0xffffff,.9),PEDN),
  uylukL:rigMesh(PG.uyluk ,M(0xffffff,.9),PEDN), uylukR:rigMesh(PG.uyluk ,M(0xffffff,.9),PEDN),
  baldirL:rigMesh(PG.baldir,M(0xffffff,.9),PEDN),baldirR:rigMesh(PG.baldir,M(0xffffff,.9),PEDN),
  ayakL :rigMesh(PG.ayak  ,M(0xffffff,.7),PEDN), ayakR :rigMesh(PG.ayak  ,M(0xffffff,.7),PEDN),
  govde :rigMesh(PG.govde ,M(0xffffff,.86),PEDN),
  omuz  :rigMesh(PG.omuz  ,M(0xffffff,.86),PEDN),
  kafa0 :rigMesh(PG.kafa,new THREE.MeshStandardMaterial({map:YUZ[0],roughness:.88}),PEDN),
  kafa1 :rigMesh(PG.kafa,new THREE.MeshStandardMaterial({map:YUZ[1],roughness:.88}),PEDN),
  sac   :rigMesh(PG.sac   ,M(0xffffff,.95),PEDN),
  ustKolL:rigMesh(PG.ustKol,M(0xffffff,.86),PEDN),ustKolR:rigMesh(PG.ustKol,M(0xffffff,.86),PEDN),
  onKolL:rigMesh(PG.onKol ,M(0xffffff,.86),PEDN), onKolR:rigMesh(PG.onKol ,M(0xffffff,.86),PEDN),
  elL   :rigMesh(PG.el    ,M(0xffffff,.88),PEDN), elR   :rigMesh(PG.el    ,M(0xffffff,.88),PEDN)
};
const TEN=[0xf2dcc4,0xe8c6a6,0xd9ab86,0xc0906c,0x9d7050,0x7c5539];
const SACR=[0x241a12,0x100d0b,0x46301f,0x6b5136,0x9a7a45,0xb9b3ad,0x7a4326];
const USTR=[0x1b1d22,0x2f4a6b,0x7a2f34,0x3c5a46,0xd9d3c6,0x4a3f5c,0xc9702f,0x2b6b6b,0x8a8f99];
const ALTR=[0x2f3a52,0x3c4152,0x22252c,0x5a4a38,0x6b7180,0x1d2733];
const AYKR=[0x1a1a1e,0x2e2419,0xe0ddd6,0x3a3f4a];
function pedColors(k,kisaKol){
  const c=RIG.col, ten=pick(TEN), sac=pick(SACR), ust=pick(USTR),
        alt=pick(ALTR), ayk=pick(AYKR);
  pedMesh.kalca.setColorAt(k,c.setHex(alt));
  pedMesh.uylukL.setColorAt(k,c.setHex(alt)); pedMesh.uylukR.setColorAt(k,c.setHex(alt));
  pedMesh.baldirL.setColorAt(k,c.setHex(alt)); pedMesh.baldirR.setColorAt(k,c.setHex(alt));
  pedMesh.ayakL.setColorAt(k,c.setHex(ayk)); pedMesh.ayakR.setColorAt(k,c.setHex(ayk));
  pedMesh.govde.setColorAt(k,c.setHex(ust)); pedMesh.omuz.setColorAt(k,c.setHex(ust));
  pedMesh.ustKolL.setColorAt(k,c.setHex(ust)); pedMesh.ustKolR.setColorAt(k,c.setHex(ust));
  const kolR=kisaKol?ten:ust;
  pedMesh.onKolL.setColorAt(k,c.setHex(kolR)); pedMesh.onKolR.setColorAt(k,c.setHex(kolR));
  pedMesh.kafa0.setColorAt(k,c.setHex(ten)); pedMesh.kafa1.setColorAt(k,c.setHex(ten));
  pedMesh.elL.setColorAt(k,c.setHex(ten)); pedMesh.elR.setColorAt(k,c.setHex(ten));
  pedMesh.sac.setColorAt(k,c.setHex(sac));
}

const PMX=[]; for(let i=0;i<8;i++) PMX.push(new THREE.Matrix4());
/* Yürüyüş çevrimi. Faz biriktiriliyor — eski hâli sin(t × hız) kullandığı
   için hız her değiştiğinde bacaklar sıçrıyordu. Yürüyüş ve koşu ayrı iki
   animasyon değil, hıza göre sürekli karışım. */
function writePed(p,dt,sp){
  const k=p.k;
  if(!p.on){ for(const n in pedMesh) rigHide(pedMesh[n],k); return; }
  sp=sp||0;
  const olu=p.dead;
  let uylukL=0,uylukR=0,dizL=.06,dizR=.06,aykL=0,aykR=0,
      kolLx=0,kolRx=0,dirL=-.25,dirR=-.25,kolZ=.06,
      govdeRx=.03,govdeRy=0,govdeRz=0,kalcaRy=0,kalcaRz=0,bob=0,basRx=-.02,basRy=0;
  if(olu){
    uylukL=uylukR=.25; dizL=dizR=.7; dirL=dirR=-.5;
  } else if(sp>.35){
    const hk=Math.min(clamp(sp/3.2,0,1.9),1.9);
    p.faz+=dt*(1.6+sp*1.9);
    const f=p.faz, A=.30+.34*hk, K=.45+.72*hk, KOL=.20+.31*hk;
    const kosF=clamp((sp-3.6)/2.6,0,1);
    const fL=f, fR=f+Math.PI;
    uylukL=-Math.sin(fL)*A; uylukR=-Math.sin(fR)*A;
    /* diz yalnız öne savrulurken bükülür, geçiş anında tepe yapar */
    dizL=.06+K*Math.pow(Math.max(0,Math.cos(fL+.55)),1.4);
    dizR=.06+K*Math.pow(Math.max(0,Math.cos(fR+.55)),1.4);
    aykL=-(uylukL+dizL)*.55+Math.sin(fL+1.1)*(.14+kosF*.16);
    aykR=-(uylukR+dizR)*.55+Math.sin(fR+1.1)*(.14+kosF*.16);
    kolLx=Math.sin(fL)*KOL; kolRx=Math.sin(fR)*KOL;   /* kollar bacakların tersi */
    dirL=-(.26+kosF*.78+Math.max(0,Math.sin(fL))*(.26+kosF*.12));
    dirR=-(.26+kosF*.78+Math.max(0,Math.sin(fR))*(.26+kosF*.12));
    kolZ=.06+kosF*.10;
    govdeRx=.045+kosF*.16;
    govdeRy=Math.sin(f)*(.09+kosF*.08);
    govdeRz=Math.sin(f*2)*(.02+kosF*.03);
    kalcaRy=-Math.sin(f)*(.07+kosF*.06);
    kalcaRz=Math.sin(f)*(.035+kosF*.035);
    bob=(.028+kosF*.047)*(.5+.5*Math.cos(2*f))+(kosF>0?Math.max(0,Math.sin(f*2))*.03*kosF:0);
    basRx=-govdeRx*.7; basRy=-govdeRy*.45;
  } else {
    p.faz+=dt*1.1;
    const nf=Math.sin(p.faz*1.3)*.5+.5;
    govdeRx=.02+nf*.012; govdeRy=Math.sin(p.faz*.55)*.045;
    kalcaRy=Math.sin(p.faz*.55)*-.03; bob=nf*.006;
    basRy=Math.sin(p.faz*.42)*.10;
    dizL=dizR=.05; dirL=dirR=-.22-nf*.03;
  }

  const kokM=trs(PMX[0],p.x,p.y+bob,p.z,0,-p.ang+Math.PI/2,olu?Math.PI/2:0,
                 p.genis,p.boy,p.genis);
  /* bacaklar */
  const kalcaM=PMX[1].multiplyMatrices(kokM,trs(PMX[7],0,OLC.kalca,0,0,kalcaRy,kalcaRz));
  pedMesh.kalca.setMatrixAt(k,kalcaM);
  let a=PMX[2].multiplyMatrices(kalcaM,trs(PMX[7],-.105,-.06,0,uylukL,0,0));
  pedMesh.uylukL.setMatrixAt(k,a);
  let b=PMX[3].multiplyMatrices(a,trs(PMX[7],0,-OLC.uyluk,0,dizL,0,0));
  pedMesh.baldirL.setMatrixAt(k,b);
  pedMesh.ayakL.setMatrixAt(k,PMX[4].multiplyMatrices(b,trs(PMX[7],0,-OLC.baldir,0,aykL,0,0)));
  a=PMX[2].multiplyMatrices(kalcaM,trs(PMX[7],.105,-.06,0,uylukR,0,0));
  pedMesh.uylukR.setMatrixAt(k,a);
  b=PMX[3].multiplyMatrices(a,trs(PMX[7],0,-OLC.uyluk,0,dizR,0,0));
  pedMesh.baldirR.setMatrixAt(k,b);
  pedMesh.ayakR.setMatrixAt(k,PMX[4].multiplyMatrices(b,trs(PMX[7],0,-OLC.baldir,0,aykR,0,0)));
  /* gövde */
  const govdeM=PMX[1].multiplyMatrices(kokM,trs(PMX[7],0,OLC.kalca,0,govdeRx,govdeRy,govdeRz));
  pedMesh.govde.setMatrixAt(k,govdeM);
  pedMesh.omuz.setMatrixAt(k,govdeM);
  const basM=PMX[5].multiplyMatrices(govdeM,trs(PMX[7],0,OLC.govde+.19,0,basRx,basRy,0));
  if(p.yuz){ pedMesh.kafa1.setMatrixAt(k,basM); rigHide(pedMesh.kafa0,k); }
  else     { pedMesh.kafa0.setMatrixAt(k,basM); rigHide(pedMesh.kafa1,k); }
  if(p.sacli) pedMesh.sac.setMatrixAt(k,basM); else rigHide(pedMesh.sac,k);
  /* kollar */
  a=PMX[5].multiplyMatrices(govdeM,trs(PMX[7],-.245,OLC.govde-.02,0,kolLx,0,-kolZ));
  pedMesh.ustKolL.setMatrixAt(k,a);
  b=PMX[6].multiplyMatrices(a,trs(PMX[7],0,-OLC.ustKol,0,dirL,0,0));
  pedMesh.onKolL.setMatrixAt(k,b); pedMesh.elL.setMatrixAt(k,b);
  a=PMX[5].multiplyMatrices(govdeM,trs(PMX[7],.245,OLC.govde-.02,0,kolRx,0,kolZ));
  pedMesh.ustKolR.setMatrixAt(k,a);
  b=PMX[6].multiplyMatrices(a,trs(PMX[7],0,-OLC.ustKol,0,dirR,0,0));
  pedMesh.onKolR.setMatrixAt(k,b); pedMesh.elR.setMatrixAt(k,b);
}

/* ── dört ayaklılar ── */
const DOGD={body:[.78,.36,.32],bodyY:.46,head:[.3,.28,.26],headP:[.48,.6,0],
  snout:[.2,.14,.16],snoutP:[.66,.54,0],tail:[.34,.08,.08],tailP:[-.38,.56,0],
  leg:[.11,.42,.12],legY:.42,legX:.28,legZ:.13,swing:.8,rough:.9};
const CATD={body:[.46,.2,.2],bodyY:.26,head:[.19,.17,.17],headP:[.3,.36,0],
  tail:[.3,.05,.05],tailP:[-.24,.32,0],
  leg:[.06,.24,.07],legY:.24,legX:.16,legZ:.07,swing:.8,rough:.9};
function quadRig(d,count){
  const bg=new THREE.BoxGeometry(d.body[0],d.body[1],d.body[2]);
  const hg=new THREE.BoxGeometry(d.head[0],d.head[1],d.head[2]);
  const tg=new THREE.BoxGeometry(d.tail[0],d.tail[1],d.tail[2]); tg.translate(-d.tail[0]/2,0,0);
  const lg=new THREE.BoxGeometry(d.leg[0],d.leg[1],d.leg[2]);    lg.translate(0,-d.leg[1]/2,0);
  const r={d,body:rigMesh(bg,M(0xffffff),count),head:rigMesh(hg,M(0xffffff),count),
    tail:rigMesh(tg,M(0xffffff),count),
    l1:rigMesh(lg,M(0xffffff,d.rough),count),l2:rigMesh(lg,M(0xffffff,d.rough),count),
    l3:rigMesh(lg,M(0xffffff,d.rough),count),l4:rigMesh(lg,M(0xffffff,d.rough),count)};
  if(d.snout){ const sg=new THREE.BoxGeometry(d.snout[0],d.snout[1],d.snout[2]);
    r.snout=rigMesh(sg,M(0xffffff,d.rough),count); }
  return r;
}
function quadColor(rig,k,col){
  const c=RIG.col.setHex(col);
  rig.body.setColorAt(k,c); rig.head.setColorAt(k,c); rig.tail.setColorAt(k,c);
  rig.l1.setColorAt(k,c); rig.l2.setColorAt(k,c); rig.l3.setColorAt(k,c); rig.l4.setColorAt(k,c);
  if(rig.snout) rig.snout.setColorAt(k,c);
}
function writeQuad(rig,a,time,sp){
  const d=rig.d, rootM=rigRoot(a.x,zeminY(a.x,a.z),a.z,-a.ang+Math.PI/2,0);
  const s=clamp(sp/3,0,1.5), sw=Math.sin(time*sp*3.2), sg=d.swing;
  rigPart(rig.body,a.k,rootM,0,d.bodyY,0);
  rigPart(rig.head,a.k,rootM,d.headP[0],d.headP[1],d.headP[2]);
  if(rig.snout) rigPart(rig.snout,a.k,rootM,d.snoutP[0],d.snoutP[1],d.snoutP[2]);
  rigPart(rig.tail,a.k,rootM,d.tailP[0],d.tailP[1],d.tailP[2],0,Math.sin(time*7)*.5,0);
  rigPart(rig.l1,a.k,rootM, d.legX,d.legY, d.legZ, sw*sg*s);
  rigPart(rig.l2,a.k,rootM, d.legX,d.legY,-d.legZ,-sw*sg*s);
  rigPart(rig.l3,a.k,rootM,-d.legX,d.legY, d.legZ,-sw*sg*s);
  rigPart(rig.l4,a.k,rootM,-d.legX,d.legY,-d.legZ, sw*sg*s);
}

/* ═════════════════ ARAÇLAR ═════════════════
   +X ileri. Her sınıfın parçaları üç mesh'e birleştiriliyor: boya (örnek
   rengiyle boyanır), detay (cam/tampon/krom) ve lamba. Yedi gerçek siluet
   toplam 30 civarı çizim çağrısına sığıyor. */
const VCLASS=[
  {id:"hatchback",n:"Hatchback",acc:19,top:36,grip:1.02,mass:.95,
   uz:3.92,en:1.74,yer:.16,gY:.62,kUz:.50,kY:.70,kKay:-.04,ustOran:.60,arka:"kesik",ray:0,kap:0,R:.31},
  {id:"crossover",n:"Crossover",acc:17,top:34,grip:.98,mass:1.1,
   uz:4.14,en:1.82,yer:.26,gY:.70,kUz:.48,kY:.78,kKay:-.04,ustOran:.62,arka:"kesik",ray:1,kap:1,R:.35},
  {id:"sedan",n:"Sedan",acc:21,top:40,grip:1.10,mass:1.0,
   uz:4.62,en:1.78,yer:.14,gY:.60,kUz:.42,kY:.62,kKay:-.10,ustOran:.52,arka:"bagajlı",ray:0,kap:0,R:.32},
  {id:"minibus",n:"Minibüs",acc:11,top:26,grip:.78,mass:1.5,
   uz:5.10,en:1.92,yer:.22,gY:.74,kUz:.74,kY:1.12,kKay:.02,ustOran:.92,arka:"dik",ray:1,kap:0,R:.34},
  {id:"kamyonet",n:"Kamyonet",acc:13,top:29,grip:.85,mass:1.35,
   uz:4.86,en:1.88,yer:.30,gY:.72,kUz:.32,kY:.82,kKay:.24,ustOran:.80,arka:"kasa",ray:0,kap:1,R:.37},
  {id:"panelvan",n:"Panelvan",acc:12,top:28,grip:.82,mass:1.4,
   uz:4.70,en:1.86,yer:.20,gY:.72,kUz:.68,kY:1.06,kKay:.08,ustOran:.90,arka:"dik",ray:0,kap:0,R:.34},
  {id:"spor",n:"Spor",acc:27,top:47,grip:1.18,mass:.85,
   uz:4.30,en:1.84,yer:.10,gY:.52,kUz:.40,kY:.52,kKay:-.06,ustOran:.50,arka:"kesik",ray:0,kap:0,R:.34}
];
const CARCOL=[0xb8452f,0x2f5fb8,0xd0a83c,0x3f8f60,0xa8adb8,0x7a3f9c,0x2a2f3c,0xd8d3c6,
              0xbfae99,0xe6e3dc,0x24365e];
const CARN=Q.car+4;
const CAM=0x0e131b, SIYAH=0x1a1d24, KROM=0xb9bec6;

function aracGeoYap(s){
  const B=[],D=[],F=[],S=[];
  const uz=s.uz, en=s.en, tabanY=s.yer+s.R*.55, gY=s.gY;
  const kUz=uz*s.kUz, kY=s.kY, kayX=uz*s.kKay, ustUz=kUz*s.ustOran;
  /* gövde */
  ekle(B,prizma(uz,en*.94,uz*.97,en,gY),0,tabanY,0);
  ekle(D,prizma(uz*.99,en*.9,uz*.99,en*.9,.2),0,tabanY+.05,0,undefined,undefined,undefined,SIYAH);
  /* camlık */
  ekle(D,prizma(kUz,en*.96,ustUz,en*.80,kY,-kUz*.05,0),kayX,tabanY+gY,0,0,0,0,CAM);
  ekle(B,prizma(ustUz*1.02,en*.81,ustUz*1.02,en*.81,.08),kayX-kUz*.05,tabanY+gY+kY,0);
  /* A ve C direkleri: dört köşede ince ve eğik */
  const ustX0=kayX-kUz*.05;
  [[1,1],[1,-1],[-1,1],[-1,-1]].forEach(q=>{
    const altX=kayX+q[0]*(kUz/2-.05), altZ=q[1]*en*.47;
    const usX=ustX0+q[0]*(ustUz/2-.05), usZ=q[1]*en*.385;
    ekle(B,prizma(.10,.09,.10,.09,kY,usX-altX,usZ-altZ),altX,tabanY+gY,altZ);
  });
  /* arka biçim */
  if(s.arka==="bagajlı") ekle(B,prizma(uz*.28,en*.96,uz*.26,en*.92,.28),-uz*.34,tabanY+gY,0);
  if(s.arka==="kasa"){
    const kx=uz*.40;
    ekle(B,prizma(kx,en*.96,kx,en*.96,.5),-uz*.25,tabanY+gY,0);
    [-1,1].forEach(sz=>ekle(B,prizma(kx,.11,kx,.11,.42),-uz*.25,tabanY+gY+.5,sz*en*.47));
    ekle(B,prizma(.11,en*.96,.11,en*.96,.42),-uz*.25-kx/2,tabanY+gY+.5,0);
  }
  if(s.id==="panelvan") [-1,1].forEach(sz=>
    ekle(B,prizma(kUz*.5,.06,kUz*.5,.06,kY*.82),kayX-kUz*.2,tabanY+gY,sz*en*.47));
  /* çamurluk kaplaması */
  if(s.kap) [uz*.32,-uz*.32].forEach(dx=>[-1,1].forEach(sz=>
    ekle(D,prizma(s.R*2.5,.16,s.R*2.5,.16,.30),dx,s.R*1.35,sz*(en*.5+.02),
      undefined,undefined,undefined,SIYAH)));
  /* tavan rayı */
  if(s.ray) [-1,1].forEach(sz=>ekle(D,prizma(ustUz*.82,.09,ustUz*.82,.09,.07),
    kayX-kUz*.05,tabanY+gY+kY,sz*en*.30,undefined,undefined,undefined,SIYAH));
  /* tamponlar, ızgara, aynalar */
  ekle(D,prizma(.22,en*.98,.22,en*.98,.26), uz/2-.10,tabanY+.14,0,0,0,0,SIYAH);
  ekle(D,prizma(.22,en*.98,.22,en*.98,.26),-uz/2+.10,tabanY+.14,0,0,0,0,SIYAH);
  ekle(D,prizma(.10,en*.52,.10,en*.52,.20), uz/2-.02,tabanY+gY*.38,0,0,0,0,KROM);
  [-1,1].forEach(sz=>{
    const my=tabanY+gY+kY*.28, mx=kayX+kUz*.40;
    ekle(D,prizma(.10,.05,.10,.05,.045),mx,my,sz*(en*.48),0,0,0,SIYAH);
    ekle(D,prizma(.17,.07,.17,.07,.11),mx,my,sz*(en*.52+.05),0,0,0,SIYAH);
  });
  /* farlar ve stoplar */
  [-1,1].forEach(sz=>ekle(F,prizma(.14,.46,.14,.46,.20),uz/2-.05,tabanY+gY*.62,sz*en*.28,
    0,0,0,0xfff4d8));
  const stopBoy=s.arka==="dik"?[.12,.20,.48]:[.12,.42,.22];
  [-1,1].forEach(sz=>ekle(S,prizma(stopBoy[0],stopBoy[1],stopBoy[0],stopBoy[1],stopBoy[2]),
    -uz/2+.04,tabanY+gY*.58,sz*en*.32,0,0,0,0xff3546));
  return {boya:birlestir(B,false),detay:birlestir(D,true),
          far:birlestir(F,true),stop:birlestir(S,true),
          tabanY,dingil:uz*.32,tekZ:en*.5-.02,R:s.R,
          sirenY:tabanY+gY+kY+.1};
}

const carMat={
  boya :new THREE.MeshStandardMaterial({roughness:.28,metalness:.6}),
  detay:new THREE.MeshStandardMaterial({vertexColors:true,roughness:.35,metalness:.45}),
  far  :new THREE.MeshStandardMaterial({vertexColors:true,emissive:new THREE.Color(0xfff0cc),
          emissiveIntensity:1.2,roughness:.2}),
  stop :new THREE.MeshStandardMaterial({vertexColors:true,emissive:new THREE.Color(0xff2a3c),
          emissiveIntensity:.9,roughness:.3}),
  lastik:new THREE.MeshStandardMaterial({map:LASTIK_DOKU,roughness:.95}),
  jant :new THREE.MeshStandardMaterial({map:JANT_DOKU,roughness:.35,metalness:.6}),
  sirR :new THREE.MeshStandardMaterial({color:0xff2a3c,emissive:new THREE.Color(0xff2a3c),
          emissiveIntensity:2,roughness:.4}),
  sirB :new THREE.MeshStandardMaterial({color:0x2a7cff,emissive:new THREE.Color(0x2a7cff),
          emissiveIntensity:2,roughness:.4})
};
const SINIF=VCLASS.map(s=>{
  const g=aracGeoYap(s);
  return {s,g,
    boya :rigMesh(g.boya ,carMat.boya ,CARN),
    detay:rigMesh(g.detay,carMat.detay,CARN),
    far  :rigMesh(g.far  ,carMat.far  ,CARN),
    stop :rigMesh(g.stop ,carMat.stop ,CARN)};
});
VCLASS.forEach((s,i)=>{ s.idx=i; });
/* tekerlek: eksen Z'de, dönüş Z etrafında, direksiyon Y etrafında */
const LASTIK_G=(()=>{ const g=new THREE.CylinderGeometry(1,1,.26,20); g.rotateX(Math.PI/2); return g; })();
const JANT_G=(()=>{ const g=new THREE.CylinderGeometry(.64,.64,.28,16); g.rotateX(Math.PI/2); return g; })();
const tekMesh={
  lastik:rigMesh(LASTIK_G,carMat.lastik,CARN*4),
  jant  :rigMesh(JANT_G  ,carMat.jant  ,CARN*4)
};
const SIREN_G=new THREE.BoxGeometry(.34,.14,.5);
const sirenMesh={ s1:rigMesh(SIREN_G,carMat.sirR,CARN), s2:rigMesh(SIREN_G,carMat.sirB,CARN) };

const CMX=[new THREE.Matrix4(),new THREE.Matrix4(),new THREE.Matrix4()];
function tekerYaz(mesh,idx,kokM,px,py,pz,direksiyon,donus,olcek){
  const A=CMX[1].makeRotationY(direksiyon||0);
  A.multiply(CMX[2].makeRotationZ(donus||0));
  A.scale(GS.set(olcek,olcek,olcek));
  A.setPosition(px,py,pz);
  mesh.setMatrixAt(idx,CMX[0].multiplyMatrices(kokM,A));
}
function writeCar(c){
  const k=c.k, S=SINIF[c.cl.idx];
  if(!c.on){
    for(const q of SINIF){ rigHide(q.boya,k); rigHide(q.detay,k); rigHide(q.far,k); rigHide(q.stop,k); }
    rigHide(sirenMesh.s1,k); rigHide(sirenMesh.s2,k);
    for(let i=0;i<4;i++){ rigHide(tekMesh.lastik,k*4+i); rigHide(tekMesh.jant,k*4+i); }
    return;
  }
  /* Gövde virajda yatıyor (süspansiyon), tekerlekler yatmıyor: bu yüzden
     iki ayrı kök matrisi var. */
  const govdeM=rigRoot(c.x,c.y||0,c.z,-c.ang-(c.drift||0),c.yat||0).clone();
  for(const q of SINIF){
    if(q===S){ q.boya.setMatrixAt(k,govdeM); q.detay.setMatrixAt(k,govdeM);
               q.far.setMatrixAt(k,govdeM); q.stop.setMatrixAt(k,govdeM); }
    else { rigHide(q.boya,k); rigHide(q.detay,k); rigHide(q.far,k); rigHide(q.stop,k); }
  }
  const kokM=rigRoot(c.x,c.y||0,c.z,-c.ang-(c.drift||0),0);
  const g=S.g, R=g.R, o=R;
  tekerYaz(tekMesh.lastik,k*4  ,kokM, g.dingil,R, g.tekZ,c.steer,c.spin,o);
  tekerYaz(tekMesh.lastik,k*4+1,kokM, g.dingil,R,-g.tekZ,c.steer,c.spin,o);
  tekerYaz(tekMesh.lastik,k*4+2,kokM,-g.dingil,R, g.tekZ,0,c.spin,o);
  tekerYaz(tekMesh.lastik,k*4+3,kokM,-g.dingil,R,-g.tekZ,0,c.spin,o);
  tekerYaz(tekMesh.jant,k*4  ,kokM, g.dingil,R, g.tekZ+.015,c.steer,c.spin,o);
  tekerYaz(tekMesh.jant,k*4+1,kokM, g.dingil,R,-g.tekZ-.015,c.steer,c.spin,o);
  tekerYaz(tekMesh.jant,k*4+2,kokM,-g.dingil,R, g.tekZ+.015,0,c.spin,o);
  tekerYaz(tekMesh.jant,k*4+3,kokM,-g.dingil,R,-g.tekZ-.015,0,c.spin,o);
  if(c.cop){ rigPart(sirenMesh.s1,k,govdeM,-.1,g.sirenY,.42);
             rigPart(sirenMesh.s2,k,govdeM,-.1,g.sirenY,-.42); }
  else { rigHide(sirenMesh.s1,k); rigHide(sirenMesh.s2,k); }
}
function carFlush(){
  for(const q of SINIF){ q.boya.instanceMatrix.needsUpdate=true;
    q.detay.instanceMatrix.needsUpdate=true; q.far.instanceMatrix.needsUpdate=true;
    q.stop.instanceMatrix.needsUpdate=true; }
  rigFlush(tekMesh); rigFlush(sirenMesh);
}

/* ═════════════════ aktörler ═════════════════ */
const birdObj=new THREE.Object3D();
const DIRS=[{x:1,z:0},{x:-1,z:0},{x:0,z:1},{x:0,z:-1}];
const LO={x:0,z:0};
const laneOff=(d,o)=>{ o.x=-d.z*LANE; o.z=d.x*LANE; return o; };
const boats=[];
let player, cars=[], peds=[], dogs=[], cats=[], birds=null, birdData=[], rain=null;
let dogRig=null, catRig=null, playerPed=null;
let inCar=null, hp=100, wanted=0, crimeT=0, hour=18.3, weather="clear", wxT=0, money=0, nightF=0;

function newCar(k,cop,on){
  const cl=cop?VCLASS[2]:pick(VCLASS);          /* devriye sedan */
  const d=pick(DIRS), i=ri(1,SEA_I-1), j=ri(1,GRID-1); laneOff(d,LO);
  SINIF[cl.idx].boya.setColorAt(k,RIG.col.setHex(cop?0x1c2740:pick(CARCOL)));
  return {k,on:!!on,cl,cop:!!cop,i,j,dir:d,ang:Math.atan2(d.z,d.x),
    x:i*CELL+LO.x-d.x*rnd(6,40), z:j*CELL+LO.z-d.z*rnd(6,40),
    y:0,v:0,sp:rnd(9,15),hp:100,dead:false,drift:0,spin:0,steer:0,chase:false,
    yat:0,vites:1,vitesT:0,pedal:0,bekle:0};
}
function spawnCop(){
  for(const c of cars){
    if(!c.cop||c.on) continue;
    const d=pick(DIRS); laneOff(d,LO);
    c.on=true; c.dead=false; c.hp=100; c.v=0; c.drift=0; c.steer=0; c.chase=false;
    c.dir=d; c.ang=Math.atan2(d.z,d.x);
    const spot=roadSpot(90);
    c.x=clamp(spot.x,20,SEA_I*CELL-20);
    c.z=clamp(spot.z,20,WORLD-20);
    syncGrid(c);
    return c;
  }
  return null;
}
/* ════ kaldırım şeridi ════
   Yayalar artık serbest dolaşmıyor; blok çevresindeki kaldırımı takip
   ediyor, karşıya sadece geçiş yaparak geçiyorlar. Kenar numarası saat
   yönünde: 0 kuzey, 1 doğu, 2 güney, 3 batı. */
const KALDIRIM_IC=1.7;
const KENAR_ACI=[0,Math.PI/2,Math.PI,-Math.PI/2];
function kaldirimKutu(ci,cj,o){
  o.ax=ci*CELL+ROAD/2+KALDIRIM_IC; o.bx=ci*CELL+CELL-ROAD/2-KALDIRIM_IC;
  o.az=cj*CELL+ROAD/2+KALDIRIM_IC; o.bz=cj*CELL+CELL-ROAD/2-KALDIRIM_IC;
  return o;
}
const KB={ax:0,bx:0,az:0,bz:0};
function kaldirimNokta(p,o){
  kaldirimKutu(p.ci,p.cj,KB);
  if(p.kenar===0){ o.x=KB.ax+(KB.bx-KB.ax)*p.u; o.z=KB.az; }
  else if(p.kenar===1){ o.x=KB.bx; o.z=KB.az+(KB.bz-KB.az)*p.u; }
  else if(p.kenar===2){ o.x=KB.bx-(KB.bx-KB.ax)*p.u; o.z=KB.bz; }
  else { o.x=KB.ax; o.z=KB.bz-(KB.bz-KB.az)*p.u; }
  return o;
}
const gecerliBlok=(i,j)=>i>=0&&j>=0&&i<GRID&&j<GRID&&i!==SEA_I;
function kaldirimaYerlestir(p,yakinX,yakinZ){
  for(let deneme=0;deneme<24;deneme++){
    let i,j;
    if(yakinX===undefined){ i=ri(0,GRID-1); j=ri(0,GRID-1); }
    else { i=clamp(Math.round(yakinX/CELL)+ri(-2,2),0,GRID-1);
           j=clamp(Math.round(yakinZ/CELL)+ri(-2,2),0,GRID-1); }
    if(!gecerliBlok(i,j)) continue;
    p.ci=i; p.cj=j; p.kenar=ri(0,3); p.u=rnd(.05,.95); p.yon=Math.random()<.5?1:-1;
    p.gec=null; p.dead=false; p.deadT=0; p.fear=0; p.y=.34;
    kaldirimNokta(p,p); p.ang=KENAR_ACI[p.kenar]+(p.yon<0?Math.PI:0);
    return p;
  }
  p.ci=1; p.cj=1; p.kenar=0; p.u=.5; p.yon=1; p.gec=null;
  kaldirimNokta(p,p); return p;
}
/* karşıya geçiş: bulunduğu kenardan dışa doğru komşu bloğa */
const GEC_KOMSU=[[0,-1,2],[1,0,3],[0,1,0],[-1,0,1]];
function gecisBaslat(p){
  const g=GEC_KOMSU[p.kenar], ni=p.ci+g[0], nj=p.cj+g[1];
  if(!gecerliBlok(ni,nj)) return false;
  const inis=g[2];
  kaldirimKutu(ni,nj,KB);
  let hx,hz,ht;
  if(inis===0||inis===2){
    hx=clamp(p.x,KB.ax,KB.bx); hz=(inis===0)?KB.az:KB.bz;
    ht=(inis===0)?(hx-KB.ax)/(KB.bx-KB.ax):(KB.bx-hx)/(KB.bx-KB.ax);
  } else {
    hz=clamp(p.z,KB.az,KB.bz); hx=(inis===3)?KB.ax:KB.bx;
    ht=(inis===1)?(hz-KB.az)/(KB.bz-KB.az):(KB.bz-hz)/(KB.bz-KB.az);
  }
  p.gec={sx:p.x,sz:p.z,hx,hz,u:0,ni,nj,inis,ht:clamp(ht,0,1),
         uz:Math.max(.5,Math.hypot(hx-p.x,hz-p.z))};
  p.ang=Math.atan2(hz-p.z,hx-p.x);
  return true;
}
function yayaYurut(p,dt,sp){
  if(p.gec){
    const g=p.gec;
    g.u+=sp*dt/g.uz;
    if(g.u>=1){
      p.ci=g.ni; p.cj=g.nj; p.kenar=g.inis; p.u=g.ht;
      p.yon=Math.random()<.5?1:-1; p.gec=null;
      kaldirimNokta(p,p); p.ang=KENAR_ACI[p.kenar]+(p.yon<0?Math.PI:0);
      return;
    }
    p.x=g.sx+(g.hx-g.sx)*g.u; p.z=g.sz+(g.hz-g.sz)*g.u;
    return;
  }
  kaldirimKutu(p.ci,p.cj,KB);
  const uzun=(p.kenar%2===0)?(KB.bx-KB.ax):(KB.bz-KB.az);
  p.u+=p.yon*sp*dt/Math.max(1,uzun);
  if(p.u>1){ p.u=0; p.kenar=(p.kenar+1)%4; }
  else if(p.u<0){ p.u=1; p.kenar=(p.kenar+3)%4; }
  /* arada bir karşıya geç */
  if(Math.random()<dt*.07&&gecisBaslat(p)) return;
  kaldirimNokta(p,p);
  p.ang=KENAR_ACI[p.kenar]+(p.yon<0?Math.PI:0);
}

function newPed(k,on){
  const kisaKol=Math.random()<.45;
  pedColors(k,kisaKol);
  const p={k,on:!!on,x:0,y:.34,z:0,ang:0,sp:rnd(1.1,1.7),dead:false,deadT:0,fear:0,
    fixed:false,faz:rnd(0,TAU),boy:rnd(.93,1.09),genis:rnd(.90,1.16),
    ci:1,cj:1,kenar:0,u:.5,yon:1,gec:null,
    yuz:Math.random()<.35?1:0,sacli:Math.random()<.86};
  kaldirimaYerlestir(p);
  return p;
}
function placePed(p,x,z){ p.x=x; p.z=z; p.y=0; p.dead=false; p.deadT=0; p.fear=0;
  p.ang=rnd(0,TAU); p.fixed=true; p.on=true; return p; }
function newDog(k){ quadColor(dogRig,k,pick([0x9a7248,0x3b3a38,0xd8c9a8,0x6b4a32]));
  return {k,x:ri(1,SEA_I-1)*CELL+rnd(-16,16),z:ri(1,GRID-1)*CELL+rnd(-16,16),
    ang:rnd(0,TAU),sp:rnd(2.2,3.4),t:rnd(1,4),target:null}; }
function newCat(k){ quadColor(catRig,k,pick([0x2e2e33,0xd8b98a,0xa8a49c]));
  return {k,x:ri(1,SEA_I-1)*CELL+rnd(-16,16),z:ri(1,GRID-1)*CELL+rnd(-16,16),
    ang:rnd(0,TAU),sp:rnd(2.6,4),t:rnd(1,4),flee:0}; }
function makeBirds(){
  const geo=new THREE.ConeGeometry(.14,.7,4); geo.rotateZ(-Math.PI/2);
  birds=new THREE.InstancedMesh(geo,new THREE.MeshStandardMaterial({color:0xe6e3da,roughness:.7}),Q.bird);
  scene.add(birds);
  for(let k=0;k<Q.bird;k++) birdData.push({x:rnd(100,WORLD-160),y:rnd(14,34),z:rnd(100,WORLD-100),
    vx:rnd(-4,4),vy:0,vz:rnd(-4,4),ph:rnd(0,9),land:0});
}
function makeRain(){
  const g=new THREE.BufferGeometry(), n=Q.rain, pos=new Float32Array(n*3);
  for(let i=0;i<n;i++){ pos[i*3]=rnd(-40,40); pos[i*3+1]=rnd(0,34); pos[i*3+2]=rnd(-40,40); }
  g.setAttribute("position",new THREE.BufferAttribute(pos,3));
  rain=new THREE.Points(g,new THREE.PointsMaterial({color:0xa8c4e0,size:.14,transparent:true,
    opacity:0,depthWrite:false}));
  rain.frustumCulled=false; scene.add(rain);
}
/* duman / lastik dumanı havuzu */
const PN=90, pPos=new Float32Array(PN*3), pCol=new Float32Array(PN*3), pLife=new Array(PN).fill(0),
      pVel=[]; for(let i=0;i<PN;i++) pVel.push({x:0,y:0,z:0});
let smoke=null, pHead=0;
const SMOKE_TIRE=[.85,.85,.88], SMOKE_HIT=[.55,.55,.6],
      SMOKE_DEAD=[.4,.4,.44], SMOKE_WARN=[.6,.6,.62];
function makeSmoke(){
  const g=new THREE.BufferGeometry();
  for(let i=0;i<PN;i++){ pPos[i*3+1]=-99; }
  g.setAttribute("position",new THREE.BufferAttribute(pPos,3));
  g.setAttribute("color",new THREE.BufferAttribute(pCol,3));
  smoke=new THREE.Points(g,new THREE.PointsMaterial({size:1.5,vertexColors:true,transparent:true,
    opacity:.42,depthWrite:false}));
  smoke.frustumCulled=false; scene.add(smoke);
}
function puff(x,y,z,c,spread){
  const i=pHead=(pHead+1)%PN;
  pPos[i*3]=x+rnd(-spread,spread); pPos[i*3+1]=y; pPos[i*3+2]=z+rnd(-spread,spread);
  pVel[i]={x:rnd(-.6,.6),y:rnd(.8,2.2),z:rnd(-.6,.6)};
  pCol[i*3]=c[0]; pCol[i*3+1]=c[1]; pCol[i*3+2]=c[2];
  pLife[i]=rnd(1.1,2.2);
}
function updateSmoke(dt){
  let any=false;
  for(let i=0;i<PN;i++){
    if(pLife[i]<=0){ if(pPos[i*3+1]>-50){ pPos[i*3+1]=-99; any=true; } continue; }
    pLife[i]-=dt; any=true;
    pPos[i*3]+=pVel[i].x*dt; pPos[i*3+1]+=pVel[i].y*dt; pPos[i*3+2]+=pVel[i].z*dt;
    pVel[i].y*=.985;
  }
  if(any){ smoke.geometry.attributes.position.needsUpdate=true;
           smoke.geometry.attributes.color.needsUpdate=true; }
}

/* ═════════════════ HUD yardımcıları ═════════════════ */
const feedEl=document.getElementById("feed"), hintEl=document.getElementById("hint");
const ESCMAP={"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"};
const esc=v=>String(v).replace(/[&<>"']/g,c=>ESCMAP[c]);
function feed(txt,tag){
  const d=document.createElement("div");
  d.innerHTML=(tag?"<b>"+esc(tag)+"</b> · ":"")+esc(txt);
  feedEl.appendChild(d);
  while(feedEl.children.length>4) feedEl.removeChild(feedEl.firstChild);
  setTimeout(()=>{ if(d.parentNode){ d.style.transition="opacity .6s"; d.style.opacity=0;
    setTimeout(()=>d.remove(),700);} },7000);
}
function flash(){ const f=document.getElementById("flash");
  f.style.opacity=.35; setTimeout(()=>f.style.opacity=0,90); }

/* ═════════════════ görevler ═════════════════ */
const marker=new THREE.Group();
const mkRing=new THREE.Mesh(new THREE.CylinderGeometry(3,3,14,18,1,true),
  new THREE.MeshBasicMaterial({color:0xffc24a,transparent:true,opacity:.28,side:THREE.DoubleSide,depthWrite:false}));
mkRing.position.y=7;
const mkDisc=new THREE.Mesh(new THREE.CircleGeometry(3,20),
  new THREE.MeshBasicMaterial({color:0xffc24a,transparent:true,opacity:.4,depthWrite:false}));
mkDisc.rotation.x=-Math.PI/2; mkDisc.position.y=.12;
marker.add(mkRing); marker.add(mkDisc); marker.visible=false; scene.add(marker);
let mission=null, passenger=null;
const mTitle=document.getElementById("mtitle"), mSub=document.getElementById("msub"),
      mBox=document.getElementById("mission");
/* Verilen noktanın yakınında engelsiz bir yer bul: müşteri artık binanın
   ya da direğin içinde doğmuyor. */
const BOS={x:0,z:0};
function bosNokta(x,z,r){
  for(let k=0;k<16;k++){
    const a=k*(TAU/8), d=(k<8?2.6:5.2);
    BOS.x=x+(k?Math.cos(a)*d:0); BOS.z=z+(k?Math.sin(a)*d:0);
    if(BOS.x<4||BOS.z<4||BOS.x>DENIZ_X-3||BOS.z>WORLD-4) continue;
    const t={x:BOS.x,z:BOS.z};
    if(!pushOut(t,r||.8)){ BOS.x=t.x; BOS.z=t.z; return BOS; }
  }
  BOS.x=clamp(x,4,DENIZ_X-3); BOS.z=clamp(z,4,WORLD-4); return BOS;
}
function roadSpot(minDist){
  for(let k=0;k<40;k++){ const n=pick(roadNodes);
    if(dist2(n.x,n.z,player.x,player.z)>minDist*minDist) return {x:n.x+rnd(-8,8),z:n.z+rnd(-8,8)}; }
  return {x:player.x+rnd(-120,120),z:player.z+rnd(-120,120)};
}
function startMission(){
  if(mission){ endMission(false,"İş bırakıldı"); return; }
  const type=pick(["kurye","taksi","yaris"]);
  if(type==="kurye"){
    const a=roadSpot(60), b=roadSpot(200);
    mission={type,name:"Kurye",stages:[
      {pos:a,txt:"Paketi al",car:true},{pos:b,txt:"Paketi teslim et",car:true}],
      i:0,t:120,reward:420};
  } else if(type==="taksi"){
    const a=roadSpot(50), b=roadSpot(180);
    const mp=bosNokta(a.x+3,a.z+3,.9);
    passenger=placePed(peds[PED_MUSTERI],mp.x,mp.z);
    mission={type,name:"Taksi",stages:[
      {pos:a,txt:"Müşteriyi al",car:true},{pos:b,txt:"Müşteriyi bırak",car:true}],
      i:0,t:150,reward:360};
  } else {
    const st=[]; for(let k=0;k<5;k++) st.push({pos:roadSpot(70+k*20),txt:"Kontrol noktası "+(k+1),car:true});
    mission={type,name:"Zamana karşı",stages:st,i:0,t:95,reward:700};
  }
  marker.visible=true; sfx.ok();
  feed(mission.name+" işi alındı","iş");
  updateMarker();
}
function updateMarker(){
  if(!mission){ marker.visible=false; mBox.classList.remove("on"); return; }
  const s=mission.stages[mission.i];
  marker.position.set(s.pos.x,0,s.pos.z);
  mTitle.textContent=mission.name+" — "+s.txt;
  mBox.classList.add("on");
}
function endMission(ok,msg){
  if(passenger){ passenger.on=false; passenger=null; }
  if(ok){ money+=mission.reward; sfx.cash(); feed("Ödeme alındı: ₺"+mission.reward,"iş"); saveCfg();
    konus("İş tamam. "+mission.reward+" lira kazandın",true); }
  else { sfx.fail(); feed(msg||"İş başarısız","iş");
    konus(msg||"İş başarısız",true); }
  mission=null; marker.visible=false; mBox.classList.remove("on");
}
function updateMission(dt,time){
  if(!mission) return;
  mission.t-=dt;
  if(mission.t<=0){ endMission(false,"Süre doldu"); return; }
  mSub.textContent=Math.ceil(mission.t)+" sn · ₺"+mission.reward+
    (mission.stages.length>2?"  ("+(mission.i+1)+"/"+mission.stages.length+")":"");
  const s=mission.stages[mission.i];
  marker.rotation.y=time*.7; mkDisc.scale.setScalar(1+Math.sin(time*3)*.08);
  const near=dist2(player.x,player.z,s.pos.x,s.pos.z)<64;
  /* Tekne de taşıttır: eskiden tekneyle işaretçiye gidilince görev
     tetiklenmiyordu. */
  const tasitta=inCar||inBoat;
  if(near && (!s.car || tasitta)){
    sfx.tick(); mission.i++;
    if(mission.type==="taksi" && mission.i===1 && passenger){
      passenger.on=false; passenger=null; feed("Müşteri bindi","taksi"); }
    if(mission.i>=mission.stages.length){
      mission.reward=Math.round(mission.reward*(1+clamp(mission.t/120,0,.5)));
      endMission(true); return; }
    updateMarker();
  } else if(near && s.car && !tasitta) hintText="bir taşıta binmelisin";
}

/* ═════════════════ zaman & hava ═════════════════ */
const KEYS=[
  {h:0,top:0x060a16,bot:0x121a2e,sun:0x2a3a60,si:.06,amb:.16,hemi:.22,night:1,fog:0x0d1424},
  {h:5.4,top:0x24345f,bot:0xd98a5a,sun:0xff9d5c,si:.4,amb:.24,hemi:.42,night:.55,fog:0x3a3a52},
  {h:7.5,top:0x6f9bd4,bot:0xd6dfe8,sun:0xfff0d0,si:1.0,amb:.3,hemi:.6,night:0,fog:0x9fb2c8},
  {h:12,top:0x5b8fd6,bot:0xd4e2f0,sun:0xffffff,si:1.2,amb:.34,hemi:.68,night:0,fog:0xa8bdd4},
  {h:17,top:0x4a7ab6,bot:0xe8b07a,sun:0xffcf94,si:1.0,amb:.3,hemi:.55,night:0,fog:0xb69a92},
  {h:19.2,top:0x1d2a52,bot:0xe2703f,sun:0xff8a4a,si:.42,amb:.24,hemi:.4,night:.6,fog:0x54415a},
  {h:21,top:0x080c18,bot:0x141c30,sun:0x2a3a60,si:.08,amb:.16,hemi:.24,night:1,fog:0x101728},
  {h:24,top:0x060a16,bot:0x121a2e,sun:0x2a3a60,si:.06,amb:.16,hemi:.22,night:1,fog:0x0d1424}];
const cA=new THREE.Color(), cT=new THREE.Color(), cB=new THREE.Color(), cF=new THREE.Color();
function applyTime(){
  let a=KEYS[0], b=KEYS[1];
  for(let i=0;i<KEYS.length-1;i++) if(hour>=KEYS[i].h&&hour<=KEYS[i+1].h){a=KEYS[i];b=KEYS[i+1];break;}
  const t=clamp((hour-a.h)/((b.h-a.h)||1),0,1), wet=weather==="rain"?1:0;
  cT.setHex(a.top).lerp(cA.setHex(b.top),t);
  cB.setHex(a.bot).lerp(cA.setHex(b.bot),t);
  cF.setHex(a.fog).lerp(cA.setHex(b.fog),t);
  nightF=lerp(a.night,b.night,t);
  sun.color.setHex(a.sun).lerp(cA.setHex(b.sun),t);
  sun.intensity=lerp(a.si,b.si,t)*(wet?.35:1);
  amb.intensity=lerp(a.amb,b.amb,t)*(wet?1.3:1);
  hemi.intensity=lerp(a.hemi,b.hemi,t)*(wet?.85:1);
  scene.fog.color.copy(cF); if(wet) scene.fog.color.lerp(cA.setHex(0x555f70),.55);
  scene.fog.density=lerp(.0034,.0072,wet)*lerp(1,1.25,nightF)*Q.fog;
  renderer.toneMappingExposure=lerp(1.08,.9,nightF);
  const g=skyCtx.createLinearGradient(0,0,0,256);
  const top=cT.clone(), bot=cB.clone();
  if(wet){ top.lerp(cA.setHex(0x4a5464),.6); bot.lerp(cA.setHex(0x6e7788),.6); }
  g.addColorStop(0,"#"+top.getHexString()); g.addColorStop(1,"#"+bot.getHexString());
  skyCtx.fillStyle=g; skyCtx.fillRect(0,0,4,256); skyTex.needsUpdate=true;
  const glow=clamp(nightF*1.15,0,1);
  winMats.forEach(m=>m.emissiveIntensity=glow*1.5);
  if(lampMat) lampMat.emissiveIntensity=glow*2.4;
  if(poolMat) poolMat.opacity=glow*.16;
  if(groundMat) groundMat.color.setHex(wet?0x6a7080:0x9aa0b0);
  if(waterMat){ waterMat.color.copy(cB).multiplyScalar(.75).lerp(cA.setHex(0x14384f),.55);
    waterMat.roughness=wet?.5:.2; }
  const el=(hour-6)/12*Math.PI;
  sun.position.set(Math.cos(el)*170+player.x,Math.max(Math.sin(el)*170,-40),80+player.z);
  sun.target.position.set(player.x,0,player.z); sun.target.updateMatrixWorld();
}
function setWeather(w){ weather=w;
  document.getElementById("wx").textContent=w==="rain"?"Yağmurlu":"Açık";
  feed(w==="rain"?"Denizden yağmur geliyor":"Bulutlar dağıldı","hava"); }

/* ═════════════════ hareket ═════════════════ */
let hintText="", bakisSerbest=0;
let YK_SEKME=null;
const MOVE={x:0,y:0}, TMPA={x:0,z:0}, TMPB={x:0,z:0};
function moveAxes(){
  let x=(held("right")?1:0)-(held("left")?1:0);
  let y=(held("back")?1:0)-(held("fwd")?1:0);
  if(Math.hypot(padAxes.mx,padAxes.my)>.02){ x=padAxes.mx; y=padAxes.my; }
  if(MOBILE&&(Math.abs(touch.mx)>.1||Math.abs(touch.my)>.1)){ x=touch.mx; y=touch.my; }
  const m=Math.hypot(x,y); if(m>1){ x/=m; y/=m; }
  MOVE.x=clamp(x,-1,1); MOVE.y=clamp(y,-1,1); return MOVE;
}
/* Kontrol düzeni sürüş ve yaya modunda farklı: araçta gaz/fren/korna,
   yayada koş. Geçiş araç değiştiği anda kendiliğinden oluyor. */
let sonKontrolMod=null;
function kontrolModu(){
  const durum=(inCar?"arac":(inBoat?"tekne":(iceride?"ic":
    (yakinGemi?"gemi":(yakinKapi?"kapi":"yaya")))));
  if(sonKontrolMod===durum) return;
  sonKontrolMod=durum;
  const arac=!!inCar;
  if(!MOBILE) return;
  const g=id=>document.getElementById(id);
  const yaz=(id,metin,gizli)=>{ const e=g(id); if(!e) return;
    if(metin!==null) e.textContent=metin; e.classList.toggle("yok",!!gizli); };
  const foto=CAMS[camMode]==="Foto";
  /* araçtayken butonlar büyür: parmak gaz ile fren arasında geziyor */
  document.body.classList.toggle("surus",arac||!!inBoat);
  yaz("tUse",(arac||inBoat)?"İn":(iceride?"Çık":((yakinKapi||yakinGemi)?"Bin":"Bin")),false);
  yaz("tGas",(arac||inBoat)?"Gaz":"Koş",false);
  yaz("tBrk",arac?"Fren/geri":"Fren",!arac&&!inBoat);
  yaz("tHand",arac?"El fr.":"Zıpla",!!inBoat||!!iceride);
  yaz("tHorn",foto?"Çek":"Korna",!arac&&!foto);
  yaz("tCam","Kam",false);
  yaz("tJob","İş",false);
}

/* ══ kapıdan giriş çıkış ══ */
let yakinKapi=null;
let yakinGemi=null;
function kapiTara(){
  yakinKapi=null; yakinGemi=null;
  if(inCar||inBoat||iceride||!player) return;
  let eg=9*9;
  for(const b of boats){
    if(!b.userData.gemi) continue;
    const d=dist2(b.position.x,b.position.z,player.x,player.z);
    if(d<eg){ eg=d; yakinGemi=b; }
  }
  let en=2.8*2.8;
  for(const k of kapilar){
    const d=dist2(k.x,k.z,player.x,player.z);
    if(d<en){ en=d; yakinKapi=k; }
  }
}
const icKapidaMi=()=>iceride&&dist2(icKapi[iceride.tip].x,icKapi[iceride.tip].z,
  player.x,player.z)<3.2*3.2;
function iceriGir(k){
  iceride={tip:k.tip,disX:player.x,disZ:player.z};
  const g=icGiris[k.tip];
  player.x=g.x; player.z=g.z; player.y=0; player.speed=0;
  playerPed.x=g.x; playerPed.z=g.z; playerPed.y=0;
  yaw=Math.PI;                         /* kapıya sırtı dönük, içeri bakıyor */
  yakinKapi=null; sonKontrolMod=null; kontrolModu();
  flash(); sfx.door();
  feed(k.tip==="daire"?"Daireye girdin":(k.tip==="dukkan"?"Dükkâna girdin":"İçeri girdin"),"kapı");
  const mn=document.getElementById("mini"); if(mn) mn.style.opacity="0";
}
function icerdenCik(){
  const d=iceride; iceride=null;
  player.x=d.disX; player.z=d.disZ; player.y=zeminY(d.disX,d.disZ);
  player.speed=0; sonKontrolMod=null; kontrolModu();
  flash(); sfx.door(); feed("Dışarı çıktın","kapı");
  const mn=document.getElementById("mini"); if(mn) mn.style.opacity="";
}

function gemiyeBin(b){
  inBoat=b; playerPed.on=false; b.userData.v=0;
  yaw=Math.PI/2-b.userData.ang;
  sonKontrolMod=null; kontrolModu(); sfx.door();
  feed(b.userData.ad+"'e bindin","deniz");
}
function gemidenIn(){
  const b=inBoat; inBoat=null; playerPed.on=true;
  player.x=b.position.x-Math.sin(b.userData.ang)*(b.userData.uz*.3+2);
  player.z=b.position.z+Math.cos(b.userData.ang)*(b.userData.uz*.3+2);
  player.y=0; player.speed=0;
  sonKontrolMod=null; kontrolModu(); sfx.door(); feed("Tekneden indin","deniz");
}

function toggleCar(){
  if(!started) return;
  initAudio(); sfx.door();
  if(inCar){ const c=inCar; inCar=null;
    player.x=c.x-Math.sin(c.ang)*2.8; player.z=c.z+Math.cos(c.ang)*2.8;
    pushOut(player,.6,true); playerPed.on=true; headL.intensity=0;
    kontrolModu(); feed("Araçtan indin"); return; }
  let best=null,bd=28;
  for(const c of cars){ if(!c.on) continue;
    const d=dist2(c.x,c.z,player.x,player.z);
    if(d<bd){bd=d;best=c;} }
  if(best){ inCar=best; playerPed.on=false; yaw=Math.PI/2-best.ang; kontrolModu();
    feed(best.cop?"Devriye aracını gasp ettin — "+best.cl.n:best.cl.n+"'e bindin","sürüş");
    if(best.cop){ wanted=Math.min(5,wanted+2); crimeT=0; } }
  else feed("Yakında araç yok");
}
function honk(){ initAudio();
  if(!inCar){ feed("Korna için araçta olmalısın"); return; }
  sfx.horn(); scarePeds(28,1.5); scareBirds(75); rumble(.3,90); }
function scarePeds(r,f){ for(const p of peds){ if(!p.on||p.dead||p.fixed)continue;
  const dx=p.x-player.x, dz=p.z-player.z;
  if(dx*dx+dz*dz>=r*r) continue;
  p.fear=Math.max(p.fear,f);
  /* kaldırımdan çıkamaz; yönünü oyuncudan uzağa çevirsin */
  if(!p.gec && (Math.cos(p.ang)*dx+Math.sin(p.ang)*dz)<0) p.yon=-p.yon;
} }
function scareBirds(r){ let n=0;
  for(const b of birdData){ if(dist2(b.x,b.z,player.x,player.z)<r*r&&b.land>0){ b.land=0; b.vy=6; n++; } }
  if(n>4){ feed(n+" martı havalandı","olay"); sfx.gull(); } }

function updatePlayer(dt,time){
  /* bakış ve yön girdisi: kare hızından bağımsız yumuşatma —
     FPS düştüğünde bile aynı hızda ve titremeden döner */
  const ks=1-Math.exp(-(28-smooth*22)*dt);
  lookF.x+=(padAxes.lx-lookF.x)*ks; lookF.y+=(padAxes.ly-lookF.y)*ks;
  if(Math.abs(lookF.x)<.0015) lookF.x=0;
  if(Math.abs(lookF.y)<.0015) lookF.y=0;
  yaw-=lookF.x*2.6*sens*dt;
  pitch=clamp(pitch+(invY?-1:1)*lookF.y*1.8*sens*dt,-.4,1.05);
  if(yaw>TAU) yaw-=TAU; else if(yaw<-TAU) yaw+=TAU;
  const rawA=moveAxes(), km=1-Math.exp(-26*dt);
  moveF.x+=(rawA.x-moveF.x)*km; moveF.y+=(rawA.y-moveF.y)*km;
  if(Math.abs(moveF.x)<.004) moveF.x=0;
  if(Math.abs(moveF.y)<.004) moveF.y=0;

  /* Araç ve teknede kamera kendiliğinden arkaya geçer. Eskiden kamera
     serbestti: oyuncu aracın önünden bakınca "sağ" ekranda sola düşüyor,
     direksiyon ters gibi hissediliyordu. Oyuncu bakarken hizalama durur. */
  if(inCar||inBoat){
    if(Math.abs(lookF.x)>.03||Math.abs(lookF.y)>.03) bakisSerbest=1.3;
    else bakisSerbest=Math.max(0,bakisSerbest-dt);
    if(bakisSerbest<=0){
      let ang=inCar?inCar.ang:inBoat.userData.ang;
      /* Geri vitesteyken kamera gidilen yöne, yani arkaya baksın:
         eskiden önü göstermeye çalışıyordu ve geri manevra kör gidiyordu. */
      if(inCar&&inCar.v<-1.2) ang+=Math.PI;
      let d=(Math.PI/2-ang)-yaw;
      while(d>Math.PI)d-=TAU; while(d<-Math.PI)d+=TAU;
      const hiz=inCar?(1.7+clamp(Math.abs(inCar.v)/10,0,1)*3.0):2.2;
      yaw+=d*Math.min(1,hiz*dt);
    }
  } else bakisSerbest=0;

  if(inBoat){
    const b=inBoat, u=b.userData;
    let thr=trig("sprint")-trig("brake");
    if(Math.abs(thr)<.06) thr=-moveF.y;
    u.v+=thr*7*dt; u.v*=Math.pow(.72,dt);
    u.v=clamp(u.v,-u.top*.35,u.top);
    if(Math.abs(u.v)>.3)
      u.ang+=moveF.x*.62*dt*clamp(Math.abs(u.v)/6,.25,1)*Math.sign(u.v);
    const nx=b.position.x+Math.cos(u.ang)*u.v*dt;
    const nz=b.position.z+Math.sin(u.ang)*u.v*dt;
    /* denizde kal */
    b.position.x=clamp(nx,SEA_I*CELL+ROAD/2+9,WORLD*1.35);
    b.position.z=clamp(nz,12,WORLD-12);
    b.rotation.y=-u.ang;
    player.x=b.position.x; player.z=b.position.z; player.y=u.guverte;
    player.speed=Math.abs(u.v);
    headL.intensity=0;
    if(Math.abs(u.v)>3&&Math.random()<dt*10)
      puff(b.position.x-Math.cos(u.ang)*u.uz*.5,.3,b.position.z-Math.sin(u.ang)*u.uz*.5,
           SMOKE_TIRE,.5);
    if(hp>0&&hp<100) hp=clamp(hp+dt*.5,0,100);
    return;
  }
  if(inCar){
    const c=inCar, cl=c.cl;
    /* ── VİTES ──
       Eskiden fren tuşu aynı anda hem geri vites torku uyguluyor hem el
       freni çekiyordu; düşük hızda geri gitmek isteyen oyuncunun aracı önce
       duruyor sonra aniden geri fırlıyordu. Artık fren ile el freni ayrı
       tuşta ve geri vitese geçmek için aracın durması gerekiyor. */
    const gaz=trig("sprint"), fren=Math.max(trig("brake"),Math.max(0,moveF.y));
    const ileriIstek=Math.max(gaz,Math.max(0,-moveF.y));
    const hand=held("hand");
    if(c.vites===undefined){ c.vites=1; c.vitesT=0; }
    const durgun=Math.abs(c.v)<.9;
    c.vitesT=Math.max(0,(c.vitesT||0)-dt);
    if(c.vitesT<=0){
      if(c.vites===1&&durgun&&fren>.25&&ileriIstek<.1){ c.vites=-1; c.vitesT=.32; }
      else if(c.vites===-1&&durgun&&ileriIstek>.25){ c.vites=1; c.vitesT=.32; }
    }
    /* ── KADEMELİ GAZ ──
       Gaz pedalı artık anında tam açılmıyor: ağır araç daha yavaş toparlıyor. */
    const pedalIstek=(c.vites===1)?ileriIstek:fren;
    c.pedal=(c.pedal||0); c.pedal+=(pedalIstek-c.pedal)*Math.min(1,(5.5/cl.mass)*dt);
    if(c.pedal<.01) c.pedal=0;
    /* ── HASARIN SÜRÜŞE ETKİSİ ──
       Hurdaya yakın araç hem yavaş hem tutuşsuz: motor kaybı ve sağa çekme. */
    const saglik=clamp((c.hp||100)/100,0,1);
    const motorK=c.dead?.22:(.52+saglik*.48);
    const tutusK=c.dead?.55:(.68+saglik*.32);
    let thr=c.pedal*c.vites*(c.vitesT>0?0:1);
    if(c.dead) thr=Math.min(thr,0);
    /* (2026-11-29) Yön düzeltmesi: ileri yön (cos ang, sin ang) ve kamera arkadan bakarken ang ARTINCA
       araç ekranda SAĞA döner. Eskiden işaret tersti: sağa basınca sola dönüyordu (tekne de aynı). */
    const steer=moveF.x;
    if(Math.abs(thr)>.02) c.v+=cl.acc*motorK*thr*dt*(c.vites===-1?.62:1);
    else c.v*=Math.pow(.62,dt);
    /* fren: gidiş yönünün tersine basınca durdurur, tork uygulamaz */
    const frenliyor=(c.vites===1&&fren>.1&&c.v>.2)||(c.vites===-1&&ileriIstek>.1&&c.v<-.2);
    if(frenliyor){ const g=Math.max(fren,ileriIstek);
      c.v-=Math.sign(c.v)*(13+9*g)*g*dt*(weather==="rain"?.78:1);
      if(Math.abs(c.v)<.35) c.v=0;
      if(Math.abs(c.v)>6&&Math.random()<dt*7) sfx.fren(Math.abs(c.v)); }
    if(hand){ c.v*=Math.pow(.22,dt);
      if(Math.abs(c.v)>5&&Math.random()<dt*9) sfx.lastik(Math.abs(c.v)); }
    c.v=clamp(c.v-Math.sign(c.v)*2.2*dt,-12,cl.top*(c.dead?.25:1)*motorK);
    const gripK=(weather==="rain"?.82:1)*cl.grip*tutusK;
    if(Math.abs(c.v)>.4){
      c.ang+=steer*1.35*dt*clamp(Math.abs(c.v)/12,.25,1)*Math.sign(c.v)*(hand?1.7:1)*gripK;
      /* hasarlıysa direksiyon hafifçe bir yana çeker */
      if(saglik<.6&&!c.dead){
        if(c.cek===undefined) c.cek=(c.k%2?1:-1)*.12;
        c.ang+=c.cek*(.6-saglik)*dt*Math.sign(c.v)*clamp(Math.abs(c.v)/14,0,1); }
    }
    // drift açısı (görsel)
    const wantDrift=(hand?steer*.55:steer*.13)*clamp(Math.abs(c.v)/cl.top,0,1);
    /* süspansiyon: virajda ve frende gövde yatar (2. not §3) */
    const yatIstek=clamp(steer*clamp(Math.abs(c.v)/cl.top,0,1)*.085,-.09,.09);
    c.yat=lerp(c.yat||0,yatIstek,Math.min(1,7*dt));
    c.drift=lerp(c.drift,wantDrift,Math.min(1,6*dt));
    if(hand&&Math.abs(c.v)>10&&Math.random()<dt*22){
      const bx=c.x-Math.cos(c.ang)*1.6, bz=c.z-Math.sin(c.ang)*1.6;
      puff(bx,.3,bz,SMOKE_TIRE,.7);
    }
    const ox=c.x, oz=c.z;
    let nx=ox+Math.cos(c.ang)*c.v*dt, nz=oz+Math.sin(c.ang)*c.v*dt;
    TMPA.x=nx+Math.cos(c.ang)*2; TMPA.z=nz+Math.sin(c.ang)*2;
    TMPB.x=nx; TMPB.z=nz;
    if(pushOut(TMPA,1.5)||pushOut(TMPB,1.5)){
      const imp=Math.abs(c.v);
      nx=ox; nz=oz; c.v*=-.24;
      /* rıhtım gibi "sert" engelde araç sıkışmasın: tam durdur ve geri it */
      for(const b of nearRects(ox,oz)){
        if(!b.sert) continue;
        const kx=clamp(ox,b.x,b.x+b.w), kz=clamp(oz,b.z,b.z+b.d);
        if(dist2(ox,oz,kx,kz)<16){
          c.v=-Math.sign(imp||1)*Math.min(4,imp*.3);
          nx=ox-Math.cos(c.ang)*1.4; nz=oz-Math.sin(c.ang)*1.4; break; }
      }
      if(imp>7){ const dmg=imp*1.6/cl.mass; c.hp-=dmg; hp-=dmg*.55;
        shake=.5; rumble(.9,220); sfx.crash(imp); flash();
        /* kaza sesini duyan yayalar ve kuşlar kaçışır */
        scarePeds(clamp(imp*1.6,14,34),1.7); scareBirds(clamp(imp*3,30,80));
        puff(nx,1.2,nz,SMOKE_HIT,.9);
        if(c.hp<=0&&!c.dead){ c.dead=true; feed(cl.n+" hurdaya döndü","hasar"); }
        else feed("Çarpışma","hasar"); }
    }
    c.x=nx; c.z=nz;
    c.spin+=c.v*dt*1.6;
    /* Gövdenin dönüşü rotation.y=-ang, tekerlek yuvası ise +steer.
       Aynı yöne bakmaları için işaret ters çevrilmeli; önceden tekerlekler
       aracın aksine dönüyordu. */
    c.steer=-steer*.55;
    if(c.dead && Math.random()<dt*14) puff(nx+Math.cos(c.ang)*1.8,1.1,nz+Math.sin(c.ang)*1.8,SMOKE_DEAD,.5);
    else if(c.hp<45 && Math.random()<dt*5) puff(nx+Math.cos(c.ang)*1.8,1.1,nz+Math.sin(c.ang)*1.8,SMOKE_WARN,.4);
    player.x=nx; player.z=nz; player.y=c.y||0;
    // far
    headL.intensity=(nightF*1.6+(weather==="rain"?.4:0))*(c.dead?0:2.2);
    headL.position.set(nx+Math.cos(c.ang)*2.2,1.15+(c.y||0),nz+Math.sin(c.ang)*2.2);
    headL.target.position.set(nx+Math.cos(c.ang)*26,0,nz+Math.sin(c.ang)*26);
    headL.target.updateMatrixWorld();
    for(const pd of peds){ if(!pd.on||pd.dead)continue;
      if(dist2(pd.x,pd.z,nx,nz)<6 && Math.abs(c.v)>4){
        pd.dead=true; pd.y=.3; pd.deadT=rnd(20,34);
        wanted=Math.min(5,wanted+1); crimeT=0; c.v*=.7; shake=.45; rumble(.7,180);
        sfx.crash(14); flash(); feed("Yaya çarpıldı — aranıyorsun","suç"); } }
    scarePeds(15,1); if(Math.abs(c.v)>12) scareBirds(42);
  } else {
    headL.intensity=0;
    /* ── SU ──
       Eskiden oyuncu rıhtımdan denize atlayınca suyun dibinde (y=0) yürümeye
       devam ediyor, hiçbir şey olmuyordu. Artık yüzüyor, yavaşlıyor ve uzun
       kalırsa boğuluyor. */
    const suda=player.x>DENIZ_X+1.2;
    if(suda){
      yuzT+=dt;
      if(yuzT>11){ hp-=dt*15;
        if(!nefesUyari){ nefesUyari=true; feed("Nefesin tükeniyor","deniz");
          konus("Nefesin tükeniyor, kıyıya dön"); } }
      if(player.speed>1.2&&Math.random()<dt*3) sfx.su();
    } else { yuzT=0; nefesUyari=false; }
    /* ── İVMELENME ──
       Yürüyüş–koşu–duruş arasında artık kademeli geçiş var; eskiden hız
       anında değişiyor ve karakter kayıyormuş gibi görünüyordu. */
    const taban=held("sprint")?6.4:3.1;
    const sp=suda?2.0:taban;
    const m=Math.hypot(moveF.x,moveF.y);
    const istek=m>.08?sp*Math.min(m,1):0;
    const ivme=(istek>player.speed)?(suda?3.0:9.0):(suda?2.4:12.5);
    player.speed+=(istek-player.speed)*(1-Math.exp(-ivme*dt));
    if(player.speed<.02) player.speed=0;
    if(m>.08){
      const ca=Math.cos(yaw), sa=Math.sin(yaw), mm=Math.max(m,1);
      /* (2026-11-29) Kameraya göre yön: ileri = (sin yaw, cos yaw), sağ = (-cos yaw, sin yaw).
         Eskiden z bileşeni ters çevrilmişti: görüntü aynalanıyor, sağ tuşu sola/geriye götürüyordu. */
      const dx=(-moveF.x*ca-moveF.y*sa)/mm, dz=(moveF.x*sa-moveF.y*ca)/mm;
      const L=Math.hypot(dx,dz)||1;
      player.x+=dx/L*player.speed*dt; player.z+=dz/L*player.speed*dt;
      player.tAng=Math.atan2(dx,dz);
    } else if(player.speed>.01){
      /* bırakınca son yönde süzülerek dur */
      player.x+=Math.sin(player.tAng)*player.speed*dt;
      player.z+=Math.cos(player.tAng)*player.speed*dt;
    }
    /* ZIPLAMA: yayada el freni tuşu zıplatır (2. not §1).
       Yükselen kenar kendimiz ölçülüyor; böylece klavye, oyun kolu ve
       dokunmatik düğme aynı şekilde çalışıyor. */
    const hBas=held("hand");
    if(hBas&&!player.handPrev&&player.havada<=0&&!suda){
      player.vy=4.7; player.havada=1; sfx.tick(); }
    player.handPrev=hBas;
    pushOut(player,.55,true);   /* yaya oyuncuya deniz de açık */
    /* Haritanın dışındaki sonsuz gri düzleme yürümek engellendi. */
    player.x=clamp(player.x,2,DENIZ_X+150);
    player.z=clamp(player.z,2,WORLD-2);
    /* araçlar artık katı: içinden geçilmiyor, hızlı gelen çarpıyor */
    player.hitT=Math.max(0,player.hitT-dt);
    for(const c of cars){ if(!c.on) continue;
      const dx=player.x-c.x, dz=player.z-c.z, d2=dx*dx+dz*dz;
      if(d2>4.9) continue;
      const d=Math.sqrt(d2)||.001, v=Math.abs(c.v);
      player.x+=dx/d*(2.21-d); player.z+=dz/d*(2.21-d);
      if(v>4&&player.hitT<=0){
        player.hitT=1.2; hp-=clamp(v*1.5,7,46);
        player.x+=dx/d*1.8; player.z+=dz/d*1.8; c.v*=.7;
        shake=.55; rumble(.85,210); sfx.crash(v); flash();
        puff(player.x,1,player.z,SMOKE_HIT,.6);
        feed("Araç sana çarptı","hasar");
      }
    }
    let d=player.tAng-player.ang; while(d>Math.PI)d-=TAU; while(d<-Math.PI)d+=TAU;
    /* Dönüş yumuşatıldı ve kare hızından bağımsız: sert dönme hissi gitti. */
    player.ang+=d*(1-Math.exp(-(7+clamp(player.speed,0,7))*dt));
    /* oyuncu da havuzdaki bir yaya yuvası: yürüyüş çevrimi ortak */
    const zem=(player.x>DENIZ_X+1.2)?-.32:zeminY(player.x,player.z);
    if(player.havada>0){
      player.vy-=14.5*dt; player.y+=player.vy*dt;
      if(player.y<=zem){ player.y=zem; player.vy=0; player.havada=0; }
    } else {
      /* kaldırım ve merdiven geçişi daha yumuşak: ani basamak yok */
      player.y+=clamp(zem-player.y,-4.0*dt,4.0*dt);
      if(Math.abs(zem-player.y)<.002) player.y=zem;
    }
    playerPed.x=player.x; playerPed.z=player.z; playerPed.y=player.y;
    /* writePed dönüşü -ang+π/2 olarak uyguluyor; player.ang zaten doğrudan
       bir rotation.y. Tersini almak gerekiyor, yoksa model 180° ters durup
       ileri giderken geri yürüyormuş gibi görünüyor. */
    playerPed.ang=Math.PI/2-player.ang;
    playerPed.on=true;
    writePed(playerPed,dt,player.speed);
    if(player.speed>5) scareBirds(16);
  }
  /* Can ancak oyuncu HAYATTAYKEN yenilenir. Eskiden sıfıra inen can
     bir sonraki karede 0.008'e çıkıyor ve ölüm kontrolü bir daha asla
     tutmuyordu. */
  if(hp>0&&hp<100) hp=clamp(hp+dt*.5,0,100);
}
/* Devriye kovalamacadan çıkınca ızgara hedefini tazele.
   Konuma hiç dokunulmaz — eskiden buradaki hizalama aracı düğüme ışınlıyordu.
   Şeride oturma işini driveAI kare kare yapıyor. */
const oppDir=q=>DIRS.find(d=>d.x===-q.x&&d.z===-q.z);
function syncGrid(c){
  const cx=Math.cos(c.ang), cz=Math.sin(c.ang);
  let best=DIRS[0], bs=-9;
  for(const q of DIRS){ const sc=cx*q.x+cz*q.z; if(sc>bs){bs=sc;best=q;} }
  const gi=Math.round(c.x/CELL), gj=Math.round(c.z/CELL);
  let i=gi+best.x, j=gj+best.z;
  /* harita kenarındaysak hedef düğüm aracın arkasında kalır ve driveAI onu
     anında kavşağa ışınlardı — bu durumda yönü çevir */
  if(i<1||i>SEA_I-1||j<1||j>GRID-1){ best=oppDir(best); i=gi+best.x; j=gj+best.z; }
  c.dir=best; c.ang=Math.atan2(best.z,best.x);
  c.i=clamp(i,1,SEA_I-1); c.j=clamp(j,1,GRID-1);
}
function driveAI(c,dt){
  laneOff(c.dir,LO);
  const tx=c.i*CELL+LO.x, tz=c.j*CELL+LO.z;
  const rem=(tx-c.x)*c.dir.x+(tz-c.z)*c.dir.z;
  if(rem<1.2){
    let opts=DIRS.filter(d=>!(d.x===-c.dir.x&&d.z===-c.dir.z))
      .filter(d=>{const ni=c.i+d.x,nj=c.j+d.z; return ni>0&&nj>0&&ni<SEA_I&&nj<GRID;});
    if(!opts.length) opts=[{x:-c.dir.x,z:-c.dir.z}];
    const st=opts.find(d=>d.x===c.dir.x&&d.z===c.dir.z);
    const nd=(st&&Math.random()<.6)?st:pick(opts);
    c.dir=nd; c.i+=nd.x; c.j+=nd.z; c.ang=Math.atan2(nd.z,nd.x);
  }
  /* Şeride oturma artık ani değil: saniyede ~9 m yanal düzeltme.
     Eskiden her düğümde konum doğrudan atanıyordu ve araç gözle görülür şekilde
     zıplıyordu; şimdi dönüşler yay çiziyor. */
  laneOff(c.dir,LO);
  if(c.dir.x){ const w=c.j*CELL+LO.z; c.z+=clamp(w-c.z,-9*dt,9*dt); }
  else       { const w=c.i*CELL+LO.x; c.x+=clamp(w-c.x,-9*dt,9*dt); }
  let slow=false;
  /* Kavşakta iki araç birbirini keserse ikisi de durup sonsuza kadar
     bekliyordu. Artık uzun bekleyen araç geçiş hakkını alıyor; eşitlik
     araç numarasıyla bozuluyor, böylece ikisi birden atılmıyor. */
  c.bekle=(c.bekle||0);
  const gecisHakki=c.bekle>2.4;
  for(const o2 of cars){ if(o2===c||!o2.on)continue;
    const dx=o2.x-c.x, dz=o2.z-c.z;
    if(dx*c.dir.x+dz*c.dir.z>0 && dx*dx+dz*dz<115){
      /* ikisi de beklemedeyse küçük numaralı geçer */
      if(gecisHakki&&(o2.bekle||0)>c.bekle) { slow=true; break; }
      if(gecisHakki&&c.k<o2.k) continue;
      slow=true; break; } }
  if(!slow) for(const p of peds){ if(!p.on||p.dead)continue;
    const dx=p.x-c.x, dz=p.z-c.z;
    if(dx*c.dir.x+dz*c.dir.z>0 && dx*dx+dz*dz<70){slow=true;break;} }
  if(!slow&&!inCar){ const dx=player.x-c.x, dz=player.z-c.z;
    if(dx*c.dir.x+dz*c.dir.z>0 && dx*dx+dz*dz<70) slow=true; }
  c.bekle=slow?c.bekle+dt:0;
  /* 5 sn'den fazla bekleyen araç yavaşça sürünerek düğümü açar */
  const hedefH=slow?(c.bekle>5?1.8:0):c.sp;
  c.v+=(hedefH-c.v)*Math.min(1,2.4*dt);
  c.x+=c.dir.x*c.v*dt; c.z+=c.dir.z*c.v*dt;
  c.spin+=c.v*dt*1.6; c.steer=0;
}
/* ═════════════════ TÜRKÇE SESLENDİRME ═════════════════
   Cihazın kendi Türkçe sesini kullanır: ek dosya yok, çevrimdışı çalışır,
   ücretsiz. Cihazda Türkçe ses yoksa sessizce atlanır. */
const SES={acik:true,ses:null,varMi:false,sonMetin:"",sonT:-9};
/* ═════════════════ APK KÖPRÜSÜ ═════════════════
   Oyun tarayıcıda da, Android kabuğunun içinde de aynı dosya. Kabuk varsa
   window.YKAndroid tanımlı olur; yoksa buradaki her şey sessizce atlanır.
   Kural: güncelleme uygulamanın içinden yapılmaz, yalnız Uygulama Merkezi
   üzerinden. Merkez kurulu değilse kabuk bunu kullanıcıya bildirir. */
const APK={icinde:false,kanal:"web"};
function apkKur(){
  const k=(typeof window!=="undefined")?window.YKAndroid:null;
  if(!k) return;
  APK.icinde=true;
  try{ APK.kanal=String(k.kanal&&k.kanal()||"kok"); }catch(e){ APK.kanal="kok"; }
  if(APK.kanal==="test") document.body.classList.add("kanal-test");
  const satir=document.getElementById("gncRow");
  if(satir) satir.classList.remove("yok");
  const dugme=document.getElementById("gnc");
  if(dugme) dugme.onclick=()=>{
    try{ k.guncelle(); }
    catch(e){ feed("Uygulama Merkezi açılamadı","sistem"); }
  };
}
function sesKur(){
  if(typeof speechSynthesis==="undefined") return;
  const sec=()=>{
    let l=[];
    try{ l=speechSynthesis.getVoices()||[]; }catch(e){ return; }
    const tr=l.filter(v=>v&&/^tr/i.test(v.lang||""));
    SES.ses=tr[0]||null; SES.varMi=tr.length>0;
    const el=document.getElementById("sesv");
    if(el) el.textContent=SES.varMi?(SES.acik?"Açık":"Kapalı")
                                   :"cihazda Türkçe ses yok";
  };
  sec();
  try{ speechSynthesis.onvoiceschanged=sec; }catch(e){}
}
function konus(metin,kes){
  if(!SES.acik||!metin||typeof speechSynthesis==="undefined") return;
  const t=(typeof performance!=="undefined"?performance.now():Date.now())/1000;
  if(metin===SES.sonMetin&&t-SES.sonT<4) return;   /* aynı cümleyi tekrarlama */
  SES.sonMetin=metin; SES.sonT=t;
  try{
    if(kes) speechSynthesis.cancel();
    const u=new SpeechSynthesisUtterance(metin);
    u.lang="tr-TR"; if(SES.ses) u.voice=SES.ses;
    u.rate=1.05; u.pitch=1; u.volume=.9;
    speechSynthesis.speak(u);
  }catch(e){}
}
function sesDurdur(){ try{ speechSynthesis.cancel(); }catch(e){} }

/* ═════════════════ POLİS ZEKÂSI ═════════════════
   Eski davranış: her devriye dümdüz oyuncunun bulunduğu noktaya gidiyordu,
   hepsi arka arkaya diziliyor ve hiç kesmeye çalışmıyordu.
   Yeni davranış: kesişme noktası hesabı, birbirinden ayrışma ve üç durumlu
   bir durum makinesi (devriye → takip → kesme).
   Yönlendirmeyi Yuka yapar; kütüphane yüklenmez ya da sürümü uyuşmazsa
   aynı işi yapan yerleşik hesap devreye girer. */
const ZEKA={mod:"yedek",yuka:null,hedef:null,denendi:false};
function zekaKur(){
  if(ZEKA.denendi) return ZEKA.mod;
  ZEKA.denendi=true;
  const Y=(typeof window!=="undefined")?window.YUKA:null;
  const gerekli=Y&&["EntityManager","Vehicle","MovingEntity","Vector3",
                    "PursuitBehavior","SeparationBehavior"].every(k=>typeof Y[k]==="function");
  if(gerekli){
    try{
      /* deneme koşusu: API gerçekten beklediğimiz gibi mi çalışıyor */
      const yon=new Y.EntityManager();
      const hedef=new Y.MovingEntity();
      hedef.position.set(40,0,0); hedef.velocity.set(0,0,0);
      yon.add(hedef);
      const arac=new Y.Vehicle();
      arac.position.set(0,0,0); arac.maxSpeed=20; arac.maxForce=40;
      arac.steering.add(new Y.PursuitBehavior(hedef,1));
      yon.add(arac);
      for(let i=0;i<8;i++) yon.update(1/60);
      if(arac.position.x>0.01&&isFinite(arac.position.x)){
        ZEKA.yuka=Y; ZEKA.mod="yuka";
      }
    }catch(e){ ZEKA.mod="yedek"; }
  }
  const el=(typeof document!=="undefined")&&document.getElementById("zeka");
  if(el) el.textContent=ZEKA.mod==="yuka"?"Yuka":"yerleşik";
  return ZEKA.mod;
}
/* Yuka tarafı: her devriyeye bir "hayalet" ajan. Aracın kendi fiziği
   değişmiyor — hayalet sadece nereye gidileceğini söylüyor. */
function zekaHayalet(){
  if(ZEKA.mod!=="yuka") return null;
  const Y=ZEKA.yuka;
  if(!ZEKA.yon){ ZEKA.yon=new Y.EntityManager();
    ZEKA.hedef=new Y.MovingEntity(); ZEKA.yon.add(ZEKA.hedef); }
  const v=new Y.Vehicle();
  v.maxSpeed=30; v.maxForce=42; v.mass=1;
  v.updateNeighborhood=true; v.neighborhoodRadius=26;
  v.steering.add(new Y.PursuitBehavior(ZEKA.hedef,1.4));
  const ayr=new Y.SeparationBehavior(); ayr.weight=4;
  v.steering.add(ayr);
  ZEKA.yon.add(v);
  return v;
}
function zekaGuncelle(dt){
  if(ZEKA.mod!=="yuka"||!ZEKA.hedef) return;
  const hiz=inCar?Math.abs(inCar.v):player.speed;
  const ac=inCar?inCar.ang:player.ang;
  const vx=inCar?Math.cos(ac)*inCar.v:Math.sin(ac)*hiz;
  const vz=inCar?Math.sin(ac)*inCar.v:Math.cos(ac)*hiz;
  ZEKA.hedef.position.set(player.x,0,player.z);
  ZEKA.hedef.velocity.set(vx,0,vz);
  try{ ZEKA.yon.update(dt); }catch(e){ ZEKA.mod="yedek"; }
}
/* Yerleşik hesap: kesişme noktası + ayrışma */
const POLHEDEF={x:0,z:0};
function polisHedefi(c){
  const hiz=inCar?Math.abs(inCar.v):player.speed;
  const ac=inCar?inCar.ang:player.ang;
  const vx=inCar?Math.cos(ac)*inCar.v:Math.sin(ac)*hiz;
  const vz=inCar?Math.sin(ac)*inCar.v:Math.cos(ac)*hiz;
  const dx=player.x-c.x, dz=player.z-c.z, d=Math.hypot(dx,dz)||1;
  /* kesişme: oyuncunun gideceği yeri tahmin et */
  const t=clamp(d/Math.max(8,28+hiz),0,2.2);
  let hx=player.x+vx*t, hz=player.z+vz*t;
  if(c.durum==="kesme"){ hx=player.x+vx*1.9; hz=player.z+vz*1.9; }
  /* ayrışma: devriyeler üst üste binmesin */
  for(const o of cars){
    if(o===c||!o.on||!o.cop||!o.chase) continue;
    const ax=c.x-o.x, az=c.z-o.z, ad=Math.hypot(ax,az);
    if(ad>1e-3&&ad<24){ const g=(24-ad)*.55; hx+=ax/ad*g; hz+=az/ad*g; }
  }
  POLHEDEF.x=hx; POLHEDEF.z=hz; return POLHEDEF;
}
/* Üç durumlu makine */
function polisDurum(c,d){
  const onceki=c.durum||"devriye";
  let yeni=onceki;
  if(wanted<=0) yeni="devriye";
  else if(d<26) yeni="kesme";
  else yeni="takip";
  if(yeni!==onceki){
    c.durum=yeni; c.durumT=0;
    if(yeni==="kesme") konus("Devriye önünü kesiyor");
  } else c.durumT=(c.durumT||0)+1;
  return yeni;
}

function chaseAI(c,dt){
  const d=Math.hypot(player.x-c.x,player.z-c.z)||1;
  polisDurum(c,d);
  let hx,hz;
  if(ZEKA.mod==="yuka"&&c.hayalet){
    const h=c.hayalet;
    /* hayalet araçtan çok uzaklaşırsa geri çek */
    if(dist2(h.position.x,h.position.z,c.x,c.z)>30*30) h.position.set(c.x,0,c.z);
    hx=h.position.x; hz=h.position.z;
  } else { const t=polisHedefi(c); hx=t.x; hz=t.z; }
  const dx=hx-c.x, dz=hz-c.z;
  const want=Math.atan2(dz,dx); let diff=((want-c.ang+Math.PI*3)%TAU)-Math.PI;
  c.ang+=clamp(diff,-2*dt,2*dt);
  const istenen=(c.durum==="kesme")?(d<9?5:22):28;
  c.v+=(istenen-c.v)*Math.min(1,1.2*dt);
  TMPA.x=c.x+Math.cos(c.ang)*c.v*dt; TMPA.z=c.z+Math.sin(c.ang)*c.v*dt;
  if(pushOut(TMPA,1.6)){ c.v*=.4; c.ang+=rnd(-1,1)*dt*4; }
  c.x=TMPA.x; c.z=TMPA.z; c.spin+=c.v*dt*1.6; c.steer=-clamp(diff,-.4,.4);
  if(d<6){ hp-=(inCar?7:16)*dt; shake=Math.max(shake,.22); }
}
function updateWorld(dt,time){
  /* siren yanıp sönmesi artık ortak: tek malzeme, tüm devriyeler senkron */
  zekaGuncelle(dt);
  const sOn=Math.sin(time*9)>0;
  carMat.sirR.emissiveIntensity=sOn?3.2:.12;
  carMat.sirB.emissiveIntensity=sOn?.12:3.2;
  carMat.far.emissiveIntensity=nightF*2.4+.15;
  // yönetici: trafik yoğunluğu (0-1). Fazla araçlar oyuncudan uzaktayken kaybolur, artınca uzakta yeniden belirir.
  const TRF=Math.round(Q.car*(window.AY?Math.max(0,Math.min(1,AY("trafikYogunlugu",1))):1));
  for(const c of cars){
    if(!c.cop&&c!==inCar&&!c.dead&&!iceride){
      if(c.k>=TRF&&c.on&&dist2(c.x,c.z,player.x,player.z)>140*140){ c.on=false; writeCar(c); continue; }
      if(c.k<TRF&&!c.on){ const d=pick(DIRS), i=clamp(Math.round(player.x/CELL)+ri(-3,3),1,SEA_I-1), j=clamp(Math.round(player.z/CELL)+ri(-3,3),1,GRID-1);
        laneOff(d,LO); c.i=i;c.j=j;c.dir=d;c.ang=Math.atan2(d.z,d.x); c.x=i*CELL+LO.x-d.x*70; c.z=j*CELL+LO.z-d.z*70; c.v=0; c.on=true; }
    }
    if(!c.on){ writeCar(c); continue; }
    if(c!==inCar){
      if(c.cop&&wanted>0){
        c.chase=true;
        if(ZEKA.mod==="yuka"&&!c.hayalet){ c.hayalet=zekaHayalet();
          if(c.hayalet) c.hayalet.position.set(c.x,0,c.z); }
        chaseAI(c,dt);
      }
      else{
        if(c.chase){ c.chase=false; syncGrid(c); }
        driveAI(c,dt);
      }
      const far=dist2(c.x,c.z,player.x,player.z);
      if(c.cop&&wanted===0&&far>200*200){ c.on=false; writeCar(c); continue; }
      if(!iceride && !c.cop && far>520*520){
        const d=pick(DIRS), i=clamp(Math.round(player.x/CELL)+ri(-3,3),1,SEA_I-1),
              j=clamp(Math.round(player.z/CELL)+ri(-3,3),1,GRID-1);
        laneOff(d,LO);
        c.i=i;c.j=j;c.dir=d;c.ang=Math.atan2(d.z,d.x);
        c.x=i*CELL+LO.x-d.x*70; c.z=j*CELL+LO.z-d.z*70;
      }
    }
    /* kaldırım yüksekliğine yumuşak geçiş */
    c.y+=clamp(zeminY(c.x,c.z)-c.y,-4*dt,4*dt);
    writeCar(c);
  }
  carFlush();
  for(const p of peds){
    if(!p.on){ writePed(p,dt,0); continue; }
    if(p.dead){
      /* ezilen yaya bir süre sonra, oyuncu uzaktayken şehre geri döner */
      p.deadT-=dt;
      if(p.deadT<=0&&dist2(p.x,p.z,player.x,player.z)>120*120){
        kaldirimaYerlestir(p,player.x,player.z); p.fixed=false; p.on=true;
      }
      writePed(p,dt,0); continue;
    }
    if(p.fixed){ writePed(p,dt,0); continue; }
    p.fear=Math.max(0,p.fear-dt*.5);
    const sp=p.sp*(1+p.fear*1.6);
    yayaYurut(p,dt,sp);
    if(!iceride && dist2(p.x,p.z,player.x,player.z)>340*340)
      kaldirimaYerlestir(p,player.x,player.z);
    p.y=zeminY(p.x,p.z);
    writePed(p,dt,sp);
  }
  rigFlush(pedMesh);
  for(const d of dogs){
    d.t-=dt;
    if(!d.target||d.t<=0){ d.t=rnd(3,8);
      let near=null;
      for(const c of cats) if(dist2(c.x,c.z,d.x,d.z)<1200){ near=c; break; }
      d.target=(near&&Math.random()<.7)?near:null;
      if(d.target&&Math.random()<.5){ feed("Bir köpek kedi kovalıyor","sokak");
        if(dist2(d.x,d.z,player.x,player.z)<3000) sfx.bark(); } }
    let sp=d.sp;
    if(d.target){ d.ang=Math.atan2(d.target.z-d.z,d.target.x-d.x); sp=d.sp*1.5; d.target.flee=1.4;
      if(dist2(d.target.x,d.target.z,d.x,d.z)<5) d.target=null; }
    else if(d.t<=0) d.ang+=rnd(-1.5,1.5);
    d.x+=Math.cos(d.ang)*sp*dt; d.z+=Math.sin(d.ang)*sp*dt;
    TMP.x=d.x; TMP.z=d.z;
    if(pushOut(TMP,.5)) d.ang+=rnd(1.8,3.4);
    d.x=TMP.x; d.z=TMP.z;
    if(dist2(d.x,d.z,player.x,player.z)>260*260){
      d.x=player.x+rnd(-70,70); d.z=player.z+rnd(-70,70); }
    writeQuad(dogRig,d,time,sp);
  }
  rigFlush(dogRig);
  for(const c of cats){
    c.flee=Math.max(0,c.flee-dt*.6); c.t-=dt;
    if(c.t<=0){ c.ang+=rnd(-2.2,2.2); c.t=rnd(2,5); }
    if(dist2(c.x,c.z,player.x,player.z)<50){
      c.ang=Math.atan2(c.z-player.z,c.x-player.x); c.flee=1.2; }
    const sp=c.sp*(c.flee>0?1.7:.5);
    c.x+=Math.cos(c.ang)*sp*dt; c.z+=Math.sin(c.ang)*sp*dt;
    TMP.x=c.x; TMP.z=c.z;
    if(pushOut(TMP,.35)) c.ang+=rnd(1.8,3.4);
    c.x=TMP.x; c.z=TMP.z;
    if(dist2(c.x,c.z,player.x,player.z)>240*240){
      c.x=player.x+rnd(-60,60); c.z=player.z+rnd(-60,60); }
    writeQuad(catRig,c,time,sp);
  }
  rigFlush(catRig);
  // martılar
  const dm=birdObj;
  let cx=0,cz=0; birdData.forEach(b=>{cx+=b.x;cz+=b.z;}); cx/=birdData.length; cz/=birdData.length;
  birdData.forEach((b,k)=>{
    if(b.land>0){ b.land-=dt; b.y=lerp(b.y,.4,Math.min(1,4*dt)); if(b.land<=0) b.vy=5; }
    else{
      b.vx+=((cx-b.x)*.02+rnd(-2,2))*dt; b.vz+=((cz-b.z)*.02+rnd(-2,2))*dt;
      const dx=b.x-player.x, dz=b.z-player.z;
      if(dx*dx+dz*dz<900){ b.vx+=dx*.06; b.vz+=dz*.06; b.vy+=3*dt; }
      const s=Math.hypot(b.vx,b.vz)||1, mx=clamp(s,5,13);
      b.vx=b.vx/s*mx; b.vz=b.vz/s*mx;
      b.vy+=(clamp(20-b.y,-6,6)-b.vy)*.6*dt;
      b.y=clamp(b.y+b.vy*dt,1,44);
      if(Math.random()<.05*dt&&b.y<12) b.land=rnd(3,9);
    }
    b.x+=b.vx*dt; b.z+=b.vz*dt; b.ph+=dt*14;
    if(dist2(b.x,b.z,player.x,player.z)>320*320){ b.x=player.x+rnd(-120,120); b.z=player.z+rnd(-120,120); }
    dm.position.set(b.x,b.y,b.z);
    dm.rotation.set(0,-Math.atan2(b.vz,b.vx),Math.sin(b.ph)*.5);
    dm.updateMatrix(); birds.setMatrixAt(k,dm.matrix);
  });
  birds.instanceMatrix.needsUpdate=true;
  if(Math.random()<dt*.25) sfx.gull();
  // tekneler sallanır
  boats.forEach(b=>{ b.userData.ph+=dt;
    b.position.y=Math.sin(b.userData.ph*.8)*(b===inBoat?.09:.18);
    b.rotation.z=Math.sin(b.userData.ph*.6)*.035; });
  // aranma
  if(wanted>0){
    crimeT+=dt;
    const near=cars.some(c=>c.on&&c.cop&&dist2(c.x,c.z,player.x,player.z)<120*120);
    let have=0; for(const c of cars) if(c.cop&&c.on) have++;
    while(have<wanted&&have<4){ if(!spawnCop()) break; have++; feed("Devriye yola çıktı","polis");
      konus("Devriye yola çıktı"); }
    if(crimeT>22&&!near){ wanted--; crimeT=0; feed(wanted?"Baskı azalıyor":"Temizsin","polis");
      konus(wanted?"Baskı azalıyor":"Temizsin",true); }
  }
  // yağmur
  if(rain){
    rain.material.opacity=lerp(rain.material.opacity,weather==="rain"?.55:0,Math.min(1,2*dt));
    rain.position.set(player.x,0,player.z);
    if(rain.material.opacity>.01){
      const pos=rain.geometry.attributes.position.array;
      for(let i=0;i<pos.length;i+=3){ pos[i+1]-=26*dt; pos[i]+=2.5*dt;
        if(pos[i+1]<0){ pos[i]=rnd(-40,40); pos[i+1]=rnd(28,36); pos[i+2]=rnd(-40,40); } }
      rain.geometry.attributes.position.needsUpdate=true;
    }
  }
  if(waterMat&&waterMat.map){ waterMat.map.offset.x+=dt*.012; waterMat.map.offset.y+=dt*.006; }
  updateSmoke(dt);
}

/* ═════════════════ kamera ═════════════════ */
/* Oyuncudan kameraya doğru örnekleyip ilk engelin berisine çeker.
   Böylece araya giren duvar görüşü kapatmıyor. */
function kamerayiYaklastir(hedef,px,pz,zy){
  const dx=hedef.x-px, dz=hedef.z-pz, uz=Math.hypot(dx,dz);
  if(uz<.4) return;
  /* Tarama OYUNCUDAN başlar ve ilk engelde durur. Kameradan başlayıp ilk boş
     noktada dönmek yanlıştı: kameranın kendi noktası neredeyse hep boş
     olduğundan arada duran duvar hiç görülmüyordu. */
  /* örnek aralığı mesafeye değil ~1.6 m'ye bağlı: ince duvarlar atlanmasın */
  const N=Math.max(3,Math.min(14,Math.round(uz/1.6)));
  let iyi=0;
  for(let k=1;k<=N;k++){
    const t=k/N;
    TMP.x=px+dx*t; TMP.z=pz+dz*t;
    if(pushOut(TMP,1.05)) break;    /* buradan ötesi kapalı */
    iyi=t;
  }
  if(iyi>=1) return;                /* yol tamamen açık, kamera yerinde kalsın */
  /* İlk örnek bile kapalıysa oyuncu duvara yapışmış: kamerayı omzuna al.
     Sabit bir oran (ör. %20) uzak kamerada hâlâ duvarın içinde kalıyordu. */
  const t=Math.max(iyi,Math.min(1.2/uz,1));
  hedef.x=px+dx*t; hedef.z=pz+dz*t;
  hedef.y=Math.max(hedef.y*t+(1.5+zy)*(1-t),.9);
}
const CAMS=["Takip","Omuz","Kaput","Tampon","İç","Sinematik","Foto"];
let camMode=0, shake=0, cineT=0, cineShot=0;
const camPos=new THREE.Vector3(), camLook=new THREE.Vector3();
const camBak={v:new THREE.Vector3(),bas:false};
function updateCamera(dt,time){
  const speedK=inCar?clamp(Math.abs(inCar.v)/inCar.cl.top,0,1):
    (inBoat?clamp(Math.abs(inBoat.userData.v)/12,0,1):clamp(player.speed/6.4,0,1));
  const zy=inCar?(inCar.y||0):(player.y||0);   /* kaldırımda kamera da yükselsin */
  const mode=CAMS[camMode];
  if(hit("look")) yaw=(inCar?inCar.ang:player.ang)+Math.PI;
  const ez=r=>1-Math.exp(-r*dt);          /* kare hızından bağımsız takip */
  if(mode==="Omuz"){
    /* omuz kamerası: oyuncunun sağ arkasından, yakın plan (2. not §2) */
    const tgtY=(inCar?1.78:1.52)+zy, sag=inCar?.95:.62;
    const dist=(inCar?4.6:2.6)+speedK*1.4;
    camPos.set(player.x-Math.sin(yaw)*Math.cos(pitch)*dist+Math.cos(yaw)*sag,
               Math.max(tgtY+Math.sin(pitch)*dist+.45,.9),
               player.z-Math.cos(yaw)*Math.cos(pitch)*dist-Math.sin(yaw)*sag);
    kamerayiYaklastir(camPos,player.x,player.z,zy);
    camera.position.lerp(camPos,ez(inCar?11:14));
    camLook.set(player.x+Math.cos(yaw)*sag*.45,tgtY+.18,player.z-Math.sin(yaw)*sag*.45);
  } else if(mode==="İç"&&inCar){
    /* araç içi birinci şahıs: sürücü koltuğundan (2. not §2) */
    const c=inCar, ya=-Math.sin(c.ang)*.36, yz=Math.cos(c.ang)*.36;
    camPos.set(c.x+Math.cos(c.ang)*.12+ya,1.16+zy,c.z+Math.sin(c.ang)*.12+yz);
    camLook.set(c.x+Math.cos(c.ang)*30+ya,1.06+zy,c.z+Math.sin(c.ang)*30+yz);
    camera.position.lerp(camPos,ez(26));
  } else if(mode==="Kaput"&&inCar){
    const c=inCar;
    camPos.set(c.x+Math.cos(c.ang)*.3,1.75+zy,c.z+Math.sin(c.ang)*.3);
    camLook.set(c.x+Math.cos(c.ang)*30,1.4+zy,c.z+Math.sin(c.ang)*30);
    camera.position.lerp(camPos,ez(22));
  } else if(mode==="Tampon"&&inCar){
    const c=inCar;
    camPos.set(c.x+Math.cos(c.ang)*2.3,.62+zy,c.z+Math.sin(c.ang)*2.3);
    camLook.set(c.x+Math.cos(c.ang)*30,.7+zy,c.z+Math.sin(c.ang)*30);
    camera.position.lerp(camPos,ez(22));
  } else if(mode==="Sinematik"){
    cineT-=dt;
    if(cineT<=0){ cineT=rnd(4,7); cineShot=ri(0,3); }
    const ang=[0.7,2.3,4.1,5.4][cineShot], dd=[14,9,20,11][cineShot], hh=[2.2,1.2,7,3][cineShot];
    camPos.set(player.x+Math.cos(ang+time*.05)*dd,hh+zy,player.z+Math.sin(ang+time*.05)*dd);
    /* Eskiden kamera yalnız binanın içinden dışarı itiliyordu; kamerayla
       oyuncu arasına bina girdiğinde görüş tamamen kapanıyordu. Artık
       oyuncudan kameraya doğru tarayıp ilk engelin berisinde duruyor. */
    kamerayiYaklastir(camPos,player.x,player.z,zy);
    camLook.set(player.x,1.3+zy,player.z);
    camera.position.lerp(camPos,ez(2.6));
  } else {
    const tgtY=(inCar?1.9:(inBoat?3.2:1.5))+zy,
          dist=(inCar?9.5:(inBoat?(inBoat.userData.uz*.9+8):5.6))+speedK*2.8;
    camPos.set(player.x-Math.sin(yaw)*Math.cos(pitch)*dist,
               Math.max(tgtY+Math.sin(pitch)*dist+1.1,.9),
               player.z-Math.cos(yaw)*Math.cos(pitch)*dist);
    kamerayiYaklastir(camPos,player.x,player.z,zy);
    camera.position.lerp(camPos,ez(inCar?7:10));
    camLook.set(player.x,tgtY+.35,player.z);
  }
  const wantFov=(mode==="Foto"?42:54)+speedK*16;
  if(Math.abs(camera.fov-wantFov)>.05){
    camera.fov=lerp(camera.fov,wantFov,ez(3)); camera.updateProjectionMatrix(); }
  /* boştayken kamera neredeyse hiç sallanmıyor — "kararsız görüntü" hissini bu veriyordu */
  const hs=shake*2.2+(inCar?speedK*.035:.003);
  camera.position.x+=Math.sin(time*11.3)*hs*.3+(shake?rnd(-1,1)*shake*.6:0);
  camera.position.y+=Math.sin(time*8.7)*hs*.26+(shake?rnd(-1,1)*shake*.5:0);
  /* Bakış noktası da yumuşatılıyor: kamera dönüşleri artık kırılmıyor. */
  if(!camBak.bas){ camBak.bas=true; camBak.v.copy(camLook); }
  camBak.v.lerp(camLook,ez(inCar?16:13));
  camera.lookAt(camBak.v);
  camera.rotateZ(Math.sin(time*1.7)*.0016+(inCar?(inCar.yat||0)*.35:0));
  shake=Math.max(0,shake-dt*1.8);
  sky.position.copy(camera.position);
}

/* ═════════════════ mini harita ═════════════════ */
const mini=document.getElementById("mini"), mg=mini.getContext("2d");
function drawMini(){
  const R=230, S=264/(R*2);
  mg.clearRect(0,0,264,264);
  mg.save(); mg.translate(132,132); mg.scale(S,S); mg.translate(-player.x,-player.z);
  // deniz
  mg.fillStyle="#14384f";
  mg.fillRect(SEA_I*CELL+ROAD/2,player.z-R,600,R*2);
  mg.strokeStyle="#39405c"; mg.lineWidth=ROAD*.7; mg.beginPath();
  const i0=Math.floor((player.x-R)/CELL), i1=Math.ceil((player.x+R)/CELL);
  const j0=Math.floor((player.z-R)/CELL), j1=Math.ceil((player.z+R)/CELL);
  for(let i=Math.max(0,i0);i<=Math.min(SEA_I,i1);i++){ mg.moveTo(i*CELL,player.z-R); mg.lineTo(i*CELL,player.z+R); }
  for(let j=Math.max(0,j0);j<=Math.min(GRID,j1);j++){ mg.moveTo(Math.max(player.x-R,0),j*CELL);
    mg.lineTo(Math.min(player.x+R,SEA_I*CELL),j*CELL); }
  mg.stroke();
  /* Binalar da çizilir: harita artık yalnız yol ızgarası değil. */
  mg.fillStyle="#262c42";
  const ci0=clamp(Math.floor((player.x-R)/CELL),0,GRID-1);
  const ci1=clamp(Math.ceil((player.x+R)/CELL),0,GRID-1);
  const cj0=clamp(Math.floor((player.z-R)/CELL),0,GRID-1);
  const cj1=clamp(Math.ceil((player.z+R)/CELL),0,GRID-1);
  for(let i=ci0;i<=ci1;i++) for(let j=cj0;j<=cj1;j++)
    for(const b of rectGrid[i][j]){
      if(b.rihtim||b.w>120||b.d>120) continue;
      mg.fillRect(b.x,b.z,b.w,b.d); }
  /* kurum kapıları: nereye girilebileceği haritadan görünsün */
  mg.fillStyle="#3fe0c0";
  for(const kp of kapilar){
    if(dist2(kp.x,kp.z,player.x,player.z)>R*R) continue;
    mg.fillRect(kp.x-2,kp.z-2,4,4); }
  mg.fillStyle="#5b6280";
  for(const c of cars) if(c.on&&!c.cop) mg.fillRect(c.x-3.4,c.z-3.4,6.8,6.8);
  mg.fillStyle="#ff5468";
  for(const c of cars) if(c.on&&c.cop) mg.fillRect(c.x-5,c.z-5,10,10);
  if(mission){ const s=mission.stages[mission.i];
    mg.fillStyle="#ffc24a"; mg.beginPath(); mg.arc(s.pos.x,s.pos.z,8,0,TAU); mg.fill(); }
  mg.restore();
  // oyuncu oku
  mg.save(); mg.translate(132,132); mg.rotate((inCar?inCar.ang:player.ang)+Math.PI/2);
  mg.fillStyle="#3fe0c0"; mg.beginPath(); mg.moveTo(0,-7); mg.lineTo(5,6); mg.lineTo(-5,6);
  mg.closePath(); mg.fill(); mg.restore();
  mg.fillStyle="rgba(236,233,225,.5)"; mg.font="9px monospace"; mg.fillText("K",128,12);
}

/* ═════════════════ menü & ayarlar ═════════════════ */
const menuEl=document.getElementById("menu"), bindsEl=document.getElementById("binds");
const NICE={KeyW:"W",KeyA:"A",KeyS:"S",KeyD:"D",ShiftLeft:"Shift",Space:"Boşluk",KeyF:"F",KeyE:"E",
  KeyJ:"J",KeyV:"V",KeyC:"C",KeyT:"T",KeyR:"R",KeyM:"M",KeyP:"P",Escape:"Esc"};
const PADNAME={0:"A",1:"B",2:"X",3:"Y",4:"LB",5:"RB",6:"LT",7:"RT",8:"Sel",9:"Start",
  10:"L3",11:"R3",12:"D↑",13:"D↓",14:"D←",15:"D→"};
const keyName=c=>NICE[c]||c.replace("Key","").replace("Digit","");
function drawBinds(){
  bindsEl.innerHTML="";
  ACTIONS.forEach(([id,label])=>{
    const row=document.createElement("div"); row.className="row";
    row.innerHTML='<div class="nm">'+label+'</div>';
    const k=document.createElement("div"); k.className="key"+(listening===id?" listen":"");
    k.textContent=listening===id?"basın…":keyName(bind[id].key);
    k.onclick=()=>{listening=listening===id?null:id;drawBinds();};
    const p=document.createElement("div"); p.className="key pad";
    /* -1 = kolda karşılığı yok (tüm standart düğmeler dolu) */
    p.textContent=bind[id].pad<0?"—":
      (PADNAME[bind[id].pad]!==undefined?PADNAME[bind[id].pad]:"B"+bind[id].pad);
    p.onclick=()=>{listening=listening===id?null:id;drawBinds();};
    row.appendChild(k); row.appendChild(p); bindsEl.appendChild(row);
  });
}
drawBinds();
function saveCfg(){ store.set("yalikent:cfg",{bind,money,deadzone,sens,invY,quality,vol:A.vol,
  name:playerName,smooth,autoRes,fx:fxOn,fps:showFps,fpsCap,axisMode,
  tts:SES.acik,ver:VERSION}); }
/* kaydırıcı her piksel hareketinde localStorage'a yazmasın */
let saveTid=null;
function saveSoon(){ if(saveTid) clearTimeout(saveTid);
  saveTid=setTimeout(()=>{saveTid=null;saveCfg();},350); }

const AXNAME={auto:"Oto",a23:"2·3",a34:"3·4",a25:"2·5"}, AXORDER=["auto","a23","a34","a25"];
const FPSCAPS=[30,60,90,120];
const $=id=>document.getElementById(id);

/* menüdeki her denetimi mevcut duruma göre tazele — yükleme ve sıfırlama ortak kullanır */
function syncUI(){
  drawBinds();
  $("dz").value=Math.round(deadzone*100);   $("dzv").textContent=deadzone.toFixed(2);
  $("sens").value=Math.round(sens*100);     $("sensv").textContent=sens.toFixed(2);
  $("smo").value=Math.round(smooth*100);    $("smov").textContent=smooth.toFixed(2);
  $("vol").value=Math.round(A.vol*100);     $("volv").textContent=Math.round(A.vol*100);
  $("invy").textContent=invY?"Açık":"Kapalı";
  $("ares").textContent=autoRes?"Açık":"Kapalı";
  $("fxv").textContent=fxOn?"Açık":"Kapalı";
  $("fpsv").textContent=showFps?"Açık":"Kapalı";
  $("fpst").textContent=fpsCap;
  $("sesv").textContent=SES.varMi?(SES.acik?"A\u00e7\u0131k":"Kapal\u0131")
    :"cihazda T\u00fcrk\u00e7e ses yok";
  $("zeka").textContent=ZEKA.mod==="yuka"?"Yuka":"yerle\u015fik";
  $("fsv").textContent=wantFS?"Açık":"Kapalı";
  $("axm").textContent=AXNAME[axisMode]||"Oto";
  document.querySelectorAll("#qual div").forEach(x=>x.classList.toggle("on",x.dataset.q===quality));
  if(!showFps) $("fps").textContent="";
}
function applyQuality(q){
  if(!QSET[q]) return;
  quality=q;
  /* aktör sayıları havuz boyutuna bağlı olduğu için korunur */
  Q=Object.assign({},QSET[quality],{ped:Q.ped,dog:Q.dog,cat:Q.cat,bird:Q.bird,car:Q.car,rain:Q.rain});
  dynScale=1; applyScale(); applyFx(); setShadows(QSET[quality].shadow);
}
let yeniOyuncu=false;
async function loadCfg(){
  const c=await store.get("yalikent:cfg"); if(!c){ yeniOyuncu=true; ilkPara(); return; }
  if(c.bind) bind=Object.assign(JSON.parse(JSON.stringify(DEF)),c.bind);
  if(typeof c.money==="number") money=c.money;
  if(c.deadzone) deadzone=c.deadzone; if(c.sens) sens=c.sens; if(c.invY) invY=c.invY;
  if(c.vol!==undefined) A.vol=c.vol;
  if(typeof c.smooth==="number") smooth=c.smooth;
  if(typeof c.autoRes==="boolean") autoRes=c.autoRes;
  if(typeof c.fx==="boolean") fxOn=c.fx;
  if(typeof c.fps==="boolean") showFps=c.fps;
  if(FPSCAPS.indexOf(c.fpsCap)>=0) fpsCap=c.fpsCap;
  if(typeof c.tts==="boolean") SES.acik=c.tts;
  if(c.axisMode) axisMode=c.axisMode;
  if(typeof c.name==="string") playerName=c.name;
  if(c.quality) applyQuality(c.quality); else { applyScale(); applyFx(); }
  syncUI();
  if(money) feed("Kayıt yüklendi: ₺"+money,"kayıt");
}
$("reset").onclick=()=>{bind=JSON.parse(JSON.stringify(DEF));listening=null;syncUI();saveCfg();};
/* kaydı sil: bellekteki ayarlar da fabrika değerine dönmeli, yoksa
   25 saniyelik otomatik kayıt eski değerleri geri yazıyordu */
$("wipe").onclick=()=>{
  store.del("yalikent:cfg");
  bind=JSON.parse(JSON.stringify(DEF)); listening=null;
  money=0; deadzone=.18; sens=1; invY=false; smooth=.45; A.vol=.7;
  autoRes=true; fxOn=true; showFps=true; fpsCap=60; wantFS=true; SES.acik=true;
  axisMode="auto"; lookLocked=false; axPeak.length=0; axMin.length=0;
  padCal=[]; padCalDone=false;
  applyQuality(MOBILE?"mid":"high");
  syncUI(); feed("Kayıt silindi","kayıt");
};
$("dz").oninput=function(){deadzone=this.value/100;$("dzv").textContent=deadzone.toFixed(2);saveSoon();};
$("sens").oninput=function(){sens=this.value/100;$("sensv").textContent=sens.toFixed(2);saveSoon();};
$("smo").oninput=function(){smooth=this.value/100;$("smov").textContent=smooth.toFixed(2);saveSoon();};
$("vol").oninput=function(){A.vol=this.value/100;$("volv").textContent=this.value;saveSoon();};
$("invy").onclick=function(){invY=!invY;this.textContent=invY?"Açık":"Kapalı";saveCfg();};
$("fsv").onclick=function(){wantFS=!wantFS;this.textContent=wantFS?"Açık":"Kapalı";saveCfg();};
document.querySelectorAll("#qual div").forEach(d=>{
  d.onclick=()=>{ applyQuality(d.dataset.q); syncUI(); saveCfg(); };
});
function goFullscreen(){
  if(!wantFS) return;
  const el=document.documentElement;
  const rq=el.requestFullscreen||el.webkitRequestFullscreen||el.mozRequestFullScreen;
  if(rq) { try{ const p=rq.call(el); if(p&&p.catch) p.catch(()=>{}); }catch(e){} }
  setTimeout(()=>{ try{ if(screen.orientation&&screen.orientation.lock)
    screen.orientation.lock("landscape").catch(()=>{}); }catch(e){} },120);
  scrollTo(0,1);
}
$("axm").onclick=function(){
  axisMode=AXORDER[(AXORDER.indexOf(axisMode)+1)%AXORDER.length];
  lookLocked=false; axPeak.length=0; axMin.length=0;
  this.textContent=AXNAME[axisMode]; saveCfg(); };
$("cal").onclick=function(){
  padCal=[]; padCalDone=false; lookF.x=lookF.y=0;
  this.textContent=calibratePad()?"Tamam ✓":"Kol yok";
  setTimeout(()=>{this.textContent="Kalibre et";},1400); };
$("ares").onclick=function(){ autoRes=!autoRes;
  if(!autoRes){ dynScale=1; applyScale(); }
  this.textContent=autoRes?"Açık":"Kapalı"; saveCfg(); };
$("fxv").onclick=function(){ fxOn=!fxOn; applyFx();
  this.textContent=fxOn?"Açık":"Kapalı"; saveCfg(); };
$("fpsv").onclick=function(){ showFps=!showFps;
  if(!showFps) $("fps").textContent="";
  this.textContent=showFps?"Açık":"Kapalı"; saveCfg(); };
/* FPS hedefi: eskiden ekranın tazeleme hızı hedefleniyordu; 120 Hz panelde
   oyun 60 FPS'te akıcıyken bile boşuna çözünürlük düşürüyordu */
/* sekme geçişi: tek dinleyici, hangi sekmeye dokunulduysa onu açar */
(function(){
  const tb=document.getElementById("tabs");
  if(!tb) return;
  const sekmeler=[].slice.call(tb.children);
  const sayfalar=[].slice.call(document.querySelectorAll(".tp"));
  const ac=ad=>{
    sekmeler.forEach(e=>e.classList.toggle("on",e.dataset.t===ad));
    sayfalar.forEach(e=>e.classList.toggle("on",e.dataset.t===ad));
  };
  sekmeler.forEach(e=>{ e.onclick=()=>ac(e.dataset.t); });
  YK_SEKME=ac;
})();
$("sesv").onclick=function(){
  SES.acik=!SES.acik;
  if(!SES.acik) sesDurdur();
  this.textContent=SES.varMi?(SES.acik?"A\u00e7\u0131k":"Kapal\u0131"):"cihazda T\u00fcrk\u00e7e ses yok";
  if(SES.acik) konus("Seslendirme a\u00e7\u0131k",true);
  saveCfg(); };
$("fpst").onclick=function(){
  fpsCap=FPSCAPS[(FPSCAPS.indexOf(fpsCap)+1)%FPSCAPS.length];
  dynScale=1; applyScale(); this.textContent=fpsCap; saveCfg(); };

let started=false, gateDone=false;
document.getElementById("play").onclick=()=>{
  menuEl.classList.add("hide"); started=true; listening=null;
  goFullscreen(); initAudio();
  if(!MOBILE) kilitIste();
};

/* ═════════════════ giriş ekranı ═════════════════ */
const gateEl=document.getElementById("gate"), nameEl=document.getElementById("pname"),
      errEl=document.getElementById("gerr");
function enterGame(){
  const v=(nameEl.value||"").replace(/\s+/g," ").trim().slice(0,16);
  if(v.length<2){ errEl.textContent="En az 2 karakter yaz."; nameEl.focus(); return; }
  playerName=v; gateDone=true;
  document.getElementById("who").textContent=playerName;
  document.getElementById("menuName").textContent=playerName;
  gateEl.classList.add("hide"); menuEl.classList.remove("hide");
  resize(); saveCfg(); initAudio();
  feed("Hoş geldin "+playerName+", şehir seni bekliyor.","yalıkent");
}
document.getElementById("gstart").onclick=enterGame;
nameEl.addEventListener("keydown",e=>{ e.stopPropagation();
  if(e.key==="Enter"){ e.preventDefault(); enterGame(); } });
nameEl.addEventListener("keyup",e=>e.stopPropagation());
nameEl.addEventListener("input",()=>{ errEl.textContent=""; });
/* (2026-11-30) Ortak hesapla girildiyse oyunun kendi isim ekranı atlanır: ad hesaptan gelir. Misafir kendi takma adını yine buradan yazar. */
// yönetici: yeni oyuncunun başlangıç parası (bir kez)
function ilkPara(){ if(!yeniOyuncu||!window.Baglanti||!Baglanti.ayarlar) return; const p=Math.max(0,Math.min(1e6,Math.round(AY("baslangicParasi",0)))); if(!p) return; yeniOyuncu=false; money+=p; try{ saveCfg(); }catch{} }
window.addEventListener("baglanti:ayar",ilkPara); window.addEventListener("baglanti:giris",ilkPara);
window.addEventListener("baglanti:giris",e=>{ const o=e.detail||{};
  if(gateDone||o.misafir||!o.ad) return;
  nameEl.value=String(o.ad).slice(0,16); enterGame(); });

/* ═════════════════ kurulum ═════════════════ */
asama("şehir"); buildCity();
player={x:(SEA_I-2)*CELL+6,z:GRID/2*CELL+6,y:0,ang:0,tAng:0,speed:0,hitT:0,
        vy:0,havada:0};
playerPed=newPed(PED_OYUNCU,true); playerPed.fixed=true;
kontrolModu();   /* tuş düzenini başlangıç moduna göre kur */
asama("aktörler"); dogRig=quadRig(DOGD,Q.dog); catRig=quadRig(CATD,Q.cat);
for(let k=0;k<CARN;k++) cars.push(newCar(k,k>=Q.car,k<Q.car));
/* son yuva oyuncunun: peds dizisine girmez, yoksa updateWorld onu gizler */
for(let k=0;k<PED_OYUNCU;k++) peds.push(newPed(k,k<Q.ped));
for(let k=0;k<Q.dog;k++) dogs.push(newDog(k));
for(let k=0;k<Q.cat;k++) cats.push(newCat(k));
for(const q of SINIF) if(q.boya.instanceColor) q.boya.instanceColor.needsUpdate=true;
rigColorFlush(pedMesh); rigColorFlush(dogRig); rigColorFlush(catRig);
for(const c of cars) writeCar(c);
writePed(playerPed,0,0);
for(const p of peds) writePed(p,0,0);
for(const d of dogs) writeQuad(dogRig,d,0,0);
for(const c of cats) writeQuad(catRig,c,0,0);
carFlush(); rigFlush(pedMesh); rigFlush(dogRig); rigFlush(catRig);
asama("hava ve ışık"); makeBirds(); makeRain(); makeSmoke(); applyTime();
apkKur(); sesKur(); zekaKur();
document.getElementById("load").classList.add("hide");
feed("Gün batımı. Liman sakin.","yalıkent");
loadCfg().then(()=>{ if(playerName) nameEl.value=playerName;
  if(!MOBILE) nameEl.focus(); }).catch(()=>{});

function resize(){ camera.aspect=innerWidth/innerHeight; camera.updateProjectionMatrix();
  renderer.setSize(innerWidth,innerHeight); applyScale(); }
addEventListener("resize",resize);
addEventListener("orientationchange",()=>setTimeout(resize,250));
document.body.addEventListener("touchstart",()=>{ if(started) goFullscreen(); initAudio(); },{once:true});

const clockEl=document.getElementById("clock"), spdEl=document.getElementById("spd"),
      hpEl=document.getElementById("hp"), dmgEl=document.getElementById("dmg"),
      moneyEl=document.getElementById("money"), carEl=document.getElementById("carname"),
      starEl=document.getElementById("stars");
let last=performance.now(), acc=0, cine=false, saveT=0;
let hudT=0, miniT=0, shT=0, statT=0;
let wantShot=false;
const takeShot=()=>{ wantShot=true; };
let fpsAcc=0, fpsN=0, fpsShow=0, resLockT=0, resPending=false, fpsBefore=0, lowN=0;
const fpsEl=document.getElementById("fps");
function frame(now){
  requestAnimationFrame(frame);
  let dt=(now-last)/1000; last=now; dt=Math.min(dt,.05);
  const time=now/1000;
  pollPad();
  /* giriş ekranındayken sahne çizilmez; tuş tamponu da birikmemeli */
  if(!gateDone){ for(const k in pressed) pressed[k]=false; return; }
  hintText="";
  kapiTara();
  if(MOBILE) kontrolModu();
  if(iceride) hintText=icKapidaMi()?keyName(bind.use.key)+" — dışarı çık":"";
  else if(inBoat) hintText=keyName(bind.use.key)+" — tekneden in";
  else if(yakinGemi) hintText=keyName(bind.use.key)+" — tekneye bin";
  else if(yakinKapi) hintText=keyName(bind.use.key)+" — içeri gir";

  if(hit("menu")){ started=!started; menuEl.classList.toggle("hide",started);
    if(!started) sesDurdur();
    if(started){ goFullscreen(); initAudio(); }
    else if(document.pointerLockElement) document.exitPointerLock();
    drawBinds(); }

  if(started){
    if(hit("use")){
      if(iceride){ if(icKapidaMi()) icerdenCik(); }
      else if(inBoat) gemidenIn();
      else {
        /* Bir araç bina kapısının önünde park etmişse eskiden kapı önceliğiyle
           binaya giriliyor, araca binilemiyordu. Artık hangisi yakınsa o. */
        let aracD=1e9;
        for(const c of cars){ if(!c.on) continue;
          const d=dist2(c.x,c.z,player.x,player.z);
          if(d<aracD) aracD=d; }
        const aracM=Math.sqrt(aracD);
        const kapiM=yakinKapi?Math.hypot(yakinKapi.x-player.x,yakinKapi.z-player.z):1e9;
        const gemiM=yakinGemi?Math.hypot(yakinGemi.position.x-player.x,
                                         yakinGemi.position.z-player.z):1e9;
        /* Araç kolu uzunluğundaysa ona binilir. Kapının tam önünde dururken
           bile 1.6 m'lik bir kayırma araca veriliyor: oyuncu kapıya değecek
           kadar yakın olsa da yanındaki arabaya binebilsin. Kapı belirgin
           biçimde daha yakınsa kapı kazanır. */
        if(aracM<5.3&&aracM<=kapiM+1.6&&aracM<=gemiM+1.6) toggleCar();
        else if(gemiM<=kapiM&&yakinGemi) gemiyeBin(yakinGemi);
        else if(yakinKapi) iceriGir(yakinKapi);
        else toggleCar();
      }
    }
    /* foto modunda korna tuşu deklanşör olur (mobilde de aynı tuş) */
    const shotNow=hit("shot")||(CAMS[camMode]==="Foto"&&hit("horn"));
    if(shotNow) takeShot(); else if(hit("horn")) honk();
    if(hit("job")) startMission();
    if(hit("mute")){ A.muted=!A.muted; feed(A.muted?"Ses kapalı":"Ses açık"); }
    if(hit("cam")){ camMode=(camMode+1)%CAMS.length;
      const photo=CAMS[camMode]==="Foto";
      document.body.classList.toggle("photo",photo);
      document.body.classList.toggle("cine",cine||photo||CAMS[camMode]==="Sinematik");
      if(MOBILE){ sonKontrolMod=null; kontrolModu(); }
      feed(photo?"Kamera: Foto — çekmek için korna/P":"Kamera: "+CAMS[camMode]); }
    if(hit("cine")){ cine=!cine; document.body.classList.toggle("cine",cine); }
    const rate=held("time")?260:1;

    updatePlayer(dt,time);
    updateWorld(dt,time);
    updateMission(dt,time);
    hour=(hour+dt*rate*(window.AY?Math.max(0,Math.min(10,AY("gunHizi",1))):1)/240)%24;   // yönetici: gün/gece hızı (0 = saat durur)
    if(wanted&&window.AY&&AY("polisAcik",true)===false){ wanted=0; crimeT=0; }   // yönetici: polis kapalı
    acc+=dt; if(acc>.25){ acc=0; applyTime(); }
    wxT+=dt; if(wxT>rnd(75,140)){ wxT=0; setWeather(weather==="rain"?"clear":"rain"); }
    saveT+=dt; if(saveT>25){ saveT=0; saveCfg(); }
    if(hp<=0){ hp=100; wanted=0; crimeT=0;
      if(inCar){ inCar=null; playerPed.on=true; kontrolModu(); }
      if(mission) endMission(false,"Hastanede uyandın");
      money=Math.max(0,money-150);
      /* İç mekânda ya da teknede ölünce bu alanlar sıfırlanmıyordu: oyuncu
         hastaneye ışınlanmasına rağmen iç mekân duvarları ve tekne
         kontrolleri aktif kalıyordu. */
      if(iceride){ iceride=null; }
      if(inBoat){ const b=inBoat; inBoat=null; if(b.userData) b.userData.v=0; }
      playerPed.on=true;
      player.vy=0; player.havada=0; yuzT=0; nefesUyari=false;
      /* Sabit koordinat haritada yolun ortasına denk geliyordu. Artık
         gerçekten kurulan HASTANE binasının kapısının önü. */
      const hk=kapilar.find(k=>k.kurum==="hastane")||kapilar.find(k=>k.kurum==="karakol");
      if(hk){ const ds=bosNokta(hk.x+Math.sin(hk.ry)*3.2,hk.z+Math.cos(hk.ry)*3.2,.8);
        player.x=ds.x; player.z=ds.z; }
      else { player.x=(SEA_I-2)*CELL+6; player.z=GRID/2*CELL+6; }
      player.y=zeminY(player.x,player.z); player.hitT=0;
      sonKontrolMod=null; kontrolModu();
      feed("Hastanede uyandın (−₺150)","olay"); shake=.6; sfx.fail();
      konus("Hastanede uyandın. Yüz elli lira kesildi",true); }
  }
  updateCamera(dt,time);
  audioFrame(dt);

  /* ── FPS ölçümü + dinamik çözünürlük ── */
  fpsAcc+=dt; fpsN++;
  if(fpsAcc>=.5){
    fpsShow=Math.round(fpsN/fpsAcc); fpsAcc=0; fpsN=0;
    if(fpsShow>refreshMax&&fpsShow<=144) refreshMax=fpsShow;
    /* hedef, panelin tazeleme hızı değil, ayarlardaki FPS tavanı */
    const tgt=Math.min(refreshMax,fpsCap);
    const lo=tgt*.78, hi=tgt*.94;
    if(resLockT>0) resLockT-=.5;
    if(resPending){
      resPending=false;
      /* ölçeği düşürmek işe yaramadıysa geri al — boşuna bulanık görüntü olmasın */
      if(fpsShow<fpsBefore*1.05){ dynScale=Math.min(1,dynScale+.1); applyScale(); resLockT=12; }
    } else if(autoRes&&started&&resLockT<=0){
      if(fpsShow<lo&&dynScale>.55){
        fpsBefore=fpsShow; dynScale=Math.max(.55,dynScale-.1); applyScale(); resPending=true; }
      else if(fpsShow>hi&&dynScale<1){ dynScale=Math.min(1,dynScale+.05); applyScale(); }
    }
    if(started&&fpsShow<lo*.8&&dynScale<=.6){
      if(++lowN>=4&&Q.shadow){ setShadows(false); lowN=0;
        feed("Akıcılık için gölgeler kapatıldı","sistem"); }
    } else lowN=0;
    if(showFps) fpsEl.textContent=fpsShow+" FPS · %"+Math.round(dynScale*100);
  }
  /* gölge haritası saniyede ~22 kez yenilenir, her karede değil */
  shT+=dt;
  if(renderer.shadowMap.enabled&&shT>=1/22){ shT=0; renderer.shadowMap.needsUpdate=true; }

  /* HUD saniyede 10 kez güncellenir — her karede DOM yazmak büyük ekranda pahalı */
  hudT+=dt;
  if(hudT>=.1){
    hudT=0;
    const h=Math.floor(hour), m=Math.floor((hour%1)*60);
    clockEl.textContent=String(h).padStart(2,"0")+":"+String(m).padStart(2,"0");
    /* Tekne hızı da gösterilir: eskiden inCar kontrolü yüzünden tekne ne
       kadar hızlı giderse gitsin 0 KM/S yazıyordu. */
    const hizMS=inCar?Math.abs(inCar.v):(inBoat?Math.abs(inBoat.userData.v):0);
    spdEl.innerHTML=Math.round(hizMS*3.6)+' <em>KM/S</em>';
    carEl.textContent=(inCar?inCar.cl.n:(inBoat?inBoat.userData.ad:"yaya"))+" · "+CAMS[camMode];
    hpEl.style.width=hp+"%"; hpEl.style.background=hp<35?"#ff5468":"#3fe0c0";
    dmgEl.style.width=(inCar?clamp(inCar.hp,0,100):0)+"%";
    moneyEl.textContent="₺"+money;
    const stx="<b>"+"★".repeat(wanted)+"</b>"+"☆".repeat(5-wanted);
    if(starEl.dataset.v!==stx){ starEl.dataset.v=stx; starEl.innerHTML=stx; }
    if(!inCar&&started){
      let near=false;
      for(const c of cars) if(c.on&&dist2(c.x,c.z,player.x,player.z)<28){near=true;break;}
      if(near) hintText=keyName(bind.use.key)+" — araca bin";
      else if(!hintText) hintText=keyName(bind.sprint.key)+" — koş";
    }
    hintEl.classList.toggle("on",!!hintText);
    if(hintText) hintEl.textContent=hintText;
  }
  /* İçerideyken mini harita görünmüyordu ama arka planda her karede
     çizilmeye devam ediyor, boşuna CPU yiyordu. */
  miniT+=dt; if(miniT>=1/12){ miniT=0; if(!iceride) drawMini(); }
  statT+=dt; if(statT>=.25){ statT=0; if(!menuEl.classList.contains("hide")) padStatus(); }

  for(const k in pressed) pressed[k]=false;
  renderer.render(scene,camera);
  /* preserveDrawingBuffer kapalı olduğu için tuval ancak render'la aynı karede
     okunabilir — bu yüzden yakalama tam burada yapılıyor */
  if(wantShot){
    wantShot=false;
    try{
      const url=renderer.domElement.toDataURL("image/png");
      const a=document.createElement("a");
      a.href=url; a.download="yalikent-"+Date.now()+".png";
      document.body.appendChild(a); a.click(); a.remove();
      feed("Fotoğraf kaydedildi","foto"); sfx.tick();
    }catch(e){ feed("Fotoğraf alınamadı","foto"); }
  }
}
requestAnimationFrame(frame);
})();
</script>
<!-- Ortak bağlantı (Admin Paneli Adım 1): giriş ekranı, ortak hesap (Puan Tablosu/SAHA ile aynı), çevrim içi kaydı -->
<script>window.AY=function(k,d){try{var v=window.Baglanti&&Baglanti.ayar?Baglanti.ayar(k,d):d;if(typeof d==="number"){v=Number(v);return isFinite(v)?v:d}return v==null?d:v}catch(e){return d}};</script>
