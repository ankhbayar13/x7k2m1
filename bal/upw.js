/* bal/upw.js — Барилгын товчнууд нэг мөрөнд + шинэ «Сайжруулах» цонх. ЗӨВХӨН /bal/ тест хуудсанд (post.js).
   1) Барилга дарахад гарах дугуй товчнууд (мэдээлэл, нүүлгэх, сайжруулах, тусгай) барилгын дээр нэг шулуун мөрөнд.
   2) Ногоон товч → цонх: юу нэмэгдэх, хугацаа, шаардлага («Очих»), материал (байгаа/хэрэгтэй),
      хурдасгагч (тоо, минут), «Сайжруулах», «Алтаар шууд».
   Тоглоомын жинхэнэ функцууд (upgrade, upCost, upNeed, upBlock, upNeedRes, gerMiss, gerNeed, upRush) хэвээр.
   Унтраах: localStorage dxx_upwoff=1. */
(function(){
'use strict';
var W = window;
if(W.__upw5) return; W.__upw5 = 1;
function off(){ try{ return localStorage.getItem('dxx_upwoff') === '1'; }catch(e){ return false; } }
function ok(fn){ try{ return fn(); }catch(e){ try{ console.warn('[upw5]', e); }catch(x){} } }
function im(k, px){ try{ return ico(k, px) || ''; }catch(e){ return ''; } }
function fm(v){ return Math.floor(v || 0).toLocaleString('en-US'); }
function n(k){ return (S.it && S.it[k]) || 0; }
function tt(s){ var r = ''; ok(function(){ r = fmtT(s); }); return r || (Math.round(s / 60) + ' мин'); }
var UK = null;

/* ---------- 1. товчнууд нэг мөрөнд ---------- */
var _rd = radDraw;
radDraw = function(){ if(off()) return _rd.apply(this, arguments);
  var d = document.getElementById('rad'); if(!d || !RADK || !S.pos[RADK] || !BUILD[RADK]){ radClose(); return; }
  var k = RADK, r = brect(k), L = radBtns(k), m = SC * Z;
  var bw = r.w * m, cx = (r.x + r.w / 2 - cam.x) * m, top = (r.y - cam.y) * m;
  var sz = Math.max(36, Math.min(44, bw * 0.2)), us = Math.round(sz * 1.25), gap = 10;
  /* дараалал: мэдээлэл, нүүлгэх, сайжруулах, бусад */
  var up = L[0], rest = L.slice(1), row = rest.slice(0, 2).concat([up]).concat(rest.slice(2));
  var ws = row.map(function(b){ return b === up ? us : sz; }), tot = ws.reduce(function(a, b){ return a + b; }, 0) + gap * (row.length - 1);
  var x0 = Math.max(8, Math.min(innerWidth - 8 - tot, cx - tot / 2)), y = Math.max(us / 2 + 44, top - us * 0.15);
  var h = '<div class="rt" style="left:' + cx + 'px;top:' + (y - us / 2 - 6) + 'px;font-size:15px">' + BUILD[k].n + '<b style="font-size:12px">Түвшин ' + (S.bld[k] || 1) + '</b></div>', x = x0;
  row.forEach(function(b, i){ var s = ws[i], a = b.a;
    if(b === up && a === "radUp('" + k + "')") a = "upw5Open('" + k + "')";
    var iu = (typeof IC !== 'undefined' && IC && b.im && IC['rb_' + b.im]) ? IC['rb_' + b.im] : '';
    h += '<button class="rb ' + b.c + (iu ? ' im' : '') + '" style="left:' + (x + s / 2) + 'px;top:' + y + 'px;width:' + s + 'px;height:' + s + 'px;margin:' + (-s / 2) + 'px 0 0 ' + (-s / 2) + 'px;font-size:' + Math.round(s * 0.5) + 'px' + (iu ? ';background-image:url(' + iu + ')' : '') + '" onclick="' + a + ';event.stopPropagation()">' + (iu ? '' : b.i) + (b.t ? '<small>' + b.t + '</small>' : '') + '</button>';
    x += s + gap; });
  d.innerHTML = h; d.style.display = 'block'; };

/* ---------- 2. сайжруулах цонх ---------- */
function row(ic, name, have, need, okk, go){
  return '<div class="upw5-r"><span class="upw5-ic">' + ic + '</span><div><b>' + name + '</b>' + (need != null ? '<div class="sm"><span style="color:' + (okk ? '#2f7a1f' : '#b3261e') + '">' + have + '</span> / ' + need + '</div>' : '') + '</div>'
    + (go ? '<button class="sh2-ub" onclick="upw5Go(\'' + go + '\')">Очих</button>' : '<span class="upw5-ck">' + (okk ? '✔' : '✖') + '</span>') + '</div>'; }
function html(k){ var d = BUILD[k], L = S.bld[k] || 0, mx = L >= MAXB;
  if(S.upg && S.upg[k] && S.upg[k].need > S.upg[k].p && typeof W.spd5Panel === 'function'){ var sp = W.spd5Panel(k); if(sp) return '<div class="upw5-p"><button class="upw5-x" onclick="upw5Close()">✕</button><div class="upw5-hd"><b>' + d.n + '</b><span>Түв. ' + L + ' → ' + (L + 1) + ' · сайжирч байна</span></div><div class="upw5-sc upw5-sp">' + sp + '</div></div>'; }
  var h = '<div class="upw5-p"><button class="upw5-x" onclick="upw5Close()">✕</button><div class="upw5-hd"><b>' + d.n + '</b><span>Түв. ' + L + (mx ? ' (дээд)' : ' → ' + (L + 1)) + '</span></div><div class="upw5-sc">';
  if(mx) return h + '<div class="upw5-bx"><div class="upw5-in">Дээд түвшинд хүрсэн.</div></div></div></div>';
  var eff = ''; ok(function(){ eff = upEff(k); });
  var need = 0; ok(function(){ need = upNeed(k); });
  h += '<div class="upw5-bx"><div class="upw5-t">Сайжруулалтын урамшуулал</div><div class="upw5-in">' + (eff || '<div class="sm">' + (d.desc || '') + '</div>') + '<div class="upw5-tm">⏱ Хугацаа: <b>' + tt(need) + '</b></div></div></div>';
  /* шаардлага */
  var rq = '', all = true;
  ok(function(){ var used = Object.keys(S.upg || {}).length, q = UPQ(), okq = used < q; all = all && okq;
    rq += row(im('m_barilga', 30), 'Барилгын дараалал', used, q + ' хүртэл', okq, null); });
  ok(function(){ if(k === 'ger'){ gerMiss().slice(0, 6).forEach(function(x){ all = false; rq += row('🏠', x.n + ' Түв. ' + L, x.lv, L, false, x.up ? null : x.k); }); }
    else { var bk = upBlock(k); if(bk){ all = false; var gL = S.bld.ger || 1; if(/Гэр/.test(bk)) rq += row('🏠', BUILD.ger.n + ' Түв. ' + (L + 1), gL, L + 1, false, 'ger'); else rq += '<div class="upw5-r"><div><b>' + bk + '</b></div></div>'; }
      else rq += row('🏠', BUILD.ger.n + ' Түв. ' + (L + 1), S.bld.ger || 1, L + 1, true, null); } });
  h += '<div class="upw5-bx"><div class="upw5-t">Шаардлага</div>' + rq + '</div>';
  /* материал */
  var mt = '', c = 0; ok(function(){ c = upCost(k); });
  var g = S.res.gold || 0; mt += row(im('nd_gold', 30) || '🪙', 'Зоос', fm(g), fm(c), g >= c, null); all = all && g >= c;
  ok(function(){ var rr = upNeedRes(k) || {};
    if(rr.wood){ var w = S.res.wood || 0; mt += row(im('rs_wood', 30), 'Мод', fm(w), fm(rr.wood), w >= rr.wood, null); all = all && w >= rr.wood; }
    if(rr.stone){ var s = S.res.stone || 0; mt += row('<img src="hf/sq/st_ic.webp" style="height:30px" alt="">', 'Чулуу', fm(s), fm(rr.stone), s >= rr.stone, null); all = all && s >= rr.stone; } });
  if(k === 'ger') ok(function(){ var gn = gerNeed(), w = S.res.wood || 0, gr = S.res.grain || 0;
    mt += row(im('rs_wood', 30), 'Мод', fm(w), fm(gn.wood), w >= gn.wood, null) + row(im('rs2_grain', 30), 'Тариа', fm(gr), fm(gn.grain), gr >= gn.grain, null); all = all && w >= gn.wood && gr >= gn.grain; });
  ok(function(){ if(!W.ecoNeed) return; var en = W.ecoNeed(k) || {}; if(en.esgii){ var es = S.res.esgii || 0; mt += row(iconHTML('esgii', 30), 'Эсгий', fm(es), fm(en.esgii), es >= en.esgii, null); all = all && es >= en.esgii; } });
  h += '<div class="upw5-bx"><div class="upw5-t">Материал</div>' + mt + '</div>';
  /* хурдасгагч */
  var a = n('b1'), b = n('b8'), sec = a * 3600 + b * 28800;
  h += '<div class="upw5-bx"><div class="upw5-t">Хурдасгагч</div>'
    + (a + b ? (b ? '<div class="upw5-r"><span class="upw5-ic">' + im('m_barilga', 30) + '</span><div><b>Барилгын хурдасгагч 8 ц</b><div class="sm">×' + b + ' · ' + fm(b * 480) + ' мин</div></div></div>' : '')
      + (a ? '<div class="upw5-r"><span class="upw5-ic">' + im('m_barilga', 30) + '</span><div><b>Барилгын хурдасгагч 1 ц</b><div class="sm">×' + a + ' · ' + fm(a * 60) + ' мин</div></div></div>' : '')
      + '<div class="upw5-r"><div class="sm">' + (sec >= need ? 'Хурдасгагчаар бүрэн дуусгаж болно' : 'Хурдасгагч ашиглавал ' + tt(need - sec) + ' үлдэнэ') + '. Эхлүүлсний дараа ашиглана.</div></div>'
      : '<div class="upw5-r"><div class="sm">Барилгын хурдасгагч алга.</div></div>') + '</div>';
  var rc = 0; ok(function(){ rc = rushC({p: 0, need: need}); });
  h += '</div><div class="upw5-ft"><button class="sh2-ub upw5-al" ' + (all ? '' : 'disabled') + ' onclick="upw5Alt(\'' + k + '\')">' + (rc ? im('ui_gem', 18) + ' ' + rc + ' Алт · шууд' : 'Шууд дуусгах') + '</button><button class="sh2-ub upw5-go" ' + (all ? '' : 'disabled') + ' onclick="upw5Up(\'' + k + '\')">Сайжруулах</button></div></div>';
  return h; }
function draw(){ var o = document.getElementById('upw5'); if(!UK || !BUILD[UK]){ if(o) o.remove(); return; }
  if(!o){ o = document.createElement('div'); o.id = 'upw5'; o.onclick = function(e){ if(e.target === o) W.upw5Close(); }; document.body.appendChild(o); }
  var h = ''; ok(function(){ h = html(UK); }); if(!h){ W.upw5Close(); return; } o.innerHTML = h; W.__upw5s = h.replace(/[0-9,.:]/g, ''); }
W.upw5Open = function(k){ if(S.upg && S.upg[k] && typeof W.spd5Panel !== 'function'){ try{ radClose(); }catch(e){} try{ openM('bld:' + k); }catch(e){} return; } UK = k; draw(); };
W.upw5Close = function(){ UK = null; var o = document.getElementById('upw5'); if(o) o.remove(); };
W.upw5Go = function(x){ W.upw5Close(); try{ radClose(); }catch(e){} try{ openM('bld:' + x); }catch(e){} };
function started(k){ return !!(S.upg && S.upg[k]); }
W.upw5Up = function(k){ try{ upgrade(k); }catch(e){} if(started(k) && typeof W.spd5Panel !== 'function'){ W.upw5Close(); try{ radClose(); }catch(e){} try{ openM('bld:' + k); }catch(e){} } else draw(); };
/* хурдасгагч ашигласны дараа цонхыг шинэчилнэ */
['spd5Use', 'spd5All', 'spd5Help'].forEach(function(fn){ var o = W[fn]; if(typeof o !== 'function') return; W[fn] = function(){ var r = o.apply(this, arguments); try{ if(UK) draw(); }catch(e){} try{ if(r && r.then) r.then(function(){ if(UK) draw(); }); }catch(e){} return r; }; });
W.upw5Alt = function(k){ var need = 0, rc = 0; ok(function(){ need = upNeed(k); rc = rushC({p: 0, need: need}); });
  var go = function(){ if(rc && (S.res.alt || 0) < rc){ try{ say('Алт хүрэхгүй байна'); sfx('err'); }catch(e){} return; }
    try{ upgrade(k); }catch(e){} if(!started(k)){ draw(); return; } try{ upRush(k); }catch(e){} W.upw5Close(); try{ radClose(); }catch(e){} };
  if(!rc) return go();
  try{ dxAsk('<b>' + BUILD[k].n + ' Түв. ' + ((S.bld[k] || 0) + 1) + '</b><br>' + rc + ' Алт зарцуулж шууд дуусгах уу?<br><span class="sm">Зоос, материал мөн зарцуулагдана. Таны Алт: ' + fm(S.res.alt) + '</span>', 'Дуусгах · ' + rc + ' Алт', go, 'Болих'); }catch(e){} };
/* нөөц өөрчлөгдөхөд цонхыг шинэчилнэ */
setInterval(function(){ if(UK && document.getElementById('upw5')) ok(function(){ var sig = html(UK).replace(/[0-9,.:]/g, ''); if(sig !== W.__upw5s){ W.__upw5s = sig; draw(); } }); }, 1000);

ok(function(){ var st = document.createElement('style'); st.id = 'upw5css';
  st.textContent = '#upw5{position:fixed;inset:0;z-index:99950;background:rgba(0,0,0,.6);display:flex;align-items:flex-end;justify-content:center}'
    + '.upw5-p{position:relative;width:100%;max-width:480px;max-height:86vh;display:flex;flex-direction:column;background:#e9dcbd;border-radius:14px 14px 0 0;color:#3a2208;padding-bottom:env(safe-area-inset-bottom,0)}'
    + '.upw5-hd{display:flex;align-items:baseline;gap:8px;background:#5a3a1c;color:#ffe9b0;border-radius:14px 14px 0 0;padding:12px 44px 10px 14px}.upw5-hd b{font-size:19px}.upw5-hd span{opacity:.85;font-size:14px}'
    + '.upw5-x{position:absolute;right:8px;top:6px;border:0;background:none;color:#ffe9b0;font:bold 22px sans-serif;padding:2px 8px}'
    + '.upw5-sc{overflow-y:auto;padding:0 10px;-webkit-overflow-scrolling:touch}.upw5-bx{background:#f6ecd2;border-radius:10px;margin-top:10px;overflow:hidden}.upw5-t{background:#7a6a55;color:#fff4dc;font:bold 14px sans-serif;padding:6px 12px}'
    + '.upw5-in{padding:8px 12px}.upw5-in .sm{color:#4a3418}.upw5-tm{margin-top:6px;font-size:14px}'
    + '.upw5-r{display:flex;align-items:center;gap:10px;padding:8px 10px;border-top:1px solid #d9c7a0}.upw5-r>div{flex:1;min-width:0}.upw5-r b{font-size:14px}.upw5-r .sm{color:#6a5030}.upw5-r .sh2-ub{flex:none;width:auto;min-width:80px}'
    + '.upw5-ic{flex:none;width:34px;text-align:center;font-size:24px}.upw5-ck{flex:none;font-size:18px;font-weight:bold}'
    + '.upw5-sp{padding-bottom:10px}.upw5-sp .spd5-hd{display:none}.upw5-sp .spd5{margin:0}.upw5-ft{display:flex;gap:8px;padding:10px}.upw5-ft .sh2-ub{flex:1}.upw5-go{filter:hue-rotate(-60deg) saturate(1.2)}.upw5-ft .sh2-ub[disabled]{filter:grayscale(.8);opacity:.6}';
  document.head.appendChild(st); });
try{ if(RADK) radDraw(); }catch(e){}
})();
