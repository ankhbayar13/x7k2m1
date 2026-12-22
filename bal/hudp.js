/* Зүүн дээд самбар: нэр, мал, хүн ам нэг AI зураг (hf/hb/hudp.webp) дээр; профайл хүрээ хэвээр. Баруун талын Чат товчийг нуув (доод талд чатын мөр бий), уншаагүй улаан цэг нь доод мөр дээр гарна.
   Унтраах: localStorage dxx_hudpoff=1 */
(function(){
  try{ if(localStorage.getItem('dxx_hudpoff')) return; }catch(e){}
  var P = '#pcard #hudp ', N = P + '#pname.pl.pn', st = document.createElement('style'); st.id = 'hudpcss';
  st.textContent = [
  '#pcard #hudp{position:relative;width:100px;aspect-ratio:940/1278;margin:0 0 2px;background:url(hf/hb/hudp.webp?v=2) 0 0/100% 100% no-repeat;filter:drop-shadow(0 2px 3px #0009)}',
  P + '.pl,' + N + '{position:absolute!important;box-sizing:border-box!important;min-width:0!important;margin:0!important;padding:0!important;border:0!important;border-image:none!important;background:none!important;box-shadow:none!important;border-radius:0!important;white-space:nowrap;transform:none!important;overflow:hidden!important}',
  N + '{left:15.32%!important;width:69.36%!important;top:21.36%!important;height:12.21%!important;display:flex!important;align-items:center;justify-content:center;font:800 12px/1 Inter,Arial,sans-serif!important;font-size:var(--nf,12px)!important;letter-spacing:-.2px!important;color:#ffe08a!important;text-shadow:0 1px 2px #000!important}',
  /* VIP: ард нь өнгөгүй, үсэг нь профайл дээрх шиг алт-цагаан-цэнхэр урсдаг */
  N + '.vipn{background:linear-gradient(100deg,#ffe58a 0%,#fff 18%,#8fd0ff 34%,#ffe58a 52%,#fff 66%,#6fb8ff 82%,#ffe58a 100%) 0 0/250% 100%!important;-webkit-background-clip:text!important;background-clip:text!important;color:transparent!important;-webkit-text-fill-color:transparent;text-shadow:none!important;animation:vipt 3.5s linear infinite!important;filter:drop-shadow(0 0 3px #4aa8ffaa) drop-shadow(0 1px 1px #000)}' + P + '#pname.vipn::before,' + P + '#pname.vipn::after,' + P + '#pname .khsp{display:none!important}',
  P + '.hprow{left:3.19%!important;width:93.62%!important;height:16.12%!important;font-size:0!important;cursor:pointer}' + P + '#hpherd{top:42.41%!important}' + P + '#pwkrow{top:59.39%!important}',
  P + '.hprow b{position:absolute;z-index:1;left:28.86%;right:5%;top:1px;bottom:0;display:flex;align-items:center;justify-content:center;font:800 13px/1 Inter,Arial,sans-serif!important;color:#fff3cf;text-shadow:0 1px 2px #000,0 0 3px #000}' + P + '.hprow.hplg b{font-size:10.5px!important;letter-spacing:-.3px}',
  P + '.hprow img.emj{display:none!important}',
  P + '#hpherd .hb{position:absolute;left:28.41%;right:5.2%;top:17.5%;height:66%;width:auto!important;margin:0!important;background:none!important;border:0!important;border-radius:0 9px 9px 0;overflow:hidden}' + P + '#hpherd .hb i{height:100%;border-radius:0;background:linear-gradient(#5f9a34cc,#2f5c18cc)!important}',
  'body #pcard{left:0!important}#pcard .pi,#pcard .pi:has(#pname.vipn){transform:none!important;margin-top:-6px!important}#pcard #vipbtn{margin:-4px auto 0!important;align-self:center}body #rcol #obb,body #rcol #ofbtn{left:19px!important}',
  'body.hpch #rcol button[onclick="chatOpen()"]{display:none!important}',
  '#jfeed.hpun::after{content:"";position:absolute;left:10.2%;top:12%;width:12px;height:12px;box-sizing:border-box;border-radius:50%;background:#ff3b30;border:2px solid #fff;pointer-events:none}'
  ].join('');
  document.head.appendChild(st);
  function run(){ try{
    var pi = document.querySelector('#pcard .pi'), nm = document.getElementById('pname'), h = document.getElementById('pherd'), w = document.getElementById('pwkrow');
    if(!pi || !nm || !h || !w) return;
    var box = document.getElementById('hudp'), hr = h.closest('.pl');
    if(!box){ box = document.createElement('div'); box.id = 'hudp'; pi.insertBefore(box, pi.firstChild); box.appendChild(nm); hr.id = 'hpherd'; hr.classList.add('hprow'); w.classList.add('hprow'); box.appendChild(hr); box.appendChild(w); }
    [hr, w].forEach(function(r){ r.classList.toggle('hplg', r.textContent.trim().replace(/[^\d\/]/g, '').length > 7); });
    nm.style.setProperty('--nf', Math.max(8, Math.min(12.5, 105 / Math.max(1, nm.textContent.trim().length))).toFixed(1) + 'px');
    var jf = document.getElementById('jfeed'); /* чатын мөр харагдаж байвал л товчийг нууна; цонх нээлттэй үед төлөвийг хэвээр үлдээнэ */
    var ds = function(i){ var e = document.getElementById(i); return !!e && getComputedStyle(e).display !== 'none'; };
    if(ds('jfeed')) document.body.classList.add('hpch'); else if(!ds('modal') && !ds('chat')) document.body.classList.remove('hpch'); if(jf) jf.classList.toggle('hpun', !!document.querySelector('#rcol button[onclick="chatOpen()"] .chdot.on'));
  }catch(e){} }
  run(); setInterval(run, 1500);
})();
