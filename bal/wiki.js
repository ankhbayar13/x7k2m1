/* bal/wiki.js — Цэс → Заавар: дэлгэрэнгүй гарын авлага (2026-12-22).
   Ангилал → жагсаалт (зурагтай) → дарахад дэлгэрэнгүй: юу хийдэг, хэдэн түвшинд нээгддэг, түвшин бүрийн
   үзүүлэлт (үр нөлөө, үнэ, хугацаа) жижиг хүснэгтээр, «Очих» товчтой.
   Тоо бүгд тоглоомын өөрийн өгөгдөл, функцээс (BUILD, BREQ, UPEFF, upCost, upNeed, upNeedRes, armyCap, balUnitPow,
   HEROES, HSK, SKB, STC, hlCost, TECH, rsCost, rsSecs, ENEMIES, WM_P …) тухайн үед нь уншина → засвар хийхэд өөрөө шинэчлэгдэнэ.
   Сервер рүү юу ч уншихгүй, бичихгүй. Шиги Хутугийн хуучин сэдвүүд «Эхлэх заавар» хэсэгт хэвээр.
   Унтраах: localStorage dxx_wikioff=1. Буцаах: index.html-ээс wiki.js мөрийг хасах. */
(function(){
'use strict';
var W = window;
if(W.__wiki) return; W.__wiki = 1;
try{ if(localStorage.getItem('dxx_wikioff') === '1') return; }catch(e){}
function ok(fn){ try{ return fn(); }catch(e){ try{ console.warn('[wiki]', e); }catch(x){} } }
function esc(t){ return String(t == null ? '' : t).replace(/[&<>"']/g, function(c){ return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]; }); }
function fm(n){ var r = String(Math.round(n)); ok(function(){ r = f(Math.round(n)); }); return r; }
function tt(s){ s = Math.max(0, Math.round(s)); var d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60), x = s % 60;
  return d ? d + 'ө ' + h + 'ц' : h ? h + 'ц ' + m + 'м' : m ? m + 'м' + (x ? ' ' + x + 'с' : '') : x + 'с'; }
function lb(k){ return (S && S.bld && S.bld[k]) || 0; }
function G(){ return lb('ger') || 1; }
function spr(k){ var u = ''; ok(function(){ var d = SPRDATA[k]; if(d) u = d[0]; }); return u; }
function img(u, e){ return u ? '<img src="' + u + '">' : '<em>' + (e || '❓') + '</em>'; }
/* төлөвийг түр сольж тоглоомын функцээр тооцоолно, дараа нь буцаана (хадгалахгүй) */
function withBld(map, fn){ var o = {}, k; for(k in map){ o[k] = S.bld[k]; S.bld[k] = map[k]; } try{ return fn(); }catch(e){ return null; } finally { for(k in o){ if(o[k] === undefined) delete S.bld[k]; else S.bld[k] = o[k]; } } }
function withHero(id, st, lvl, fn){ var oh = S.heroes[id], ol = (S.hl || {})[id]; S.heroes[id] = st; S.hl = S.hl || {}; S.hl[id] = lvl;
  try{ return fn(); }catch(e){ return null; } finally { if(oh === undefined) delete S.heroes[id]; else S.heroes[id] = oh; if(ol === undefined) delete S.hl[id]; else S.hl[id] = ol; } }

/* ---------- CSS ---------- */
var css = document.createElement('style'); css.id = 'wikicss';
css.textContent =
'.wk-bk{margin:0 0 8px;padding:6px 12px!important;font-size:13px!important;background:#5b3d1e!important}' +
'.wk-gr{display:grid;grid-template-columns:repeat(auto-fill,minmax(96px,1fr));gap:7px;margin:6px 0 10px}' +
'.wk-c{display:flex;flex-direction:column;align-items:center;gap:3px;padding:9px 4px;border-radius:11px;border:2px solid #6b4a24;background:linear-gradient(#3b2815,#2a1c0e);color:#f1e4c4;font:800 12.5px sans-serif;cursor:pointer}' +
'.wk-c span{font-size:26px;line-height:1.1}' +
'.wk-l{display:flex;align-items:center;gap:9px;padding:7px 6px;border-bottom:1px solid #ffffff14;cursor:pointer}' +
'.wk-l .im{flex:none;width:44px;height:44px;display:flex;align-items:center;justify-content:center}.wk-l .im img{max-width:44px;max-height:44px;object-fit:contain}.wk-l .im em{font-size:26px;font-style:normal}' +
'.wk-l .bd{flex:1;min-width:0}.wk-l b{color:#fff;font-size:13.5px}.wk-l .sm{font-size:11.5px}.wk-l .ar{color:#ffd770;font-weight:900}' +
'.wk-h{display:flex;gap:10px;align-items:center;margin-bottom:6px}.wk-h .im{flex:none;width:70px;height:70px;display:flex;align-items:center;justify-content:center}.wk-h .im img{max-width:70px;max-height:70px;object-fit:contain}.wk-h .im em{font-size:42px;font-style:normal}' +
'.wk-h h3{margin:0 0 2px}.wk-kv{display:flex;justify-content:space-between;gap:8px;padding:4px 2px;border-bottom:1px solid #ffffff10;font-size:12.5px}.wk-kv b{color:#ffd770;text-align:right}' +
'.wk-tb{width:100%;border-collapse:collapse;font-size:11.5px;margin-top:4px}.wk-tb th{position:sticky;top:0;background:#4a3218;color:#ffd770;padding:4px 3px;text-align:left;font-weight:800}' +
'.wk-tb td{padding:3px;border-bottom:1px solid #ffffff10;color:#f1e4c4;vertical-align:top}.wk-tb tr.me td{background:#ffd77022;color:#fff;font-weight:700}' +
'.wk-sc{max-height:300px;overflow:auto;border-radius:8px;border:1px solid #6b4a24}.wk-p{font-size:12.5px;line-height:1.5;color:#f1e4c4;margin:4px 0}.wk-p b{color:#ffd770}' +
'.wk-go{width:100%;margin-top:8px}';
document.head.appendChild(css);

/* ---------- ангилал ---------- */
var GV = {c:null, i:null};
var _wkP = W.wkGo;   /* Ажилчид цонхны «хүн рүү очих» (p, g) хуучнаараа ажиллана */
W.wkGo = function(c, i){ if((c === 'p' || c === 'g') && typeof _wkP === 'function') return _wkP.apply(this, arguments); GV.c = c; GV.i = (i == null ? null : i); ok(function(){ sfx('tap'); }); ok(function(){ fillM(); }); ok(function(){ var b = document.getElementById('mbody'); if(b) b.scrollTop = 0; }); };
W.wkBack = function(){ if(GV.i != null) GV.i = null; else GV.c = null; ok(function(){ fillM(); }); };
W.wkOchih = function(fn){ ok(function(){ closeM(); }); setTimeout(function(){ ok(fn); }, 60); };
function back(){ return '<button class="btn wk-bk" onclick="wkBack()">‹ Буцах</button>'; }
function kv(a, b){ return '<div class="wk-kv"><span>' + a + '</span><b>' + b + '</b></div>'; }
function table(head, rows, meRow){ return '<div class="wk-sc"><table class="wk-tb"><tr>' + head.map(function(x){ return '<th>' + x + '</th>'; }).join('') + '</tr>' +
  rows.map(function(r, i){ return '<tr' + (i === meRow ? ' class="me"' : '') + '>' + r.map(function(x){ return '<td>' + x + '</td>'; }).join('') + '</tr>'; }).join('') + '</table></div>'; }
function goBtn(js, t){ return '<button class="btn wk-go" onclick="wkOchih(function(){ ' + js + ' })">' + (t || 'Очих ›') + '</button>'; }

/* ===== 1. Барилга ===== */
var SKIP = /^(tarialan|modcex)\d$|^ger[2-5]$|^quarry$/;
function bKeys(){ var L = []; ok(function(){ L = Object.keys(BUILD).filter(function(k){ return !SKIP.test(k) && BUILD[k] && BUILD[k].n; }); });
  L = L.filter(function(k){ return ['stable','range','yard'].indexOf(k) < 0; });
  if(L.indexOf('ger2') < 0) L.push('ger2');
  L.sort(function(a, b){ return (req(a) - req(b)) || 0; }); return L; }
function req(k){ var r = 1; ok(function(){ r = (BREQ && BREQ[k]) || 1; }); return r; }
function bName(k){ var M = {hashaa:'Малын хашаа', ger:'Гол гэр', ger2:'Жижиг гэр'}; if(M[k]) return M[k]; var n = k; ok(function(){ n = BUILD[k].n; }); return n; }
function bImg(k){ var u = ''; ok(function(){ u = spr(BUILD[k].spr); }); return u; }
function bEff(k, L){ var t = '';
  ok(function(){ if(typeof UPEFF !== 'undefined' && UPEFF[k]) t = UPEFF[k](L); });
  if(!t && k === 'hureo') ok(function(){ t = 'Армийн хязгаар ' + fm(withBld({hureo:L}, function(){ return W.armyCap ? W.armyCap() : armyCap(); })); });
  if(!t && k === 'ger') ok(function(){ t = 'Барилгын дараалал ' + withBld({ger:L}, function(){ return UPQ(); }); });
  if(!t && /^(airag|aaruul|tos|esgii|buuz)$/.test(k)) ok(function(){ if(W.WSQI && W.WSQI.per) t = 'Цагт ~' + fm(withBld((function(){ var o = {}; o[k] = L; return o; })(), function(){ return 3600 / W.WSQI.per(k); })) + ' ширхэг'; });
  return t || ''; }
function bCost(k, L){ /* L → L+1 */
  return withBld((function(){ var o = {}; o[k] = L; if(k !== 'ger') o.ger = Math.max(G(), L + 1); return o; })(), function(){
    var c = {gold:upCost(k), sec:upNeed(k)};
    ok(function(){ var r = upNeedRes(k); c.wood = r.wood || 0; c.stone = r.stone || 0; });
    ok(function(){ if(k === 'ger'){ var n = gerNeed(); c.wood = (c.wood || 0) + n.wood; c.grain = n.grain; } });
    ok(function(){ var e = ecoNeed(k); if(e && e.esgii) c.esgii = e.esgii; });
    return c; }); }
function costTxt(c){ if(!c) return '-'; var o = ['🪙' + fm(c.gold)]; if(c.wood) o.push('🪵' + fm(c.wood)); if(c.grain) o.push('🌾' + fm(c.grain)); if(c.stone) o.push('🪨' + fm(c.stone)); if(c.esgii) o.push('🧶' + fm(c.esgii)); return o.join(' '); }
function bDetail(k){ var d = {}; ok(function(){ d = BUILD[k] || {}; }); var L = lb(k), r = req(k), mx = 25; ok(function(){ mx = MAXB; });
  var h = '<div class="wk-h"><div class="im">' + img(bImg(k), '🏠') + '</div><div><h3>' + esc(bName(k)) + '</h3><div class="sm">' + esc(d.desc || '') + '</div></div></div>';
  h += kv('Нээгдэх', 'Гол гэр Lv' + r + (G() >= r ? ' ✓' : '')) + kv('Таны түвшин', L ? 'Lv' + L : 'Бариагүй') + kv('Барих үнэ', '🪙' + fm(d.cost || 0));
  if(d.proc) ok(function(){ var p = d.proc, it = (ITEMS[p.out] || {}).n || p.out; h += kv('Үйлдвэрлэл', Object.keys(p.in).map(function(x){ return p.in[x] + ' ' + ((ITEMS[x] || {}).n || (x === 'gold' ? 'зоос' : x)); }).join(' + ') + ' → 1 ' + it); });
  var rows = [], me = -1;
  for(var l = 1; l <= mx; l++){ var e = bEff(k, l), c = l < mx ? bCost(k, l) : null; rows.push(['Lv' + l, esc(e || '—'), l < mx ? costTxt(c) : 'Дээд', c ? tt(c.sec) : '']); if(l === L) me = l - 1; }
  h += '<div class="wk-p" style="margin-top:8px"><b>Түвшин бүрийн үзүүлэлт</b> (үнэ, хугацаа нь дараагийн түвшинд ахиулах)</div>' + table(['Түв.', 'Үр нөлөө', 'Ахиулах үнэ', 'Хугацаа'], rows, me);
  h += goBtn("if(window.q3GoB) q3GoB('" + k + "'," + Math.max(1, L + (L ? 1 : 0)) + "); else openM('barilga')", L ? '⬆ Сайжруулах цонх руу очих' : '🔨 Барих газар руу очих');
  return h; }

/* ===== 2. Цэрэг ===== */
var TRD = {t_spr:'Явган цэрэг эгнээг барьж, морин цэргийн эсрэг хүчтэй.', t_arc:'Харваач холоос буудна, хүнд морьтны эсрэг хүчтэй.', t_cav:'Морьт цэрэг хурдан, харваачийн эсрэг хүчтэй.'};
function trList(){ var L = []; ok(function(){ L = TR.slice(); }); return L; }
function trDetail(k){ var T = trList().find(function(x){ return x.k === k; }); if(!T) return '';
  var icn = {t_spr:'ic_tspr', t_arc:'ic_tarc', t_cav:'ic_tcav'}[k];
  var h = '<div class="wk-h"><div class="im">' + img(spr(icn), '⚔') + '</div><div><h3>' + esc(T.n) + '</h3><div class="sm">' + esc(TRD[k] || '') + '</div></div></div>';
  h += kv('Танд байгаа', fm(S.res[k] || 0)) + kv('Сургах', '6 🌾 + 4 🪵, 3 сек (1 цэрэг)') + kv('Хаана', 'Цэргийн хуаран → Цэрэг сургах');
  ok(function(){ var nm = ttNames(), m = ttMults(), rows = [];
    for(var i = 0; i < 10; i++){ var p = W.balUnitPow ? W.balUnitPow(T, i) : T.pw * m[i], u = i < 9 ? upUnit(T, i) : null;
      rows.push([nm[i], '×' + m[i], fm(p), u ? '🪙' + u.gold + ' + ' + u.main + (u.mk === 'wood' ? '🪵' : '🥩') + ' · ' + u.t + 'с' : 'Дээд']); }
    h += '<div class="wk-p" style="margin-top:8px"><b>Цэргийн I–X зэрэг</b> (хуаран дээр нэг нэгээр нь ахиулна, үнэ нь 1 цэргийнх)</div>' + table(['Зэрэг', 'Хүч ×', 'Нэг цэргийн хүч', 'Дараагийн зэрэг'], rows, -1); });
  ok(function(){ var rows = [], hl = lb('hureo'); for(var l = 1; l <= 25; l++) rows.push(['Lv' + l, fm(withBld({hureo:l}, function(){ return W.armyCap ? W.armyCap() : armyCap(); }))]);
    h += '<div class="wk-p" style="margin-top:8px"><b>Армийн хязгаар</b> (Цэргийн хуарангийн түвшнээр). Хязгаараас илүү цэрэг «Нөөц»-д хадгалагдана.</div>' + table(['Хуаран', 'Хязгаар'], rows, hl - 1); });
  h += '<div class="wk-p">Нум → хүнд морьт, хүнд морьт → морин, морин → нум дээр хүчтэй.</div>';
  return h + goBtn("openM('bld:hureo')", '⚔ Цэрэг сургах руу очих'); }

/* ===== 3. Баатар ===== */
var RARN = {5:'S+', 4:'S', 3:'A', 2:'B', 1:'C'};
function heroes(){ var L = []; ok(function(){ L = HEROES.slice().sort(function(a, b){ return b.s - a.s; }); }); return L; }
function hImg(id){ return spr('hp_' + id); }
function hDetail(id){ var H = heroes().find(function(x){ return x.id === id; }); if(!H) return ''; var own = S.heroes && S.heroes[id];
  var ty = 'cav'; ok(function(){ ty = typeof hcls === 'function' ? hcls(id) : htype(id); });
  var h = '<div class="wk-h"><div class="im">' + img(hImg(id), '🦸') + '</div><div><h3>' + esc(H.n) + '</h3><div class="sm">Зэрэглэл <b>' + (RARN[H.s] || H.s) + '</b> · ' + (TNAME[ty] || '') + ' · ' + (TROW[htype(id)] || '') + '</div><div class="sm">' + (own ? '✓ Танд бий · ' + own + ' од' : 'Танд байхгүй') + '</div></div></div>';
  ok(function(){ var F = FACS.find(function(x){ return x.ids.indexOf(id) >= 0; }); if(F) h += kv('Овог', F.e + ' ' + F.n + ' (2+ гишүүн хамт → бонус)'); });
  ok(function(){ var d = HSK[id]; if(d) h += '<div class="wk-p" style="margin-top:6px"><b>✦ ' + esc(d[1]) + '</b><br>' + esc(d[2]) + '<br>Хүлээлт ' + d[3] + ' сек</div>'; });
  ok(function(){ var rows = []; for(var s = 1; s <= STMAX + 1; s++){ var p = withHero(id, s, 1, function(){ return heroPower(id); }); rows.push([s + ' од', fm(p), '+' + (SKB[s - 1] || 0) + '%', s <= STMAX ? stcOf(id, s - 1) + ' хэлтэрхий' : 'Дээд']); }
    h += '<div class="wk-p" style="margin-top:8px"><b>Од нэмэх</b> (Lv1 үеийн хүч). Давхцсан баатар → +' + DUPSH + ' хэлтэрхий.</div>' + table(['Од', 'Хүч', 'Ур чадвар', 'Дараагийн од'], rows, own ? own - 1 : -1); });
  ok(function(){ var rows = [], st = own || 1, my = own ? hlv(id) : 0;
    for(var l = 1; l <= HLMAX; l += (l < 10 ? 1 : 5)){ var p = withHero(id, st, l, function(){ return heroPower(id); }), c = withHero(id, st, l, function(){ return hlCost(id); });
      rows.push(['Lv' + l, fm(p), l < HLMAX ? '🪙' + fm(c.g) + ' + 🔮' + c.s : 'Дээд']); }
    h += '<div class="wk-p" style="margin-top:8px"><b>Түвшин ахиулах</b> (' + st + ' одтой үеийн хүч, 🔮 = Ид шидийн чулуу). Түвшин бүр +3%.</div>' + table(['Түв.', 'Хүч', 'Дараагийн түвшин'], rows, -1); });
  return h + (own ? goBtn("openM('baatar')", '🦸 Баатрууд руу очих') : goBtn("openM('summon')", '🎴 Баатар дуудах руу очих')); }

/* ===== 4. Зэр зэвсэг, хуяг ===== */
/* Тэмдэглэл: Дарханы эдлэлийн тоо (V, C, SREQ, MAT) тоглоомын хаалттай хэсэгт байдаг тул энд хуулав (index.html gear2). */
var GV2 = {V:[3,6,10,14,19,25], C:[200,800,3000,9000,25000,60000], SREQ:[1,1,2,3,5,7], MAT:[{},{},{wood:300},{wood:600,wool:400},{wood:1000,wool:800,meat:600},{wood:1500,wool:1200,meat:1000,stn:200}], TN:['Энгийн','Сайн','Ховор','Онцгой','Баатарлаг','Домогт']};
var MN = {wood:'🪵', wool:'🧶', meat:'🥩', stn:'🔮'};
function gearDetail(){ var h = '<div class="wk-p"><b>Дарханы газар</b>-т цэргийн 3 төрөлд (Морьт, Харваач, Явган) тус бүр 6 эдлэл хийнэ: дуулга, хуяг, гутал, зэвсэг, … Эдлэл тухайн төрлийн цэрэг, баатарт <b>цохилт</b> эсвэл <b>бие</b> нэмнэ. Дарханы газар түвшин бүр үнийг 6% хямдруулна.</div>';
  var rows = GV2.TN.map(function(n, i){ return [n, '+' + GV2.V[i] + '%', '🪙' + fm(GV2.C[i]) + (Object.keys(GV2.MAT[i]).length ? ' ' + Object.keys(GV2.MAT[i]).map(function(k){ return (MN[k] || k) + fm(GV2.MAT[i][k]); }).join(' ') : ''), 'Дархан Lv' + GV2.SREQ[i]]; });
  h += table(['Зэрэг', 'Нэмэгдэл', 'Үнэ', 'Шаардлага'], rows, -1);
  ok(function(){ h += '<div class="wk-p" style="margin-top:10px"><b>Баатрын зэвсэг</b> (баатрын цонх, зүүн тал): ' + WPN.map(function(w){ return w.e + ' ' + w.n + ' +' + w.v + '% ' + (w.st === 'a' ? 'цохилт' : 'бие'); }).join(', ') + ' түвшин бүрт, дээд Lv' + WMAX + '. Lv N → N+1: 🪙(N+1)·200 + 🔮(N+1)·2.</div>'; });
  ok(function(){ var rows = RELICS.slice().sort(function(a, b){ return b.s - a.s; }).slice(0, 12).map(function(r){ return [esc(r.n), '★' + r.s, (r.st === 'atk' ? 'Цохилт' : 'Бие') + ' +' + r.v + '%']; });
    h += '<div class="wk-p" style="margin-top:10px"><b>Сахиус</b> (баатрын цонх, баруун тал). Сахиусны хайрцаг, дэлхийн газрын зургаас олдоно.</div>' + table(['Сахиус', 'Од', 'Нэмэгдэл'], rows, -1); });
  return h + goBtn("openM('gear')", '⚒ Зэр зэвсэг рүү очих'); }

/* ===== 5. Ид шидийн чулуу ===== */
function stnDetail(){ var n = 0; ok(function(){ n = stnN(); });
  var h = '<div class="wk-h"><div class="im"><em>🔮</em></div><div><h3>Ид шидийн чулуу</h3><div class="sm">Танд: <b>' + fm(n) + '</b></div></div></div>';
  h += '<div class="wk-p"><b>Юунд хэрэгтэй:</b><br>• Баатрын түвшин ахиулах<br>• Баатрын зэвсэг (сэлэм, нум, жад) сайжруулах<br>• Дарханы «Домогт» зэрэглэлийн эдлэл</div>';
  h += '<div class="wk-p"><b>Хаанаас олох:</b><br>• Өдрийн даалгаврын сав (+10)<br>• Өдрийн нэмэлт сав (+10)<br>• 7 хоногийн том сав (+40)<br>• Дутвал Алтаар худалдаж авна (баатрын цонх)</div>';
  ok(function(){ var rows = []; for(var l = 1; l < HLMAX; l += (l < 10 ? 1 : 5)) rows.push(['Lv' + l + ' → ' + (l + 1), '🔮' + (Math.ceil(l * 1.2) + 1), '🪙' + fm(l * 120)]);
    h += '<div class="wk-p" style="margin-top:6px"><b>Баатрын түвшин ахиулах үнэ</b></div>' + table(['Түвшин', 'Чулуу', 'Зоос'], rows, -1); });
  return h + goBtn("openM('baatar')", '🦸 Баатрууд руу очих'); }

/* ===== 6. Од ахиулах ===== */
function starMul(s){ var id = 'arav', r = 1; ok(function(){ var a = withHero(id, 1, 1, function(){ return heroPower(id); }), b = withHero(id, s, 1, function(){ return heroPower(id); }); if(a > 0) r = b / a; }); return r; }
function starDetail(){ var h = '<div class="wk-p">Баатар бүр 1–' + (function(){ var m = 6; ok(function(){ m = STMAX + 1; }); return m; })() + ' одтой. Од нэмэхэд баатрын <b>хүч</b> болон <b>ур чадварын хүч</b> өснө.</div>';
  h += '<div class="wk-p"><b>Хэлтэрхий:</b> давхцсан баатар дуудахад +' + (function(){ var d = 3; ok(function(){ d = DUPSH; }); return d; })() + ' хэлтэрхий автоматаар орно. Хүрмэгц од нэмэгдэнэ. Зэрэг өндөр бол илүү хэлтэрхий хэрэгтэй.</div><div class="wk-p"><b>6 одны дараа:</b> илүү хэлтэрхийг Ид шидийн чулуу болгоно (1 хэлтэрхий: C 1, B 2, A 3, S 5, S+ 8), эсвэл ижил зэргийн баатарт 10 → 5-аар өгнө.</div>';
  ok(function(){ var rows = []; for(var s = 0; s < STMAX; s++) rows.push([(s + 1) + ' → ' + (s + 2) + ' од', STG[1][s], STG[3][s], STG[4][s], STG[5][s], '+' + SKB[s + 1] + '%', '×' + starMul(s + 2).toFixed(2)]);
    h += table(['Од', 'C, B', 'A', 'S', 'S+', 'Ур чадвар', 'Хүч'], rows, -1); });
  return h + goBtn("openM('summon')", '🎴 Баатар дуудах руу очих'); }

/* ===== 7. Судалгаа ===== */
function techs(){ var L = []; ok(function(){ L = TECH.slice(); }); return L; }
function techDetail(id){ var t = techs().find(function(x){ return x.id === id; }); if(!t) return ''; var dn = !!(S.rs && S.rs.done && S.rs.done[id]);
  var br = ''; ok(function(){ br = BR[t.b] ? BR[t.b].e + ' ' + BR[t.b].n : t.b; });
  var h = '<div class="wk-h"><div class="im"><em>' + (t.e || '🔬') + '</em></div><div><h3>' + esc(t.n) + '</h3><div class="sm">' + esc(br) + (dn ? ' · ✓ Судалсан' : '') + '</div></div></div>';
  h += kv('Үр нөлөө', esc(t.d)); ok(function(){ h += kv('Нээгдэх үе', AGES[t.age].e + ' ' + AGES[t.age].n + ' (Гол гэр Lv' + AGES[t.age].min + ')'); });
  ok(function(){ var c = rsCost(t); h += kv('Үнэ', Object.keys(c).map(function(k){ return (k === 'gold' ? '🪙' : k === 'wood' ? '🪵' : k === 'wool' ? '🧶' : k === 'milk' ? '🥛' : k) + fm(c[k]); }).join(' ')); });
  ok(function(){ h += kv('Хугацаа', tt(rsSecs(t))); });
  ok(function(){ var prev = TECH.find(function(x){ return x.b === t.b && Number(x.id[1]) === Number(t.id[1]) - 1; }); if(prev) h += kv('Өмнө нь', esc(prev.n)); });
  return h + goBtn("openM('res')", '🔬 Судалгаа руу очих'); }

/* ===== 8. Дайн ===== */
function warDetail(){ var h = '<div class="wk-p"><b>Дайн</b> цонхонд 7 дайсан дарааллаар. Өдөрт ' + (function(){ var n = 3; ok(function(){ n = DNMAX; }); return n; })() + ' удаа дайрна, шөнө 00:00-д шинэчлэгдэнэ. Дахин дайрахад шагнал багасна.</div>';
  ok(function(){ var rows = ENEMIES.map(function(e, i){ return [(i + 1) + '. ' + esc(e.n), fm(e.p), '🪙' + fm(e.g) + ' 🥩' + fm(e.m)]; }); h += table(['Дайсан', 'Хүч', 'Шагнал'], rows, (S.won || 0)); });
  ok(function(){ var n = CAMP.length; h += '<div class="wk-p" style="margin-top:10px"><b>Түүхэн аян</b>: ' + n + ' бүлэг, бүлэг бүр ' + CSN(0) + ' тулаан (сүүлчийнх нь БОСС). Бүлэг дуусахад тухайн аймаг нэгдэж, баатар нэгдэнэ. Нэгдсэн: ' + joinedN() + '/' + n + '.</div>'; });
  ok(function(){ var D = wmGen(); var rows = D.ks.slice().sort(function(a, b){ return String(a.n).localeCompare(String(b.n)); }).map(function(k){ var w = (wmSt().st['w' + k.id] || 0); return [esc(k.n), wmScouted(k) ? fm(wmPw(k)) : '🔒 Тагна', w ? '✓ ' + w : '—']; });
    h += '<div class="wk-p" style="margin-top:10px"><b>Дэлхийн газрын зураг</b> (Хааны зэрэг 5-аас): улс, дээрэмчдийн бааз, нөөцийн цэг. Улсыг ялах бүрт хүч нь 8% өснө. Анхны эзлэлтэд Алт, зоос. Хүчийг нь мэдэхийн тулд газрын зураг дээр тагнана.</div>' + table(['Улс', 'Хүч', 'Ялсан'], rows, -1); });
  h += '<div class="wk-p" style="margin-top:6px"><b>Дээрэмчдийн бааз</b> : Lv1–Lv5. Түвшин өсөх тусам хүчтэй, 8 минутын дараа дахин гарна. Хүчийг нь тагнаж мэднэ.</div>';
  return h + '<div style="display:flex;gap:6px">' + goBtn("openM('dain')", '⚔ Дайн') + goBtn("openM('camp')", '📜 Аян') + goBtn("openM('wmap')", '🌍 Дэлхий') + '</div>'; }

/* ===== 9. Худалдаа ===== */
function tradeDetail(){ var h = '<div class="wk-p"><b>Агуулах</b>: түүхий эд, бүтээгдэхүүнээ зарж зоос авна. «Бүгдийг зарах» хэрэгтэй хэмжээгээ үлдээгээд зарна.</div>';
  ok(function(){ var rows = Object.keys(ITEMS).filter(function(k){ return ITEMS[k].p > 0; }).map(function(k){ return [esc(ITEMS[k].n), '🪙' + ITEMS[k].p]; }); h += '<div class="wk-p"><b>Суурь үнэ</b> (1 ширхэг, судалгаа, барилгаар өснө)</div>' + table(['Бараа', 'Үнэ'], rows, -1); });
  h += '<div class="wk-p" style="margin-top:8px"><b>Зах</b> (Гол гэр Lv2): материал хооронд солилцоно.<br><b>Захиалгын байр</b> (Lv4): айлууд бараа захиална, хүргэвэл зоос, Алт.<br><b>Цех</b> (айраг, ааруул, тос, эсгий, бууз): захиалга өгөхөд цагаар бүтээгдэхүүн гарна.<br><b>Цуваа</b>: дэлхийн газрын зураг дээрх нөөцийн цэгээс мод, мах, тариа, зоос цуглуулна.</div>';
  return h + '<div style="display:flex;gap:6px">' + goBtn("openM('agh')", '🏚 Агуулах') + goBtn("openM('orders')", '📦 Захиалга') + '</div>'; }

/* ===== 10. Клан ===== */
function clanDetail(){ var my = ''; ok(function(){ var k = wmClanId(); if(k >= 0) my = CLN[k].n; });
  var h = '<div class="wk-p">' + (my ? 'Таны клан: <b>' + esc(my) + '</b>' : 'Та кланд элсээгүй байна.') + '</div>';
  h += '<div class="wk-p"><b>Элсэх:</b> Клан цонхноос 10 кланы аль нэгийг сонгоно (дүүрсэн бол болохгүй).<br><b>Туслах 🤝:</b> гишүүд бие биеийнхээ барилгын хугацааг богиносгоно (хамгийн ихдээ 5 тусламж, нэг бүр ~3%).<br><b>Кланы чат:</b> зөвхөн гишүүд.<br><b>Клан дайн:</b> долоо хоног бүр өрсөлдөгч клантай, дэлхийн газрын зураг дээр оноо цуглуулна. Ялсан клан газар нутаг авч, нөөц +25%.<br><b>Хуралдай:</b> кланы шийдвэр, санал.</div>';
  return h + goBtn('ckOpen()', '🤝 Клан руу очих'); }

/* ---------- ангиллын жагсаалт ---------- */
var CATS = [
  {id:'b', n:'Барилга', e:'🏠', list:function(){ return bKeys().map(function(k){ var L = lb(k); return {id:k, n:bName(k), im:bImg(k), sub:'Гол гэр Lv' + req(k) + '-д нээгдэнэ' + (L ? ' · Таны Lv' + L : '')}; }); }, det:bDetail},
  {id:'t', n:'Цэрэг', e:'⚔', list:function(){ return trList().map(function(T){ return {id:T.k, n:T.n, im:spr({t_spr:'ic_tspr', t_arc:'ic_tarc', t_cav:'ic_tcav'}[T.k]), sub:'Танд ' + fm(S.res[T.k] || 0)}; }); }, det:trDetail},
  {id:'h', n:'Баатар', e:'🦸', list:function(){ return heroes().map(function(H){ var o = S.heroes && S.heroes[H.id]; var sk = ''; ok(function(){ sk = HSK[H.id] ? HSK[H.id][1] : ''; }); return {id:H.id, n:H.n, im:hImg(H.id), sub:(RARN[H.s] || '') + (sk ? ' · ✦ ' + sk : '') + (o ? ' · ✓ ' + o + ' од' : '')}; }); }, det:hDetail},
  {id:'g', n:'Зэр зэвсэг, хуяг', e:'⚒', one:gearDetail},
  {id:'s', n:'Ид шидийн чулуу', e:'🔮', one:stnDetail},
  {id:'st', n:'Од ахиулах', e:'⭐', one:starDetail},
  {id:'r', n:'Судалгаа', e:'🔬', list:function(){ return techs().map(function(t){ var dn = !!(S.rs && S.rs.done && S.rs.done[t.id]), br = ''; ok(function(){ br = BR[t.b].n; }); return {id:t.id, n:t.n, e:t.e, sub:br + ' · ' + t.d + (dn ? ' · ✓' : '')}; }); }, det:techDetail},
  {id:'w', n:'Дайн', e:'🏆', one:warDetail},
  {id:'m', n:'Худалдаа', e:'💰', one:tradeDetail},
  {id:'c', n:'Клан', e:'🤝', one:clanDetail}
];
function catOf(id){ return CATS.find(function(c){ return c.id === id; }); }
function listHTML(c){ var L = []; ok(function(){ L = c.list(); });
  return '<h2>' + c.e + ' ' + c.n + '</h2>' + back() + '<div class="card" style="padding:4px 8px">' + L.map(function(x){ return '<div class="wk-l" onclick="wkGo(\'' + c.id + '\',\'' + x.id + '\')"><div class="im">' + img(x.im, x.e || c.e) + '</div><div class="bd"><b>' + esc(x.n) + '</b><div class="sm">' + esc(x.sub || '') + '</div></div><span class="ar">›</span></div>'; }).join('') + '</div>'; }
function homeHTML(prev){
  var h = '<h2>❓ Заавар</h2><div class="card"><h3>📚 Гарын авлага</h3><div class="sm">Ангилал сонгоод дар. Тоо бүгд тоглоомын өөрийнх, үргэлж шинэ.</div><div class="wk-gr">';
  CATS.forEach(function(c){ h += '<div class="wk-c" onclick="wkGo(\'' + c.id + '\')"><span>' + c.e + '</span>' + c.n + '</div>'; });
  h += '</div></div>';
  var old = String(prev || '').replace(/<h2>[^<]*<\/h2>/, '');
  if(old) h += '<div class="card"><h3>📖 Эхлэх заавар (Шиги Хутуг)</h3>' + old + '</div>';
  return h; }
ok(function(){ var _mc = modalContent; modalContent = function(k){ if(k !== 'gd') return _mc.apply(this, arguments);
  try{ if(!GV.c) return homeHTML(_mc.apply(this, arguments));
    var c = catOf(GV.c); if(!c){ GV.c = null; return homeHTML(_mc.apply(this, arguments)); }
    if(c.one) return '<h2>' + c.e + ' ' + c.n + '</h2>' + back() + '<div class="card">' + c.one() + '</div>';
    if(GV.i == null) return listHTML(c);
    return '<h2>' + c.e + ' ' + c.n + '</h2>' + back() + '<div class="card">' + c.det(GV.i) + '</div>';
  }catch(e){ ok(function(){ console.warn('[wiki] render', e); }); GV.c = null; GV.i = null; return _mc.apply(this, arguments); } }; });
ok(function(){ var _om = openM; openM = function(k){ if(k === 'gd' && cur !== 'gd'){ GV.c = null; GV.i = null; } return _om.apply(this, arguments); }; });
W.wikiCats = function(){ return CATS.map(function(c){ return c.id; }); };
})();
