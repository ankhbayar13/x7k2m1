/* VIP самбар: Багц (Хааны шагнал, тэтгэмж), Шагнал (20 шат), 7 хоног, Зэрэг нэг дор, дэлгэц дүүрэн.
   Зөвхөн дэлгэц — шагнал, үнэ, тооцоог хуучин функцүүд (logClaim, passClaim, rkGift, vipClaim, buyReal) хийнэ. Зураг: hf/vh/ */
(function(){
  if(typeof S === 'undefined' && typeof openM !== 'function') return;
  var P = 'hf/vh/', V = '?v=2', TAB = 0, INFO = 0;
  var u = function(n){ return 'url(' + P + n + '.webp' + V + ')'; };
  var st = document.createElement('style'); st.id = 'vhcss';
  st.textContent = [
  '#rcol button[onclick="daily()"]{display:none!important}',
  '#pcard #vipbtn{position:relative;overflow:visible!important}#pcard #vipbtn.dot::after{content:"";position:absolute;right:-4px;top:-4px;width:12px;height:12px;box-sizing:border-box;border-radius:50%;background:#ff3b30;border:2px solid #fff;pointer-events:none;z-index:2}',
  '#hbio.vh{padding:0!important;display:block!important;background:#030a26!important;color:#f6e7c0;font-family:Inter,Arial,sans-serif;font-size:15px;line-height:1.3;overflow:hidden}',
  '.vh *{box-sizing:border-box}.vh .wr{position:relative;height:100%;max-width:470px;margin:0 auto;display:flex;flex-direction:column;padding-top:env(safe-area-inset-top,0px);background:linear-gradient(#0000 95px,#030a2699 190px,#030a2600 260px),' + u('bg') + ' center calc(env(safe-area-inset-top,0px) - 46px)/auto 640px no-repeat #030a26}',
  '.vh .top{position:relative;flex:none;height:108px}.vh .top .v{position:absolute;left:8px;top:8px;height:52px}.vh .lv{position:absolute;left:4px;top:61px;width:114px;text-align:center;white-space:nowrap;font-size:12.5px;line-height:1.22;color:#dfe9ff;text-shadow:0 1px 3px #000,0 0 5px #000}.vh .lv b{color:#ffd770}',
  '.vh .x{position:absolute;right:10px;top:12px;width:44px;height:44px;padding:0;border-radius:50%;border:2px solid #f0c75e;background:linear-gradient(#b3271c,#6e1510);color:#fff;font:900 18px/38px Arial;text-align:center;cursor:pointer}',
  '.vh .tb{flex:none;display:grid;grid-template-columns:repeat(4,1fr);gap:4px;padding:0 6px}.vh .tb div{position:relative;height:56px;padding:16px 0 0;display:flex;align-items:center;justify-content:center;font-weight:900;font-size:13.5px;white-space:nowrap;color:#e8d3a0;text-shadow:0 1px 2px #000;cursor:pointer;background:' + u('t_off') + ' center bottom/100% 45px no-repeat}.vh .tb .on{color:#fff;background:' + u('t_on') + ' center bottom/100% 55px no-repeat}.vh .tb em{position:absolute;right:4px;top:12px;width:12px;height:12px;border-radius:50%;background:#ff3b30;border:2px solid #fff}',
  '.vh .bd{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;-webkit-overflow-scrolling:touch;padding:8px 12px 10px}.vh .bd::-webkit-scrollbar{display:none}',
  '.vh .ft{flex:none;padding:4px 10px calc(14px + env(safe-area-inset-bottom,0px));text-align:center}',
  '.vh .buy{display:block;width:318px;max-width:100%;height:74px;margin:0 auto;border:0;border-radius:0;padding:4px 0 0;background:' + u('b_gold') + ' center/100% 100%;font:900 17px Inter,Arial;color:#2a1500;text-shadow:0 1px 0 #ffe9a0;cursor:pointer}.vh .buy:active,.vh .p:active{transform:scale(.97)}',
  '.vh .buy.r{background-image:' + u('b_red') + ';color:#fff;text-shadow:0 1px 2px #000}.vh .buy:disabled{background-image:' + u('b_grey') + ';color:#e6e2d8;text-shadow:0 1px 2px #000}',
  '.vh .two{display:grid;grid-template-columns:1fr 1fr;gap:4px;padding:6px 0 10px}.vh .two .buy{width:100%;height:46px;font-size:13.5px;padding:2px 0 0}',
  '.vh .cd{position:relative;z-index:0}.vh .cd::before{content:"";position:absolute;inset:0;z-index:-1;border-style:solid;border-width:32px 44px;border-image:' + u('p_blue') + ' 104 142 fill/32px 44px stretch}',
  '.vh .hero{position:relative;height:226px;background:' + u('hero') + ' center/100% 100%;border-radius:6px;box-shadow:0 0 0 1px #c9a24a}.vh .hero .in{position:absolute;left:28px;top:30px;width:172px}.vh .hero h2{margin:0;padding:0;border:0;background:none;text-align:left;font:900 27px/1.08 Inter,Arial;letter-spacing:0;color:#ffd770;text-shadow:0 2px 0 #4a2a05,0 0 10px #000}.vh .hero h2::before,.vh .hero h2::after{display:none}.vh .hero p{margin:8px 0 0;font-size:14px;line-height:1.35;color:#e8eefc;text-shadow:0 1px 3px #000}.vh .hero .pr{display:inline-block;margin:10px 0 0 -8px;padding:9px 32px 11px;font-weight:900;font-size:18px;color:#fff;text-shadow:0 1px 2px #000;background:' + u('b_red') + ' center/100% 100%;white-space:nowrap}.vh .hero .pr.g{background-image:' + u('b_green') + ';font-size:14px;padding:11px 28px 12px}',
  '.vh .bn{margin-top:6px;padding:12px 26px}.vh .bn>div{display:flex;align-items:center;gap:12px;min-height:50px;border-top:1px solid #ffffff18}.vh .bn>div:first-child{border:0}.vh .bn .i{flex:none;width:46px;height:42px;display:flex;align-items:center;justify-content:center;font-size:28px}.vh .bn .i img{max-width:46px;max-height:42px}.vh .bn b{display:block;font-size:14.5px;color:#ffe9b0}.vh .bn small{font-size:12.5px;color:#b9c6e2}',
  '.vh .m2{margin-top:6px;padding:12px 24px;display:flex;align-items:center;gap:12px;min-height:76px}.vh .m2.v::before{border-image-source:' + u('p_vio') + '}.vh .m2 .e{flex:none;width:46px;display:flex;justify-content:center;font-size:32px}.vh .m2 .e img{max-width:50px;max-height:50px}.vh .m2 .t{flex:1;min-width:0}.vh .m2 b{font-size:15px;color:#fff}.vh .m2 small{display:block;font-size:12.5px;color:#dbe2f5;line-height:1.35}',
  '.vh .p{flex:none;border:0;border-radius:0;min-width:82px;height:42px;padding:2px 18px 0;background:' + u('b_gold') + ' center/100% 100%;color:#2a1500;font:900 13px Inter,Arial;text-shadow:0 1px 0 #ffe9a0;cursor:pointer;white-space:nowrap}.vh .p.g{background-image:' + u('b_green') + ';color:#fff;text-shadow:0 1px 2px #000}.vh .p:disabled{background-image:' + u('b_grey') + ';color:#eee;text-shadow:0 1px 2px #000}',
  '.vh .br{flex:1;height:20px;border-radius:10px;background:#050b18;border:1.5px solid #c9a24a;overflow:hidden;position:relative}.vh .br i{display:block;height:100%;background:linear-gradient(#ffe27a,#e8a820)}.vh .br span{position:absolute;inset:0;text-align:center;font:800 12px/17px Inter,Arial;color:#fff;text-shadow:0 1px 2px #000,0 0 3px #000}',
  '.vh .pg{padding:19px 24px;display:flex;align-items:center;gap:9px;white-space:nowrap;font-size:13px}.vh .pg b{font-size:15px}',
  '.vh .hd,.vh .rw{display:grid;grid-template-columns:1fr 58px 1fr;align-items:center}.vh .hd{text-align:center;font-weight:900;font-size:14px;margin:5px 0 7px}.vh .hd b:last-child{color:#ffd770}',
  '.vh .ls{position:relative}.vh .ls::before,.vh .ls::after{content:"";position:absolute;left:50%;top:32px;width:8px;margin-left:-4px;background:' + u('rope') + ' center top/8px 120px repeat-y}.vh .ls::before{bottom:40px;filter:grayscale(1) brightness(.45)}.vh .ls::after{height:var(--h)}',
  '.vh .rw{height:64px;margin-bottom:9px;position:relative;z-index:1}.vh .no{justify-self:center;width:44px;height:44px;font:900 16px/44px Inter,Arial;text-align:center;color:#c8d6f3;background:' + u('n_lock') + ' center/100% 100%}.vh .no.k{background-image:' + u('n_done') + ';color:#2e1800}.vh .no.n{width:72px;height:72px;margin:-14px;line-height:72px;background-image:' + u('n_now') + ';color:#2e1800}',
  '.vh .cl{position:relative;z-index:0;height:64px;display:flex;align-items:center;justify-content:center;text-align:center;font-weight:800;font-size:13px;line-height:1.2;padding:4px 14px}.vh .cl::before{content:"";position:absolute;inset:0;z-index:-1;background:' + u('c_free') + ' center/100% 100%}.vh .cl.g{padding:4px 26px 4px 16px}.vh .cl.g::before{inset:-7px -3px;background-image:' + u('c_khan') + '}.vh .cl.o{opacity:.5}.vh .cl.c{cursor:pointer}.vh .cl.c::before{filter:drop-shadow(0 0 5px #ffd24a) brightness(1.35)}.vh .cl .z{position:absolute;right:17px;top:11px;font-size:13px;line-height:1}.vh .cl .z.y{color:#8fe36a;font-weight:900;font-size:17px}',
  '.vh .it{display:flex;flex-wrap:wrap;justify-content:center;align-items:center;gap:1px 7px}.vh .it>span{display:inline-flex;align-items:center;gap:3px;white-space:nowrap}.vh .it small{font-size:11px;white-space:nowrap}',
  '.vh .tt{text-align:center;font-weight:900;font-size:17px;color:#ffd770;text-shadow:0 1px 3px #000;padding-top:4px}.vh .nt{text-align:center;font-size:13px;color:#b9c6e2;margin-top:6px}',
  '.vh .dy{display:grid;grid-template-columns:repeat(3,1fr);gap:6px 8px;margin-top:4px}.vh .d{position:relative;height:166px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:8px;font-weight:900;font-size:16px;background:' + u('d_next') + ' center/100% 100%}.vh .d>b{font-size:13px;color:#b9c6e2}.vh .d:not(.w) .it{flex-direction:column;gap:5px}.vh .d.o{background-image:' + u('d_done') + ';padding-bottom:22px}.vh .d.o>*{opacity:.55}.vh .d.o::after{content:"✓";position:absolute;bottom:20px;color:#8fe36a;font-size:26px;line-height:1}',
  '.vh .d.n{background:none;z-index:1;color:#2e1800;cursor:pointer}.vh .d.n::before{content:"";position:absolute;inset:-13px -5px;z-index:-1;background:' + u('d_now') + ' center/100% 100%}.vh .d.n>b{color:#2e1800;font-size:14px}.vh .d.w{grid-column:1/-1;height:160px;background-image:' + u('d_7') + ';text-shadow:0 1px 3px #000,0 0 6px #000;color:#fff}.vh .d.w>b{font-size:16px;color:#ffd770}.vh .d.w.n::before{display:none}.vh .d.w.n{background:' + u('d_7') + ' center/100% 100%;filter:drop-shadow(0 0 7px #ffd24a)}.vh .d.w small{font-size:13px}',
  '.vh .rk{padding:34px 34px 20px 28px;display:flex;align-items:center;gap:10px;background:' + u('p_red') + ' center/100% 100%;min-height:148px}.vh .rk .g{flex:none;width:92px;height:92px}.vh .rk .g img{display:block;height:92px!important;width:92px!important}.vh .rk .t{flex:1;min-width:0}.vh .rk h3{margin:0 0 6px;padding:0;border:0;background:none;text-align:left;font:900 18px/1.15 Inter,Arial;color:#ffd770}.vh .rk small{display:block;margin-top:5px;font-size:12.5px;color:#e6d3c5}',
  '.vh .ar{display:flex;align-items:center;gap:6px;margin:4px 0}.vh .ar i{flex:none;width:44px;height:44px;font:900 22px/40px Arial;color:#3b2200;text-align:center;background:' + u('n_done') + ' center/100% 100%;cursor:pointer}.vh .ar i.off{opacity:.35;pointer-events:none}.vh .ar b{flex:1;height:46px;line-height:44px;text-align:center;font-size:15px;color:#fff3cf;text-shadow:0 1px 2px #000;background:' + u('b_red') + ' center/100% 100%}',
  '.vh .vpk{padding:12px 28px}.vh .vpk>div{display:flex;justify-content:space-between;align-items:center;gap:8px;min-height:33px;border-top:1px solid #ffffff18;font-size:14px}.vh .vpk>div:first-child{border:0}.vh .vpk b{color:#9fe08a;text-align:right;white-space:nowrap}',
  '@media (max-height:560px){#hbio.vh{overflow-y:auto}.vh .wr{height:auto;min-height:100%}.vh .bd{flex:none;overflow:visible}}'
  ].join('\n');
  document.head.appendChild(st);

  var today = function(){ return nowD().toDateString(); };
  var K = function(n){ return n >= 1000 && n % 100 === 0 ? n / 1000 + 'K' : f(n); };
  /* зэргийн өдрийн бэлэг: яг олгогдох хэмжээгээр (Алтны зарим нь зоос болдог) */
  function gift(l, up){ var g = up ? {alt: 5 * l, gold: 500 * l} : rkGiftOf(l), o = {alt: g.alt, gold: g.gold}; try{ if(window.balRw) o = balRw(o, up ? 'rankup' : 'rank'); }catch(e){} return (o.alt ? o.alt + ' Алт · ' : '') + f(o.gold || 0) + ' 🪙'; }
  window.vhGift = gift;
  function rew(r){ var h = ''; if(!r) return h; if(r.gold) h += '<span>🪙 ' + K(r.gold) + '</span>';
    if(r.alt) h += '<span>' + ico('ui_gem', 17) + ' ' + r.alt + '</span>';
    for(var k in (r.res || {})) h += '<span>' + (k === 'gold' ? '🪙' : iconHTML(k, 19)) + ' ' + K(r.res[k]) + '</span>';
    if(r.relic) h += '<small>+ ★ сахиус</small>'; if(r.frame === 'kh') h += '<small>+ 👑 Хүрээ</small>';
    return '<div class="it">' + h + '</div>'; }
  function pass(){ if(!S.pass) S.pass = {p: 0, c: 0}; return S.pass; }
  function canPass(){ var p = pass(), can = Math.min(PASSN, Math.floor(p.p / PASSP)); return can > (p.vip ? Math.min(p.c, p.vc || 0) : p.c); }
  function dots(){ var d = [0, 0, 0, 0]; try{ d[0] = (vipActive() && S.vip.last !== today()) ? 1 : 0; d[1] = canPass() ? 1 : 0; d[2] = logState().claimed ? 0 : 1; d[3] = rkBadge() ? 1 : 0; }catch(e){} return d; }
  function lux(){ try{ return vipLux() ? Math.ceil(vipLuxLeft() / 864e5) : 0; }catch(e){ return 0; } }
  function amt(){ try{ return window.vipAmt(); }catch(e){ return 25; } }
  var price = function(){ return fmtMnt(PASSV.mnt); };
  var btn = function(t, js, off, c){ return '<button class="buy' + (c ? ' ' + c : '') + '"' + (off ? ' disabled' : '') + ' onclick="' + js + '">' + t + '</button>'; };

  function pack(){ var sl = ''; try{ var q = passSeason().left; sl = q >= 864e5 ? Math.floor(q / 864e5) + ' өдөр үлдсэн' : Math.max(1, Math.floor(q / 36e5)) + ' цаг үлдсэн'; }catch(e){}
    var L = lux(), a = 0, m = vipActive(), i;
    for(i = 0; i < PASSN; i++) a += passPrem(i).alt || 0;
    var B = function(im, t, d){ return '<div><span class="i">' + im + '</span><span><b>' + t + '</b><small>' + d + '</small></span></div>'; };
    var left = m ? Math.ceil((S.vip.end - Date.now()) / 864e5) : 0, got = m && S.vip.last === today();
    return ['<div class="hero"><div class="in"><h2>Хааны<br>шагнал</h2><p>Хүрээ, шагнал, сахиус нэг дор</p>' + (L ? '<span class="pr g">✓ ' + L + ' хоног үлдсэн</span>' : '<span class="pr">' + price() + '</span>') + '</div></div>' +
      '<div class="cd bn">' + B('<img src="hf/pfc_kh.webp?v=3">', 'Хүрээ, VIP нэр, чатын хавтан', 'Авснаас хойш яг 20 хоног') +
      B('<img src="hf/gh/chest.webp">', 'Шагналын 20 шат · ' + a + ' Алт', 'Хүрсэн шатныхаа шагналыг шууд авна') +
      B('🏺', '★★★★ сахиус', 'Авмагц 1 ширхэг шууд өгнө') + B('⚔', 'Тулаан ×3 хурд', 'Улирал дуустал · ' + sl) + '</div>' +
      '<div class="cd m2 v"><div class="e">👑</div><div class="t"><b>Хааны тэтгэмж</b><small>' + (m ? left + ' хоног үлдсэн · өдөр бүр ' + amt() + ' Алт' : '30 хоног: өдөр бүр ' + amt() + ' Алт, үйлдвэрлэл +10%') + '</small></div>' +
      (m && !got ? '<button class="p g" onclick="vhDo(\'vip\')">Авах</button>' : '<button class="p" onclick="buyReal(\'month\')">' + (m ? 'Сунгах' : fmtMnt(MONTH.mnt)) + '</button>') + '</div>',
      btn((L ? 'VIP сунгах' : 'VIP авах') + ' · ' + price(), "buyReal('passvip')")]; }

  function road(){ var p = pass(), rc = Math.min(PASSN, Math.floor(p.p / PASSP)), done = rc >= PASSN, cur = Math.min(PASSN - 1, rc), s = '', h = '', i;
    try{ var L = passSeason().left; s = '⏳ ' + (L >= 864e5 ? Math.floor(L / 864e5) + ' өдөр' : Math.max(1, Math.floor(L / 36e5)) + ' цаг'); }catch(e){}
    h = '<div class="cd pg"><b>' + (done ? 'Бүх шат' : (rc + 1) + '-р шат') + '</b><div class="br"><i style="width:' + (done ? 100 : p.p % PASSP / PASSP * 100) + '%"></i><span>' + (done ? 'Дууссан ✓' : p.p % PASSP + ' / ' + PASSP + ' оноо') + '</span></div><span>' + s + '</span></div>' +
      '<div class="hd"><b>Үнэгүй</b><b></b><b>👑 Хааны</b></div><div class="ls" style="--h:' + cur * 73 + 'px">';
    for(i = 0; i < PASSN; i++){ var ok = i < rc, fd = i < p.c, kd = i < (p.vc || 0), fc = ok && !fd, kc = ok && p.vip && !kd;
      h += '<div class="rw"><div class="cl' + (fd ? ' o' : '') + (fc ? ' c" onclick="passClaim()' : '') + '">' + rew(passRew(i)) + (fd ? '<span class="z y">✓</span>' : '') + '</div>' +
        '<div class="no' + (ok ? ' k' : '') + (i === cur && !done ? ' n' : '') + '">' + (i + 1) + '</div>' +
        '<div class="cl g' + (kd ? ' o' : '') + (kc ? ' c" onclick="passClaim()' : !p.vip ? '" onclick="vipHub(0)' : '') + '">' + rew(passPrem(i)) + (kd ? '<span class="z y">✓</span>' : !p.vip ? '<span class="z">🔒</span>' : '') + '</div></div>'; }
    h += '</div><div class="nt">Оноо: ялалт +10, өдрийн бэлэг +20, хайрцаг +5, баатар дуудах +2</div>';
    var c = canPass(), b = btn(c ? 'Шагнал авах' : 'Авах шагнал алга', 'passClaim()', !c);
    return [h, p.vip ? b : '<div class="two">' + b + btn('👑 Нээх ' + price(), "buyReal('passvip')", 0, 'r') + '</div>']; }

  function week(){ var s = logState(), h = '<div class="tt">Өдөр бүр орвол шагнал өснө</div><div class="dy">';
    LOGR.forEach(function(r, i){ var o = s.claimed ? i <= s.idx : i < s.idx, n = !s.claimed && i === s.idx;
      h += '<div class="d' + (i === 6 ? ' w' : '') + (o ? ' o' : '') + (n ? ' n" onclick="logClaim()' : '') + '"><b>' + (n ? 'Өнөөдөр' : (i + 1) + '-р өдөр') + '</b>' + rew(r) + '</div>'; });
    return [h + '</div><div class="nt">Нэг өдөр алгасвал 1-р өдрөөс эхэлнэ.</div>', btn(s.claimed ? 'Өнөөдөр авсан ✓' : (s.idx + 1) + '-р өдрийн шагнал авах', 'logClaim()', s.claimed)]; }

  function rank(){ var r = rkS(), lv = rkLv(), t = rkTH(), N = rkNames(), nx = lv < 10 ? t[lv + 1] : null, cu = t[lv] || 0, v = window.RKV == null ? Math.min(10, lv + 1) : window.RKV; v = Math.max(1, Math.min(10, v));
    var pc = nx ? Math.max(3, Math.min(100, (r.p - cu) / (nx - cu) * 100)) : 100, got = r.g === today(), on = lv >= v;
    var h = '<div class="rk"><div class="g">' + icRank(lv, 76, '<span style="font-size:52px">👑</span>') + '</div><div class="t"><h3' + (N[lv].length > 11 ? ' style="font-size:16px"' : '') + '>Lv ' + lv + ' · ' + N[lv] + '</h3><div class="br"><i style="width:' + pc + '%"></i><span>' + (nx ? r.p + ' / ' + nx : 'Дээд зэрэг') + '</span></div><small>' + (nx ? '«' + N[lv + 1] + '» хүртэл ' + (nx - r.p) + ' оноо' : 'Хамгийн дээд зэрэгт хүрлээ!') + '</small></div></div>';
    if(INFO){ var R = function(a, b){ return '<div>' + a + '<b>' + b + '</b></div>'; };
      h += '<div class="cd vpk" style="margin-top:6px">' + R('Өдөр бүр тоглох', '+10' + (r.d === today() ? ' ✓' : '')) + R('Өдрийн 5 даалгавар дуусгах', '+5' + (S.dq && S.dq.box ? ' ✓' : '')) + R('Хааны тэтгэмж авах', '+100') + R('Хааны тэтгэмжтэй өдөр бүр', '+5' + (vipActive() ? (r.d === today() ? ' ✓' : '') : ' 🔒')) + R('Дэлгүүрээс Алт авах', '100₮ = 1 оноо') + '</div>' +
        '<div class="cd m2 v"><div class="e">💎</div><div class="t"><b>Дэлгүүр</b><small>Алт авах тусам зэрэг ахина</small></div><button class="p" onclick="vhGo(\'shop\')">Нээх</button></div>';
      if(typeof cpLbOpen === 'function') h += '<div class="cd m2"><div class="e">📜</div><div class="t"><b>Түүхэн аяны Топ 10</b><small>Таны оноо: ' + f(campPts()) + '</small></div><button class="p" onclick="vhClose();cpLbOpen()">Нээх</button></div>';
      return [h, btn('‹ Буцах', 'vhInfo(0)')]; }
    h += '<div class="ar"><i class="' + (v <= 1 ? 'off' : '') + '" onclick="vhPg(-1)">‹</i><b>' + (on ? '✓' : '🔒') + ' Lv ' + v + ' · ' + N[v] + '</b><i class="' + (v >= 10 ? 'off' : '') + '" onclick="vhPg(1)">›</i></div><div class="cd vpk">';
    (window.rkPerks ? rkPerks(v) : []).forEach(function(q){ if(/\(Мөнгө\)/.test(q[0])) return; if(/\(Алт\)/.test(q[0])) q = ['Өдрийн авдар', gift(v)]; if(q[0] === 'Зэрэг ахих шагнал') q = [q[0], gift(v, 1)]; h += '<div>' + q[0] + '<b>' + q[1] + '</b></div>'; });
    h += '</div><div class="cd m2"><div class="e"><img src="hf/gh/chest.webp"></div><div class="t"><b>Өдрийн авдар</b><small>' + (lv >= 1 ? gift(lv) : 'Lv 1 болоход нээгдэнэ') + '</small></div><button class="p g" ' + (lv < 1 || got ? 'disabled' : '') + ' onclick="vhDo(\'rk\')">' + (got ? 'Авсан ✓' : 'Авах') + '</button></div>' +
      '<div class="cd m2 v"><div class="e">🛒</div><div class="t"><b>VIP дэлгүүр</b><small>Өдөр бүрийн хямдрал, тусгай багц</small></div><button class="p" onclick="vhGo(\'vshop\')">Нээх</button></div>';
    return [h, btn('Оноо хэрхэн авах вэ?', 'vhInfo(1)')]; }

  function draw(keep){ var o = document.getElementById('hbio'), old = o && o.classList.contains('vh') ? o.querySelector('.bd') : null, sc = keep && old ? old.scrollTop : -1;
    if(o && !old){ o.remove(); o = null; }
    if(!o){ o = document.createElement('div'); o.id = 'hbio'; o.className = 'vh'; document.body.appendChild(o); }
    var b = [pack, road, week, rank][TAB](), d = dots(), N = rkNames(), lv = rkLv(), t = rkTH(), eb = null; try{ eb = evBonus(); }catch(e){}
    o.innerHTML = '<div class="wr"><div class="top"><img class="v" src="hf/gh/vip_big.webp?v=1"><div class="lv"><b>Lv ' + lv + (N[lv].length > 9 ? '<br>' : ' · ') + N[lv] + '</b><br>' + (lv < 10 ? rkS().p + ' / ' + t[lv + 1] : 'Дээд зэрэг') + '</div><button class="x" onclick="vhClose()">✕</button></div><div class="tb">' +
      ['Багц', 'Шагнал', '7 хоног', 'Зэрэг'].map(function(x, i){ return '<div class="' + (i === TAB ? 'on' : '') + '" onclick="vipHub(' + i + ')">' + x + (d[i] ? '<em></em>' : '') + '</div>'; }).join('') + '</div><div class="bd">' +
      (eb && eb.n && TAB === 1 ? '<div class="nt" style="margin:0 0 4px;color:#ffd24a">🎉 ' + eb.n + ': Шагналын оноо ×' + eb.p + '</div>' : '') + b[0] + '</div><div class="ft">' + b[1] + '</div></div>';
    var m = o.querySelector('.bd'); if(sc >= 0) m.scrollTop = sc; else if(TAB === 1){ var p = pass(), i = p.vip ? Math.min(p.c, p.vc || 0) : p.c; if(i >= PASSN) i = 0; m.scrollTop = Math.max(0, (i - 1) * 73); }
    mark(); }
  function mark(){ try{ var v = document.getElementById('vipbtn'); if(v) v.classList.toggle('dot', dots().some(Boolean)); }catch(e){} }
  var isOpen = function(){ return !!document.querySelector('#hbio.vh'); };
  window.vipHub = function(t){ t = t || 0; var k = isOpen() && t === TAB; if(!k){ INFO = 0; if(t === 3) window.RKV = null; } TAB = t; try{ if(window.passCheck) passCheck(); }catch(e){} draw(k); };
  window.vhSync = function(){ if(isOpen()) draw(); };
  window.vhClose = function(){ var o = document.getElementById('hbio'); if(o) o.remove(); mark(); };
  window.vhGo = function(k){ vhClose(); openM(k); };
  window.vhPg = function(d){ var l = (window.RKV == null ? Math.min(10, rkLv() + 1) : window.RKV) + d; window.RKV = Math.max(1, Math.min(10, l)); draw(1); };
  window.vhInfo = function(v){ INFO = v; draw(); };
  window.vhDo = function(k){ if(k === 'vip') vipClaim(); else rkGift(); draw(1); };

  /* хуучин цонхнуудын оронд энэ самбар нээгдэнэ */
  evoShow = function(t){ vipHub(t ? 1 : 2); };
  daily = function(){ vipHub(0); };
  var _om = openM; openM = function(k){ if(k === 'rank'){ vipHub(3); return; } return _om.apply(this, arguments); };
  var _gp = grantPack; grantPack = function(){ var r = _gp.apply(this, arguments); if(isOpen()) draw(1); return r; };
  setInterval(function(){ if(!document.hidden) mark(); }, 2000);
})();
