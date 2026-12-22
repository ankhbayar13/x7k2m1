/* Найзууд цонх (VIP самбарын загвар): Топ · Найз · Хүсэлт · Хайх, дэлгэц дүүрэн.
   Зөвхөн дэлгэц. Өгөгдөл, үйлдлийг хуучин функцүүд (clLB, socTab, socAcc, socDec, pidFind …) хийнэ; тоглогчийн профайл хуучин цонхоороо нээгдэнэ.
   Унтраах: localStorage dxx_frold=1 */
(function(){
  if(typeof fillM !== 'function' || !window.vipHub || !window.socAva) return;
  try{ if(localStorage.getItem('dxx_frold') === '1') return; }catch(e){}
  var u = function(n){ return 'url(hf/vh/' + n + '.webp?v=2)'; }, on = false, last = '', tq = 0;
  var ADM = 436364, noA = function(x){ return (x.pid || pidOf(x.id)) !== ADM; };   /* админ жагсаалтад хэзээ ч гарахгүй (админ өөртөө ч) */
  var st = document.createElement('style'); st.id = 'frhcss'; st.textContent = [
  '.vh .tb.f4 div{font-size:13px}.vh .tb.f4 b{position:absolute;right:2px;top:8px;min-width:19px;height:19px;padding:0 5px;border-radius:10px;background:#ff3b30;border:1.5px solid #fff;color:#fff;font:900 11px/16px Arial;text-align:center}',
  '.frh .pod{display:grid;grid-template-columns:1fr 1.18fr 1fr;gap:6px;align-items:end;margin:2px 0 10px}.frh .pd{position:relative;text-align:center;cursor:pointer;min-width:0}.frh .pd .fav{display:flex;justify-content:center;position:relative;z-index:1;margin-bottom:-15px}',
  '.frh .pd .bx{position:relative;border-radius:10px 10px 4px 4px;padding:27px 5px 8px;border:1.5px solid var(--c);background:linear-gradient(var(--a),#07112cee 75%);box-shadow:0 0 12px var(--s)}.frh .pd .nn{display:block;font-weight:900;font-size:14px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;color:#fff}.frh .pd .pw{display:block;font-weight:900;font-size:16px;color:#ffd770;margin:1px 0 4px}.frh .pd small{display:block;font-size:11.5px;color:#c8d6f3}',
  '.frh .pd .md{display:block;margin:5px 4px 0;padding-top:3px;border-top:1px solid var(--c);font:900 40px/1 Georgia,serif;background:linear-gradient(#fff 5%,var(--c) 45%,var(--d) 95%);-webkit-background-clip:text;background-clip:text;color:transparent;filter:drop-shadow(0 2px 1px #000)}.frh .vtg{height:17px;width:auto;vertical-align:-3px;margin-right:4px}.frh .pd .vv{display:flex;flex-direction:column;align-items:center}.frh .pd .vv .vtg{margin:0 0 1px}.frh .pd .vv .vipnm{max-width:100%;overflow:hidden;text-overflow:ellipsis}',
  '.frh .pd.p1{--c:#ffc93c;--d:#a8640a;--a:#8a5a0ccc;--s:#ffb83a77}.frh .pd.p2{--c:#cfd8e6;--d:#66758f;--a:#51617fcc;--s:#cfd8e633}.frh .pd.p3{--c:#dc9358;--d:#7a3d14;--a:#6b3a1ccc;--s:#dc935833}.frh .pd.p1 .bx{padding-bottom:10px}.frh .pd.p1 .md{font-size:62px}.frh .pd.p3 .md{font-size:32px}.frh .pd .bx{display:flex;flex-direction:column;min-height:163px}.frh .pd.p2 .bx{min-height:178px}.frh .pd.p1 .bx{min-height:198px}.frh .pd .md{margin-top:auto!important}.frh .pd.p1 .nn{font-size:16px}.frh .pd.p1 .pw{font-size:19px}.frh .pd .kr{height:26px;display:flex;justify-content:center;align-items:center;gap:6px;margin-bottom:2px}.frh .pd .kr img{height:26px;width:auto}',
  '.frh .rwf{position:relative;z-index:0;display:flex;align-items:center;gap:9px;min-height:80px;padding:8px 20px 8px 13px;margin-bottom:6px;cursor:pointer}.frh .rwf::before{content:"";position:absolute;inset:0;z-index:-1;box-sizing:border-box;border:1px solid #7d6230;border-radius:10px;background:linear-gradient(#1b1610f2,#100d0af2)}.frh .rwf.me::before{border:1.5px solid #ffd770;background:linear-gradient(#3a2a10f2,#1d150af2)}.frh .rwf.v::before{border-radius:0;background:none;border-style:solid;border-color:transparent;border-width:20px 27px;border-image:' + u('p_blue') + ' 104 142 fill/20px 27px stretch}.frh .rwf .rn{flex:none;width:27px;text-align:center;font-weight:900;font-size:17px;color:#ffd770}.frh .rwf .tx{flex:1;min-width:0}.frh .rwf .nn{display:block;font-weight:900;font-size:15.5px;color:#fff;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}.frh .rwf small{display:block;font-size:12px;color:#b9c6e2;margin:1px 0 3px}',
  '.frh .rwf .pw{flex:none;text-align:right;font-weight:900;font-size:16px;color:#ffd770;white-space:nowrap}.frh .l1{display:flex;align-items:baseline;gap:8px}.frh .l1 .nn{flex:1;min-width:0}.frh .cp{display:flex;align-items:center;gap:8px;white-space:nowrap;overflow:hidden;font-size:11.5px;letter-spacing:-.2px;font-weight:800}.frh .cp span{display:inline-flex;align-items:center;gap:3px}.frh .cp img{height:19px;width:auto}.frh .cp .k{color:#e8d3a0}',
  '.frh .vipnm{font-weight:900}.frh .bt2{display:flex;gap:4px;flex:none}.frh .bt2 .p{min-width:108px;padding:2px 10px 0;font-size:12.5px}.frh .bt2 .p.r{background-image:' + u('b_red') + ';color:#fff;text-shadow:0 1px 2px #000;min-width:46px}',
  '.frh .mef{display:flex;align-items:center;gap:10px;text-align:left;padding:0 8px}.frh .mef .t{flex:1;min-width:0;font-weight:900;font-size:15px;color:#fff}.frh .mef small{display:block;font-size:12px;font-weight:600;color:#b9c6e2}.frh .mef .p{height:46px;min-width:150px;font-size:14px}',
  '.frh .em{padding:34px 34px;text-align:center;font-size:14.5px;line-height:1.45;color:#dbe2f5}.frh .em b{display:block;font-size:18px;color:#ffd770;margin-bottom:6px}.frh .em .p{margin-top:14px;height:46px;min-width:150px;font-size:14.5px}',
  '.frh .idc{padding:22px 24px;text-align:center;margin-bottom:8px}.frh .idc .n{font-weight:900;font-size:34px;letter-spacing:3px;color:#ffd770;text-shadow:0 2px 0 #4a2a05;margin:2px 0 8px}.frh .idc small{display:block;font-size:12.5px;color:#b9c6e2;margin-top:8px}.frh .fnd{padding:24px 26px 22px;margin-bottom:8px}.frh .fnd>b{padding-left:10px;font-size:16px;color:#ffd770}.frh .fnd div{display:flex;gap:8px;margin-top:9px}.frh .fnd input{flex:1;min-width:0;width:0;height:46px;border-radius:10px;border:1.5px solid #c9a24a;background:#050b18;color:#fff;font:800 20px Inter,Arial;letter-spacing:2px;text-align:center}.frh .fnd .p{height:46px;min-width:92px;font-size:14.5px}'
  ].join('\n'); document.head.appendChild(st);

  var C = function(id){ return (window.PXC && PXC[id]) || {}; };
  var V = function(x){ return x.v || ((CL.fd && CL.fd[x.id]) || {}).v || C(x.id) || {}; };
  function vip(x){ return (x.id === CL.uid ? (S.vipLux || 0) : (V(x).vl || 0)) > srvNow(); }
  var TG = '<img class="vtg" src="hf/gh/vip_tag.webp?v=1">';
  function nm(x, t){ return vip(x) ? '<span class="nn vv">' + (t ? TG : '') + '<span class="vipnm">' + esc2(x.n) + '</span></span>' : '<span class="nn">' + esc2(x.n) + '</span>'; }
  function kz(x){ var l = x.id === CL.uid ? rkLv() : x.rk != null ? x.rk : V(x).kz != null ? V(x).kz : C(x.id).kz; return l == null ? -1 : Math.max(0, Math.min(10, l | 0)); }
  function ar(x){ var er = 0; try{ er = rkEr(x); if(!er) rkNeed(x.id); }catch(e){} return er ? {b: RK.badge(er, 22), r: RK.of(er)} : null; }
  function chips(x){ var a = ar(x), k = kz(x); return '<div class="cp">' + (a ? '<span style="color:' + a.r.t.c + '">' + a.b + a.r.lab + '</span>' : '') + (k >= 0 ? '<span class="k"><img src="hf/kz' + k + '.webp?v=1">' + rkNames()[k] + '</span>' : '') + '</div>'; }
  var go = function(id){ return ' onclick="socOpen(\'' + socId(id) + '\')"'; }, B = function(t, js, c){ return '<button class="p' + (c ? ' ' + c : '') + '" onclick="event.stopPropagation();' + js + '">' + t + '</button>'; };
  function row(x, i){ return '<div class="rwf' + (vip(x) ? ' v' : '') + (x.id === CL.uid ? ' me' : '') + '"' + go(x.id) + '>' + (i ? '<span class="rn">' + i + '</span>' : '') + socAva(x, 38, 'margin:0 3px') + '<div class="tx"><div class="l1">' + nm(x) + '<span class="pw">' + f(x.p || 0) + '</span></div><small>' + (vip(x) ? TG : '') + 'Lv ' + (x.l || 1) + ' · #' + (x.pid || pidOf(x.id)) + (isFr(x.id) ? ' · Найз' : x.id === CL.uid ? ' · Би' : '') + '</small>' + chips(x) + '</div></div>'; }
  function pod(x, i){ if(!x) return '<div></div>'; var a = ar(x), k = kz(x);
    return '<div class="pd p' + i + '"' + go(x.id) + '><div class="fav">' + socAva(x, i === 1 ? 72 : 52) + '</div><div class="bx">' + nm(x, 1) + '<span class="pw">' + f(x.p || 0) + '</span><div class="kr">' + (a ? a.b : '') + (k >= 0 ? '<img src="hf/kz' + k + '.webp?v=1">' : '') + '</div><small>Lv ' + (x.l || 1) + (isFr(x.id) ? ' · Найз' : x.id === CL.uid ? ' · Би' : '') + '</small><span class="md">' + i + '</span></div></div>'; }
  function em(t, d, b){ return '<div class="cd em"><b>' + t + '</b>' + d + (b ? '<br>' + b : '') + '</div>'; }

  function top(){ if(!CL.lb){ if(Date.now() - tq > 15000){ tq = Date.now(); CL.lbReq2 = 1; clLB(); setTimeout(function(){ if(on && !CL.lb && cur === 'soc') fillM(); }, 15500); }   /* ачаалагдахгүй бол 15 секунд тутам өөрөө дахин оролдоно */
      return [em('Ачаалж байна…', 'Түр хүлээнэ үү'), '']; }
    try{ socHTML(); }catch(e){}   /* хуучин дэлгэцийн автомат шинэчлэлт (2 минут), картын нэр */
    var L = CL.lb.filter(noA), i = (CL.lbAll || []).filter(noA).findIndex(function(x){ return x.id === CL.uid; }), j = L.findIndex(function(x){ return x.id === CL.uid; });
    var h = L.length ? '<div class="pod">' + pod(L[1], 2) + pod(L[0], 1) + pod(L[2], 3) + '</div>' + L.slice(3).map(function(x, n){ return row(x, n + 4); }).join('') : em('Хоосон байна', 'Одоохондоо тоглогч алга');
    return [h, '<div class="mef"><div class="t">' + (j >= 0 ? 'Таны байр: ' + (j + 1) : i >= 0 ? 'Таны байр: 20-оос доош' : 'Таны хүч') + '<small>Хүч ' + f(window.rankPower ? rankPower() : Math.floor(totalPower())) + '</small></div>' + (isAdm() ? B('🔄 Шинэчлэх', 'clLB()') : '') + '</div>']; }
  function frs(){ if(!CL.fd && !CL.frBusy) socFetchFr();
    var L = (S.friends || []).map(function(x){ return Object.assign({id: x.id, n: x.n, l: x.l, p: x.p}, CL.fd && CL.fd[x.id] || {}, {id: x.id}); }).sort(function(a, c){ return (c.p || 0) - (a.p || 0); });
    if(!L.length) return [em('Найз алга байна', 'Найзынхаа ID дугаараар хайж найз болоорой', B('🔍 Найз хайх', "socTab('find')", 'g')), ''];
    return [L.map(function(x, i){ return row(x, i + 1); }).join(''), '<div class="mef"><div class="t">Найз ' + L.length + ' / 30<small>Дарж профайлыг нь үзнэ</small></div>' + B('🔍 Найз хайх', "socTab('find')") + '</div>']; }
  function req(){ if(!CL.rin) socPoll(); try{ socHTML(); }catch(e){} var L = CL.rin || [], re = '<div class="mef"><div class="t">Хүсэлт: ' + L.length + '</div>' + (isAdm() ? B('🔄 Шинэчлэх', 'CL.rin=null;socPoll()') : '') + '</div>';
    return [L.length ? L.map(function(x){ var y = {id: x.from, n: x.fn, l: x.fl, p: x.fp}; return '<div class="rwf' + (vip(y) ? ' v' : '') + '">' + socAva(y, 40) + '<div class="tx">' + nm(y) + '<small>' + (vip(y) ? TG : '') + 'Lv ' + (x.fl || 1) + '</small><span style="font-size:13px;font-weight:900;color:#ffd770">Хүч ' + f(x.fp || 0) + '</span></div><div class="bt2">' + B('Зөвшөөрөх', "socAcc('" + socId(x.from) + "')", 'g') + B('✕', "socDec('" + socId(x.from) + "')", 'r') + '</div></div>'; }).join('') : em('Хүсэлт алга', 'Шинэ найзын хүсэлт ирвэл энд гарна'), re]; }
  function res(){ var r = CL.pfr; if(!r) return ''; if(r === '...') return em('Хайж байна…', ''); if(!r.length) return em('Олдсонгүй', '#' + CL.pfn + ' дугаартай тоглогч алга'); return r.map(function(x){ return row(x); }).join(''); }
  function find(){ var p = myPid(), q = document.getElementById('pfq'), v = q ? q.value : '';
    return ['<div class="cd idc"><span>Миний ID дугаар</span><div class="n">' + (p ? '#' + p : '—') + '</div>' + (p ? B('📋 Хуулах', 'pidCopy()') : '') + '<small>Найздаа энэ дугаараа өгвөл таныг хайж олно</small></div>' +
      '<div class="cd fnd"><b>Тоглогч хайх</b><div><input id="pfq" inputmode="numeric" maxlength="7" placeholder="#123456" value="' + esc2(v) + '">' + B('Хайх', 'pidFind()', 'g') + '</div></div><div id="pfres">' + res() + '</div>', '']; }

  function draw(){ var o = document.getElementById('hbio'), t = CL.stab || 'lb', K = ['lb', 'fr', 'rq', 'find'];
    if(o && o.classList.contains('frh') && document.activeElement && document.activeElement.id === 'pfq' && t === 'find' && last === t) return;
    var sc = o && o.classList.contains('frh') && last === t ? o.querySelector('.bd').scrollTop : 0;
    var b = CL.ok ? (t === 'fr' ? frs : t === 'rq' ? req : t === 'find' ? find : top)() : [em('Интернет холбогдоогүй', 'Сүлжээгээ шалгаад дахин оролдоно уу', B('Дахин оролдох', 'clInit()')), ''];
    if(o && !o.classList.contains('frh')){ o.remove(); o = null; }
    if(!o){ o = document.createElement('div'); o.id = 'hbio'; o.className = 'vh frh'; document.body.appendChild(o); }
    var mz = +(document.getElementById('modal').style.zIndex || 0); if(mz) o.style.zIndex = mz + 1;
    var nq = (CL.rin || []).length, mb = document.getElementById('mbody'); if(mb) mb.innerHTML = '';
    o.innerHTML = '<div class="wr"><div class="top"><span class="sv">Найзууд</span><button class="x" onclick="closeM()">✕</button></div><div class="tb f4">' + ['Топ', 'Найз', 'Хүсэлт', 'Хайх'].map(function(n, i){ return '<div class="' + (K[i] === t ? 'on' : '') + '" onclick="socTab(\'' + K[i] + '\')">' + n + (i === 2 && nq ? '<b>' + nq + '</b>' : '') + '</div>'; }).join('') + '</div><div class="bd">' + b[0] + '</div>' + (b[1] ? '<div class="ft">' + b[1] + '</div>' : '') + '</div>';
    o.querySelector('.bd').scrollTop = sc; last = t; on = true; try{ uifScan(); }catch(e){} }
  function hide(){ if(!on) return; on = false; last = ''; var o = document.querySelector('#hbio.frh'); if(o) o.remove(); }

  var _f = fillM; fillM = function(){ if(cur === 'soc' && !CL.sv && !(window.GATE && document.getElementById('gate'))){ try{ draw(); return; }catch(e){ console.error(e); } } hide(); return _f.apply(this, arguments); };
  var _c = closeM; closeM = function(){ hide(); return _c.apply(this, arguments); };
  var _o = openM; openM = function(k){ if(on && k !== 'soc') closeM(); return _o.apply(this, arguments); };
  var _r = fillM2; fillM2 = function(){ if(on){ var e = document.getElementById('pfres'); if(e) e.innerHTML = res(); return; } return _r.apply(this, arguments); };
})();
