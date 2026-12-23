import asyncio
from playwright.async_api import async_playwright
D="""async()=>{ openM('menu'); await new Promise(r=>setTimeout(r,1000)); const o={}; document.querySelectorAll('#mbody .mnx,#mbody .mnc').forEach(t=>{const a=t.querySelector('img');const e=t.querySelector('em');if(a&&(t.classList.contains('mdot')||e))o[a.alt]=e?e.textContent:'dot'}); return JSON.stringify(o); }"""
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--no-sandbox'])
    c=await b.new_context(viewport={'width':393,'height':1400},device_scale_factor=2,service_workers='block'); pg=await c.new_page()
    pg.on('pageerror',lambda e:print('ERR',str(e)[:200]))
    await pg.route('**/*',lambda r: r.continue_() if '127.0.0.1' in r.request.url or r.request.url.startswith(('data:','blob:')) else r.abort())
    await pg.goto('http://127.0.0.1:8123/index.html',wait_until='domcontentloaded',timeout=120000); await pg.wait_for_timeout(11000)
    async def t(n,js):
      r=await pg.evaluate("()=>{"+js+"}"); print(n,r if r is not None else '',await pg.evaluate(D))
    K="document.querySelectorAll('#splash').forEach(e=>e.remove());document.querySelectorAll('body>*').forEach(e=>{if(e.id!=='modal'&&/нэрээ сонгоно/.test(e.textContent)&&e.tagName!=='SCRIPT')e.style.display='none'});"
    await t('init',K+"S.pl=30;S.bld.ger=20;S.bld.hureo=5;S.bld.orders=3;S.won=3;const h=HEROES[0].id;S.heroes[h]=1;for(const k of ['gold','wood','wool','milk','meat','stone','alt'])S.res[k]=1e9;cpInit();S.camp={done:{},join:{0:1}};S.stm={v:75,t:Date.now(),fr:0};return [CAMP.length,admOn(),TECH.length]")
    await pg.screenshot(path='/tmp/m1.png')
    await t('camp all done',"for(let c=0;c<CAMP.length;c++){S.camp.join[c]=1;for(let s=0;s<CSN(c);s++)S.camp.done[c+':'+s]=1}")
    await t('won=7',"S.won=7")
    await t('no raids left',"dqInit();S.dq.dn=3"); await t('raids back',"S.dq.dn=0")
    await t('poor',"for(const k in S.res)S.res[k]=0"); await t('rich',"for(const k of ['gold','wood','wool','milk','meat','stone','alt'])S.res[k]=1e9")
    await t('opened res',"openM('res');return cur"); await t('research finished',"rsInit();S.rs.done.e1=1")
    await t('only eA/mA/cA unmet',"TECH.forEach(x=>S.rs.done[x.id]=1);['e8','e9','eA','eB'].forEach(k=>delete S.rs.done[k]);S.rs.s2=1;S.rs.cur={id:'e8',left:1e6,tot:1e6}")
    await t('opened dain',"openM('dain');return cur"); await t('opened naadam',"openM('naadam');return cur")
    await b.close()
asyncio.run(main())
