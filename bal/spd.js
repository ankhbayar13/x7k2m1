/* bal/spd.js — Барилгын хурдасгах цонх (шинэ). ЗӨВХӨН /bal/ тест хуудсанд ачаална (post.js).
   Сайжирч буй барилгыг дарахад: нэр, түвшин, сайжруулалтын урамшуулал, явцын мөр + үлдсэн хугацаа,
   Хурдасгагчийн жагсаалт (тус бүр «Ашиглах»), «Бүгдийг ашиглах» (хамгийн цөөн хурдасгагчаар дуусгана),
   «Кланаас тусламж хүсэх», «Үнэгүй дуусгах» (3 минутаас бага үлдсэн бол) эсвэл Алтаар дуусгах.
   Хуучин функцууд (aliJobCut, upRush, aliHelpAsk, sh2Buy) хэвээр ашиглана.
   Унтраах: localStorage dxx_spdoff=1. */
(function(){
'use strict';
var W = window;
if(W.__spd5) return; W.__spd5 = 1;
function off(){ try{ return localStorage.getItem('dxx_spdoff') === '1'; }catch(e){ return false; } }
function ok(fn){ try{ return fn(); }catch(e){ try{ console.warn('[spd5]', e); }catch(x){} } }
function n(k){ return (S.it && S.it[k]) || 0; }
function im(k, px){ try{ return ico(k, px) || ''; }catch(e){ return ''; } }
function T(s){ s = Math.max(0, Math.ceil(s)); var h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60), c = s % 60; return (h ? h + ':' + (m < 10 ? '0' : '') : '') + m + ':' + (c < 10 ? '0' : '') + c; }
var IT = SPI.keys('b').reverse().map(function(k){ return {k: k, s: SPI.sec(k), n: 'Барилга ' + SPI.tag(k), t: SPI.tag(k)}; });
var FREE = 180;   /* rushC: 3 минутаас бага бол үнэгүй */
function job(k){ var u = S.upg && S.upg[k]; return (u && u.need > u.p) ? u : null; }
function rem(k){ var u = job(k); return u ? u.need - u.p : 0; }
function cost(u){ try{ return rushC(u); }catch(e){ return (u.need - u.p) <= FREE ? 0 : Math.ceil((u.need - u.p) / 300); } }
function inClan(){ try{ return S.clan != null && S.clan >= 0 && ckOn(); }catch(e){ return false; } }
function asked(k){ try{ var a = aliMe(); return !!(a.rq && a.rq.jk === 'b:' + k); }catch(e){ return false; } }

/* хамгийн цөөн хурдасгагчаар дуусгах төлөвлөгөө (үнэгүй хэсгийг үлдээнэ): SPI.plan */
function plan(k){ return SPI.plan('b', rem(k), FREE); }

function panel(k){ var u = job(k); if(!u) return '';
  var d = BUILD[k], L = S.bld[k] || 0, r = u.need - u.p, pc = Math.max(0, Math.min(100, Math.round(u.p / u.need * 100))), c = cost(u), eff = '';
  ok(function(){ eff = upEff(k); });
  var h = '<div class="spd5" data-k="' + k + '">'
    + '<div class="spd5-hd"><b>' + d.n + '</b><span>Түв. ' + L + ' → ' + (L + 1) + '</span></div>'
    + '<div class="spd5-bx"><div class="spd5-t">Сайжруулалтын урамшуулал</div><div class="spd5-in">' + (eff || '<div class="sm">' + (d.desc || '') + '</div>')
    + '<div class="spd5-pr"><div class="spd5-bar" data-k="' + k + '" style="width:' + pc + '%"></div><span>Түв. ' + (L + 1) + ' хүртэл сайжруулж байна</span><b>⏳ <span class="spd5-tm" data-k="' + k + '">' + T(r) + '</span></b></div></div></div>';
  var rows = IT.filter(function(x){ return n(x.k) > 0; }), p = plan(k), pn = p.n;
  h += '<div class="spd5-bx"><div class="spd5-t">Хурдасгагч</div>';
  if(rows.length){
    h += '<div class="spd5-r"><span class="spd5-ic">' + SPI.img('b', '', 40) + '</span><div><b>Нэг дор хурдасгах</b><div class="sm">' + (pn ? p.txt + (p.left > 0 ? ' · ' + T(p.left) + ' үлдэнэ' : ' · дуусна') : 'Үлдсэн хугацаа хэт бага') + '</div></div><button class="sh2-ub" ' + (pn ? '' : 'disabled') + ' onclick="spd5All(\'' + k + '\')">Ашиглах</button></div>';
    rows.forEach(function(x){ h += '<div class="spd5-r"><span class="spd5-ic">' + SPI.ico(x.k, 40) + '</span><div><b>' + x.n + '</b><div class="sm">×' + n(x.k) + '</div></div><button class="sh2-ub" onclick="spd5Use(\'' + k + '\',\'' + x.k + '\')">Ашиглах</button></div>'; });
  } else h += '<div class="spd5-r"><div><b>Барилгын хурдасгагч алга</b><div class="sm">Дэлгүүрээс авч болно.</div></div><button class="sh2-ub" onclick="sh2Buy(\'b1\')">1ц авах</button></div>';
  h += '</div><div class="spd5-ft">';
  if(inClan()) h += '<button class="sh2-ub spd5-cl" ' + (asked(k) ? 'disabled' : '') + ' onclick="spd5Help(\'' + k + '\')">🤝 ' + (asked(k) ? 'Тусламж хүссэн' : 'Кланаас тусламж хүсэх') + '</button>';
  h += '<button class="sh2-ub spd5-go" onclick="upRush(\'' + k + '\')">' + (c ? im('ui_gem', 18) + ' ' + c + ' Алт · дуусгах' : 'Үнэгүй дуусгах') + '</button></div></div>';
  return h; }

W.spd5Panel = function(k){ var p = ''; ok(function(){ p = panel(k); }); return p; };
W.spd5Use = function(k, it){ var x = IT.find(function(y){ return y.k === it; }); if(!x || n(it) < 1 || !job(k)) return;
  S.it[it]--; if(!aliJobCut('b:' + k, x.s)){ S.it[it]++; return; }
  try{ sfx('lvl'); }catch(e){} try{ say(x.n + ' ашиглалаа'); }catch(e){} try{ save(); }catch(e){} try{ refresh(); }catch(e){} };
W.spd5All = function(k){ if(!job(k)) return; var p = plan(k), used = 0;
  IT.forEach(function(x){ var it = x.k, s = x.s; for(var i = 0; i < p.use[it] && n(it) > 0 && job(k); i++){ S.it[it]--; aliJobCut('b:' + k, s); used++; } });
  if(!used) return; try{ sfx('lvl'); }catch(e){} try{ say(used + ' хурдасгагч ашиглалаа' + (job(k) ? ' · ' + T(rem(k)) + ' үлдлээ' : '')); }catch(e){} try{ save(); }catch(e){} try{ refresh(); }catch(e){} };
W.spd5Help = function(k){ if(!job(k) || asked(k)) return; try{ if(rem(k) <= 60){ say('Хугацаа бага үлдсэн'); return; } }catch(e){}
  ok(function(){ var r = aliHelpAsk('b:' + k); if(r && r.then) r.then(function(){ try{ fillM(); }catch(e){} }); }); };

/* барилгын цонх: сайжирч байвал шинэ самбар дээр, хуучин сайжруулалтын карт нуугдана */
var _bh = bldHTML;
bldHTML = function(k){ if(off() || !job(k)) return _bh.apply(this, arguments);
  var h = _bh.apply(this, arguments), p = ''; ok(function(){ p = panel(k); }); if(!p) return h;
  return ok(function(){ var t = document.createElement('template'); t.innerHTML = h;
    t.content.querySelectorAll('.upb[data-k="' + k + '"]').forEach(function(b){ var c = b.closest('.card'), h3 = c && c.querySelector('h3'); if(c && h3 && h3.textContent.indexOf('→') >= 0 && c.querySelectorAll('button').length <= 2) c.remove(); });
    var d = document.createElement('div'); d.appendChild(t.content.cloneNode(true)); return p + d.innerHTML; }) || (p + h); };

/* явцын мөр, хугацааг секунд тутам шинэчилнэ */
setInterval(function(){ ok(function(){
  document.querySelectorAll('.spd5-tm').forEach(function(e){ var u = job(e.dataset.k); if(u) e.textContent = T(u.need - u.p); });
  document.querySelectorAll('.spd5-bar').forEach(function(e){ var u = job(e.dataset.k); if(u) e.style.width = Math.round(u.p / u.need * 100) + '%'; });
  document.querySelectorAll('.spd5-go').forEach(function(b){ var k = b.closest('.spd5') && b.closest('.spd5').dataset.k, u = job(k); if(!u) return; var c = cost(u), l = c ? im('ui_gem', 18) + ' ' + c + ' Алт · дуусгах' : 'Үнэгүй дуусгах'; if(b.dataset.l !== l){ b.dataset.l = l; b.innerHTML = l; } });
}); }, 1000);

ok(function(){ var st = document.createElement('style'); st.id = 'spd5css';
  st.textContent = '.spd5{margin:0 0 10px;color:#3a2208}.spd5-hd{display:flex;align-items:baseline;gap:8px;background:#5a3a1c;color:#ffe9b0;border-radius:10px 10px 0 0;padding:8px 12px}.spd5-hd b{font-size:18px}.spd5-hd span{opacity:.8;font-size:13px}'
    + '.spd5-bx{background:#f3e6c8;border-radius:10px;margin-top:8px;overflow:hidden}.spd5-t{background:#7a6a55;color:#fff4dc;font:bold 14px sans-serif;padding:6px 12px}.spd5-in{padding:8px 12px}.spd5-in .sm{color:#4a3418}'
    + '.spd5-pr{position:relative;display:flex;justify-content:space-between;align-items:center;gap:8px;margin-top:8px;background:#5a4a38;border-radius:14px;padding:7px 12px;color:#fff4dc;font-size:13px;overflow:hidden}.spd5-pr>*{position:relative}.spd5-bar{position:absolute!important;left:0;top:0;bottom:0;background:linear-gradient(#8a6a3a,#6a4e2a);transition:width .5s}'
    + '.spd5-r{display:flex;align-items:center;gap:10px;padding:8px 10px;border-top:1px solid #d9c7a0}.spd5-r>div{flex:1;min-width:0}.spd5-r b{font-size:14px;color:#3a2208}.spd5-r .sm{color:#6a5030}.spd5-r .sh2-ub{flex:none;width:auto;min-width:96px}'
    + '.spd5-ic{position:relative;flex:none;width:40px;text-align:center}'
    + '.spd5-ft{display:flex;gap:8px;margin-top:10px}.spd5-ft .sh2-ub{flex:1}.spd5-go{}'
    /* бараан, алтан загвар */
    + '#upw5 .spd5,#mbody .spd5{color:#fff1cf}.spd5 .spd5-bx{background:#1c0f08;border:1px solid #8a6a3a}.spd5 .spd5-t{background:#3f2110;color:#ffdf9a;font:800 16px Inter,sans-serif;padding:8px 13px}.spd5 .spd5-in .sm,.spd5 .spd5-r .sm{color:#e6d3a6!important;opacity:1!important;font:700 14px/1.3 Inter,sans-serif}.spd5 .spd5-r{border-top:1px solid #c99a4a40;padding:9px 12px}.spd5 .spd5-r b{color:#fff1cf!important;font:800 15px/1.25 Inter,sans-serif}.spd5 .spd5-pr{background:#0a0502;box-shadow:inset 0 0 0 1.5px #c99a4a;color:#fff;font:800 14px Inter,sans-serif}.spd5 .spd5-bar{background:linear-gradient(#d99a24,#8a5510)!important}.spd5 .spd5-ic{width:46px}'
    + '.spd5 .sh2-ub{height:46px!important;min-width:104px;padding:0 12px 1px!important;border:0!important;border-radius:0!important;box-shadow:none!important;background:url(hf/hb/btn.webp?v=1) center/100% 100% no-repeat!important;color:#2e1704!important;font:900 14.5px/1.1 Inter,sans-serif!important;text-shadow:0 1px 0 #ffe9a888!important}.spd5 .sh2-ub:disabled{filter:grayscale(.8);opacity:.7}.spd5 .spd5-ft .sh2-ub{height:56px!important}.spd5 .spd5-cl{background-image:url(hf/hb/btx.webp?v=1)!important;color:#fff1cf!important;text-shadow:0 1px 2px #000!important}';
  document.head.appendChild(st); });
try{ if(typeof cur !== 'undefined' && cur && String(cur).indexOf('bld:') === 0) fillM(); }catch(e){}
})();
