/* bal/bag.js — Шинэ Цүнх (5 таб). ЗӨВХӨН /bal/ тест хуудсанд ачаална (post.js).
   Тоглогчийн өгөгдлийг огт өөрчлөхгүй: зөвхөн хаана харагдахыг өөрчилнө.
   - Алт, Зоос, Тэнхээ, цэргүүдийг цүнхэнд харуулахгүй (дээд мөр, Цэрэг цэсэнд хэвээр).
   - Хурдасгагч төрөл бүр нэг хавтан (дотроос 1ц/8ц), хамгаалалт, ном мөн адил.
   - Дэлгүүрт байсан хайрцаг, домогт хэлтэрхий, тоноглолын агуулах цүнхэнд шилжинэ.
   - Табууд: Хурдасгагч · Баатар · Тоноглол · Хайрцаг · Бусад.
   Унтраах: localStorage dxx_bagoff=1 (хуучин цүнх буцна). */
(function(){
'use strict';
var W = window;
if(W.__bag5) return; W.__bag5 = 1;
function off(){ try{ return localStorage.getItem('dxx_bagoff') === '1'; }catch(e){ return false; } }
function ok(fn){ try{ return fn(); }catch(e){ try{ console.warn('[bag5]', e); }catch(x){} } }
function n(k){ return (S.it && S.it[k]) || 0; }
function fm(v){ return Math.floor(v || 0).toLocaleString('en-US'); }
function im(k, px){ try{ return ico(k, px) || ''; }catch(e){ return ''; } }
function tm(s){ s = Math.max(0, Math.ceil(s)); var d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60); return d ? d + 'ө ' + h + 'ц' : h ? h + 'ц ' + m + 'м' : m + 'м'; }
function esc(t){ return String(t).replace(/[&<>"']/g, function(c){ return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[c]; }); }

/* ---- хуучин функцууд (хайрцаг, тоноглолын картыг эндээс авна) ---- */
var oldBag = W.bagHTML, oldShop = W.shopHTML;
/* HTML-ийг ачаалахгүйгээр (template) задлаад h3-ийн эхлэлээр карт олно */
function cards(html, heads){ var t = document.createElement('template'); t.innerHTML = html; var out = [];
  t.content.querySelectorAll('.card').forEach(function(c){ var h = c.querySelector('h3'); if(!h) return; var tx = h.textContent.trim();
    if(heads.some(function(x){ return tx.indexOf(x) === 0; })) out.push(c); });
  return {t: t, list: out}; }
var MOVED = ['🎁 Хайрцаг', '🧿 Домогт хэлтэрхий', '⚔ Тоноглолын агуулах', 'Баатрын хуягны агуулах'];
function shopMain(){ var keep = S.shTab, h = ''; S.shTab = 'main'; ok(function(){ h = oldShop.apply(W, []); }); S.shTab = keep; return h; }
function moved(heads){ var r = cards(shopMain(), heads); return r.list.map(function(c){ return c.outerHTML; }).join(''); }
/* хуучин цүнхнээс хурдасгагчийн «хаана ашиглах» хэсгийг авна */
function jobPanel(k){ var keep = S.agSel, h = ''; S.agSel = k; ok(function(){ h = oldBag.apply(W, []); }); S.agSel = keep;
  var t = document.createElement('template'); t.innerHTML = h; var p = t.content.querySelector('.sh2-jb'); return p ? p.outerHTML : ''; }

/* ---- өгөгдөл ---- */
var SP = [
  {id: 'b', n: 'Барилгын хурдасгагч', k: SPI.keys('b')},
  {id: 'r', n: 'Судалгааны хурдасгагч', k: SPI.keys('r')},
  {id: 't', n: 'Цэрэг, эмчилгээний хурдасгагч', k: SPI.keys('t')}
];
var SZ = {b1: '1ц', b8: '8ц', r1: '1ц', r8: '8ц', t1: '1ц', t8: '8ц', bkS: '+150', bkL: '+900', sd8: '8ц', sd24: '24ц', sd72: '72ц'};
SP.forEach(function(x){ x.k.forEach(function(k){ SZ[k] = SPI.tag(k); }); });
var TABS = [['sp', 'Хурдасгагч'], ['he', 'Баатар'], ['eq', 'Тоноглол'], ['ch', 'Хайрцаг'], ['ot', 'Бусад']];
function shSum(){ var t = 0; for(var k in (S.sh || {})) t += S.sh[k] || 0; return t; }
function rlSum(){ var t = 0; for(var k in (S.relics || {})) t += S.relics[k] || 0; return t; }
function stn(){ try{ return stnN(); }catch(e){ return S.stn || 0; } }
function hb(){ return (S.bal && S.bal.hb) || {n: 0, md: 0}; }
function stoneI(px){ return W.STONEI ? '<img src="' + W.STONEI + '" style="height:' + px + 'px">' : '🔮'; }
function heroI(id, px){ return '<img src="hf/' + id + '.webp" style="width:' + px + 'px;height:' + px + 'px;border-radius:50%;object-fit:cover" alt="">'; }
function HL(){ try{ return HEROES; }catch(e){ return []; } }
function RL(){ try{ return RELICS; }catch(e){ return []; } }
function hName(id){ var h = HL().find(function(x){ return x.id === id; }); return h ? h.n : id; }

function tiles(t){ var L = [];
  if(t === 'sp') SP.forEach(function(x){ var h = SPI.have(x.id); if(h.length) L.push({s: 'sp_' + x.id, e: SPI.img(x.id, '', 50), n: x.n, c: h.map(function(k){ return SZ[k] + ' ×' + n(k); }).join(' · ')}); });
  if(t === 'he'){
    if(stn() > 0) L.push({s: 'stn', e: stoneI(46), n: 'Ид шидийн чулуу', c: fm(stn())});
    var a = n('bkS'), b = n('bkL'); if(a + b) L.push({s: 'bk', e: im('or_scroll', 46), n: 'Туршлагын ном', c: (a ? 'жижиг ×' + a : '') + (a && b ? ' · ' : '') + (b ? 'том ×' + b : '')});
    if(shSum()) L.push({s: 'sh', e: '<span style="font-size:36px">🧩</span>', n: 'Баатрын хэлтэрхий', c: fm(shSum())});
    if(rlSum()) L.push({s: 'rl', e: ok(function(){ return im(RL()[0].ic, 46); }) || '<span style="font-size:36px">📿</span>', n: 'Сахиус', c: fm(rlSum())});
    if((S.fsum || 0) > 0) L.push({s: 'fs', e: '<img src="hf/herobox.webp?v=4" style="height:46px" alt="">', n: 'Үнэгүй дуудлага', c: fm(S.fsum)});
  }
  if(t === 'ot'){
    var sd = ['sd8', 'sd24', 'sd72'].filter(function(k){ return n(k); });
    if(sd.length) L.push({s: 'sd', e: im('ic_power', 46), n: 'Хамгаалалт', c: sd.map(function(k){ return SZ[k] + ' ×' + n(k); }).join(' · ')});
    if(n('tp')) L.push({s: 'tp', e: im('ic_world', 46), n: 'Нүүлгэгч', c: '×' + n('tp')});
    var o = hb(); if((o.md || 0) > 0 || (o.n || 0) > 0) L.push({s: 'md', e: '<span style="font-size:36px">🧪</span>', n: 'Эм, ургамал', c: 'Эм ×' + (o.md || 0) + ' · 🌿' + (o.n || 0)});
  }
  return L; }

function detail(s){ var bs = 'margin-top:6px';
  if(!s) return '';
  if(s.indexOf('sp_') === 0){ var x = SP.find(function(y){ return 'sp_' + y.id === s; }); if(!x) return '';
    var ks = x.k.filter(function(k){ return n(k); }); if(!ks.length) return '';
    var cur = ks.indexOf(S.bagSz) >= 0 ? S.bagSz : ks[0];
    var h = '<div class="sh2-jb"><div class="sh2-jl"><b>' + x.n + ' · хэмжээ</b></div><div class="sh2-jr">' + ks.map(function(k){ return '<button class="sh2-ub' + (k === cur ? ' bg5-on' : '') + '" onclick="bag5Sz(\'' + k + '\')">' + SZ[k] + ' ×' + n(k) + '</button>'; }).join('') + '</div></div>';
    return h + jobPanel(cur); }
  if(s === 'bk'){ var bk = ['bkS', 'bkL'].filter(function(k){ return n(k); }); if(!bk.length) return '';
    var c2 = bk.indexOf(S.bagSz) >= 0 ? S.bagSz : bk[0];
    return '<div class="sh2-jb"><div class="sh2-jl"><b>Туршлагын ном · хэмжээ</b></div><div class="sh2-jr">' + bk.map(function(k){ return '<button class="sh2-ub' + (k === c2 ? ' bg5-on' : '') + '" onclick="bag5Sz(\'' + k + '\')">' + (k === 'bkS' ? 'Жижиг' : 'Том') + ' ' + SZ[k] + ' ×' + n(k) + '</button>'; }).join('') + '</div></div>'
      + (typeof W.hbkList === 'function' ? W.hbkList(c2) : ''); }
  if(s === 'sd'){ var L = (S.shd || 0) - Date.now();
    return '<div class="sh2-jb"><div class="sh2-jl"><b>Хамгаалалт</b></div>' + (L > 0 ? '<div class="sm">Одоо идэвхтэй: ' + tm(L / 1000) + ' үлдсэн. Ашиглавал нэмэгдэнэ.</div>' : '<div class="sm">Ашигласан хугацаанд хэн ч дайрахгүй.</div>')
      + ['sd8', 'sd24', 'sd72'].filter(function(k){ return n(k); }).map(function(k){ return '<div class="sh2-jl" style="' + bs + '"><span>' + SZ[k] + ' ×' + n(k) + '</span><button class="sh2-ub" onclick="sh2ShUse(' + k.slice(2) + ')">Ашиглах</button></div>'; }).join('') + '</div>'; }
  if(s === 'tp') return '<div class="sh2-jb"><div class="sh2-jl"><b>Нүүлгэгч</b><button class="sh2-ub" onclick="sh2TpUse()">Ашиглах</button></div><div class="sm">Газрын зураг дээр нэг удаа үнэгүй нүүнэ. Нүүсний дараа «Нутагруугаа нүүх» товчоор буцна.</div></div>';
  if(s === 'md'){ var o = hb();
    return '<div class="sh2-jb"><div class="sh2-jl"><b>🧪 Эм ×' + (o.md || 0) + ' · 🌿 Ургамал ' + (o.n || 0) + '</b></div><div class="sm">Эм шархтан цэргийг шууд эдгээнэ. Ургамал Эмчийн гэрт ургана, 5 ургамал = 1 эм.</div>'
      + '<div class="sh2-jr" style="' + bs + '"><button class="sh2-ub" ' + ((o.md || 0) ? '' : 'disabled') + ' onclick="balMd()">Эм хэрэглэх</button><button class="sh2-ub" ' + ((o.n || 0) >= 5 ? '' : 'disabled') + ' onclick="balMk(1)">Эм хийх</button></div></div>'; }
  if(s === 'stn') return '<div class="sh2-jb"><div class="sh2-jl"><b>Ид шидийн чулуу: ' + fm(stn()) + '</b></div><div class="sm">Баатрын ур чадвар, тоноглолын од ахиулна. Тулалдаанд ялахад олдоно.</div><div class="sh2-jr" style="' + bs + '"><button class="sh2-ub" onclick="openM(\'baatar\')">Баатрууд</button><button class="sh2-ub" onclick="bag5Tab(\'eq\')">Тоноглол</button></div></div>';
  if(s === 'fs') return '<div class="sh2-jb"><div class="sh2-jl"><b>Үнэгүй дуудлага ×' + fm(S.fsum) + '</b><button class="sh2-ub" onclick="openM(\'summon\')">Дуудах</button></div></div>';
  if(s === 'sh'){ var ids = Object.keys(S.sh || {}).filter(function(k){ return S.sh[k] > 0; }).sort(function(a, b){ return S.sh[b] - S.sh[a]; });
    return '<div class="sh2-jb"><div class="sh2-jl"><b>Баатрын хэлтэрхий</b><button class="sh2-ub" onclick="openM(\'baatar\')">Од ахиулах</button></div>' + ids.map(function(id){ return '<div class="sh2-jl" style="' + bs + ';align-items:center"><b style="display:flex;align-items:center;gap:8px">' + heroI(id, 32) + esc(hName(id)) + '</b><span>×' + S.sh[id] + '</span></div>'; }).join('') + '</div>'; }
  if(s === 'rl'){ var R = RL().filter(function(r){ return S.relics && S.relics[r.id] > 0; }).sort(function(a, b){ return b.s - a.s; });
    return '<div class="sh2-jb"><div class="sh2-jl"><b>Сахиус</b><button class="sh2-ub" onclick="openM(\'baatar\')">Баатарт зүүх</button></div>' + R.map(function(r){ return '<div class="sh2-jl" style="' + bs + ';align-items:center"><b style="display:flex;align-items:center;gap:8px">' + im(r.ic, 32) + esc(r.n) + ' <span class="sm">★' + r.s + ' · ' + (r.st === 'atk' ? 'Цохилт' : 'Бие') + ' +' + r.v + '%</span></b><span>×' + S.relics[r.id] + '</span></div>'; }).join('') + '</div>'; }
  return ''; }

function grid(t){ var L = tiles(t);
  if(!L.length) return '';
  if(S.bagSel && !L.some(function(x){ return x.s === S.bagSel; })) S.bagSel = null;
  return '<div class="sh2-g">' + L.map(function(x){ return '<button class="sh2-t' + (S.bagSel === x.s ? ' sel' : '') + '" onclick="bag5Sel(\'' + x.s + '\')"><span class="sh2-te">' + x.e + '</span><b>' + x.n + '</b><em>' + x.c + '</em></button>'; }).join('') + '</div>' + detail(S.bagSel); }
function empty(t){ return '<div class="sh2-em">' + (t === 'sp' || t === 'ot' ? 'Одоохондоо зүйл алга. Дэлгүүрээс авч болно.<div style="margin-top:8px"><button class="sh2-ub" onclick="openM(\'shop\')">' + im('ic_shop', 18) + ' Дэлгүүр</button></div>' : 'Одоохондоо зүйл алга. Тулаанаас олдоно.') + '</div>'; }

function body(t){ var h = '';
  if(t === 'sp' || t === 'ot'){ h = grid(t); if(t === 'ot'){ var L = (S.shd || 0) - Date.now(); if(L > 0) h = '<div class="sh2-sb on">' + im('ic_power', 22) + ' Хамгаалалт идэвхтэй · ' + tm(L / 1000) + ' үлдсэн</div>' + h; } }
  if(t === 'he') h = grid(t) + moved(['🧿 Домогт хэлтэрхий']);
  if(t === 'eq') h = moved(['⚔ Тоноглолын агуулах', 'Баатрын хуягны агуулах']);
  if(t === 'ch') h = moved(['🎁 Хайрцаг']);
  return h || empty(t); }

function newBag(){ var t = S.bagTab || 'sp'; if(!TABS.some(function(x){ return x[0] === t; })) t = 'sp';
  return '<h2>🎒 Цүнх</h2><div class="bg5-tb">' + TABS.map(function(x){ return '<button class="' + (x[0] === t ? 'on' : '') + '" onclick="bag5Tab(\'' + x[0] + '\')">' + x[1] + '</button>'; }).join('') + '</div>' + body(t); }

W.bagHTML = function(){ if(off()) return oldBag.apply(this, arguments); var h = ''; ok(function(){ h = newBag(); }); return h || oldBag.apply(this, arguments); };
W.bag5Tab = function(t){ S.bagTab = t; S.bagSel = null; S.bagSz = null; try{ fillM(); }catch(e){} try{ var m = document.getElementById('mbody'); if(m) m.scrollTop = 0; }catch(e){} };
W.bag5Sel = function(s){ S.bagSel = S.bagSel === s ? null : s; S.bagSz = null; try{ fillM(); }catch(e){} };
W.bag5Sz = function(k){ S.bagSz = k; try{ fillM(); }catch(e){} };

/* Дэлгүүрээс хайрцаг, тоноглолын агуулахыг авч, цүнх рүү чиглүүлнэ */
W.shopHTML = function(){ var h = oldShop.apply(this, arguments); if(off() || (S.shTab && S.shTab !== 'main')) return h;
  return ok(function(){ var r = cards(h, MOVED); if(!r.list.length) return h;
    var note = document.createElement('div'); note.className = 'card';
    note.innerHTML = '<div class="row"><div><b>🎒 Хайрцаг, тоноглол</b><div class="sm">Одоо Цүнхэнд байна.</div></div><button class="btn" onclick="S.bagTab=\'ch\';openM(\'bag\')">Цүнх</button></div>';
    r.list[0].parentNode.insertBefore(note, r.list[0]); r.list.forEach(function(c){ c.remove(); });
    var d = document.createElement('div'); d.appendChild(r.t.content.cloneNode(true)); return d.innerHTML; }) || h; };

/* загвар */
ok(function(){ var st = document.createElement('style'); st.id = 'bag5css';
  st.textContent = '.bg5-tb{display:flex;gap:4px;margin:4px 0 10px;overflow-x:auto}.bg5-tb button{flex:1 0 auto;min-width:62px;border:2px solid #8a6420;border-radius:10px;background:linear-gradient(#5a3a1c,#3a2410);color:#ffe9b0;font:bold 13px sans-serif;padding:8px 6px}'
    + '.bg5-tb button.on{background:linear-gradient(#f3dca0,#d8b866);color:#3a2208;border-color:#ffd770}.sh2-ub.bg5-on{filter:brightness(1.15) drop-shadow(0 0 4px #ffd770)}';
  document.head.appendChild(st); });

/* ================= Агуулах: жижиг хавтан, дарахад зарах цонх (2026-12-20) =================
   Хуучин зарах логик (aghSet, aghFr, sellItem) хэвээр: хуучин картыг цонх дотор харуулна.
   Унтраах: localStorage dxx_aghoff=1. */
function aghOff(){ try{ return localStorage.getItem('dxx_aghoff') === '1'; }catch(e){ return false; } }
var oldAgh = W.aghHTML;
function aghKeys(){ try{ return AGHK; }catch(e){ return []; } }
/* «байгаа / багтаамж» ба дүүргэлтийн зураас */
function capS(n){ n = Math.floor(n); return n >= 1e6 ? (n/1e6).toFixed(1).replace(/\.0$/, '') + 'M' : n >= 1e4 ? Math.floor(n/1e3) + 'K' : f(n); }
function capEm(k, n){ var c = Infinity; ok(function(){ c = capItem(k); }); if(!isFinite(c)) return '<em>' + fm(n) + '</em>'; var p = Math.min(1, n/Math.max(1, c)), cl = n >= c ? '#e0452e' : p >= .9 ? '#ffc93a' : '#7fc24a';
  return '<em style="white-space:nowrap">' + capS(n) + ' / ' + capS(c) + '</em><span style="display:block;width:86%;height:5px;margin:3px auto 0;border-radius:3px;background:#0009;overflow:hidden"><i style="display:block;height:100%;width:' + Math.round(p*100) + '%;background:' + cl + '"></i></span>'; }
function newAgh(){ var src = oldAgh.apply(W, []), t = document.createElement('template'); t.innerHTML = src;
  var cs = Array.prototype.slice.call(t.content.querySelectorAll('.card')); if(!cs.length) return src;
  var top = cs[0].outerHTML, items = {}, all = '';
  cs.slice(1).forEach(function(c){ var b = c.querySelector('[id^="agB_"]'); if(b) items[b.id.slice(4)] = c.outerHTML; else all += c.outerHTML; });
  var ks = aghKeys().filter(function(k){ return items[k]; });
  if(!ks.length) return src;
  if(S.aghSel && !items[S.aghSel]) S.aghSel = null;
  var h0 = src.slice(0, src.indexOf('<div class="card"')), h = h0 + top;
  h += '<div class="sh2-g agh5-g">' + ks.map(function(k){ var n = Math.floor(S.res[k] || 0), ic = ''; ok(function(){ ic = iconHTML(k, 40); });
    return '<button class="sh2-t' + (S.aghSel === k ? ' sel' : '') + '" onclick="agh5Sel(\'' + k + '\')"><span class="sh2-te">' + ic + '</span><b>' + esc(ITEMS[k].n) + '</b>' + capEm(k, n) + '</button>'; }).join('') + (Math.floor(S.res.stone || 0) > 0 ? '<button class="sh2-t" onclick="say(\'Чулууг барилга, хэрэмд зарцуулна. Зарахгүй\')"><span class="sh2-te"><img src="hf/sq/st_ic.webp" style="height:40px" alt=""></span><b>Чулуу</b>' + capEm('stone', Math.floor(S.res.stone)) + '</button>' : '') + '</div>';
  h += all;
  if(S.aghSel){ var k = S.aghSel;
    h += '<div class="agh5-ov" onclick="if(event.target===this)agh5Sel(null)"><div class="agh5-p"><button class="agh5-x" onclick="agh5Sel(null)">✕</button>' + items[k] + '</div></div>'; }
  return h; }
W.aghHTML = function(){ if(aghOff()) return oldAgh.apply(this, arguments); var h = ''; ok(function(){ h = newAgh(); }); return h || oldAgh.apply(this, arguments); };
W.agh5Sel = function(k){ S.aghSel = k || null; try{ fillM(); }catch(e){} };
ok(function(){ var st = document.createElement('style'); st.id = 'agh5css';
  st.textContent = '.agh5-g{grid-template-columns:repeat(4,minmax(0,1fr))!important;gap:6px!important;margin:8px 0}.agh5-g .sh2-t b{font-size:12px}.agh5-g .sh2-t em{font-size:12px;font-style:normal;color:#ffd770}'
    + '.agh5-ov{position:fixed;inset:0;z-index:99990;background:rgba(0,0,0,.72);display:flex;align-items:center;justify-content:center;padding:14px}'
    + '.agh5-p{position:relative;width:100%;max-width:400px;background:#2b1d12;border:2px solid #c9a24a;border-radius:14px;padding:30px 8px 8px}.agh5-p .card{margin:0}'
    + '.agh5-x{position:absolute;right:6px;top:4px;border:0;background:none;color:#ffe9b0;font:bold 20px sans-serif;padding:2px 8px}';
  document.head.appendChild(st); });
try{ if(typeof cur !== 'undefined' && (cur === 'bag' || cur === 'shop' || cur === 'agh')) fillM(); }catch(e){}
})();
