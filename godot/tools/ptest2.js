// runs the page's own code against the files in the page folder, without a browser: engine files, first pictures, packs, single files
const fs=require('fs'),D='/home/user/godot-page/',E='/mnt/project-files/tal-nutgiin-khaan-godot/web/',h=fs.readFileSync(D+'index.html','utf8');const el=()=>({style:{},textContent:''});
global.window=global;global.location={hash:''};global.addEventListener=()=>{};global.document={getElementById:el,querySelector:el,addEventListener(){}};let miss=[];
global.fetch=async n=>{const p=fs.existsSync(D+n)?D+n:E+n;if(!fs.existsSync(p)){miss.push(n);return new Response('',{status:404});}return new Response(fs.createReadStream(p,{highWaterMark:65537}));};
const pre={},got={};let wasm,pck;
global.Engine=class{constructor(c){this.c=c}static getMissingFeatures(){return []}preloadFile(b,p){pre[p]=b.byteLength;return Promise.resolve()}async startGame(){wasm=await (await fetch('index.wasm')).arrayBuffer();pck=await (await fetch('index.pck')).arrayBuffer();}copyToFS(p,b){got[p]=b}};
eval(h.match(/<script>([\s\S]*?)<\/script>/)[1]);const eq=(b,p)=>Buffer.from(b).equals(fs.readFileSync(p));
(async()=>{while(!pck)await new Promise(r=>setTimeout(r,50));console.log('pck',eq(pck,'/tmp/god/web/index.pck'),'boot',Object.keys(pre).length);
gfile('fight.pak');gfile('land.pak');gfile('ay/b1.webp');for(let i=0;i<150&&Object.keys(got).length<239;i++)await new Promise(r=>setTimeout(r,100));
console.log('files',Object.keys(got).length,'fight',eq(got['/w/fight.pak'],'/tmp/god/web/fight.pak'),'land',eq(got['/w/land.pak'],'/tmp/god/web/land.pak'),'one',eq(got['/w/ay/b1.webp'],D+'w/ay/b1.webp'),'missing',miss);
await WebAssembly.compile(wasm);console.log('engine compiles');process.exit(0)})()
