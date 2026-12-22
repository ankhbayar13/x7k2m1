/* bal/gd.js — Шинэ тоглогчид ойлгомжтой болгох (2026-12-21). Бүх тоглогчид (index.html).
   1 Гол гэрийн цонхонд: аль түвшинд ямар барилга нээгдэхийн жагсаалт.
   2 Шинэ хүн ирээд гэрт зай алга бол нэг удаа зөвлөгөө: «Жижиг гэрээ ахиул».
   3 Цэс → Заавар: хуруу, гэрлээр заахгүй. Сэдэв бүрийг Шиги Хутуг өгүүлбэрээр тайлбарлаад «Ойлголоо».
   5 (v3) Утас хэвтээ → босоо эргэхэд доод 5 товч томорч үлддэг алдаа: утасны хэвтээ дэлгэц (өргөн ≥900, өндөр <600) компьютерийн
      «цэс 520px» загварт орж байсан. Утсанд энэ загварыг хэрэглэхгүй, эргэх бүрт доод цэсийг дахин зуруулна.
   4 (v2) Хэрэм тосгоны 15 хэсэг бүгд нээгдсэний дараа л барих боломжтой. Нээгдэх үед Шиги Хутуг нэг удаа хэлнэ. Өмнө барьсан хэрэм хэвээр.
   Унтраах: localStorage dxx_gdoff=1. */
