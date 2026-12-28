// Başsız çekim: node araclar/gor.mjs <liste.json|js> ; dist: cikti/*.jpg
import {chromium} from 'playwright-core';import http from 'http';import fs from 'fs';import path from 'path';
const KOK=path.resolve('../test'),T={'.js':'text/javascript','.html':'text/html','.json':'application/json','.webp':'image/webp','.glb':'model/gltf-binary'};
const s=http.createServer((q,r)=>{const u=decodeURIComponent(q.url.split('?')[0]);if(u==='/g.html'){r.setHeader('content-type','text/html');return r.end('<body style="margin:0;background:#000"><script src="/_c/gor.js"></script>')}const f=u.startsWith('/_c/')?path.resolve('cikti',u.slice(4)):path.join(KOK,u);if(!fs.existsSync(f)){r.statusCode=404;return r.end()}r.setHeader('content-type',T[path.extname(f)]||'application/octet-stream');fs.createReadStream(f).pipe(r)}).listen(0);
const W=+process.env.W||960,H=+process.env.H||540,L=JSON.parse(process.argv[2]);
const b=await chromium.launch({executablePath:process.env.CHROME||'/usr/bin/google-chrome',args:['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--no-sandbox','--enable-webgl']});
const p=await b.newPage({viewport:{width:W,height:H}});let n=0;p.on('console',m=>{const t=m.text();if(n++<60&&!/GPU stall/.test(t))console.log('·',t.slice(0,900))});p.on('pageerror',e=>console.log('HATA',e.message,(e.stack||'').slice(0,500)));
await p.goto(`http://localhost:${s.address().port}/g.html`);const t0=Date.now();await p.evaluate(([w,h])=>basla(w,h),[W,H]).catch(e=>{console.log('KURULUM',e.message.slice(0,1500))});console.log('kurulum',Date.now()-t0);
for(const o of L){const t=Date.now();const r=await p.evaluate(o=>{if(o.js)eval(o.js);const r=cek(o);return[r,document.querySelector('canvas').toDataURL('image/jpeg',.92)]},o).catch(e=>{console.log(o.ad,e.message.slice(0,600));return null});if(r){fs.writeFileSync(`cikti/${o.ad}.jpg`,Buffer.from(r[1].split(',')[1],'base64'));console.log(o.ad,r[0].join(' / '),Date.now()-t,'ms')}}
await b.close();process.exit(0);
