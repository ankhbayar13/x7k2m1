/* hg5.js — Хуягны хэвтээ дэлгэц (2026-12-22): G5.forge() хувиргах, G5.hero(id, нүд) баатрын хуяг.
   Өгөгдөл, дүрэм нь bal.js-ийн __g2 дотор (F D C B A, fu = дараагийн зэрэгт хэдэн ширхэг). Унтраах: dxx_hg5off=1 */
(function(){
  var W = window; try{ if(localStorage.getItem('dxx_hg5off') === '1') return; }catch(e){}
  if(!W.__g2 || !W.__g2.Fuse) return;
  var g = W.__g2, G2 = g.G2, SL = G2.sl, A = ['', '#4b4742', '#2f5a2a', '#23486f', '#54307a', '#8a5a12'], B = ['', '#25211d', '#142610', '#0f1e33', '#231138', '#3a2204'];
  var T = null, blk = 0, was = 0;
  var fm = function(n){ return Math.floor(n || 0).toLocaleString('en-US'); }, pc = function(v){ return Math.round(v * 100); };
  var sn = function(s){ var x = SL.find(function(q){ return q[0] === s; }); return x ? x[1] : ''; }, emo = function(s){ var x = SL.find(function(q){ return q[0] === s; }); return x ? x[2] : ''; };
  var stt = function(s){ var x = SL.find(function(q){ return q[0] === s; }); return x && x[3] === 'a' ? 'Цохилт' : 'Бие'; };
  var hero = function(id){ return HEROES.find(function(x){ return x.id === id; }) || {n: ''}; };
  var img = function(s, r){ return '<img src="rts/it_g5_' + s + '_' + r + '.webp?v=2" alt="" onerror="this.outerHTML=\'<span style=&quot;font-size:40px&quot;>' + emo(s) + '</span>\'">'; };
  var stn = function(){ return W.STONEI ? '<img class="g5s" src="' + W.STONEI + '" alt="">' : '🔮'; };
  function face(id){ if(!id) return ''; var d = null; try{ d = SPRDATA['hp_' + id]; }catch(e){} return '<img src="hv2/th/' + id + '.webp?v=1" class="wr" alt=""' + (d ? ' onerror="this.onerror=null;this.src=SPRDATA[\'hp_' + id + '\'][0]"' : ' onerror="this.remove()"') + '>'; }
  // нэг хуягны дөрвөлжин
  function box(it, sz, o){ o = o || {}; var r = it.r; return '<button class="it ' + (o.c || '') + '" ' + (o.a || '') + ' style="--c:' + G2.col[r] + ';--a:' + A[r] + ';--b:' + B[r] + ';width:' + sz + 'px;height:' + sz + 'px">' + img(it.s, r) + '<i class="gr">' + G2.rn[r] + '</i>' + (it.st > 1 ? '<span class="g5st">' + '<svg viewBox="0 0 24 24"><path d="M12 1.8l3.1 6.6 7.2.9-5.300 5 1.400 7.100L12 17.900 5.600 21.400 7 14.300 1.700 9.300l7.200-.9z"/></svg>'.repeat(it.st) + '</span>' : '') + (o.w ? face(o.w) : '') + (o.ck ? '<i class="ck">✓</i>' : '') + (it.h ? '<i class="hh">♥</i>' : '') + '</button>'; }
  function hole(sz, s, x, a){ return '<button class="it ho" ' + (a || '') + ' style="width:' + sz + 'px;height:' + sz + 'px">' + (s ? img(s, 1) : '<b>+</b>') + (x || '') + '</button>'; }

  var css = document.createElement('style'); css.textContent = `
#g5{position:fixed;inset:0;z-index:99970;background:#140a04;overflow:hidden;user-select:none;-webkit-user-select:none;touch-action:manipulation}
#g5 *{box-sizing:border-box}#g5 .g5w{position:absolute;left:0;top:0;overflow:hidden}
#g5 .g5c{position:absolute;left:0;top:0;transform-origin:0 0;font:600 21px/1.25 system-ui,-apple-system,"Segoe UI",sans-serif;color:#fbe9c2;background:#140a04 url(hf/camp.webp) 50% 45%/cover}
#g5 .g5c:before{content:"";position:absolute;inset:0;background:radial-gradient(70% 90% at 50% 50%,#1008048c,#0a0502e8)}
#g5 button{font:inherit;color:inherit;padding:0;margin:0;cursor:pointer;-webkit-tap-highlight-color:transparent;-webkit-appearance:none;appearance:none}
#g5 .top{position:absolute;left:0;top:0;height:66px;min-width:520px;padding:0 90px 0 0;display:flex;align-items:center;background:linear-gradient(90deg,#7a3e10ee,#b7661ccc 45%,#0000);z-index:3}
#g5 .bk{width:78px;height:66px;border:0;background:none!important;font:700 50px/56px Georgia,serif!important;color:#ffe3a0!important}
#g5 .top b{font:700 33px Georgia,serif;color:#fff1c2;text-shadow:0 2px 0 #5a2600;white-space:nowrap}
#g5 .cur{position:absolute;right:24px;top:12px;display:flex;gap:12px;z-index:3}#g5 .cur span{display:flex;align-items:center;gap:7px;background:#1a0d05e0;border:1.5px solid #a8742a;border-radius:22px;padding:7px 18px;font-weight:800;color:#ffe9a8}
#g5 .g5s{width:26px;height:26px;object-fit:contain;vertical-align:-5px}
#g5 .p{position:absolute;background:linear-gradient(#2c1608f2,#160a03f5);border:2px solid #b37d2f;border-radius:14px;box-shadow:inset 0 0 26px #000b,0 8px 24px #000a;padding:16px}
#g5 h2{font:700 25px Georgia,serif;color:#ffd777;margin:0;background:none;border:0;padding:0;text-align:left;text-shadow:none}
#g5 .it{position:relative;border-radius:13px;border:2.5px solid var(--c);background:radial-gradient(circle at 50% 38%,var(--a),var(--b) 78%);box-shadow:inset 0 0 14px #0009,0 3px 8px #0009;display:flex;align-items:center;justify-content:center;flex:none}
#g5 .it>img:first-child{width:78%;height:78%;object-fit:contain;filter:drop-shadow(0 3px 4px #000b);pointer-events:none}
#g5 .it.ho{--c:#7a5a2c;border-style:dashed;background:#160b04cc}#g5 .it.ho>img:first-child{opacity:.28;filter:grayscale(1)}#g5 .it.ho b{font-size:38px;color:#8a6a38}
#g5 .gr{position:absolute;left:-2.5px;top:-2.5px;min-width:30px;height:30px;padding:0 6px;display:flex;align-items:center;justify-content:center;font:800 20px system-ui,sans-serif;color:#1a0d04;background:var(--c);border-radius:12px 0 12px 0}
#g5 .g5st{position:absolute;bottom:1px;left:0;right:0;text-align:center;font-size:15px;line-height:0;pointer-events:none}#g5 .g5st svg{width:16px;height:16px;fill:#ffdf4a;stroke:#3a1c02;stroke-width:1.6}
#g5 .wr{position:absolute;right:-8px;top:-8px;width:38px;height:38px;border-radius:50%;border:2px solid #ffd777;object-fit:cover;background:#46230c}
#g5 .ck,#g5 .ex,#g5 .hh{position:absolute;right:3px;bottom:3px;width:27px;height:27px;border-radius:50%;background:#4fae3a;color:#fff;font:800 17px system-ui,sans-serif;display:flex;align-items:center;justify-content:center}
#g5 .ex{right:-9px;top:-9px;bottom:auto;background:#e0402e}#g5 .ex.u{background:#4fae3a}#g5 .hh{right:auto;left:3px;background:none;color:#ff7b8a}
#g5 .sel{outline:3px solid #fff3c4;outline-offset:2px}#g5 .dim{opacity:.5}
#g5 .btn5{border-radius:12px!important;border:2px solid #ffe09a!important;background:linear-gradient(#ffd45e,#d8901a)!important;color:#3a1c02!important;font:800 24px system-ui,sans-serif!important;display:flex;align-items:center;justify-content:center;gap:8px;box-shadow:0 4px 10px #0009,inset 0 1px 0 #fff8;text-shadow:none}
#g5 .btn5.d{background:linear-gradient(#6b4320,#2e1908)!important;color:#ffe3a0!important;border-color:#c08a3a!important}#g5 .btn5:disabled{filter:grayscale(.8) brightness(.6)}#g5 .btn5:active{transform:scale(.98)}
#g5 .sm5{font-size:19px;font-weight:500;color:#d9c193}
#g5 .tabs{display:flex;gap:7px;margin:12px 0 0}#g5 .tabs button{flex:1;height:44px;border-radius:9px;font-weight:800;border:1.5px solid var(--c);color:var(--c);background:#0006}#g5 .tabs button.on{background:var(--c);color:#2a1402}
#g5 .gl{overflow-y:auto;-webkit-overflow-scrolling:touch;touch-action:pan-x pan-y;scrollbar-width:none}#g5 .gl::-webkit-scrollbar{display:none}
#g5 .gg{display:grid;grid-template-columns:repeat(4,88px);justify-content:space-between;row-gap:18px;padding:12px 8px 14px 5px}
#g5 .ld{display:flex;align-items:center;gap:11px;padding:9px 10px;border-radius:12px;background:#0005;border:1.5px solid #5c3c18;width:100%;text-align:left}#g5 .ld.on{background:#5a360f99;border-color:#ffd777}
#g5 .ld .it{pointer-events:none}#g5 .ld .bar{height:10px;margin-top:7px;border-radius:5px;background:#0009;overflow:hidden}#g5 .ld .bar i{display:block;height:100%}
#g5 .rg{position:absolute;transition:transform .42s cubic-bezier(.5,0,.8,.4),opacity .42s}
#g5 .go .rg{transform:translate(var(--dx),var(--dy)) scale(.25);opacity:0}
#g5 .out{position:absolute;filter:drop-shadow(0 0 22px var(--g))}#g5 .out.pop{animation:g5p .6s cubic-bezier(.2,1.5,.4,1)}
@keyframes g5p{0%{transform:scale(.2);filter:brightness(4)}60%{transform:scale(1.18);filter:brightness(1.6)}100%{transform:scale(1)}}
#g5 .fl{position:absolute;border-radius:50%;background:radial-gradient(circle,#fff,#ffe9a0aa 30%,#ffb63a00 68%);animation:g5f .7s ease-out forwards;pointer-events:none}
@keyframes g5f{0%{transform:scale(.2);opacity:1}100%{transform:scale(1.7);opacity:0}}
#g5 .cmp{flex:1;min-width:0;border-radius:12px;background:#0005;border:1.5px solid #5c3c18;padding:12px;display:flex;gap:14px;align-items:center}#g5 .cmp.n{background:#23420f66;border-color:#7fd66a}#g5 .cmp .it{pointer-events:none}
#g5 .wh{display:grid;grid-template-columns:1fr 1fr;gap:4px 24px;margin-top:6px}#g5 .wh div{display:flex;justify-content:space-between;border-bottom:1px solid #5c3c18;padding:6px 0;font-size:19px;font-weight:500}#g5 .wh b{color:#ffd777}
#g5 .ask{position:absolute;inset:0;z-index:9;background:#000b;display:flex;align-items:center;justify-content:center}#g5 .ask .p{position:relative;width:620px;padding:26px;text-align:center}
#g5 .tst{position:absolute;left:50%;top:10px;transform:translateX(-50%);z-index:8;background:#1a0d05f2;border:1.5px solid #ffd777;border-radius:12px;padding:10px 22px;white-space:nowrap;color:#ffe9a8;pointer-events:none}
@media (prefers-reduced-motion:reduce){#g5 .rg{transition:none}#g5 .out.pop,#g5 .fl{animation:none;opacity:1}#g5 .fl{display:none}}`;
  document.head.appendChild(css);

  function fit(o){ var w0 = innerWidth, h0 = innerHeight, rot = h0 > w0, w = rot ? h0 : w0, h = rot ? w0 : h0, sc = Math.min(h / 720, w / 1400), a = o.querySelector('.g5w'), c = o.querySelector('.g5c');
    a.style.width = w + 'px'; a.style.height = h + 'px'; a.style.transformOrigin = '0 0'; a.style.transform = rot ? 'translateX(' + w0 + 'px) rotate(90deg)' : 'none';
    c.style.width = (w / sc) + 'px'; c.style.height = (h / sc) + 'px'; c.style.transform = 'scale(' + sc + ')'; return [w / sc, h / sc]; }
  var need = function(r){ return G2.fu[r] || 0; };
  var free = function(r){ return g.S().it.filter(function(x){ return x.r === r && !g.Who(x.id); }); };
  // автоматаар тавихад: одтой, баатрын нэртэй хуягийг оролцуулахгүй
  var easy = function(r){ return free(r).filter(function(x){ return x.st === 1 && !x.h; }); };
  // төрөл бүрээс хамгийн олонтойг нь эхэлж зарцуулна
  function auto(r){ var n = need(r), L = easy(r); if(!n || L.length < n) return L.slice(0, n).map(function(x){ return x.id; }); var by = {}; SL.forEach(function(s){ by[s[0]] = L.filter(function(x){ return x.s === s[0]; }); });
    var out = []; while(out.length < n){ var k = Object.keys(by).sort(function(a, b){ return by[b].length - by[a].length; })[0]; if(!by[k].length) break; out.push(by[k].pop().id); } return out; }
  // хамгийн дутуу төрөл
  function lack(r){ var it = g.S().it; return SL.map(function(s){ return [s[0], it.filter(function(x){ return x.s === s[0] && x.r >= r; }).length]; }).sort(function(a, b){ return a[1] - b[1]; })[0][0]; }

  function forgeHTML(D){
    var CW = D[0], CH = D[1], S0 = g.S(), all = S0.it.slice().sort(function(a, b){ return a.r - b.r || SL.findIndex(function(x){ return x[0] === a.s; }) - SL.findIndex(function(x){ return x[0] === b.s; }) || a.st - b.st; });
    var L = T.f ? all.filter(function(x){ return x.r === T.f; }) : all, r = T.r, n = need(r), full = T.sel.length === n, col = G2.col[r + 1];
    var h = '<div class="p" style="left:24px;top:82px;bottom:24px;width:430px;display:flex;flex-direction:column"><div style="display:flex;justify-content:space-between;align-items:center"><h2>Миний хуяг</h2><span class="sm5">' + all.length + ' ширхэг</span></div><div class="tabs"><button data-a="f" data-i="0" style="--c:#ffd777;flex:1.5" class="' + (T.f ? '' : 'on') + '">Бүгд</button>'
      + [1, 2, 3, 4, 5].map(function(k){ return '<button data-a="f" data-i="' + k + '" class="' + (T.f === k ? 'on' : '') + '" style="--c:' + G2.col[k] + '">' + G2.rn[k] + '</button>'; }).join('') + '</div>'
      + '<div class="gl" style="flex:1;margin-top:8px">' + (L.length ? '<div class="gg">' + L.slice(0, 200).map(function(x){ var w = g.Who(x.id), on = T.sel.indexOf(x.id) >= 0; return box(x, 88, {a: 'data-a="it" data-i="' + x.id + '"', w: w, ck: on, c: on ? 'sel' : (w ? 'dim' : '')}); }).join('') + '</div>' : '<div class="sm5" style="padding:60px 20px;text-align:center">Хуяг алга.<br>Тулаанд ялж, хайрцаг нээж олно.</div>') + '</div>'
      + '<div class="sm5" style="padding-top:8px">Баатар өмссөн хуяг орохгүй</div></div>';
    var cw = CW - 454 - 418, x0 = 454, cx = cw / 2, R = Math.min(170, cw / 2 - 58), cy = 224, ring = '', ln = '';
    for(var i = 0; i < n; i++){ var a = -Math.PI / 2 + i * 2 * Math.PI / n, x = cx + R * Math.cos(a), y = cy + R * .94 * Math.sin(a), it = T.sel[i] != null ? S0.it.find(function(q){ return q.id === T.sel[i]; }) : null;
      ring += '<div class="rg" style="left:' + (x - 44) + 'px;top:' + (y - 44) + 'px;--dx:' + (cx - x) + 'px;--dy:' + (cy - y) + 'px">' + (it ? box(it, 88, {a: 'data-a="it" data-i="' + it.id + '"'}) : hole(88, '', '', 'data-a="auto"')) + '</div>';
      ln += '<line x1="' + x + '" y1="' + y + '" x2="' + cx + '" y2="' + cy + '" stroke="' + (it ? '#ffb63a' : '#6b4a24') + '" stroke-width="5" opacity=".75"/>' + (it ? '<line x1="' + x + '" y1="' + y + '" x2="' + cx + '" y2="' + cy + '" stroke="#fff2b8" stroke-width="1.6"/>' : ''); }
    var res = T.res && S0.it.find(function(q){ return q.id === T.res; }), oi = res || {s: T.s, r: r + 1, st: 1};
    h += '<div class="g5m" style="position:absolute;left:' + x0 + 'px;top:' + Math.max(74, (CH - 646) / 2 + 37) + 'px;width:' + cw + 'px;height:640px"><svg width="' + cw + '" height="450" style="position:absolute;left:0;top:0"><defs><radialGradient id="g5q"><stop offset="0" stop-color="' + G2.col[oi.r] + '" stop-opacity=".5"/><stop offset=".5" stop-color="#c8701a" stop-opacity=".22"/><stop offset="1" stop-opacity="0" stop-color="#c8701a"/></radialGradient></defs><circle cx="' + cx + '" cy="' + cy + '" r="220" fill="url(#g5q)"/><ellipse cx="' + cx + '" cy="' + cy + '" rx="' + R + '" ry="' + R * .94 + '" fill="none" stroke="#d79a3c" stroke-width="3" opacity=".8"/><ellipse cx="' + cx + '" cy="' + cy + '" rx="' + (R + 12) + '" ry="' + (R * .94 + 12) + '" fill="none" stroke="#d79a3c" stroke-width="1.2" stroke-dasharray="3 9"/>' + ln + '</svg>'
      + '<div class="out' + (res ? ' pop' : '') + '" style="left:' + (cx - 66) + 'px;top:' + (cy - 66) + 'px;--g:' + G2.col[oi.r] + '99;' + (full || res ? '' : 'opacity:.6') + '">' + box(oi, 132) + '</div>' + (res ? '<div class="fl" style="left:' + (cx - 130) + 'px;top:' + (cy - 130) + 'px;width:260px;height:260px"></div>' : '') + ring
      + '<div style="position:absolute;left:' + (cx - 225) + 'px;top:432px;width:450px;display:flex;justify-content:space-between">' + SL.map(function(s){ var on = s[0] === T.s; return '<div style="text-align:center;width:84px">' + box({s: s[0], r: r + 1, st: 1}, 72, {a: 'data-a="s" data-i="' + s[0] + '"', c: on ? 'sel' : 'dim'}) + '<div class="sm5" style="margin-top:7px;color:' + (on ? '#fff3c4' : '#b59d70') + '">' + s[1] + '</div></div>'; }).join('') + '</div>'
      + '<button class="btn5" data-a="go" ' + (full ? '' : 'disabled') + ' style="position:absolute;left:' + (cx - 225) + 'px;top:560px;width:450px;height:62px">Хувиргах · ' + n + ' ' + G2.rn[r] + ' → 1 ' + G2.rn[r + 1] + '</button></div>';
    h += '<div class="p" style="right:24px;top:82px;bottom:24px;width:394px;display:flex;flex-direction:column;gap:11px"><h2>Зэрэг ахиулах</h2>' + [1, 2, 3, 4].map(function(k){ var c = free(k).length, m = need(k); return '<button class="ld' + (k === r ? ' on' : '') + '" data-a="r" data-i="' + k + '">' + box({s: 'armor', r: k, st: 1}, 56).replace(/button/g, 'div') + '<div style="flex:1"><div style="display:flex;justify-content:space-between;font-weight:800;white-space:nowrap"><span>' + m + ' ' + G2.rn[k] + ' → 1 ' + G2.rn[k + 1] + '</span><span style="color:' + (c >= m ? '#9be37f' : '#d9c193') + '">' + c + '/' + m + '</span></div><div class="bar"><i style="width:' + Math.min(100, c / m * 100) + '%;background:linear-gradient(90deg,' + G2.col[k] + ',' + G2.col[k + 1] + ')"></i></div></div>' + box({s: 'armor', r: k + 1, st: 1}, 56).replace(/button/g, 'div') + '</button>'; }).join('')
      + '<div style="flex:1"></div><button class="btn5 d" data-a="auto" style="height:56px">Автоматаар тавих</button><button class="btn5" data-a="all" ' + (easy(r).length >= n ? '' : 'disabled') + ' style="height:56px">Бүх ' + G2.rn[r] + '-г хувиргах</button></div>';
    return '<div class="top"><button class="bk" data-a="x" aria-label="Буцах">‹</button><b>Хуяг хувиргах</b></div><div class="cur"><span>' + stn() + fm(S.stn) + '</span></div>' + h; }

  function heroHTML(D){
    var CW = D[0], id = T.id, o = g.S(), e = o.eq[id] || {}, s = T.s, val = function(x){ return g.Val(x, id); };
    var get = function(k){ return e[k] ? o.it.find(function(x){ return x.id === e[k]; }) : null; }, cur = get(s);
    var L = o.it.filter(function(x){ return x.s === s; }).sort(function(a, b){ return (b === cur) - (a === cur) || val(b) - val(a); });
    var pk = T.pk != null ? o.it.find(function(x){ return x.id === T.pk; }) : null; if(!pk || pk.s !== s) pk = L.filter(function(x){ return x !== cur && !g.Who(x.id) && val(x) > val(cur); })[0] || cur || L[0] || null;
    var pw = 640, h = '<div style="position:absolute;left:56px;top:92px;width:330px;display:flex;flex-direction:column;gap:' + Math.min(30, (D[1] - 92 - 24 - 500) / 4) + 'px">' + SL.map(function(x){ var k = x[0], it = get(k), b = o.it.some(function(y){ return y.s === k && y !== it && !g.Who(y.id) && val(y) > val(it); }), a = 'data-a="hs" data-i="' + k + '"', ex = b ? '<i class="ex' + (it ? ' u' : '') + '">' + (it ? '▲' : '!') + '</i>' : '';
      return '<div style="display:flex;align-items:center;gap:16px;text-shadow:0 1px 4px #000,0 0 8px #000">' + (it ? box(it, 100, {a: a, c: k === s ? 'sel' : ''}).replace(/<\/button>$/, ex + '</button>') : hole(100, k, ex, a).replace('it ho', 'it ho' + (k === s ? ' sel' : ''))) + '<div><b style="color:' + (it ? G2.col[it.r] : '#fbe9c2') + '">' + (it ? G2.rn[it.r] + ' · ' : '') + x[1] + '</b><div class="sm5">' + (it ? stt(k) + ' +' + pc(val(it)) + '%' : 'Хоосон') + '</div></div></div>'; }).join('') + '</div>';
    var art = ''; try{ if(typeof HFULL !== 'undefined' && HFULL.indexOf(id) >= 0) art = '<img src="hf/' + id + '.webp?v=2" style="width:100%;height:100%;object-fit:contain;object-position:50% 100%">'; else if(SPRDATA['hp_' + id]) art = '<img src="' + SPRDATA['hp_' + id][0] + '" style="position:absolute;left:12%;top:20%;width:76%;border-radius:18px;border:3px solid #b37d2f">'; }catch(x){}
    h += '<div style="position:absolute;left:330px;right:' + (pw + 30) + 'px;top:60px;bottom:0;pointer-events:none;background:radial-gradient(50% 48% at 50% 50%,#ffb64a55,#0000)">' + art + '</div>';
    var cmp = function(it, t, n){ return '<div class="cmp' + (n ? ' n' : '') + '">' + (it ? box(it, 84) : hole(84, s)) + '<div style="min-width:0"><div class="sm5">' + t + '</div><b style="color:' + (it ? G2.col[it.r] : '#fbe9c2') + '">' + (it ? G2.rn[it.r] + ' · ' + sn(s) : 'Хоосон') + '</b><div style="white-space:nowrap;font-weight:800;color:' + (n && val(it) > val(cur) ? '#9be37f' : '#d9c193') + '">' + stt(s) + ' +' + pc(val(it)) + '%</div></div></div>'; };
    h += '<div class="p" style="right:24px;top:82px;bottom:24px;width:' + pw + 'px;padding:18px;display:flex;flex-direction:column"><h2>' + sn(s) + ' сонгох</h2>';
    if(pk){ var up = pk.st < 5, c = g.Cost(pk), w = g.Who(pk.id);
      h += '<div style="display:flex;gap:12px;margin-top:12px">' + (pk === cur ? cmp(cur, 'Өмссөн', 0) : cmp(cur, 'Одоо', 0) + '<div style="align-self:center;font-size:30px;color:#9be37f">➜</div>' + cmp(pk, w ? hero(w).n + ' өмссөн' : 'Шинэ', 1)) + '</div>'
        + '<div class="gl" style="margin-top:8px;flex:1;min-height:112px"><div style="display:flex;flex-wrap:wrap;gap:16px;padding:10px 9px">' + L.map(function(x){ return box(x, 88, {a: 'data-a="pk" data-i="' + x.id + '"', w: g.Who(x.id), c: x === pk ? 'sel' : ''}); }).join('') + '</div></div>'
        + '<div style="display:flex;gap:12px;margin-top:10px">' + (pk === cur ? '<button class="btn5 d" data-a="off" style="flex:1;height:58px">Тайлах</button>' : '<button class="btn5" data-a="eq" style="flex:1.3;height:58px">Өмсгөх</button>')
        + (up ? '<button class="btn5 d" data-a="up" ' + ((S.stn || 0) >= c ? '' : 'disabled') + ' style="flex:1;height:58px">Од +1 · ' + c + ' ' + stn() + '</button>' : '') + '<button class="btn5 d" data-a="fg" style="flex:1;height:58px">Хувиргах</button></div>'; }
    else h += '<div class="sm5" style="margin:26px 0;text-align:center;flex:1">Энэ төрлийн хуяг алга.<br>Бусад 5 F-г нийлүүлж ' + sn(s).toLowerCase() + ' гаргаж болно.</div><button class="btn5" data-a="fg" style="height:58px">Хувиргах</button>';
    h += '<h2 style="margin-top:14px;font-size:22px">Хаанаас олох</h2><div class="wh">' + [['Тулаанд ялах', Math.round(G2.drop * 100) + '%'], ['Аяны бүлгийн босс', 'заавал'], ['Дайн, баазын хайрцаг', 'D'], ['Клан дайн, эзлэлт', 'C'], ['Домогт хайрцаг', 'A'], ['Хувиргах', '5 F → D']].map(function(x){ return '<div><span>' + x[0] + '</span><b>' + x[1] + '</b></div>'; }).join('') + '</div></div>';
    var pwr = 0; try{ pwr = (typeof heroPowerEff === 'function' ? heroPowerEff : heroPower)(id); }catch(x){}
    return '<div class="top"><button class="bk" data-a="x" aria-label="Буцах">‹</button><b>' + hero(id).n + ' · Хуяг</b></div><div class="cur"><span>⚔ ' + fm(pwr) + '</span><span>' + stn() + fm(S.stn) + '</span></div>' + h; }

  function draw(){ var o = document.getElementById('g5'); if(!o || !T) return; var D = fit(o), c = o.querySelector('.g5c'), gl = c.querySelector('.gl'), y = gl ? gl.scrollTop : 0;
    c.innerHTML = (T.v === 'hero' ? heroHTML(D) : forgeHTML(D)) + (T.ask ? '<div class="ask"><div class="p">' + T.ask + '</div></div>' : '') + (T.msg ? '<div class="tst">' + T.msg + '</div>' : ''); gl = c.querySelector('.gl'); if(gl && !T.top) gl.scrollTop = y; T.top = 0; }
  var mt = 0; function msg(t){ if(!T) return; T.msg = t; draw(); clearTimeout(mt); mt = setTimeout(function(){ if(T){ T.msg = ''; var q = document.querySelector('#g5 .tst'); if(q) q.remove(); } }, 1900); }
  function snd(k){ try{ sfx(k); }catch(e){} }
  function open(t){ if(!W.balHg2 || !W.balHg2()) return; var o = document.getElementById('g5'); if(!o){ o = document.createElement('div'); o.id = 'g5'; o.innerHTML = '<div class="g5w"><div class="g5c"></div></div>'; document.body.appendChild(o); o.addEventListener('click', clk); was = W.BT_LAND || 0; W.BT_LAND = 1; } T = t; T.top = 1; blk = 0; draw(); }
  function close(){ var o = document.getElementById('g5'); if(o) o.remove(); T = null; W.BT_LAND = was; try{ refresh(); }catch(e){} try{ if(W.HV2 && document.querySelector('#hs.hv2')) W.HV2.render(); else fillM(); }catch(e){} }
  function forge(bk){ var r = 1; for(var k = 1; k <= 4; k++) if(easy(k).length >= need(k)){ r = k; break; } open({v: 'forge', r: r, f: 0, s: lack(r + 1), sel: auto(r), bk: bk || null}); }
  function setR(r){ T.r = r; T.res = 0; T.s = lack(r + 1); T.sel = auto(r); }
  function clk(e){ var b = e.target.closest('[data-a]'); if(!b || blk || !T) return; e.stopPropagation(); var a = b.dataset.a, i = b.dataset.i, o = g.S();
    if(a === 'x'){ if(T.bk){ var q = T.bk; q.pk = null; q.msg = ''; T = q; T.top = 1; return draw(); } return close(); }
    if(a === 'no'){ T.ask = ''; T.sure = 0; return draw(); }
    if(T.ask && a !== 'yes') return;
    if(T.v === 'hero'){ var id = T.id;
      if(a === 'hs'){ T.s = i; T.pk = null; T.top = 1; return draw(); }
      if(a === 'pk'){ T.pk = +i; return draw(); }
      if(a === 'fg'){ return forge(T); }
      var cur = (o.eq[id] || {})[T.s], sel = document.querySelector('#g5 .gl .sel'), pid = sel ? +sel.dataset.i : 0;
      if(a === 'eq' && pid){ W.balG2Eq(id, pid); T.pk = null; return msg('Өмсгөлөө ✓'); }
      if(a === 'off' && cur){ W.balG2Off(id, T.s); T.pk = null; return draw(); }
      if(a === 'up' && pid){ T.pk = pid; W.balG2Up(pid); return draw(); }
      return; }
    if(a === 'f'){ T.f = +i; T.top = 1; return draw(); }
    if(a === 'r'){ setR(+i); return draw(); }
    if(a === 's'){ T.s = i; T.res = 0; return draw(); }
    if(a === 'auto'){ T.res = 0; T.sel = auto(T.r); if(T.sel.length < need(T.r)) return msg(G2.rn[T.r] + ' хуяг дутуу: ' + easy(T.r).length + '/' + need(T.r)); return draw(); }
    if(a === 'it'){ i = +i; T.res = 0; var it = o.it.find(function(x){ return x.id === i; }), k = T.sel.indexOf(i); if(!it) return; if(k >= 0){ T.sel.splice(k, 1); return draw(); }
      if(g.Who(i)) return msg(hero(g.Who(i)).n + ' өмссөн байна'); if(!need(it.r)) return msg('A бол дээд зэрэг'); if(it.r !== T.r){ T.r = it.r; T.sel = []; T.s = lack(it.r + 1); }
      if(T.sel.length >= need(T.r)) T.sel.shift(); T.sel.push(i); return draw(); }
    if(a === 'go'){ if(T.sel.length !== need(T.r)) return; var bad = T.sel.some(function(x){ var y = o.it.find(function(z){ return z.id === x; }); return y && (y.st > 1 || y.h); });
      if(bad && !T.sure){ T.sure = 1; T.ask = '<h2 style="text-align:center">Одтой хуяг байна</h2><div class="sm5" style="margin:14px 0 22px">Хувиргавал алга болно. Одонд зарцуулсан чулууны тал буцаж ирнэ.</div><div style="display:flex;gap:14px"><button class="btn5 d" data-a="no" style="flex:1;height:60px">Болих</button><button class="btn5" data-a="yes" data-i="go" style="flex:1;height:60px">Хувиргах</button></div>'; return draw(); }
      return fuse(); }
    if(a === 'all'){ var n = Math.floor(easy(T.r).length / need(T.r)); if(!n) return; T.ask = '<h2 style="text-align:center">' + n * need(T.r) + ' ' + G2.rn[T.r] + ' → ' + n + ' ' + G2.rn[T.r + 1] + '</h2><div class="sm5" style="margin:14px 0 22px">Гарах төрөл нь танд хамгийн дутуугаас эхэлнэ.<br>Өмссөн, одтой хуяг орохгүй.</div><div style="display:flex;gap:14px"><button class="btn5 d" data-a="no" style="flex:1;height:60px">Болих</button><button class="btn5" data-a="yes" data-i="all" style="flex:1;height:60px">Хувиргах</button></div>'; return draw(); }
    if(a === 'yes'){ T.ask = ''; if(i === 'go') return fuse(); var c = 0, r = T.r, last = null; for(var z = 0; z < 200; z++){ var ids = auto(r); if(ids.length < need(r)) break; last = g.Fuse(ids, lack(r + 1)); if(!last) break; c++; } if(c){ snd('win'); try{ save(); }catch(x){} } setR(r); if(last) T.res = last.it.id; return msg(c + ' ширхэг ' + G2.rn[r + 1] + ' хуяг авлаа'); } }
  function fuse(){ var r = T.r, R = g.Fuse(T.sel, T.s); T.sure = 0; if(!R){ T.sel = []; return msg('Болсонгүй, дахин сонгоно уу'); } try{ save(); }catch(e){} blk = 1; T.ask = ''; var q = document.querySelector('#g5 .ask'); if(q) q.remove(); var m = document.querySelector('#g5 .g5m'); if(m) m.classList.add('go'); snd('ok');
    var me = T; setTimeout(function(){ blk = 0; if(T !== me) return; T.sel = auto(r); T.res = R.it.id; snd('win'); msg(G2.rn[r + 1] + ' ' + sn(R.it.s).toLowerCase() + ' гарлаа!' + (R.back ? ' +' + R.back + ' 🔮' : '')); }, 430); }
  var rz = 0; addEventListener('resize', function(){ if(!T) return; clearTimeout(rz); rz = setTimeout(draw, 150); });
  // нэг удаагийн мэдэгдэл
  var iv = setInterval(function(){ try{ if(typeof S === 'undefined' || !S || !S.res || !S.bal || !S.bal.v || !W.balHg2()) return; clearInterval(iv); var o = g.S(); if(o.ml5) return; o.ml5 = 1;
    if(o.it.length) mailAdd('⚔ Хуяг одоо F D C B A зэрэгтэй', 'Таны хуяг хэвээр, хүч нь буураагүй: Энгийн → D, Ховор → C, Домогт → A боллоо. Ижил зэрэгтэй хуягуудаа нийлүүлж дараагийн зэрэгт хүргэнэ: 5 F → D, 3 D → C, 4 C → B, 5 B → A. Баатар → Хэрэгсэл хэсэгт байна.'); save(); }catch(e){} }, 4000);
  W.G5 = {forge: function(){ forge(null); }, hero: function(id, s){ if(!S.heroes[id]) return; open({v: 'hero', id: id, s: s || 'sword', pk: null}); }, close: close, st: function(){ return T; }};
})();
