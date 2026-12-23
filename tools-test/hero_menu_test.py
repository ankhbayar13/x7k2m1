import asyncio,sys
from playwright.async_api import async_playwright
H="document.querySelectorAll('#splash').forEach(e=>e.remove());document.querySelectorAll('body>*').forEach(e=>{if(e.id!=='modal'&&e.id!=='hs'&&/нэрээ сонгоно|Ойлголоо/.test(e.textContent)&&!/SCRIPT|STYLE/.test(e.tagName))e.style.display='none'});"
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--no-sandbox'])
    for lang in ('mn',):
      c=await b.new_context(viewport={'width':393,'height':1500 if lang=='mn' else 1500},device_scale_factor=2,service_workers='block'); pg=await c.new_page()
      await c.add_init_script("try{localStorage.setItem('dxx_lang','%s')}catch(e){}"%lang)
      await pg.route('**/*',lambda r: r.continue_() if '127.0.0.1' in r.request.url or r.request.url.startswith(('data:','blob:')) else r.abort())
      pg.on('pageerror',lambda e:print('ERR',str(e)[:300])); pg.on('response',lambda r:print('404',r.url[21:]) if r.status==404 else None)
      pg.on('console',lambda m:print('C',m.text[:220]) if m.type=='error' and 'ERR_' not in m.text and 'Failed to fetch' not in m.text else None)
      await pg.goto('http://127.0.0.1:8123/index.html',wait_until='domcontentloaded',timeout=120000); await pg.wait_for_timeout(12000)
      await pg.evaluate("()=>{"+H+"S.pl=30;S.bld.ger=20;S.bld.orders=3;for(const k of ['gold','wood','wool','milk','meat','stone','alt'])S.res[k]=1e9;openM('menu')}"); await pg.wait_for_timeout(2500); await pg.evaluate("()=>{"+H+"}")
      print(lang,await pg.evaluate("[...document.querySelectorAll('#mbody .mna b')].map(b=>b.textContent+':'+Math.round(b.offsetWidth/b.parentNode.offsetWidth*100)).join(', ')"), await pg.evaluate("[...document.querySelectorAll('#mbody .mng>button')].map(b=>b.textContent)"))
      await pg.screenshot(path=f'/tmp/n_{lang}1.png'); await pg.evaluate("()=>{const b=document.querySelector('#modal .box');b.scrollTop=9999}"); await pg.wait_for_timeout(900); await pg.screenshot(path=f'/tmp/n_{lang}2.png')
      if lang=='mn':
        W="[cur,!!document.getElementById('hd'),(document.getElementById('hs')||{}).className,typeof HV2!=='undefined'&&HV2.state.sel]"
        await pg.set_viewport_size({'width':393,'height':800})
        async def t(n,j):
          e=await pg.evaluate("()=>{"+H+"try{"+j+"}catch(e){return ''+e.stack}}"); await pg.wait_for_timeout(1300); print(n,e or '',await pg.evaluate(W))
        await t('no barracks, tap Баатар',"closeM();S.bld.hureo=0;openM('baatar')")
        await t('no barracks heroInfo',"HEROES.slice(0,12).forEach(h=>S.heroes[h.id]=1);heroInfo('jelme')"); await pg.screenshot(path='/tmp/n_h1.png')
        await t('jamInfo',"hsClose();jamInfo()"); await t('taHero',"hsClose();taHero('zev')")
        await t('barracks tap',"hsClose();S.bld.hureo=3;openM('baatar')")
        await t('hlUp',"S.stn=9999;hlUp(HV2.state.sel)"); await t('star',"S.sh[HV2.state.sel]=99;starUp(HV2.state.sel)"); await t('skUp',"skUp(HV2.state.sel,0)")
        r=await pg.evaluate("(async()=>{const o=[];for(const a of ['stats','gear','bio']){const e=document.querySelector('#hs [data-hv=\"'+a+'\"]');if(e){e.click();await new Promise(r=>setTimeout(r,400));o.push(a+':ok')}else o.push(a+':-')}return o})()"); print(r)
        await t('pick',"HV2.state.md=null;hsPick('chinggis')"); await pg.screenshot(path='/tmp/n_h2.png')
        await t('relEq',"S.relics[RELICS[0].id]=2;relEq('chinggis',RELICS[0].id)"); await t('close',"hsClose()"); await t('summon',"openM('summon')"); await t('shop',"closeM();openM('shop')"); await t('res dot',"closeM();localStorage.setItem('dxx_mgon','1');openM('menu')"); print(await pg.evaluate("document.querySelectorAll('#mbody .mnc').length")); print('b_', await pg.evaluate("performance.getEntriesByType('resource').filter(e=>/menu.bin|hf.b_|mn_/.test(e.name)).map(e=>e.name)"))
      await c.close()
    await b.close()
asyncio.run(main())
