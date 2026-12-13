import { loadCampaign, chapterProgress } from './campaign-data.js';
import { loadSave, writeSave } from './save-system.js';

const style = document.createElement('style');
style.textContent = `
#campaignLayer{position:fixed;inset:0;z-index:20;display:none;background:#080d0beF;padding:env(safe-area-inset-top,12px) 12px env(safe-area-inset-bottom,12px);color:#f5e8c8}
#campaignLayer.open{display:flex;align-items:center;justify-content:center}
#campaignBox{width:min(760px,100%);height:min(88dvh,900px);display:flex;flex-direction:column;background:linear-gradient(145deg,#30291e,#141b16);border:1px solid #c69a45;border-radius:16px;box-shadow:0 18px 70px #000c;overflow:hidden}
#campaignHead{padding:14px 16px;border-bottom:1px solid #8c6c36;display:flex;align-items:center;justify-content:space-between;gap:12px}
#campaignHead h2{font-size:18px;margin:0;color:#f2d18a}
#campaignClose{font-size:22px;min-width:42px;padding:6px}
#campaignProgress{padding:9px 16px;color:#e5d2a7;font-size:12px;border-bottom:1px solid #604b2b}
#campaignProgress progress{width:100%;height:7px;accent-color:#d2a64d;margin-top:6px}
#campaignBody{min-height:0;flex:1;display:grid;grid-template-columns:minmax(150px,38%) 1fr}
#chapterList{overflow:auto;border-right:1px solid #604b2b;padding:8px}
.chapterChoice{display:block;width:100%;text-align:left;margin:4px 0;background:#201f18;border:1px solid #66502d;padding:10px;border-radius:9px;color:#f5e8c8}
.chapterChoice.active{background:#514023;border-color:#e0b85e}
.chapterChoice small{display:block;color:#c9b27d;margin-top:3px}
#chapterDetail{overflow:auto;padding:16px;line-height:1.65}
#chapterDetail h3{color:#f2d18a;margin:0 0 5px}
#chapterDetail .meta{color:#d0b77f;font-size:12px;margin-bottom:14px}
#chapterDetail p{white-space:pre-wrap;margin:0 0 13px}
#chapterDetail .intro{color:#dfcda6;font-size:13px}
#chapterComplete{margin-top:12px}
@media(max-width:560px){#campaignBody{grid-template-columns:1fr;grid-template-rows:minmax(120px,34%) 1fr}#chapterList{display:flex;gap:6px;overflow-x:auto;overflow-y:hidden;border-right:0;border-bottom:1px solid #604b2b}#chapterList .chapterChoice{flex:0 0 170px;align-self:stretch;margin:0}#chapterDetail{padding:13px}}
`;
document.head.append(style);

const layer = document.createElement('section');
layer.id = 'campaignLayer';
layer.setAttribute('role','dialog');
layer.setAttribute('aria-modal','true');
layer.setAttribute('aria-label','Түүхэн аялал');
layer.innerHTML = `
 <div id="campaignBox">
  <header id="campaignHead"><h2>📜 Түүхэн аялал</h2><button id="campaignClose" aria-label="Хаах">×</button></header>
  <div id="campaignProgress">Түүхийн өгөгдөл ачаалж байна…</div>
  <div id="campaignBody"><nav id="chapterList" aria-label="Бүлгүүд"></nav><article id="chapterDetail" aria-live="polite"></article></div>
 </div>`;
document.body.append(layer);

let campaign = null;
let save = loadSave();
let activeId = Math.max(1, Number(save.selectedChapter) || 1);
const $ = id => document.getElementById(id);

function updateProgress(){
 const p = chapterProgress(campaign.chapters, save.completedChapters);
 $('campaignProgress').innerHTML = `Уншсан бүлэг: ${p.completed} / ${p.total}<progress max="${p.total}" value="${p.completed}"></progress>`;
}
function renderList(){
 $('chapterList').replaceChildren();
 campaign.chapters.forEach(ch=>{
  const b=document.createElement('button');
  b.className='chapterChoice'+(ch.id===activeId?' active':'');
  const done=save.completedChapters.includes(ch.id);
  b.innerHTML=`<span>${done?'✓':'○'} ${ch.id}. ${escapeText(ch.title)}</span><small>${escapeText(ch.section)} · ${escapeText(ch.period)}</small>`;
  b.addEventListener('click',()=>{activeId=ch.id;save=writeSave({...save,selectedChapter:activeId});render();});
  $('chapterList').append(b);
 });
}
function renderDetail(){
 const ch=campaign.chapters.find(x=>x.id===activeId)||campaign.chapters[0];
 const detail=$('chapterDetail');detail.replaceChildren();
 const h=document.createElement('h3');h.textContent=ch.title;detail.append(h);
 const meta=document.createElement('div');meta.className='meta';meta.textContent=ch.section+' · '+ch.period;detail.append(meta);
 if(campaign.intro){const intro=document.createElement('p');intro.className='intro';intro.textContent=campaign.intro;detail.append(intro);}
 ch.paragraphs.forEach(t=>{const p=document.createElement('p');p.textContent=t;detail.append(p);});
 const done=save.completedChapters.includes(ch.id);
 const btn=document.createElement('button');btn.id='chapterComplete';btn.textContent=done?'✓ Уншсан':'Бүлгийг уншсан гэж тэмдэглэх';
 btn.addEventListener('click',()=>{
  const completed=new Set(save.completedChapters);
  if(done) completed.delete(ch.id); else completed.add(ch.id);
  save=writeSave({...save,completedChapters:[...completed],selectedChapter:ch.id});
  render();
 });
 detail.append(btn);
}
function escapeText(s){return String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));}
function render(){updateProgress();renderList();renderDetail();}
async function openCampaign(){
 $('campaignProgress').textContent='Түүхийн өгөгдөл ачаалж байна…';
 layer.classList.add('open');
 try{
  campaign ||= await loadCampaign();
  if(!campaign.chapters.length) throw new Error('Түүхийн бүлэг олдсонгүй.');
  activeId=Math.min(Math.max(1,activeId),campaign.chapters.length);
  render();
 }catch(err){
  $('campaignProgress').textContent='Түүхийн өгөгдөл ачаалж чадсангүй.';
  $('chapterDetail').textContent=err.message||'Алдаа гарлаа.';
 }
}
function closeCampaign(){layer.classList.remove('open');}
$('campaignClose').addEventListener('click',closeCampaign);
layer.addEventListener('click',e=>{if(e.target===layer)closeCampaign();});
document.addEventListener('keydown',e=>{if(e.key==='Escape')closeCampaign();});
const openButton=document.getElementById('campaign');
if(openButton) openButton.addEventListener('click',openCampaign);