(function(){
'use strict';
var W = window;
if(W.__gd) return; W.__gd = 1;
try{ if(localStorage.getItem('dxx_gdoff') === '1') return; }catch(e){}
function ok(f){ try{ return f(); }catch(e){ try{ console.warn('[gd]', e); }catch(x){} } }
function lv(k){ return Math.max(0, +((S && S.bld && S.bld[k]) || 0) || 0); }
function rq(k){ return (typeof BREQ !== 'undefined' && BREQ[k]) || 1; }
function sp(k){ var s = ''; ok(function(){ var d = (k === 'hashaa' ? (SPRDATA.pn3 || SPRDATA.pen_honi) : null) || SPRDATA[BUILD[k].spr]; if(d) s = d[0]; }); return s; }
function nm(k){ return (BUILD[k] && BUILD[k].n) || k; }

/* ---------- 1. Гол гэр: нээгдэх жагсаалт ---------- */
function unlockCard(){
  var G = lv('ger') || 1, by = {};
  Object.keys(BREQ).forEach(function(k){ if(!BUILD[k] || k === 'ger') return; var r = rq(k); if(r < 2) return; (by[r] = by[r] || []).push(k); });
  var zl = 5; ok(function(){ zl = Math.max.apply(null, ZREQ); }); if(!wallOk() && !hasWall()){ (by[zl] = by[zl] || []).push('__herem'); }
  var lvls = Object.keys(by).map(Number).sort(function(a, b){ return a - b; }).filter(function(r){ return r > G; });
  if(!lvls.length) return '';
  var h = '<div class="card gd-ul"><h3 class="rb">🔓 Нээгдэх барилга</h3>';
  lvls.forEach(function(r, i){
    h += '<div class="gd-ur' + (i === 0 ? ' nx' : '') + '"><b>Lv' + r + '</b><div class="gd-ub">' + by[r].map(function(k){ var s = k === '__herem' ? wallImg() : sp(k);
      return '<span>' + (s ? '<img src="' + s + '">' : '') + '<i>' + (k === '__herem' ? 'Хэрэм (бүх газар)' : nm(k)) + '</i></span>'; }).join('') + '</div></div>'; });
  return h + '</div>'; }
W.gdUnlockCard = unlockCard;
ok(function(){ var _bh = bldHTML; bldHTML = function(k){ var h = _bh.apply(this, arguments);
  if(k === 'ger') ok(function(){ var c = unlockCard(); if(!c) return; var m = h.lastIndexOf('<div class="card"><div class="row" style="gap:8px;flex-wrap:wrap"><button class="btn" onclick="startMove');
    h = m > 0 ? h.slice(0, m) + c + h.slice(m) : h + c; });
  return h; }; });

/* ---------- 4. Хэрэм: бүх газар нээгдсэний дараа ---------- */
function wallOk(){ var o = true; ok(function(){ for(var c = 0; c < ZC; c++) for(var r = 0; r < ZR; r++) if(!zoneOpen(c, r)) o = false; }); return o; }
function hasWall(){ return !!(S && S.hrm && S.hrm.lv > 0); }
function wallImg(){ var s = ''; ok(function(){ s = W.hrmThumb ? W.hrmThumb(1) : ''; }); return s; }
W.gdWallOk = wallOk;
var WTXT = 'Тосгоны бүх газар нээгдсэний дараа хэрэм барина';
ok(function(){ if(typeof bCanNew !== 'function') return; var _bn = bCanNew; W.bCanNew = bCanNew = function(k){ if(k === 'herem' && !hasWall() && !wallOk()) return false; return _bn.apply(this, arguments); }; });
ok(function(){ var _bc = bcard; bcard = function(k){ var h = _bc.apply(this, arguments);
  if(k === 'herem' && !hasWall() && !wallOk()) ok(function(){ h = h.replace('class="bcard"', 'class="bcard lock"').replace(/<div class="bs (ds|lk)">[\s\S]*?<\/div>/, '<div class="bs lk">🔒 Бүх газар нээгдэхэд</div>'); });
  return h; }; });
ok(function(){ if(!W.hrmUp) return; var _hu = W.hrmUp; W.hrmUp = function(){ if(!hasWall() && !wallOk()){ ok(function(){ say(WTXT); }); ok(function(){ sfx('err'); }); return; } return _hu.apply(this, arguments); }; });
ok(function(){ if(!W.heremHTML) return; var _hh = W.heremHTML; W.heremHTML = function(){ var h = _hh.apply(this, arguments);
  if(!hasWall() && !wallOk()) ok(function(){ var n = 0; for(var c = 0; c < ZC; c++) for(var r = 0; r < ZR; r++) if(zoneOpen(c, r)) n++;
    var i = h.indexOf('</h2>'); var note = '<div class="card" style="text-align:center;color:#ffd770">🔒 ' + WTXT + ' (' + n + '/' + (ZC*ZR) + ')</div>'; h = i > 0 ? h.slice(0, i + 5) + note + h.slice(i + 5) : note + h; });
  return h; }; });
function shigiSay(t, x){ var el = document.getElementById('gdpop'); if(el) el.remove(); el = document.createElement('div'); el.id = 'gdpop';
  el.innerHTML = '<div class="gd-box"><div class="gd-who"><img src="hf/shigi.webp?v=2"><b>Шиги Хутуг</b></div><h3>' + t + '</h3><p>' + x + '</p><button class="btn gd-ok" onclick="document.getElementById(\'gdpop\').remove()">Ойлголоо</button></div>';
  document.body.appendChild(el); }
setInterval(function(){ ok(function(){ if(!S || !S.bld || S.gdHw || hasWall() || !wallOk()) return; if(document.getElementById('gdpop') || (typeof cur !== 'undefined' && cur)) return;
  S.gdHw = 1; ok(function(){ save(); }); shigiSay('Нутаг бүхэлдээ нээгдлээ!', 'Хаан минь, тосгоны бүх газар нээгдлээ. Одоо тосгоноо тойруулан хэрэм барьж болно. Хэрэм дайралтаас хамгаалж, дээрэмд алдах нөөцийг багасгана. Барилга цэснээс хэрмээ бариарай.'); }); }, 5000);

/* ---------- 2. гэрт зай алга үед зөвлөгөө ---------- */
var hl = -1;
setInterval(function(){ ok(function(){ if(!W.hmLayout || !S || !S.bld) return; var n = W.hmLayout().homeless.length;
  if(hl >= 0 && n > hl && n > 0) ok(function(){ say('🏠 Шинэ хүн ирсэн ч гэрт зай алга. Жижиг гэрээ ахиулж эсвэл шинэ гэр барьж зай гарга'); });
  hl = n; }); }, 8000);

/* ---------- 3. Заавар: Шиги Хутугийн тайлбар ---------- */
var T = [
  {id: 'ger', img: function(){ return sp('ger'); }, t: 'Гол гэр', x: function(){ return 'Гол гэр бол нутгийн зүрх. Түүнийг ахиулах тусам шинэ барилга нээгдэнэ. Гол гэрээ ахиулахын өмнө бусад барилгаа түүнтэй ижил түвшинд хүргэ. Жижиг гэр үүнд хамаарахгүй. Аль түвшинд юу нээгдэхийг Гол гэрийн цонхноос хараарай.'; }},
  {id: 'mal', img: function(){ return sp('hashaa'); }, t: 'Мал', x: function(){ return 'Хашаанд мал өсгөнө. Мал мах, сүү, ноос өгнө. Хашааны дээр гарч ирэх бөмбөлгийг дарж хураа. Хашаагаа ахиулбал илүү олон мал багтана.'; }},
  {id: 'taria', img: function(){ return sp('tarialan'); }, t: 'Тариа', x: function(){ return 'Тариаланд тариа ургана. Цэрэг тариа иднэ, гэр ахиулахад ч тариа хэрэгтэй. Тоглоом хаалттай байхад ч ургана.'; }},
  {id: 'mod', img: function(){ return sp('modcex'); }, t: 'Мод, чулуу', x: function(){ return 'Модны цех мод бэлтгэнэ. Цех 6-р түвшинд хүрмэгц чулуу ч олборлоно. Тосгон дахь хаднууд дээр дарвал ажилчин чулуу цохиж авчирна. Цех тоглоом хаалттай байхад ч ажиллана.'; }},
  {id: 'cex', img: function(){ return sp('airag'); }, t: 'Цех', x: function(){ return 'Айраг, ааруул, тос, эсгий, буузыг цехэд захиалж хийнэ. Цехээ дараад хэмжээгээ сонгоод «Захиалах» товч дар. Дууссаны дараа «Хураах» товч дар. Тоглоом хаалттай байхад ч хийгдсээр байна.'; }},
  {id: 'esgii', img: function(){ return sp('esgii'); }, t: 'Эсгий', x: function(){ return 'Эсгийг Эсгийн талбайд ноосоор хийнэ. Эсгийн талбай гол гэр ' + rq('esgii') + '-р түвшинд нээгдэнэ. Гол гэр ' + ((W.ECO && W.ECO.esgFrom) || 6) + '-р түвшнээс эхлэн гэрээ ахиулахад эсгий хэрэгтэй болно.'; }},
  {id: 'zah', img: function(){ return sp('market'); }, t: 'Зах', x: function(){ return 'Илүү гарсан нөөцөө зах дээр зарж зоос ол. Өдөрт тодорхой хэмжээг бүтэн үнээр зарна, түүнээс илүүг хагас үнээр. Дутсан мод, чулуу, тариаг зоосоор худалдаж авч болно.'; }},
  {id: 'hun', img: function(){ return 'hf/rs/rs_e1.webp'; }, t: 'Хүн, жижиг гэр', x: function(){ return 'Хүн бүр гэрт амьдарна. Гэрт зай дуусвал шинэ хүн гэргүй үлдэнэ. Тэр үед жижиг гэрээ ахиул эсвэл шинэ гэр бариарай. Хүмүүсийг цехүүдэд Ажилчид цонхноос хуваарилна.'; }},
  {id: 'cereg', img: function(){ return 'hf/tr/tr_f3.webp'; }, t: 'Цэрэг', x: function(){ return 'Цэргийн барилгуудад цэрэг бэлтгэнэ. Цэрэг их байх тусам дайнд хүчтэй. Цэрэг мах, тариа иднэ, тиймээс хүнсээ дутаахгүй байгаарай.'; }},
  {id: 'baatar', img: function(){ return 'hf/b_jelme.webp'; }, t: 'Баатар', x: function(){ return 'Баатрууд таны төлөө тулалдана. Түвшин, зэр зэвсэг, сахиус, од нь баатрыг хүчтэй болгоно.'; }},
  {id: 'dain', img: function(){ return 'hf/stbg/1.webp'; }, t: 'Аян, дайн', x: function(){ return 'Түүхэн аянаар аймгуудыг нэг нэгээр нь ялж шагнал авна. Дэлхийн газрын зураг дээр бусад тоглогчидтой тулалдаж газар эзэлнэ.'; }},
  {id: 'klan', img: function(){ return 'hf/rs/rs_c9.webp'; }, t: 'Клан', x: function(){ return 'Бусад тоглогчидтой нэгдэж хамтдаа тулалдана. Кланы нөхөд барилгыг чинь хурдан дуусгахад тусална.'; }},
  {id: 'herem', img: function(){ return wallImg(); }, e: '🧱', t: 'Хэрэм', x: function(){ return 'Тосгоны бүх газар нээгдсэний дараа тосгоноо тойруулан хэрэм барина. Хэрэм 15 түвшинтэй: эхлээд модон хашлага, дараа нь чулуун хана, эцэст нь их хэрэм болно. Дайралтаас хамгаалж, дээрэмд алдах нөөцийг багасгана. Дайралтад эвдэрвэл засуулаарай.'; }},
  {id: 'hurd', img: function(){ return ''; }, e: '⏩', t: 'Хурдасгах', x: function(){ return 'Барилга, судалгаа, цехийг хурдасгагч, зоос эсвэл Алтаар хурдасгана. Зоосоор хурдасгах нь өдөрт хязгаартай.'; }}
];
function seen(){ S.gds = S.gds || {}; return S.gds; }
function listHTML(){ var s = seen();
  var h = '<h2>❓ Заавар</h2><div class="gd-hd"><img src="hf/shigi.webp?v=2"><div>Сайн байна уу, Хаан минь! Юуны тухай мэдмээр байна? Сэдвээ сонго.</div></div><div class="gd-gr">';
  T.forEach(function(o, i){ var im = o.img();
    h += '<button class="gd-t' + (s[o.id] ? ' ok' : '') + '" onclick="gdShow(' + i + ')"><span class="gd-ti">' + (im ? '<img src="' + im + '">' : '<em>' + (o.e || '❓') + '</em>') + '</span><b>' + o.t + '</b>' + (s[o.id] ? '<i>✓</i>' : '') + '</button>'; });
  return h + '</div>'; }
W.gdShow = function(i){ var o = T[i]; if(!o) return; ok(function(){ sfx('tap'); });
  var el = document.getElementById('gdpop'); if(el) el.remove();
  el = document.createElement('div'); el.id = 'gdpop';
  el.innerHTML = '<div class="gd-box"><div class="gd-who"><img src="hf/shigi.webp?v=2"><b>Шиги Хутуг</b></div><h3>' + o.t + '</h3><p>' + o.x() + '</p><button class="btn gd-ok" onclick="gdOk(' + i + ')">Ойлголоо</button></div>';
  document.body.appendChild(el); };
W.gdOk = function(i){ var o = T[i]; if(o){ seen()[o.id] = 1; ok(function(){ save(); }); } var el = document.getElementById('gdpop'); if(el) el.remove(); ok(function(){ sfx('tap'); }); ok(function(){ if(cur === 'gd') fillM(); }); };
ok(function(){ var _mc = modalContent; modalContent = function(k){ if(k === 'gd'){ var h = ''; ok(function(){ h = listHTML(); }); return h; } return _mc.apply(this, arguments); }; });
/* Цэсний «Заавар» = энэ цонх (хуруу, гэрлээр заадаг хуучин зааврын оронд) */
W.tutReplay = function(){ ok(function(){ openM('gd'); }); };

/* ---------- 5. эргэх үед доод цэс ---------- */
ok(function(){ var st = document.createElement('style'); st.textContent = '@media (min-width:900px) and (max-height:599px){#menu{left:0!important;right:0!important;width:auto!important;margin-left:0!important}}'; document.head.appendChild(st); });
function menuFix(){ ok(function(){ var m = document.getElementById('menu'); if(!m) return; m.style.display = 'none'; void m.offsetHeight; m.style.display = ''; }); }
addEventListener('orientationchange', function(){ [150, 500, 1000].forEach(function(t){ setTimeout(menuFix, t); }); });
var lastO = innerWidth > innerHeight; addEventListener('resize', function(){ var o = innerWidth > innerHeight; if(o !== lastO){ lastO = o; [150, 500].forEach(function(t){ setTimeout(menuFix, t); }); } });

ok(function(){ var css = document.createElement('style'); css.textContent =
  '.gd-ur{display:flex;gap:8px;align-items:center;padding:6px 4px;border-top:1px solid rgba(201,151,43,.25)}.gd-ur>b{flex:none;width:44px;text-align:center;color:#c9b58a;font-size:16px}.gd-ur.nx>b{color:#ffd770}.gd-ur.nx{background:rgba(255,215,112,.08);border-radius:8px}'
  + '.gd-ub{display:flex;flex-wrap:wrap;gap:6px}.gd-ub span{display:flex;flex-direction:column;align-items:center;width:64px}.gd-ub img{height:38px;max-width:60px;object-fit:contain}.gd-ub i{font-style:normal;font-size:11px;color:#e8d9a8;text-align:center;line-height:1.15}'
  + '.gd-hd{display:flex;gap:10px;align-items:center;margin:4px 0 10px}.gd-hd img{width:64px;height:64px;border-radius:50%;border:2px solid #c9972b;object-fit:cover}.gd-hd div{font-size:15px;color:#ffe9b0}'
  + '.gd-gr{display:grid;grid-template-columns:repeat(3,1fr);gap:8px}.gd-t{position:relative;background:#46301a;border:2px solid #6b4a24;border-radius:12px;padding:6px 2px;color:#ffe9b0;display:flex;flex-direction:column;align-items:center;gap:3px}.gd-t b{font-size:13px}.gd-t.ok{border-color:#5a9a4a}.gd-t i{position:absolute;right:5px;top:3px;color:#8fe39a;font-style:normal}'
  + '.gd-ti{height:48px;display:flex;align-items:center}.gd-ti img{max-height:48px;max-width:70px;object-fit:contain}.gd-ti em{font-style:normal;font-size:30px}'
  + '#gdpop{position:fixed;inset:0;z-index:100000;background:rgba(0,0,0,.6);display:flex;align-items:center;justify-content:center;padding:16px}'
  + '.gd-box{width:min(420px,94vw);background:#3a2714;border:3px solid #c9972b;border-radius:16px;padding:14px;color:#ffe9b0;box-shadow:0 8px 30px rgba(0,0,0,.6)}'
  + '.gd-who{display:flex;align-items:center;gap:10px}.gd-who img{width:70px;height:70px;border-radius:50%;border:2px solid #c9972b;object-fit:cover}.gd-who b{color:#ffd770;font-size:16px}'
  + '.gd-box h3{margin:10px 0 6px;color:#ffd770}.gd-box p{margin:0;font-size:16px;line-height:1.45}.gd-ok{display:block;width:100%;margin-top:14px;font-size:18px;padding:12px;border-radius:12px}';
  document.head.appendChild(css); });
})();
