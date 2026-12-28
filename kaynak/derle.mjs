import {build} from 'esbuild';import {writeFileSync,mkdirSync} from 'fs';
const G=process.argv[2]||'oyun';
const o=await build({entryPoints:[`src/${G}.js`],bundle:true,format:'iife',minify:!process.env.ACIK,target:'es2022',outfile:G==='oyun'?'../test/uygulama.js':`cikti/${G}.js`,define:{},loader:{'.glsl':'text'},metafile:true,logLevel:'error'});
console.log(Object.entries(o.metafile.outputs).map(([k,v])=>k+' '+(v.bytes/1024|0)+' KB').join('\n'));
