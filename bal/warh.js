/* Дайн цонх: дэлгэц дүүрэн, баатрын цонхтой нэг загвар (hf/hb/). Зөвхөн дэлгэц.
   Товч, үнэ, явцыг хуучин цонхны (modalContent('dain')) агуулгаас шууд авч, хуучин функцүүдийг дуудна. Зөвхөн дайны төрлүүд: Түүхэн аян, Дэлхийн дайн, 3v3, Клан дайн, Усан флот. Танигдаагүй карт байвал доор нь хэвээр гаргана.
   Унтраах: localStorage dxx_warhoff=1 */
(function(){
  if(typeof fillM !== 'function') return;
  try{ if(localStorage.getItem('dxx_warhoff') === '1') return; }catch(e){}
  var on = false, last = '', u = function(n){ return 'url(hf/hb/' + n + '.webp?v=1)'; }, G = 'Georgia,"Times New Roman",serif', I = 'Inter,system-ui,sans-serif';
  var F = function(w, fill){ return 'content:"";position:absolute;inset:0;border-style:solid;border-width:' + w + 'px;border-image:' + u(fill ? 'pan' : 'frm') + ' 84 ' + (fill ? 'fill' : '') + '/' + w + 'px/0 stretch;pointer-events:none;'; };
  var st = document.createElement('style'); st.id = 'warhcss'; st.textContent = [
  '#hbio.wrh{padding:0!important;display:block!important;background:#0f0804!important;color:#f3e6c8;font:14px/1.35 ' + I + ';overflow:hidden}.wrh *{box-sizing:border-box}',
  '.wrh .w{position:relative;height:100%;max-width:480px;margin:0 auto;display:flex;flex-direction:column;padding-top:env(safe-area-inset-top,0px);background:linear-gradient(#0a0503a6,#0a050326 120px,#0a050380),url(rts/bg_war.webp?v=1) center top/cover no-repeat}',
  '.wrh .hd{position:relative;flex:none;height:76px}.wrh .hd .tl{position:absolute;left:36px;top:9px;width:224px;height:56px;padding:0 0 3px 46px;display:flex;align-items:center;font:700 26px/1 ' + G + ';color:#f8d58a;text-shadow:0 2px 2px #000;background:' + u('ttl') + ' center/100% 100% no-repeat}.wrh .hd .bk{position:absolute;left:10px;top:6px;width:62px;height:62px;padding:0;border:0;background:' + u('back') + ' center/100% 100% no-repeat;filter:drop-shadow(0 3px 5px #000b);cursor:pointer}.wrh .hd .pw{position:absolute;right:12px;top:22px;font:900 19px/30px ' + I + ';color:#ffe08a;text-shadow:0 2px 2px #000,0 0 8px #000}',
  '.wrh .bd{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;-webkit-overflow-scrolling:touch;padding:4px 10px calc(16px + env(safe-area-inset-bottom,0px))}.wrh .bd::-webkit-scrollbar{display:none}',
  '.wrh .b{border:0;border-radius:0;height:48px;padding:0 20px 1px;background:' + u('btn') + ' center/100% 100% no-repeat;color:#2e1704;font:800 15px/1.1 ' + I + ';text-shadow:0 1px 0 #ffe9a888;cursor:pointer;white-space:nowrap}.wrh .b:active,.wrh .wmd:active{transform:scale(.97)}.wrh .b.k,.wrh .b:disabled{background-image:' + u('btx') + ';color:#f1e4c6;text-shadow:0 1px 2px #000}.wrh .b img{height:20px!important;width:auto!important;vertical-align:-4px!important}.wrh .b div,.wrh .b span{font-size:12px!important;line-height:1.3!important}',
  '.wrh .wcm{position:relative;z-index:0;padding:0 18px 16px;margin-bottom:9px;height:226px;display:flex;flex-direction:column;justify-content:flex-end;filter:drop-shadow(0 3px 6px #000a)}.wrh .wcm::before{content:"";position:absolute;inset:3px;z-index:-1;border-radius:8px;background:linear-gradient(#0000 25%,#0c0603d9 72%,#0c0603f2),url(web/i/war.webp) 30% 30%/auto 118% no-repeat}.wrh .wcm::after{' + F(26) + '}.wrh .wcm h2{margin:0;padding:0;border:0;background:none;text-align:left;font:700 27px/1.1 ' + G + ';color:#ffdf9a;text-shadow:0 2px 3px #000,0 0 10px #000}.wrh .wcm h2::before,.wrh .wcm h2::after,.wrh .wpn h3::before,.wrh .wpn h3::after{display:none}.wrh .wnx{margin:3px 0 7px;font-weight:600;color:#fff1cf;text-shadow:0 1px 2px #000}.wrh .wnx b{color:#ffd770}',
  '.wrh .g{position:relative;height:18px;border-radius:9px;background:#0a0503;box-shadow:0 0 0 1.5px #c99a4a;overflow:hidden}.wrh .g i{display:block;height:100%;background:linear-gradient(#ffe27a,#d98f1c)}.wrh .g span{position:absolute;inset:0;text-align:center;font:800 12px/18px ' + I + ';color:#fff;text-shadow:0 1px 2px #000,0 0 3px #000}.wrh .wtw{position:relative;z-index:1;display:grid;grid-template-columns:1.25fr 1fr;gap:6px;margin-top:11px}.wrh .wtw .b{padding:0 8px 1px}',
  '.wrh .wbn{position:relative;z-index:0;height:136px;margin-bottom:9px;padding:0 16px 15px 20px;display:flex;align-items:flex-end;gap:10px;cursor:pointer;filter:drop-shadow(0 3px 6px #000a)}.wrh .wbn:active{transform:scale(.985)}.wrh .wbn::before{content:"";position:absolute;inset:3px;z-index:-1;border-radius:8px;background:linear-gradient(#0000 25%,#0c0603b8 72%,#0c0603e6),var(--p) center/cover no-repeat}.wrh .wbn::after{' + F(22) + '}.wrh .wbn .tx{flex:1;min-width:0}.wrh .wbn h2{margin:0;padding:0;border:0;background:none;text-align:left;font:700 24px/1.1 ' + G + ';color:#ffdf9a;text-shadow:0 2px 3px #000,0 0 10px #000}.wrh .wbn h2::before,.wrh .wbn h2::after{display:none}.wrh .wbn .wnx{margin:3px 0 0}.wrh .wbn .b{position:relative;z-index:1;flex:none;height:42px;min-width:104px}.wrh .wbn.lk0::before{filter:grayscale(.8) brightness(.6)}.wrh .wrk{display:inline-flex;align-items:center;gap:5px;font-weight:800}',
  '.wrh .wpn{position:relative;z-index:0;padding:18px 20px 17px;margin-bottom:9px;filter:drop-shadow(0 3px 6px #000a)}.wrh .wpn::before{' + F(24, 1) + 'z-index:-1}.wrh .wpn h3{display:flex;justify-content:space-between;align-items:baseline;margin:0 0 9px;padding:0 0 7px;border:0;border-bottom:1px solid #c99a4a66;border-image:none;background:none;text-align:left;font:700 19px/1.2 ' + G + ';color:#f8d58a;text-shadow:0 2px 2px #000}.wrh .wpn h3 small{font:800 13px ' + I + ';color:#fff1cf}.wrh .sm{font-size:12.5px;line-height:1.4;color:#d9c6a0}',
  '.wrh .emj{height:1.2em;vertical-align:-.2em}.wrh .old .card{margin:0}.wrh .old .btn{border:0!important;border-image:none!important;background:' + u('btn') + ' center/100% 100%!important;color:#2e1704!important;height:44px;padding:0 18px!important;font:800 14px ' + I + '!important}'
  ].join('\n'); document.head.appendChild(st);

  var bt = function(b, t, c){ return '<button class="b' + (c ? ' ' + c : '') + '"' + (b.disabled ? ' disabled' : '') + ' onclick="' + (b.getAttribute('onclick') || '').replace(/&/g, '&amp;').replace(/"/g, '&quot;') + '">' + t + '</button>'; };
  var att = function(b){ return (b.getAttribute('onclick') || '').replace(/&/g, '&amp;').replace(/"/g, '&quot;'); };
  function build(){ var t = document.createElement('template'); t.innerHTML = modalContent('dain'); var C = [].slice.call(t.content.querySelectorAll('.card')), out = {}, rest = [], hs = function(c){ var h = c.querySelector('h3'); return h ? h.textContent.trim() : ''; };
    C.forEach(function(c){ var h = hs(c); if(c.parentElement && c.parentElement.closest && c.parentElement.closest('.card')) return;
      if(/Түүхэн аян/.test(h) && !out.cm) out.cm = c; else if(c.querySelector('[onclick*="tarena"]')) out.md = c; else if(/хуаран/i.test(h)) out.up = c; else if(/^Цэрэг/.test(h)) out.tr = c; else if(/^Миний хүч/.test(h)) out.pw = c; else if(/^Миний баг/.test(h)) out.tm = c; else rest.push(c); });
    if(!out.cm || !out.md || !out.up) return null;
    var h = '', B, m;
    /* аян */
    B = out.cm.querySelectorAll('.btn'); m = out.cm.textContent.match(/(\d+)\s*\/\s*(\d+)/); var nx = out.cm.querySelectorAll('.sm b'), nt = nx.length > 1 ? nx[nx.length - 1].textContent : '';
    h += '<div class="wcm"><h2>Түүхэн аян</h2><div class="wnx">' + (nt ? 'Дараагийнх: <b>' + nt + '</b>' : 'Бүх тулаан дууссан') + '</div>' + (m ? '<div class="g"><i style="width:' + Math.min(100, m[1] / Math.max(1, m[2]) * 100) + '%"></i><span>' + m[1] + ' / ' + m[2] + ' тулаан</span></div>' : '') + '<div class="wtw">' + [].map.call(B, function(b, i){ return bt(b, i ? 'Газрын зураг' : 'Аянд орох', i ? 'k' : ''); }).join('') + '</div></div>';
    /* бусад дайн: бүгд аян шиг том зурагтай. Цэрэг, хуаран, баг энд гарахгүй (барилга, Баатар цонхонд байгаа) */
    var by = {}; [].forEach.call(out.md.querySelectorAll('.btn'), function(b){ var t = b.textContent; by[/рена/.test(t) ? 'ar' : /лан/.test(t) ? 'cl' : 'wm'] = att(b); });
    var rk = ''; try{ var R = RK.of(RK.my()); rk = '<span class="wrk">' + RK.badge(RK.my(), 22) + R.lab + '</span>'; }catch(e){}
    var sea = 0; try{ sea = yardInfo().lv > 0 || chOpen(22) ? 1 : 0; }catch(e){}
    [['wm', 'Дэлхийн дайн', 'Улс орнуудыг эзэл'], ['ar', '3v3 арена', rk || 'Гурван баатраараа тулалд'], ['cl', 'Клан дайн', 'Кланаараа нэгдэж тулалд'], ['se', 'Усан флотын дайн', sea ? 'Флотоо удирдаж тулалд' : '🔒 Түүхэн аяны 22-р бүлгийн дараа']].forEach(function(x){
      var js = x[0] === 'se' ? (sea ? 'closeM();yardCard()' : "say('Түүхэн аяны 22-р бүлгийг ялсны дараа нээгдэнэ')") : by[x[0]]; if(!js) return;
      h += '<div class="wbn' + (x[0] === 'se' && !sea ? ' lk0' : '') + '" style="--p:url(hf/hb/w_' + x[0] + '.webp?v=1)" onclick="' + js + '"><div class="tx"><h2>' + x[1] + '</h2><div class="wnx">' + x[2] + '</div></div><button class="b' + (x[0] === 'se' && !sea ? ' k' : '') + '">' + (x[0] === 'se' && !sea ? 'Түгжээтэй' : 'Орох') + '</button></div>'; });
    rest.forEach(function(c){ h += '<div class="wpn old">' + c.innerHTML + '</div>'; });
    return h; }

  function draw(){ var o = document.getElementById('hbio'), b = build(); if(!b) return false;
    if(o && !o.classList.contains('wrh')){ o.remove(); o = null; }
    var html = '<div class="w"><div class="hd"><span class="tl">Дайн</span><button class="bk" onclick="closeM()" aria-label="Буцах"></button><span class="pw">⚔ ' + f(totalPower()) + '</span></div><div class="bd">' + b + '</div></div>';
    if(o && last === html) return true;
    var sc = o ? o.querySelector('.bd').scrollTop : 0; if(!o){ o = document.createElement('div'); o.id = 'hbio'; o.className = 'wrh'; document.body.appendChild(o); }
    o.innerHTML = html; o.querySelector('.bd').scrollTop = sc; last = html; on = true; var mb = document.getElementById('mbody'); if(mb) mb.innerHTML = ''; return true; }
  function hide(){ if(!on) return; on = false; last = ''; var o = document.querySelector('#hbio.wrh'); if(o) o.remove(); }
  var _f = fillM; fillM = function(){ if(cur === 'dain' && !(window.GATE && document.getElementById('gate'))){ try{ if(draw()) return; }catch(e){ console.error(e); } } hide(); return _f.apply(this, arguments); };
  var _c = closeM; closeM = function(){ hide(); return _c.apply(this, arguments); };
  var _o = openM; openM = function(k){ if(on && k !== 'dain') closeM(); return _o.apply(this, arguments); };
})();
