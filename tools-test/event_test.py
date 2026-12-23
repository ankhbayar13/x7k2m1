import asyncio
from playwright.async_api import async_playwright
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--no-sandbox'])
    c=await b.new_context(viewport={'width':393,'height':1500},device_scale_factor=2,service_workers='block')
    pg=await c.new_page()
    await pg.route('**/*',lambda r: r.continue_() if '127.0.0.1' in r.request.url or r.request.url.startswith(('data:','blob:')) else r.abort())
    await pg.goto('http://127.0.0.1:8123/index.html',wait_until='domcontentloaded',timeout=120000)
    await pg.wait_for_timeout(9000)
    print(await pg.evaluate("""()=>{ document.querySelectorAll('#splash').forEach(e=>e.remove()); obOpen(); const o=__ob.S(); o.c=5;o.g=[0,1,2];o.p=350;o.m=[0]; if(o.q){o.q[0]=10;o.q[1]=5;}
      __ob.setBoard([{n:'Бат',p:900,t:1},{n:'Сараа',p:700,t:2},{n:'Дорж',p:500,t:3},{n:'Туяа',p:200,t:4}]); return !!document.getElementById('obw')}"""))
    J="(s)=>{const r=document.getElementById('obw').shadowRoot; const e=r.querySelector(s); if(e) e.click(); return !!e}"
    KL="()=>document.querySelectorAll('body>*').forEach(e=>{if(e.id!=='obw'&&/нэрээ сонгоно/.test(e.textContent)&&e.tagName!=='SCRIPT')e.style.display='none'})"
    await pg.evaluate(KL)
    for i in range(4):
      print(i,await pg.evaluate(J,f'[data-t="{i}"]')); await pg.wait_for_timeout(700)
      print(await pg.evaluate("()=>{const r=document.getElementById('obw').shadowRoot;const m={};r.querySelectorAll('*').forEach(e=>{const s=getComputedStyle(e),u=(s.borderImageSource+s.backgroundImage).match(/[\\w]+\\.webp/g);if(u&&!e.matches('main,.bm'))u.forEach(k=>{const q=e.getBoundingClientRect();const n=k+' .'+e.className+' '+Math.round(q.width)+'x'+Math.round(q.height);m[n]=(m[n]||0)+1})});return m}"))
      await pg.evaluate(KL); await pg.screenshot(path=f'/tmp/e{i}.png')
    await pg.evaluate(J,'[data-t="0"]'); await pg.evaluate(J,'[data-g="6"]'); await pg.wait_for_timeout(1500); await pg.screenshot(path='/tmp/e4.png')
    await b.close()
asyncio.run(main())
