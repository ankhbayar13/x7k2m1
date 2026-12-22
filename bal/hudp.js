/* Зүүн дээд самбар: нэр, мал, хүн ам — нэг хүрээнд. Баруун талын Чат товчийг нуув (доод талд чатын мөр бий), уншаагүй улаан цэг нь доод мөр дээр гарна.
   Унтраах: localStorage dxx_hudpoff=1 */
(function(){
  try{ if(localStorage.getItem('dxx_hudpoff')) return; }catch(e){}
  var PPL = "url(\"data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 48 40'%3E%3Cg stroke='%23301705' stroke-width='2.4'%3E%3Cg fill='%23b98234'%3E%3Ccircle cx='33' cy='11' r='7'/%3E%3Cpath d='M21 37c0-10 5-16 12-16s12 6 12 16z'/%3E%3C/g%3E%3Cg fill='%23ffd56a'%3E%3Ccircle cx='17' cy='12' r='8.5'/%3E%3Cpath d='M2 38c0-11 6-17 15-17s15 6 15 17z'/%3E%3C/g%3E%3C/g%3E%3C/svg%3E\")";
  var P = '#pcard #hudp ', st = document.createElement('style'); st.id = 'hudpcss';
  st.textContent = [
  '#pcard #hudp{width:104px;box-sizing:border-box;border:8px solid transparent;border-left-width:10px;border-right-width:10px;border-image:url(hf/hb/pan.webp) 80 fill/14px stretch;padding:0;filter:drop-shadow(0 2px 3px #0009)}',
  P + '.pl,' + P + '.pl.pn{border:0!important;border-image:none!important;background:none!important;box-shadow:none!important;width:100%!important;min-width:0!important;margin:0!important;padding:0!important;box-sizing:border-box;overflow:visible!important;white-space:nowrap}',
  P + '#pname.pl.pn{font:800 13px/17px Inter,Arial,sans-serif!important;color:#ffe08a;text-align:center;text-shadow:0 1px 2px #000;overflow:hidden!important;text-overflow:ellipsis;padding-bottom:3px!important;border-bottom:1px solid #c9972b88!important}',
  P + '#pname.pl.pn.vipn{transform:none!important;margin-bottom:1px!important;padding:1px 2px 2px!important;border:1px solid #e0b24a!important;border-radius:5px!important;background:linear-gradient(90deg,#0b2a6e,#1f62c8 50%,#0b2a6e)!important;color:#fff4c8!important}',
  P + '#pname.vipn::before,' + P + '#pname.vipn::after{display:none!important}',
  P + '#pname.pl.pn.hpnl{font-size:11px!important;letter-spacing:-.2px}',
  P + '.hprow{position:relative;height:25px;font-size:0!important;line-height:25px!important;color:#fff3cf;cursor:pointer}',
  P + '.hprow b,' + P + '.hprow #pwk{position:absolute;right:0;left:25px;top:0;text-align:center;font:800 14px/25px Inter,Arial,sans-serif!important;text-shadow:0 1px 2px #000}',
  P + '.hprow.hplg b{font-size:11.5px!important}',
  P + '.hprow img.emj{position:absolute;left:0;top:2px;width:23px!important;height:21px!important;object-fit:contain;margin:0!important}',
  P + '#hpherd{height:31px}' + P + '#hpherd .hb{position:absolute;left:0;right:0;bottom:1px;height:5px;margin:0!important}',
  P + '#pwkrow img.emj{display:none!important}' + P + '#pwkrow{background:' + PPL + ' 0 3px/23px 20px no-repeat!important}',
  'body:has(#jfeed) #rcol button[onclick="chatOpen()"]{display:none!important}',
  '#jfeed.hpun::after{content:"";position:absolute;left:10.2%;top:12%;width:12px;height:12px;box-sizing:border-box;border-radius:50%;background:#ff3b30;border:2px solid #fff;pointer-events:none}'
  ].join('');
  document.head.appendChild(st);
  function run(){ try{
    var pi = document.querySelector('#pcard .pi'), nm = document.getElementById('pname'), h = document.getElementById('pherd'), w = document.getElementById('pwkrow');
    if(!pi || !nm || !h || !w) return;
    var box = document.getElementById('hudp'), hr = h.closest('.pl');
    if(!box){ box = document.createElement('div'); box.id = 'hudp'; pi.insertBefore(box, pi.firstChild); hr.id = 'hpherd'; hr.classList.add('hprow'); w.classList.add('hprow'); box.appendChild(nm); box.appendChild(hr); box.appendChild(w); }
    [hr, w].forEach(function(r){ r.classList.toggle('hplg', r.textContent.trim().replace(/[^\d\/]/g, '').length > 7); });
    nm.classList.toggle('hpnl', nm.textContent.trim().length > 9);
    var jf = document.getElementById('jfeed'); if(jf) jf.classList.toggle('hpun', !!document.querySelector('#rcol button[onclick="chatOpen()"] .chdot.on'));
  }catch(e){} }
  run(); setInterval(run, 1500);
})();
