/* Нүүдлийн шагнал: шинэ бүтэн дэлгэцийн цонх. 6 цагаас дээш ороогүй үед л гарна (index.html offline()).
   Дэвсгэр зураг: BG. Авах үйлдэл: хуучин offClaim(). Унтраах: localStorage dxx_offhoff=1 */
(function(){
  if(typeof offPop !== 'function') return;
  var MIN = 21600, off = false; try{ off = localStorage.getItem('dxx_offhoff') === '1'; }catch(e){}
  var BG = 'hf/hb/off_bg.webp?v=1', u = function(n){ return 'url(hf/hb/' + n + '.webp?v=1)'; }, G = 'Georgia,"Times New Roman",serif', I = 'Inter,system-ui,sans-serif';
  var st = document.createElement('style'); st.id = 'offhcss'; st.textContent = [
  '#offov.ofh{position:fixed;inset:0;z-index:215!important;background:#0f0804;color:#f3e6c8;font:14px/1.35 ' + I + ';overflow:hidden}.ofh *{box-sizing:border-box}',
  '.ofh .ow{position:relative;height:100%;max-width:480px;margin:0 auto;display:flex;flex-direction:column;justify-content:flex-end;padding:env(safe-area-inset-top,0px) 14px calc(18px + env(safe-area-inset-bottom,0px));background:url(' + BG + ') center top/cover no-repeat}',
  '.ofh .ot9{align-self:center;width:330px;max-width:100%;height:58px;margin:8px 0 auto;display:flex;align-items:center;justify-content:center;font:700 29px/1 ' + G + ';color:#ffdf9a;text-shadow:0 2px 3px #000,0 0 14px #000,0 0 26px #000}',
  '.ofh .op{position:relative;z-index:0;padding:18px 20px 18px;filter:drop-shadow(0 4px 9px #000b)}.ofh .op::before{content:"";position:absolute;inset:0;z-index:-1;border-style:solid;border-width:26px;border-image:' + u('pan') + ' 84 fill/26px/0 stretch}',
  '.ofh .oh{display:flex;justify-content:space-between;align-items:center;gap:8px;font-size:14px;color:#dccaa6}.ofh .oh b{flex:none;white-space:nowrap;font:900 21px/1.2 ' + I + ';color:#fff}.ofh .og{height:12px;margin:7px 0 3px;border-radius:6px;background:#0a0503;box-shadow:0 0 0 1.5px #c99a4a;overflow:hidden}.ofh .og i{display:block;height:100%;background:linear-gradient(#ffe27a,#d98f1c)}.ofh .on9{font-size:12px;color:#c9b48c;text-align:right}',
  '.ofh .oc{display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin:12px 0 14px;max-height:36vh;overflow-y:auto}.ofh .oi9{padding:9px 4px 8px;border-radius:9px;background:linear-gradient(#3a2110cc,#170b04e6);box-shadow:inset 0 0 0 1.5px #c99a4a99;text-align:center}.ofh .oi9 .im9{height:46px;display:flex;align-items:center;justify-content:center;font-size:34px}.ofh .oi9 img{height:44px!important;width:auto!important;max-width:64px;object-fit:contain;filter:drop-shadow(0 3px 4px #000b)}.ofh .oi9 b{display:block;margin-top:3px;font:900 17px/1.2 ' + I + ';color:#fff}.ofh .oi9 span{font-size:12px;color:#d9c6a0}',
  '.ofh .ob9{display:block;width:100%;height:58px;border:0;border-radius:0;background:' + u('btn') + ' center/100% 100% no-repeat;color:#2e1704;font:900 19px/1 ' + I + ';text-shadow:0 1px 0 #ffe9a888;cursor:pointer}.ofh .ob9:active{transform:scale(.98)}',
  '@media(max-height:700px){.ofh .ow{background-position:center -78px;background-size:100% auto;background-color:#1c0906}.ofh .ot9{height:40px;font-size:25px;margin-top:2px}.ofh .oi9 .im9{height:36px}.ofh .oi9 img{height:34px!important}}'
  ].join('\n'); document.head.appendChild(st);
  var ORD = ['gold', 'meat', 'milk', 'wool', 'grain', 'wood', 'stone'], NM = {gold: 'Зоос', meat: 'Мах', milk: 'Сүү', wool: 'Ноос', grain: 'Тариа', wood: 'Мод', stone: 'Чулуу'};
  function icon(k){ try{ if(RICON[k]) return '<img src="' + RICON[k] + '" alt="">'; if(k === 'stone') return '<img src="hf/sq/st_ic.webp" alt="">'; if(ITEMS[k]) return iconHTML(k, 44); }catch(e){} return '🎁'; }
  var _p = offPop, wt = 0;
  offPop = function(){ var P = S.offp; if(!P) return;
    /* ТОГЛОХ (эсвэл нэвтрэх) дэлгэц дээр давхарлахгүй: тоглоомдоо орсны дараа гарна */
    if(document.getElementById('splash') || document.getElementById('gate')){ if(!wt) wt = setInterval(function(){ if(document.getElementById('splash') || document.getElementById('gate')) return; clearInterval(wt); wt = 0; offPop(); }, 300); return; }
    /* 6 цаг хүрээгүй хуучин үлдэгдэл: цонхгүйгээр шууд нөөцөд нэмнэ */
    if((P.secs || 0) < MIN){ var n = 0; for(var k in P.g){ var v = Math.floor(P.g[k] || 0); if(v > 0){ S.res[k] = (S.res[k] || 0) + v; n++; } } S.offp = null; if(n) try{ refresh(); }catch(e){} return; }
    if(off) return _p.apply(this, arguments);
    var K = Object.keys(P.g).filter(function(k){ return P.g[k] >= 1; }).sort(function(a, b){ return (ORD.indexOf(a) + 1 || 99) - (ORD.indexOf(b) + 1 || 99); }), cap = (typeof rkOffS === 'function' && rkOffS()) || 43200, s = Math.min(P.secs, cap), h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60), o = document.getElementById('offov'); if(o) o.remove();
    o = document.createElement('div'); o.id = 'offov'; o.className = 'ofh';
    o.innerHTML = '<div class="ow"><div class="ot9">Нүүдлийн шагнал</div><div class="op"><div class="oh"><span>Чамайг байхгүй байхад</span><b>' + h + ' цаг' + (m ? ' ' + m + ' мин' : '') + '</b></div><div class="og"><i style="width:' + s / cap * 100 + '%"></i></div><div class="on9">Дээд тал нь ' + Math.round(cap / 3600) + ' цаг. Байхгүй үед орлого ' + Math.round(AWAY_M * 100) + '%</div><div class="oc"' + (K.length > 6 ? ' style="grid-template-columns:repeat(4,1fr);gap:6px"' : '') + '>' + K.map(function(k){ var v = Math.floor(P.g[k]); return '<div class="oi9"><div class="im9">' + icon(k) + '</div><b>+' + (v < 1e5 ? f(v) : cn(v)) + '</b><span>' + (NM[k] || (ITEMS[k] && ITEMS[k].n) || k) + '</span></div>'; }).join('') + '</div><button class="ob9" onclick="offClaim()">Бүгдийг авах</button></div></div>';
    document.body.appendChild(o); };
})();
