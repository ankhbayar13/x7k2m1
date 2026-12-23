ev(require('/tmp/hx/state.js')); const O=[]; const FX={hv:`#hs.hv2 *{box-sizing:border-box}#hs.hv2 .hv-sc{height:392px!important;flex:none!important}
#hs.hv2 .hv-ttl b,#hs.hv2 .hv-nm b{background:none!important;color:#f8d58a!important;filter:none!important}#hs.hv2 .hv-nm b{color:#f5a24c!important}
#hs.hv2 .hv-sc{display:block!important;font-size:0}#hs.hv2 .hs-c.hv-hx{display:inline-block!important;width:88px!important;margin:0 1px 6px;vertical-align:top}#hs.hv2 .hv-hx .o{margin:0 -2px!important}
#hs.hv2 .hv-sk,#hs.hv2 .hv-rb,#hs.hv2 .hv-hx{display:block!important}#hs.hv2 .hv-hx{display:inline-block!important}#hs.hv2 .hv-ring .pz{width:32px!important;height:32px!important}#hs.hv2 .hv-ring .pz svg,#hs.hv2 .hv-ring .pz{overflow:hidden}
#hs.hv2 .hv-ring .pz svg{position:static!important;width:32px;height:32px}#hs.hv2 .hv-gs{display:flex!important;flex-wrap:wrap}#hs.hv2 .hv-gs>*{width:96px!important;flex:none}#hs.hv2 .hv-gs.g5>*{width:104px!important}#hs.hv2 .hv-rs{display:flex!important}
#hs.hv2 .hv-md{display:block!important}#hs.hv2 .hv-bx{margin:12px auto 0}#hs.hv2 .hv-x{display:block!important;padding:0}`,g5:'#g5 .cur span{white-space:nowrap}#g5 .g5st{display:flex;justify-content:center}'}; const W=G.W;
const files=new Map(), cr=require('crypto'); const ex=s=>s.replace(/data:image\/[a-z+]+;base64,[A-Za-z0-9+\/=]+/g,u=>{ let f=files.get(u); if(!f){ f='h'+cr.createHash('md5').update(u).digest('hex').slice(0,10); files.set(u,f); fs.writeFileSync('/tmp/ref/u/'+f,Buffer.from(u.split(',')[1],'base64')); } return 'http://x/__u/'+f; });
const css=[...G.doc.head.children].filter(e=>e.tagName==='STYLE').map(e=>e._h).join('\n'); const main=fs.readFileSync(G.ROOT+'index.html','utf8'); const st=[...main.matchAll(/<style[^>]*>([\s\S]*?)<\/style>/g)].map(m=>m[1]).join('\n');
const all=[...main.matchAll(/<style[^>]*>([\s\S]*?)<\/style>/g)].map(m=>m[1]).concat([...G.doc.head.children].filter(e=>e.tagName==='STYLE').map(e=>e._h));
const pick=re=>ex(all.filter(x=>re.test(x)&&x.length<60000).join('\n')); for(const [n,re] of [['hv',/hs\.hv2|\.grk|\.hstr/],['g5',/#g5 /],['sum',/#sumimg|\.bxbox|\.hbc|\.sh2|\.card|\.btn/]]){ fs.mkdirSync('/tmp/hx/w'+n,{recursive:true}); fs.writeFileSync('/tmp/hx/w'+n+'/all.css',pick(re)+(FX[n]||'')); O.push(n+' css '+pick(re).length); }
const put=(n,h)=>{ const d='/tmp/hx/w'+(/^g5/.test(n)?'g5':/^(summon|rbox|bio)/.test(n)?'sum':'hv')+'/'; fs.writeFileSync(d+n+'.html',ex(h)); fs.writeFileSync(d+n+'.cls',''); O.push(n+' '+h.length); };
const CWs=()=>{ const c=G.byId.hs.querySelector('.hv-wrap').querySelector?0:0; };
const hs=(n,md,pk)=>{ W.HV2.state.md=md==null?null:md; W.HV2.state.pk=pk||null; W.HV2.render(); const r=G.byId.hs, wr=r.q['.hv-wrap'], cv=r.q['.hv-cv']; const w=1169,h=540,sc=1; put(n,`<div id="hs" class="hv2" style="position:absolute;left:0;top:0;width:1169px;height:540px;right:auto;bottom:auto"><div class="hv-wrap" style="width:${w}px;height:${h}px"><div class="hv-cv" style="width:${w/sc}px;transform:scale(${sc})">${cv._h}</div></div></div>`); };
W.SKP=(h,i)=>'http://x/__u/sk_'+h+i+'.img';
try{ ev('hsOpen()'); }catch(e){ O.push('open '+e); } W.hsPick('chinggis'); 
hs('hero'); hs('stats','stats'); hs('skill','1'); hs('gear','gear'); hs('wup','gear',{t:'w',i:'sw'}); hs('rel','gear',{t:'r',i:2}); W.hsPick('zev'); hs('lock');
const g5=(n)=>{ const o=G.byId.g5; if(!o){ O.push('no g5'); return; } const c=o.q['.g5c']; const w=1558,h=720,sc=1; put(n,`<div id="g5"><div class="g5w" style="width:${w}px;height:${h}px"><div class="g5c" style="width:${w/sc}px;height:${h/sc}px;transform:scale(${sc})">${c._h}</div></div></div>`); };
try{ W.G5.hero('chinggis','boots'); g5('g5h'); W.G5.close(); W.G5.forge(); g5('g5f'); W.G5.close(); }catch(e){ O.push('g5 '+e.stack); }
put('summon','<div id="modal"><div class="box" style="width:340px;position:absolute;left:0;top:0">'+ev('summonHTML()')+'</div></div>'); put('rbox','<div id="modal"><div class="box" style="width:360px;position:absolute;left:0;top:0">'+ev('rboxHTML()')+'</div></div>');
try{ ev('heroBio("chinggis")'); put('bio',G.byId.hbio.outerHTML); }catch(e){ O.push('bio '+e); }
return [O,G.errs.slice(1,12)];
