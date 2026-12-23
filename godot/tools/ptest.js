// runs the page's own unpacking code against the files, without a browser
const fs=require('fs'),D='/home/user/godot-page/',h=fs.readFileSync(D+'index.html','utf8');const el=()=>({style:{},textContent:''});
global.window=global;global.location={hash:''};global.document={getElementById:el,querySelector:el};
global.fetch=async n=>new Response(fs.createReadStream(D+n,{highWaterMark:65537}));
global.Engine=class{constructor(c){this.c=c}static getMissingFeatures(){return []}async startGame(){}};
const s=h.match(/<script>([\s\S]*?)<\/script>/)[1];eval(s);
const md=b=>require('crypto').createHash('md5').update(Buffer.from(b)).digest('hex');
(async()=>{const w=await (await fetch('index.wasm')).arrayBuffer(),p=await (await fetch('index.pck')).arrayBuffer();
console.log('wasm',md(w)===md(fs.readFileSync('/tmp/god/web/index.wasm')),'pck',md(p)===md(fs.readFileSync('/tmp/god/web/index.pck')));
await WebAssembly.compile(w);console.log('compiles')})()
