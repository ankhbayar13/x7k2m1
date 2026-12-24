/* hv2.js — Баатрын шинэ дэлгэц (хэвтээ байрлал).
   Зүүн талд баатрын жагсаалт (зэрэглэлээр шүүх, түгжээтэй хэсэг, улаан цэг),
   төвд баатрын бүтэн зураг, хажууд нь Үзүүлэлт / Түвшин / Дэлгэрэнгүй товч,
   баруун талд нэр, 3 шошго, 4 ур чадвар (Ид шидийн чулуугаар ахиулна), хэлтэрхийн цагираг, «Од нэмэх» товч.
   Тоглоомын өгөгдөл, функцийг (starUp, hlUp, skUp, heroSkills, heroPowerEff ...) шууд ашиглана — шинэ хадгалалт үүсгэхгүй.
   Хуучин босоо дэлгэцийг 2026-12-23-нд бүрэн хассан. */
(function(){
  if(typeof HEROES==='undefined'||typeof heroInfo!=='function'||typeof window.hsOpen!=='function') return;
  const st=document.createElement('style'); st.id='hv2css'; st.textContent=`
#hs.hv2{display:block;background:#140a04;font:16px/1.35 system-ui,-apple-system,"Segoe UI",sans-serif;color:#fff3d6;user-select:none;-webkit-user-select:none}
#hs.hv2:before{display:none}
#hs.hv2 button{font:inherit;color:inherit;cursor:pointer;-webkit-tap-highlight-color:transparent}
#hs.hv2 .hv-wrap{position:absolute;left:0;top:0;overflow:hidden}
#hs.hv2 .hv-cv{position:absolute;left:0;top:0;height:540px;transform-origin:0 0;overflow:hidden;background:#3a1a08 url(hf/camp.webp) 60% 50%/cover no-repeat}
#hs.hv2 .hv-cv:before{content:"";position:absolute;inset:0;background:linear-gradient(90deg,#000c 0,#0006 18%,#0000 35%,#0000 62%,#0007 76%,#000a),linear-gradient(#0008,#0000 18%,#0000 70%,#0009);pointer-events:none}
#hs.hv2 .hs-bk.hv-bk{position:absolute;left:10px;top:8px;z-index:4;width:64px;height:48px;border:0;border-radius:0;background:none;padding:0;box-shadow:none}
#hs.hv2 .hv-bk svg{width:100%;height:100%;filter:drop-shadow(0 2px 3px #000a)}
#hs.hv2 .hv-ttl{position:absolute;left:56px;top:10px;z-index:3;height:44px;width:300px;padding:0 0 0 30px;display:flex;align-items:center;gap:14px;background:linear-gradient(90deg,#7a3e10ee,#b7661cdd 40%,#7a3e1099 80%,#0000);border-top:2px solid #ffd27a;border-bottom:2px solid #8a4a14;clip-path:polygon(0 0,100% 0,88% 100%,0 100%)}
#hs.hv2 .hv-ttl b{font:700 26px/1 Georgia,serif;color:#fff1c2;text-shadow:0 2px 0 #5a2600}
#hs.hv2 .hv-ttl span{font:800 15px system-ui,sans-serif;color:#ffe3a0}
#hs.hv2 .hv-tr{position:absolute;right:10px;top:8px;z-index:4;display:flex;gap:8px}
#hs.hv2 .hv-tb{height:40px;padding:0 14px;border-radius:10px;border:2px solid #f0c45a;background:linear-gradient(#6a4420,#2c1a0a);font:800 15px system-ui,sans-serif;color:#ffe9a8;box-shadow:0 2px 6px #000a}
#hs.hv2 .hv-tb.r{background:linear-gradient(#e0402e,#8c180e);color:#fff2c8}
#hs.hv2 .hv-lst{position:absolute;left:8px;top:62px;bottom:8px;width:196px;z-index:3;display:flex;flex-direction:column;background:linear-gradient(#2a1406e6,#1a0c04ee);border:2px solid #a8742a;border-radius:10px;box-shadow:inset 0 0 14px #000b,0 4px 12px #000b}
#hs.hv2 .hv-lh{flex:none;display:flex;align-items:center;gap:6px;padding:6px 6px 4px}
#hs.hv2 .hv-cnt{flex:none;display:flex;align-items:center;gap:4px;font:800 16px system-ui,sans-serif;color:#ffe3a0}
#hs.hv2 .hv-cnt svg{width:18px;height:18px}
#hs.hv2 .hv-flt{position:relative;flex:1}
#hs.hv2 .hv-flt>button{width:100%;height:34px;border-radius:6px;border:1.5px solid #c9973a;background:linear-gradient(#5a3a1a,#2b190a);font:800 15px system-ui,sans-serif;color:#ffe3a0;display:flex;align-items:center;justify-content:center;gap:6px}
#hs.hv2 .hv-flt>button:after{content:"";border:6px solid transparent;border-top-color:#ffd24a;margin-top:6px}
#hs.hv2 .hv-dd{position:absolute;left:0;right:0;top:38px;z-index:9;background:#2a1709fa;border:2px solid #f0c45a;border-radius:10px;padding:5px;box-shadow:0 8px 20px #000c;display:grid;gap:4px}
#hs.hv2 .hv-dd button{height:38px;border-radius:7px;border:1.5px solid #6b4a24;background:#3a2412;color:#e8d6a8;font-weight:800}
#hs.hv2 .hv-dd button.on{background:linear-gradient(#ffd24a,#d99a1a);color:#2b1d12;border-color:#ffe27a}
#hs.hv2 .hv-sc{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;padding:4px 4px 10px;scrollbar-width:none;-webkit-overflow-scrolling:touch;display:grid;grid-template-columns:1fr 1fr;align-content:start;gap:6px 4px}
#hs.hv2 .hv-sc::-webkit-scrollbar{display:none}
#hs.hv2 .hs-c.hv-hx{position:relative;display:block;width:100%;aspect-ratio:auto;padding:0 0 4px;border:0;background:none;text-align:center;filter:none;box-shadow:none}
#hs.hv2 .hs-c.hv-hx:after{display:none}
#hs.hv2 .hv-hx .o{position:relative;display:block;width:84px;height:94px;margin:0 auto;clip-path:polygon(50% 0,100% 24%,100% 76%,50% 100%,0 76%,0 24%);background:linear-gradient(var(--g));padding:4px}
#hs.hv2 .hv-hx .o img{display:block;width:100%;height:100%;object-fit:cover;object-position:50% 25%;clip-path:polygon(50% 0,100% 24%,100% 76%,50% 100%,0 76%,0 24%);background:radial-gradient(#6a4422,#1a0d04)}
#hs.hv2 .hv-hx.hn .o{background:linear-gradient(#8a8a8a,#3a3a3a)}
#hs.hv2 .hv-hx.hn .o img{filter:grayscale(1) brightness(.5)}
#hs.hv2 .hv-hx.sel .o{background:linear-gradient(#fff6c0,#ffb82c)}
#hs.hv2 .hs-c.hv-hx.sel{filter:drop-shadow(0 0 6px #ffb82c)}
#hs.hv2 .hv-hx .lv{position:absolute;left:50%;top:72px;transform:translateX(-50%);min-width:30px;height:24px;padding:0 5px;border-radius:12px;background:radial-gradient(#3fae4a,#155a1c);border:2px solid #b8f0a0;font:900 13px/20px system-ui,sans-serif;color:#fff;text-shadow:0 1px 1px #000}
#hs.hv2 .hv-hx .dm{display:block;height:14px;margin-top:2px;font-size:11px;line-height:14px;letter-spacing:1px;color:#ffffff30}
#hs.hv2 .hv-hx .dm i,#hs.hv2 .hv-st i{font-style:normal}#hs.hv2 .hv-hx .dm i.on{color:#9fd4ff;text-shadow:0 0 4px #4aa8ff}
#hs.hv2 .hv-hx .rr{position:absolute;left:4px;top:8px;z-index:2;font:900 12px/1 system-ui,sans-serif;font-style:normal;padding:3px 5px;border-radius:5px;background:linear-gradient(var(--g));color:#fff;box-shadow:0 0 0 1px #fff9;text-shadow:0 1px 1px #0008}
#hs.hv2 .hv-hx .nw{position:absolute;right:2px;top:22px;z-index:2;font:900 10px/1 system-ui,sans-serif;font-style:normal;padding:3px 4px;border-radius:5px;background:#e0402e;color:#fff}
#hs.hv2 .hv-hx .sh{display:block;margin-top:2px;font:800 13px/16px system-ui,sans-serif;color:#e8e0d0;text-shadow:0 1px 2px #000}
#hs.hv2 .hv-dot{position:absolute;z-index:2;width:14px;height:14px;border-radius:50%;background:#ff4a3a;box-shadow:0 0 0 2px #fff,0 0 6px #ff4a3a}
#hs.hv2 .hv-hx .hv-dot{right:10px;top:2px}
#hs.hv2 .hv-sep{grid-column:1/-1;margin:4px 0;padding:5px 0;text-align:center;font:800 15px system-ui,sans-serif;color:#fff;background:linear-gradient(90deg,#0000,#000c 20%,#000c 80%,#0000)}
#hs.hv2 .hv-rd{flex:none;display:flex;align-items:center;gap:8px;height:38px;padding:0 8px;border-top:1px solid #c9973a55;font:700 14px system-ui,sans-serif;color:#ffb0a0;background:#0007;border-radius:0 0 8px 8px}
#hs.hv2 .hv-rd input{flex:none;width:20px;height:20px;margin:0;accent-color:#e0402e}
#hs.hv2 .hv-hero{position:absolute;top:0;bottom:0;z-index:2}
#hs.hv2 .hv-art{position:absolute;left:0;right:0;bottom:40px;width:100%;height:430px;max-width:none;max-height:none;object-fit:contain;object-position:50% 100%;filter:drop-shadow(0 10px 10px #000c);transform-origin:50% 100%;animation:hvbr 4s ease-in-out infinite}
#hs.hv2 .hv-art.pt{left:50%;right:auto;height:280px;width:280px;margin-left:-140px;object-fit:cover;bottom:70px;border:3px solid #e3b24a;border-radius:18px;image-rendering:pixelated}
#hs.hv2 .hv-art.no{filter:grayscale(1) brightness(.35) drop-shadow(0 10px 10px #000c)}
@keyframes hvbr{0%,100%{transform:scale(1)}50%{transform:scale(1.01,1.016)}}
#hs.hv2 .hv-lvb{position:absolute;left:50%;bottom:4px;z-index:3;transform:translateX(-50%);white-space:nowrap;font:800 16px system-ui,sans-serif;color:#fff;padding:3px 12px;border-radius:12px;background:#000c;border:1.5px solid #f0c45a}
#hs.hv2 .hv-st{color:#ffffff40;letter-spacing:1px;margin-left:4px}#hs.hv2 .hv-st i.on{color:#ffd35a}
#hs.hv2 .hv-pw{position:absolute;right:18px;top:6px;z-index:5;white-space:nowrap;font:800 22px/28px system-ui,sans-serif;color:#ffe27a;text-shadow:0 2px 2px #000,0 0 8px #000}
#hs.hv2 .hv-rb{position:absolute;z-index:3;width:88px;border:0;background:none;padding:0;text-align:center}
#hs.hv2 .hv-rb .c{display:flex;align-items:center;justify-content:center;width:56px;height:56px;margin:0 auto;border-radius:50%;background:radial-gradient(#4a3a2a,#1a1008);border:3px solid #c9973a;box-shadow:0 0 0 2px #2a1a0a,0 3px 8px #000b}
#hs.hv2 .hv-rb .c svg{width:30px;height:30px}
#hs.hv2 .hv-rb small{display:block;margin-top:2px;font:800 13px/1.1 system-ui,sans-serif;color:#ffe3a0;text-shadow:0 1px 2px #000,0 0 4px #000}
#hs.hv2 .hv-rb .hv-dot{right:14px;top:0}
#hs.hv2 .hv-rp{position:absolute;right:0;top:40px;bottom:0;z-index:3;padding:16px 22px 0 26px;background:linear-gradient(90deg,#4a1e0600,#5a2808b8 14%,#4a2008d8 50%,#3a1806e6);border-top:2px solid #e8a84a99}
#hs.hv2 .hv-rp:before{content:"";position:absolute;left:14px;top:-2px;width:70%;height:2px;background:linear-gradient(90deg,#0000,#ffe0a0,#0000)}
#hs.hv2 .hv-rp:after{content:"";position:absolute;left:46%;top:-9px;width:16px;height:16px;transform:rotate(45deg);background:#3a1806;border:2px solid #ffd27a}
#hs.hv2 .hv-nm{display:flex;align-items:center;gap:8px}
#hs.hv2 .hv-nm .r{flex:none;font:900 15px/1 system-ui,sans-serif;font-style:normal;padding:4px 7px;border-radius:6px;background:linear-gradient(var(--g));color:#fff;border:1.5px solid #fff8}
#hs.hv2 .hv-nm b{font:700 30px/1.1 Georgia,serif;color:#ff9a3a;text-shadow:0 2px 0 #3a1200,0 0 10px #000;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#hs.hv2 .hv-tags{display:flex;flex-wrap:wrap;gap:4px 12px;margin-top:6px}
#hs.hv2 .hv-tags span{display:flex;align-items:center;gap:4px;font:700 14px/1.2 system-ui,sans-serif;color:#fff;white-space:nowrap;text-shadow:0 1px 2px #000,0 0 6px #000}
#hs.hv2 .hv-tags svg{flex:none;width:16px;height:16px}
#hs.hv2 .hv-lb{margin:10px 0 6px;font:700 15px system-ui,sans-serif;color:#f3dcb0;text-shadow:0 1px 2px #000}
#hs.hv2 .hv-sks{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:8px}
#hs.hv2 .hv-sk{position:relative;padding:0;border:0;background:none;text-align:center}
#hs.hv2 .hv-sk .ic{position:relative;display:block;width:62px;height:62px;margin:0 auto;border-radius:50%;overflow:hidden;border:3px solid #c9973a;box-shadow:0 0 0 2px #2a1000,0 3px 8px #000b;background:#2a1709}
#hs.hv2 .hv-sk .ic img{width:100%;height:100%;object-fit:cover;display:block}
#hs.hv2 .hv-sk.lock .ic img{filter:grayscale(1) brightness(.5)}
#hs.hv2 .hv-sk .lk{position:absolute;inset:0;display:flex;align-items:center;justify-content:center}
#hs.hv2 .hv-sk .lk svg{width:26px;height:26px;filter:drop-shadow(0 1px 2px #000)}
#hs.hv2 .hv-sk .l{position:absolute;right:2px;top:-2px;font:900 12px/1 system-ui,sans-serif;font-style:normal;padding:3px 5px;border-radius:7px;background:#2a1709;border:1.5px solid #f0c45a;color:#ffe3a0}
#hs.hv2 .hv-sk .hv-dot{left:4px;top:-2px}
#hs.hv2 .hv-sk small{display:block;margin-top:3px;font:700 12px/1.1 system-ui,sans-serif;color:#fff;text-shadow:0 1px 2px #000;white-space:nowrap}
#hs.hv2 .hv-sk.aw .ic{border-color:#ffd24a;box-shadow:0 0 0 2px #2a1000,0 0 12px #ffb82c}
#hs.hv2 .hv-ring{position:relative;width:112px;height:112px;margin:12px auto 0}
#hs.hv2 .hv-ring svg{position:absolute;inset:0;transform:rotate(-90deg)}
#hs.hv2 .hv-ring img{position:absolute;left:18px;top:18px;width:76px;height:76px;border-radius:50%;object-fit:cover;border:2px solid #c9973a}
#hs.hv2 .hv-ring .pz{position:absolute;right:4px;bottom:6px;width:32px;height:32px}
#hs.hv2 .hv-c2{margin-top:2px;text-align:center;font:900 17px system-ui,sans-serif}#hs.hv2 .hv-c2 em{font-style:normal;color:#ff5a4a}
#hs.hv2 .hv-shl{text-align:center;font:700 14px system-ui,sans-serif;color:#f3dcb0;text-shadow:0 1px 2px #000}
#hs.hv2 .hv-go{position:absolute;right:22px;bottom:14px;width:220px;height:54px;border:0;padding:0;clip-path:polygon(6% 0,100% 0,94% 100%,0 100%);background:linear-gradient(#ffe48a,#e0a22a 55%,#b9741a);font:700 23px/54px Georgia,serif;color:#5a2a00;text-shadow:0 1px 0 #fff8;box-shadow:inset 0 2px 0 #fff8}
#hs.hv2 .hv-go[disabled]{filter:grayscale(.85) brightness(.7)}
#hs.hv2 .hv-md{position:absolute;inset:0;z-index:20;background:#0009;display:flex;align-items:center;justify-content:center}
#hs.hv2 .hv-bx{position:relative;width:470px;max-height:510px;overflow:auto;padding:18px 20px 16px;background:linear-gradient(#3a2210f8,#1e1006fa);border:2px solid #f0c45a;border-radius:12px;box-shadow:0 10px 30px #000d}
#hs.hv2 .hv-bx h3{margin:0 46px 6px 0;font:700 25px/1.1 Georgia,serif;color:#ffd770}
#hs.hv2 .hv-bx .m{font:800 14px system-ui,sans-serif;color:#ffb85a;margin-bottom:8px}
#hs.hv2 .hv-bx p{margin:0;font-size:16px;line-height:1.45;color:#f3e6c8}
#hs.hv2 .hv-x{position:absolute;right:8px;top:8px;width:44px;height:44px;border-radius:50%;border:2px solid #c9973a;background:#2a1709;font:900 20px/1 system-ui,sans-serif;color:#ffe3a0}
#hs.hv2 .hv-big{display:flex;align-items:baseline;justify-content:space-between;padding-bottom:8px;margin-bottom:6px;border-bottom:1px solid #c9973a55}
#hs.hv2 .hv-big span{font:700 15px system-ui,sans-serif;color:#e3cfa3}
#hs.hv2 .hv-big b{font:700 32px/1 Georgia,serif;color:#ffd770}
#hs.hv2 .hv-row{display:grid;grid-template-columns:5.2em minmax(0,1fr) 5.4em;align-items:center;gap:10px;margin:7px 0}
#hs.hv2 .hv-row span{font:700 15px system-ui,sans-serif;color:#e3cfa3}
#hs.hv2 .hv-row b{font:800 16px system-ui,sans-serif;text-align:right}
#hs.hv2 .hv-bar{height:12px;border-radius:6px;background:#0009;box-shadow:inset 0 0 0 1px #c9973a55;overflow:hidden}
#hs.hv2 .hv-bar i{display:block;height:100%;border-radius:6px;background:linear-gradient(90deg,#b5680f,#ffd24a)}
#hs.hv2 .hv-bar.r i{background:linear-gradient(90deg,#8c180e,#ff6a4a)}#hs.hv2 .hv-bar.g i{background:linear-gradient(90deg,#2f7a3a,#8fe08a)}#hs.hv2 .hv-bar.b i{background:linear-gradient(90deg,#2b5fa8,#62aef5)}
#hs.hv2 .hv-kv{display:flex;justify-content:space-between;gap:10px;padding:6px 0;border-top:1px solid #c9973a33;font-size:15px}
#hs.hv2 .hv-kv span{color:#e3cfa3}#hs.hv2 .hv-kv b{text-align:right}
#hs.hv2 .hv-nx{text-decoration:none;color:#8fe08a}
#hs.hv2 .hv-btn{display:block;width:100%;min-height:50px;margin-top:12px;border-radius:10px;border:2px solid #ffe27a;background:linear-gradient(#ffd24a,#d99a1a);color:#3a1e00;font:800 17px system-ui,sans-serif}
#hs.hv2 .hv-btn[disabled]{filter:grayscale(.85) brightness(.7)}
#hs.hv2 .hv-stn{height:24px;width:24px;vertical-align:-6px}
#hs.hv2 .hv-slv{display:grid;grid-template-columns:auto auto minmax(0,1fr);align-items:center;gap:8px;margin:12px 0 4px}#hs.hv2 .hv-slv b{font:800 20px system-ui,sans-serif;color:#ffd770}#hs.hv2 .hv-slv span{color:#e3cfa3;font-weight:700}
#hs.hv2 .hv-need{margin-top:12px;padding:10px;border-radius:10px;background:#0007;border:1px solid #c9973a66;text-align:center;font-weight:700;color:#ffcf8a}
#hs.hv2 .hv-stl{margin-top:8px;text-align:center;font-size:15px;color:#e3cfa3}
#hs.hv2 .hv-lk{margin-top:10px;padding:10px 12px 12px;border-radius:10px;background:#0008;border:1px solid #ff9a4a88}
#hs.hv2 .hv-lkt{text-align:center;font:800 15px system-ui,sans-serif;color:#ffb07a}#hs.hv2 .hv-lkt b{color:#ff8a5a}
#hs.hv2 .hv-lk .hv-btn{min-height:42px;margin-top:8px;font-size:15px}
#hs.hv2 .hv-lks{margin-top:10px;text-align:center;font:700 14px system-ui,sans-serif;color:#ffe3a0}
#hs.hv2 .hv-lkb{display:grid;grid-template-columns:1fr 1fr;gap:8px}#hs.hv2 .hv-lkb .hv-btn{margin-top:6px}
#hs.hv2 .hv-bx.wide{width:840px;max-height:520px}
#hs.hv2 .hv-gw{display:grid;grid-template-columns:200px minmax(0,1fr);gap:18px}
#hs.hv2 .hv-gl{text-align:center}#hs.hv2 .hv-gl>img{width:150px;height:150px;border-radius:14px;object-fit:cover;border:2px solid #c9973a}#hs.hv2 .hv-gl>b{display:block;margin:4px 0;font:700 20px Georgia,serif;color:#ff9a3a}
#hs.hv2 .hv-btn.sm2{min-height:42px;font-size:14px;background:linear-gradient(#6a4420,#2c1a0a);color:#ffe9a8;border-color:#c9973a}
#hs.hv2 .hv-gh{margin:4px 0 8px;font:800 17px system-ui,sans-serif;color:#ffd770}
#hs.hv2 .hv-gs{display:grid;grid-template-columns:repeat(3,96px);gap:10px;margin-bottom:12px}#hs.hv2 .hv-gs.g5{grid-template-columns:repeat(5,minmax(0,1fr))}
#hs.hv2 .hv-gs .hv-rs{width:auto;height:auto;min-height:92px;flex-direction:column;gap:4px;padding:6px 2px}
#hs.hv2 .hv-gs .hv-rs small{font:700 12px/1.1 system-ui,sans-serif;color:#f3dcb0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:100%}
#hs.hv2 .hv-gli{max-height:300px;overflow-y:auto;display:grid;gap:6px;padding-right:4px}
#hs.hv2 .hv-it{display:grid;grid-template-columns:auto minmax(0,1fr) auto;align-items:center;gap:10px;padding:6px 8px;border-radius:10px;background:#0006;border:1px solid #c9973a44}
#hs.hv2 .hv-it b{display:block;font:800 15px/1.2 system-ui,sans-serif;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}#hs.hv2 .hv-it small{display:block;font-size:13px;color:#e3cfa3}
#hs.hv2 .hv-it button{min-width:84px;height:40px;border-radius:9px;border:2px solid #ffe27a;background:linear-gradient(#ffd24a,#d99a1a);color:#3a1e00;font:800 14px system-ui,sans-serif}
#hs.hv2 .hv-it button.off{background:linear-gradient(#6a4420,#2c1a0a);color:#ffe9a8;border-color:#c9973a}
#hs.hv2 .hv-gb{display:grid;grid-template-columns:1fr 140px;gap:10px}#hs.hv2 .hv-gb .hv-btn{margin-top:10px}#hs.hv2 .hv-btn.dk{background:linear-gradient(#6a4420,#2c1a0a);color:#ffe9a8;border-color:#c9973a}
#hs.hv2 .hv-it.up{background:#2a3a1a66;border-color:#8fe08a55}#hs.hv2 .hv-upt{font:800 15px system-ui,sans-serif}#hs.hv2 .hv-it button[disabled]{filter:grayscale(.85) brightness(.7)}
#hs.hv2 .hv-rel{position:absolute;top:66px;z-index:3;display:grid;gap:8px;justify-items:center}
#hs.hv2 .hv-rel small{font:800 13px system-ui,sans-serif;color:#ffe3a0;text-shadow:0 1px 2px #000,0 0 4px #000}
#hs.hv2 .hv-rs{display:flex;align-items:center;justify-content:center;width:58px;height:58px;padding:0;border-radius:12px;border:2px solid #c9973a;background:linear-gradient(#3e2410cc,#190d04dd);box-shadow:inset 0 0 8px #000a,0 2px 5px #000a}
#hs.hv2 .hv-rs b{font:900 28px/1 system-ui,sans-serif;color:#ffe3a0aa}
#hs.hv2 .hv-rs.on{border-color:#ffd770;box-shadow:0 0 8px #ffb82c88,inset 0 0 8px #000a}
/* 2026-12-23: эзний загвар, AI зургууд hf/hb/ (ард зураг, хавтан, самбар, зургаан өнцөгт хүрээ, дугуй товч, од) */
#hs.hv2 .hv-cv{background:#1a120c url(hf/hb/bg.webp?v=1) 50% 100%/cover no-repeat}#hs.hv2 .hv-cv:before{background:linear-gradient(90deg,#0009 0,#0000 24%,#0000 64%,#0a060470 76%,#0a060470 90%,#0a060420),linear-gradient(#0006,#0000 16%,#0000 82%,#0006)}
#hs.hv2 .hv-ttl{left:34px;top:4px;width:300px;height:62px;padding:0 0 3px 62px;background:url(hf/hb/ttl.webp?v=1) center/100% 100% no-repeat;border:0;clip-path:none}#hs.hv2 .hv-ttl b{font:700 27px/1 Georgia,"Times New Roman",serif;background:linear-gradient(#fff3c8,#f8d58a 55%,#dba145);-webkit-background-clip:text;background-clip:text;color:transparent;text-shadow:none;filter:drop-shadow(0 2px 1px #000)}
#hs.hv2 .hs-bk.hv-bk{left:12px;top:2px;width:66px;height:66px;border:0!important;border-image:none!important;background:url(hf/hb/back.webp?v=1) center/100% 100% no-repeat!important;filter:drop-shadow(0 3px 5px #000b)}#hs.hv2 .hv-bk>*{opacity:0}
#hs.hv2 .hv-lst{top:70px;bottom:5px;width:216px;padding:12px 11px 7px;border:0;border-radius:0;box-shadow:none;background:none}#hs.hv2 .hv-lst:before{content:"";position:absolute;inset:0;z-index:-1;border-style:solid;border-width:32px;border-image:url(hf/hb/pan.webp?v=1) 84 fill/32px stretch;filter:drop-shadow(0 4px 10px #000b)}
#hs.hv2 .hv-lh{padding:5px 5px 6px 8px;gap:8px}#hs.hv2 .hv-cnt{font:800 18px Inter,system-ui,sans-serif}#hs.hv2 .hv-cnt svg{width:20px;height:20px}#hs.hv2 .hv-flt>button{height:32px;border-radius:9px;border:1.5px solid #c99a4a;background:linear-gradient(#4a321c,#24160b);font:800 15px Inter,system-ui,sans-serif}
#hs.hv2 .hv-sc{gap:6px 4px;padding-top:2px}#hs.hv2 .hv-hx .o{width:92px;height:120px;padding:0;clip-path:none;background:none!important}#hs.hv2 .hv-hx .o img{position:absolute;left:10%;top:14%;width:80%;height:72%;background:radial-gradient(#5a4632,#150d07)}
#hs.hv2 .hv-hx .o:after{content:"";position:absolute;inset:0;background:url(hf/hb/f1.webp?v=1) center/100% 100% no-repeat;filter:drop-shadow(0 2px 3px #000a)}#hs.hv2 .hv-hx.hg2 .o:after{background-image:url(hf/hb/f2.webp?v=1)}#hs.hv2 .hv-hx.hg3 .o:after{background-image:url(hf/hb/f3.webp?v=1)}#hs.hv2 .hv-hx.hg4 .o:after{background-image:url(hf/hb/f4.webp?v=1)}#hs.hv2 .hv-hx.hg5 .o:after{background-image:url(hf/hb/f5.webp?v=1)}#hs.hv2 .hv-hx.hn .o:after{filter:grayscale(1) brightness(.55)}
#hs.hv2 .hs-c.hv-hx.sel{filter:brightness(1.12) drop-shadow(0 0 5px #ffc12c) drop-shadow(0 0 9px #ffa51c)}#hs.hv2 .hv-hx .rr.grk{width:34px!important;height:34px!important;left:0!important;top:4px!important}#hs.hv2 .hv-hx .hv-dot{right:6px;top:12px}#hs.hv2 .hv-hx .nw{top:36px}
#hs.hv2 .hv-hx .lv{top:94px;height:22px;min-width:32px;border:1.5px solid #a6e6a6;background:linear-gradient(#2f8a4a,#0f4a24);font:900 13px/19px Inter,system-ui,sans-serif}#hs.hv2 .hv-hx .dm{margin-top:0;font-size:12px;letter-spacing:.5px}#hs.hv2 .hv-hx .dm i.on{color:#6fc0ff;text-shadow:0 1px 1px #000,0 0 5px #2f8fff}
#hs.hv2 .hv-rd{height:34px;margin:0 8px 2px;padding:0 2px;border-top:1px solid #b9803a88;border-radius:0;background:none;color:#f3dfb0;font:700 14.5px Inter,system-ui,sans-serif;white-space:nowrap}
#hs.hv2 .hv-lvb{display:flex;align-items:center;gap:7px;bottom:5px;height:38px;padding:0 5px;border-radius:0;background:none;border-style:solid;border-color:transparent;border-width:0 19px;border-image:url(hf/hb/lvb.webp?v=1) 0 66 fill/0 19px stretch;font:900 18px/38px Inter,system-ui,sans-serif}
#hs.hv2 .hv-st{display:flex;gap:2px;margin:0;font-size:0}#hs.hv2 .hv-st i{width:23px;height:23px;background:url(hf/hb/st0.webp?v=1) center/100% 100%}#hs.hv2 .hv-st i.on{background-image:url(hf/hb/st1.webp?v=1)}
#hs.hv2 .hv-pw{top:5px;right:26px;font:900 23px/30px Inter,system-ui,sans-serif;color:#ffe08a}
#hs.hv2 .hv-rb .c{width:62px;height:62px;border:0;box-shadow:none;background:url(hf/hb/i1.webp?v=1) center/100% 100% no-repeat;filter:drop-shadow(0 3px 5px #000b)}#hs.hv2 .hv-rb .c svg{display:none}#hs.hv2 .hv-rb .c.i2{background-image:url(hf/hb/i2.webp?v=1)}#hs.hv2 .hv-rb .c.i3{background-image:url(hf/hb/i3.webp?v=1)}#hs.hv2 .hv-rb small{margin-top:1px;font:800 13.5px/1.1 Inter,system-ui,sans-serif;color:#ffe9b8}
#hs.hv2 .hv-rp{top:44px;padding:18px 26px 0 30px;background:linear-gradient(90deg,#1a100a00,#1a100a8c 13%,#1a100a8c 62%,#140c0722);-webkit-mask-image:none;mask-image:none;border-top:0}#hs.hv2 .hv-rp:before{left:0;top:0;width:100%;height:2px;background:linear-gradient(90deg,#0000,#e8b75a 25%,#ffe6a0 50%,#e8b75a 75%,#0000)}#hs.hv2 .hv-rp:after{left:50%;margin-left:-10px;top:-10px;width:18px;height:18px;background:linear-gradient(135deg,#4a2c10,#1a0f06);border:2.5px solid #f0c46a;box-shadow:0 0 6px #000}
#hs.hv2 .hv-nm b{font:700 31px/1.15 Georgia,"Times New Roman",serif;background:linear-gradient(#ffdca6,#f5a24c 55%,#d06c22);-webkit-background-clip:text;background-clip:text;color:transparent;text-shadow:none;filter:drop-shadow(0 2px 1px #000)}#hs.hv2 .hv-nm .r.grk{width:54px!important;height:54px!important}
#hs.hv2 .hv-lb{margin:9px 0 6px;padding-top:7px;border-top:1px solid #d9a24a66;font:800 16px Inter,system-ui,sans-serif;color:#f6dca0}
#hs.hv2 .hv-sk .ic{width:74px;height:74px;border:0;overflow:visible;box-shadow:none;background:none;filter:drop-shadow(0 3px 4px #000b)}#hs.hv2 .hv-sk .ic img{position:absolute;left:9px;top:9px;width:56px;height:56px;border-radius:50%}#hs.hv2 .hv-sk .ic:after{content:"";position:absolute;inset:0;background:url(hf/hb/sk.webp?v=1) center/100% 100%}#hs.hv2 .hv-sk .lk{z-index:2;left:50%;top:37px;right:auto;bottom:auto;width:26px;height:26px;margin:-13px 0 0 -13px;padding:0;transform:none}#hs.hv2 .hv-sk.lock .ic:after{filter:grayscale(1) brightness(.75)}#hs.hv2 .hv-sk.aw .ic{box-shadow:none;filter:drop-shadow(0 0 7px #ffb02c)}#hs.hv2 .hv-sk.aw.lock .ic{filter:none}
#hs.hv2 .hv-sk .l{right:0;top:0;z-index:3;background:#1c120a;border-color:#e8bd62;color:#ffe9b8;font:900 12.5px/1 Inter,system-ui,sans-serif}#hs.hv2 .hv-sk small{margin-top:0}
#hs.hv2 .hv-ring{width:128px;height:128px;margin-top:8px}#hs.hv2 .hv-ring svg:first-child{display:none}#hs.hv2 .hv-ring:before,#hs.hv2 .hv-ring:after{content:"";position:absolute;inset:0;background:url(hf/hb/ring.webp?v=1) center/100% 100%}#hs.hv2 .hv-ring:before{filter:grayscale(1) brightness(.4)}#hs.hv2 .hv-ring:after{-webkit-mask-image:conic-gradient(#000 var(--f),#0000 0);mask-image:conic-gradient(#000 var(--f),#0000 0)}#hs.hv2 .hv-ring img{left:18px;top:18px;width:92px;height:92px;border:0;background:radial-gradient(#5a4632,#150d07)}#hs.hv2 .hv-ring .pz{z-index:2;right:6px;bottom:6px}#hs.hv2 .hv-ring .pz svg{display:block;transform:none}
#hs.hv2 .hv-c2{margin-top:2px;font:900 18px Inter,system-ui,sans-serif;text-shadow:0 1px 2px #000}
#hs.hv2 .hv-go{right:50%;transform:translateX(50%);bottom:12px;width:300px;height:60px;clip-path:none;background:url(hf/hb/btn.webp?v=1) center/100% 100%;box-shadow:none;font:700 24px/58px Georgia,"Times New Roman",serif;color:#2e1704;text-shadow:0 1px 0 #ffe9a888}#hs.hv2 .hv-go[disabled]{filter:none;background-image:url(hf/hb/btx.webp?v=1);color:#e9dcc0;text-shadow:0 1px 2px #000}
/* бүх цонх, карт, товч хүрээтэй: pan (модон самбар), btn/btx (алтан/ган товч) */
#hs.hv2 .hv-bx{width:500px;max-height:528px;padding:8px 12px 6px;border:26px solid transparent;border-radius:0;background:none;box-shadow:none;border-image:url(hf/hb/pan.webp?v=1) 84 fill/32px stretch;filter:drop-shadow(0 10px 20px #000d);scrollbar-width:none}#hs.hv2 .hv-bx.wide{width:872px;max-height:532px}#hs.hv2 .hv-bx::-webkit-scrollbar{display:none}
#hs.hv2 .hv-x{right:0;top:0;border:0;background:url(hf/pf/r1.webp?v=1) center/100% 100% no-repeat,radial-gradient(#5a2314,#1c0a05 68%)}
#hs.hv2 .hv-btn{min-height:54px;padding:0;border:0 solid transparent;border-width:0 34px;border-radius:0;background:none;border-image:url(hf/hb/btn.webp?v=1) 0 110 fill/0 34px stretch;color:#2e1704;text-shadow:0 1px 0 #ffe9a888}
#hs.hv2 .hv-btn.dk,#hs.hv2 .hv-btn.sm2,#hs.hv2 .hv-btn[disabled]{filter:none;background:none;border-image:url(hf/hb/btx.webp?v=1) 0 110 fill/0 34px stretch;color:#f0e2c2;text-shadow:0 1px 2px #000}#hs.hv2 .hv-btn[disabled]{color:#c9bda2}
#hs.hv2 .hv-btn.sm2,#hs.hv2 .hv-lkb .hv-btn,#hs.hv2 .hv-gb .hv-btn{border-width:0 18px;border-image-width:0 24px;min-height:46px;white-space:nowrap}
#hs.hv2 .hv-rs{border:9px solid transparent;border-radius:0;background:none;box-shadow:none;border-image:url(hf/hb/pan.webp?v=1) 60 fill/12px stretch}#hs.hv2 .hv-rs.on{border-color:transparent;box-shadow:none;filter:drop-shadow(0 0 5px var(--rc,#ffb82c))}#hs.hv2 .hv-gs .hv-rs{padding:0}
#hs.hv2 .hv-it,#hs.hv2 .hv-need,#hs.hv2 .hv-lk{border:10px solid transparent;border-radius:0;background:none;padding:2px 4px;border-image:url(hf/hb/pan.webp?v=1) 60 fill/12px stretch}#hs.hv2 .hv-it.up{background:none;filter:hue-rotate(35deg) brightness(1.15)}
#hs.hv2 .hv-it button{border:0 solid transparent;border-width:0 14px;padding:0;border-radius:0;background:none;min-width:96px;height:42px;border-image:url(hf/hb/btn.webp?v=1) 0 110 fill/0 20px stretch;color:#2e1704}#hs.hv2 .hv-it button.off,#hs.hv2 .hv-it button[disabled]{filter:none;background:none;border-image:url(hf/hb/btx.webp?v=1) 0 110 fill/0 20px stretch;color:#f0e2c2}
#hs.hv2 .hv-gl>img{border:10px solid transparent;border-radius:0;background:#1a0d06;border-image:url(hf/hb/pan.webp?v=1) 60/14px stretch}
#hs.hv2 .hv-flt>button{height:36px;border:0 solid transparent;border-width:0 12px;border-radius:0;background:none;border-image:url(hf/hb/btx.webp?v=1) 0 110 fill/0 20px stretch;padding:0;white-space:nowrap}#hs.hv2 .hv-dd{border:10px solid transparent;border-radius:0;background:none;padding:0;border-image:url(hf/hb/pan.webp?v=1) 60 fill/12px stretch}#hs.hv2 .hv-dd button{border:0 solid transparent;border-width:0 12px;border-radius:0;background:none;padding:0;border-image:url(hf/hb/btx.webp?v=1) 0 110 fill/0 20px stretch}#hs.hv2 .hv-dd button.on{background:none;border-image:url(hf/hb/btn.webp?v=1) 0 110 fill/0 20px stretch}
#hs.hv2 .hv-fcs{display:grid;grid-template-columns:repeat(4,1fr);gap:6px;margin-top:8px}#hs.hv2 .hv-fc{border:9px solid transparent;background:none;padding:0;border-image:url(hf/hb/pan.webp?v=1) 60 fill/12px stretch;color:#ffe9bd;font:700 14px/1.2 Inter,system-ui,sans-serif}#hs.hv2 .hv-fc img{display:block;width:62px;height:62px;object-fit:cover;margin:0 auto 3px}#hs.hv2 .hv-fc u{display:block;text-decoration:none;color:#ffd770;margin-top:2px}
@media(prefers-reduced-motion:reduce){#hs.hv2 .hv-art{animation:none}}
`; document.head.appendChild(st);

  const HV={sel:null,rf:0,red:false,dd:false,md:null,pk:null};
  const f2=n=>{ try{ return f(n); }catch(e){ return String(Math.round(n)); } };
  const H=id=>HEROES.find(x=>x.id===id)||{id:id,n:id,s:1};
  const own=id=>!!(S.heroes&&S.heroes[id]);
  const SKMX=10;
  const lessonOn=()=>{ try{ return Object.keys(S.heroes||{}).length>0&&!(S.nt&&S.nt.f&&S.nt.f.h_end); }catch(e){ return false; } };
  const pw=id=>{ try{ return own(id)?heroPowerEff(id):0; }catch(e){ return 0; } };
  const ord=()=>{ let l=HEROES.slice().sort((a,b)=>(own(b.id)-own(a.id))||b.s-a.s||pw(b.id)-pw(a.id)); if(HV.rf) l=l.filter(x=>x.s===HV.rf); if(HV.red) l=l.filter(x=>red(x.id)); return l; };
  const stR=(n,c)=>{ let h=''; for(let i=0;i<STMAX;i++) h+='<i'+(i<n?' class="on"':'')+'>'+(c||'★')+'</i>'; return h; };
  const skL=id=>{ try{ return heroSkills(id)||[]; }catch(e){ return []; } };
  const skOk=(id,x)=>own(id)&&hlv(id)>=x.lv;
  const canSk=(id,x)=>{ try{ return skOk(id,x)&&x.L<Math.min(SKMX,skCap(id))&&stnN()>=skUpCost(id,x.i); }catch(e){ return false; } };
  const canLv=id=>{ try{ if(!own(id)||hlv(id)>=HLMAX) return false; const c=hlCost(id); return S.res.gold>=c.g&&stnN()>=c.s; }catch(e){ return false; } };
  const red=id=>{ try{ return own(id)&&(canStar(id)||skL(id).some(x=>canSk(id,x))); }catch(e){ return false; } };
  const fac=id=>{ try{ const F=FACS.find(x=>x.ids.indexOf(id)>=0); return F?F.n:''; }catch(e){ return ''; } };
  const cls=id=>{ try{ return typeof hcls==='function'?hcls(id):htype(id); }catch(e){ return 'cav'; } };
  const thumb=id=>{ if(HEROES.find(x=>x.id===id)&&TH.indexOf(id)>=0) return 'hv2/th/'+id+'.webp?v=1'; const d=SPRDATA['hp_'+id]; return d?d[0]:''; };
  const TH=['chinggis','subeedei','khubilai','mukhulai','jelme','borte','khasar','boorchu','borchi','zev','oelun','belgutei','ogodei','tolui','jochi','chagadai','khukhchu','arav','harvaach','sorkh','hulan','yelu','haiyun','jamukha','shigi','sorkhan'];
  const skImg=(id,x)=>{ let u=null; try{ u=(typeof SKP==='function')&&SKP(id,x.i); }catch(e){} return u||('hf/sk_'+x.k+'.webp?v=2'); };
  const IC={
    lock:'<svg viewBox="0 0 24 24" fill="#ffe3a0" stroke="#3a1a00" stroke-width="1"><path d="M7 10V8a5 5 0 0 1 10 0v2h1a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1V11a1 1 0 0 1 1-1zm2 0h6V8a3 3 0 0 0-6 0z"/></svg>',
    back:'<svg viewBox="0 0 64 48"><path d="M4 24 26 4v11h30l-8 9 8 9H26v11z" fill="#ffd24a" stroke="#6a3a08" stroke-width="3" stroke-linejoin="round"/></svg>',
    cls:{heavy:'<svg viewBox="0 0 24 24"><path d="M12 2 4 5v6c0 5 3.4 9.3 8 11 4.6-1.7 8-6 8-11V5z" fill="#ffd24a"/></svg>',cav:'<svg viewBox="0 0 24 24"><path d="M5 20l3-7-3-3 4-6 6 2 4 5-2 2-3-2-1 4 3 5z" fill="#ffd24a"/></svg>',archer:'<svg viewBox="0 0 24 24" fill="none" stroke="#ffd24a" stroke-width="2"><path d="M6 3c8 3 8 15 0 18M6 3v18M3 12h18M18 9l3 3-3 3"/></svg>',support:'<svg viewBox="0 0 24 24"><path d="M9 3h6v6h6v6h-6v6H9v-6H3V9h6z" fill="#8fe08a"/></svg>',foot:'<svg viewBox="0 0 24 24"><path d="M4 20 18 6l2-4-4 2L2 18z" fill="#ffd24a"/></svg>'},
    crown:'<svg viewBox="0 0 24 24" fill="#ffd24a"><path d="M3 18 2 7l5 4 5-7 5 7 5-4-1 11z"/><rect x="3" y="19" width="18" height="2"/></svg>',
    row:'<svg viewBox="0 0 24 24" fill="#ffd24a"><path d="M5 2h2v20H5zM8 3h11l-3 4 3 4H8z"/></svg>',
    fac:'<svg viewBox="0 0 24 24" fill="#ffd24a"><circle cx="12" cy="7" r="4"/><path d="M4 21c0-5 3.6-8 8-8s8 3 8 8z"/></svg>',
    stat:'<svg viewBox="0 0 24 24" fill="none" stroke="#ffe3a0" stroke-width="2.4" stroke-linecap="round"><path d="M5 20V12M12 20V5M19 20v-9"/></svg>',
    up:'<svg viewBox="0 0 24 24" fill="#8fe08a" stroke="#1a4a1a" stroke-width="1"><path d="M12 3 4 12h5v9h6v-9h5z"/></svg>',
    det:'<svg viewBox="0 0 24 24" fill="#ffd24a"><path d="M12 2 4 5v6c0 5 3.4 9.3 8 11 4.6-1.7 8-6 8-11V5zm-1 6h2v5h-2zm0 7h2v2h-2z"/></svg>',
    hero:'<svg viewBox="0 0 24 24" fill="#ffd24a"><path d="M12 2 9 7H4l3 5-2 6 7-3 7 3-2-6 3-5h-5z"/></svg>',
    pz:'<svg viewBox="0 0 24 24"><path d="M10 3a2 2 0 0 1 4 0v2h4v4h-1a2 2 0 0 0 0 4h1v4h-4v-1a2 2 0 0 0-4 0v1H6v-4h1a2 2 0 0 0 0-4H6V5h4z" fill="#ffb02a" stroke="#6a3a08" stroke-width="1.2"/></svg>'};
  const stoneImg=()=>window.STONEI?'<img class="hv-stn" src="'+window.STONEI+'" alt="">':'🔮';
  const stPk=()=>{ try{ return STNPK; }catch(e){ return [{n:10,a:5},{n:50,a:20}]; } };
  /* Ид шидийн чулуу хүрэхгүй бол: дайн хийж цуглуулах эсвэл Алтаар худалдаж авах */
  function stnLack(need){ let n=0; try{ n=stnN(); }catch(e){} if(!(need>n)) return ''; const alt=S.res.alt||0;
    return '<div class="hv-lk"><div class="hv-lkt">'+stoneImg()+' Ид шидийн чулуу <b>'+(need-n)+'</b> дутуу байна</div>'+
      '<button class="hv-btn dk" data-hv="war">⚔ Дайн хийж цуглуулах</button>'+
      '<div class="hv-lks">Алтаар худалдаж авах · Алт: <b>'+f2(alt)+'</b></div><div class="hv-lkb">'+
      stPk().map((p,k)=>'<button class="hv-btn" data-hv="sbuy" data-k="'+k+'"'+(alt>=p.a?'':' disabled')+'>'+p.n+' '+stoneImg()+' · '+p.a+' Алт</button>').join('')+'</div></div>'; }

  function card(x){ const id=x.id, o=own(id), r=RAR[x.s]||RAR[1];
    return '<button class="hs-c hv-hx hg'+x.s+(o?'':' hn')+(HV.sel===id?' sel':'')+'" style="--g:'+r.g+'" data-hv-id="'+id+'">'+
      '<span class="o"><img src="'+thumb(id)+'" alt=""></span><i class="rr grk g'+x.s+'">'+r.n+'</i>'+(red(id)?'<i class="hv-dot"></i>':'')+(o&&S.newH&&S.newH[id]?'<i class="nw">ШИНЭ</i>':'')+
      (o?'<span class="lv">'+hlv(id)+'</span><span class="dm">'+stR(starOf(id),'◆')+'</span>':'<span class="sh">Түгжээтэй</span>')+'</button>'; }
  function listHTML(){ const l=ord(), a=l.filter(x=>own(x.id)), b=l.filter(x=>!own(x.id));
    return a.map(card).join('')+(b.length?'<div class="hv-sep">Түгжээтэй</div>'+b.map(card).join(''):'')+(l.length?'':'<div class="hv-sep">Баатар алга</div>'); }

  function stats(id){ const o=own(id), d=BTDEF[htype(id)]||BTDEF.cav; let p,rm={a:1,h:1};
    try{ p=o?heroPower(id):basePw(id); if(o) rm=relicMul(id); }catch(e){ p=0; }
    return {p:o?pw(id):p,atk:p*0.5*d.atk*rm.a,hp:p*14*d.hp*rm.h,spd:d.spd,rng:d.rng}; }
  /* дараагийн түвшний хүчийг тоглоомын өөрийн томьёогоор тооцно (түр нэмээд буцаана, хадгалахгүй) */
  function nextPw(id){ const l0=S.hl[id]; let v=pw(id); try{ S.hl[id]=hlv(id)+1; v=heroPowerEff(id); }catch(e){} if(l0===undefined) delete S.hl[id]; else S.hl[id]=l0; return v; }
  function basePw(id){ if(own(id)) return pw(id); const k=H(id).s||1; try{ if(window.BAL&&BAL.heroBase) return Math.floor(BAL.heroBase*(0.5+0.1*Math.max(1,Math.min(5,k)))); }catch(e){} return k*50; }
  function statsBox(id){ const s=stats(id), o=own(id), l=o?hlv(id):1, pc=(v,m)=>Math.max(4,Math.min(100,v/m*100)).toFixed(0)+'%', mxA=5*50*2.5*1.87*0.5*1.1*1.6, mxH=5*50*2.5*1.87*14*1.7*1.6;
    let h='<h3>Үзүүлэлт</h3><div class="hv-big"><span>Хүч</span><b>'+f2(s.p)+'</b></div>'+
      '<div class="hv-row"><span>Цохилт</span><div class="hv-bar r"><i style="width:'+pc(s.atk,mxA)+'"></i></div><b>'+f2(s.atk)+'</b></div>'+
      '<div class="hv-row"><span>Амь</span><div class="hv-bar g"><i style="width:'+pc(s.hp,mxH)+'"></i></div><b>'+f2(s.hp)+'</b></div>'+
      '<div class="hv-row"><span>Хурд</span><div class="hv-bar b"><i style="width:'+pc(s.spd,46)+'"></i></div><b>'+s.spd+'</b></div>'+
      '<div class="hv-row"><span>Зай</span><div class="hv-bar"><i style="width:'+pc(s.rng,120)+'"></i></div><b>'+s.rng+'</b></div>'+
      '<div class="hv-kv"><span>Анги</span><b>'+(TNAME[cls(id)]||'')+' · '+(TROW[htype(id)]||'')+'</b></div>';
    if(!o) return h;
    const nx=l<HLMAX, c=hlCost(id);
    h+='<div class="hv-kv"><span>Түвшин</span><b>Lv '+l+(nx?' → <u class="hv-nx">Lv '+(l+1)+'</u>':'')+' / '+HLMAX+'</b></div>'+
      '<div class="hv-kv"><span>Түвшний хүч</span><b>+'+Math.round(0.03*(l-1)*100)+'%'+(nx?' → <u class="hv-nx">+'+Math.round(0.03*l*100)+'%</u>':'')+'</b></div>'+
      (nx?'<div class="hv-kv"><span>Хүч</span><b>'+f2(s.p)+' → <u class="hv-nx">'+f2(nextPw(id))+'</u></b></div>':'')+
      (nx?'<button class="hv-btn" data-hv="lv"'+(canLv(id)?'':' disabled')+'>Түвшин ахиулах · '+f2(c.g)+' зоос + '+c.s+' '+stoneImg()+'</button><div class="hv-stl">'+stoneImg()+' Ид шидийн чулуу: <b>'+stnN()+'</b> · Зоос: <b>'+f2(S.res.gold)+'</b></div>'+stnLack(c.s):'<div class="hv-need">Дээд түвшин</div>');
    return h; }
  /* 6 одтой баатрын илүү хэлтэрхий: чулуу болгох эсвэл ижил зэргийн баатарт өгөх */
  function shxBox(id){ const N=shSur(id), n=Math.floor(N/10)*10, k=shRate(id), L=shSame(id), b=q=>'<button class="hv-btn" data-hv="shst" data-n="'+q+'">'+q+' хэлтэрхий → '+q*k+' '+stoneImg()+'</button>';
    let h='<h3>Илүү хэлтэрхий · '+N+'</h3>'; if(N<1) return h+'<div class="hv-need">Илүү хэлтэрхий алга</div>';
    h+=(N>10?b(10):'')+b(N)+'<div class="hv-stl">'+stoneImg()+' Ид шидийн чулуу: <b>'+stnN()+'</b> · буцаах боломжгүй</div>';
    if(shLim(id)) return h;
    return h+'<div class="hv-stl" style="margin-top:12px">Эсвэл '+RAR[H(id).s].n+' зэргийн баатарт'+(n&&L.length?': <b>'+n+' → '+n/2+'</b>':'')+'</div>'+(!n?'<div class="hv-need">10 хэлтэрхий хэрэгтэй</div>':!L.length?'<div class="hv-need">Ижил зэргийн баатар алга</div>':
      '<div class="hv-fcs">'+L.map(q=>'<button class="hv-fc" data-hv="shmv" data-t="'+q+'"><img src="'+thumb(q)+'" alt="">'+H(q).n+'<u>'+shN(q)+'/'+stcOf(q,starOf(q))+'</u></button>').join('')+'</div>'); }
  function skillBox(id,i){ const x=skL(id)[i]; if(!x) return ''; const o=own(id), op=skOk(id,x), cap=(()=>{ try{ return Math.min(SKMX,skCap(id)); }catch(e){ return SKMX; } })(), mx=x.L>=SKMX, atCap=!mx&&x.L>=cap, c=(()=>{ try{ return skUpCost(id,i); }catch(e){ return 0; } })(), pct=l=>Math.round(SKLM*(l-1)*100);
    let ac='';
    if(!o) ac='<div class="hv-need">Эзэмшээгүй баатар. Дуудлагаар олно.</div>';
    else if(!op) ac='<div class="hv-need">Баатар Lv '+x.lv+' хүрэхэд нээгдэнэ (одоо Lv '+hlv(id)+')</div>';
    else if(mx) ac='<div class="hv-need">Дээд түвшин</div>';
    else if(atCap) ac='<div class="hv-need">Lv '+(x.L+1)+' болгоход баатар '+(starOf(id)+1)+' одтой болох ёстой</div><button class="hv-btn" data-hv="close">★ Од нэмэх</button>';
    else ac='<button class="hv-btn" data-hv="skup" data-i="'+i+'"'+(stnN()>=c?'':' disabled')+'>⬆ Ахиулах · '+c+' '+stoneImg()+'</button>';
    return '<h3>'+x.n+'</h3><div class="m">'+(i===3?'Сэрэлтийн ур чадвар · ':'')+'Хүлээлт '+x.cd+'с</div><p>'+x.d+'.</p>'+
      (o&&op?'<div class="hv-slv"><b>Lv '+x.L+(mx?'':' → <u class="hv-nx">'+(x.L+1)+'</u>')+'</b><span>/ '+cap+'</span><div class="hv-bar"><i style="width:'+(x.L/SKMX*100)+'%"></i></div></div>'+
        '<div class="hv-kv"><span>Одоогийн хүч</span><b>+'+pct(x.L)+'%</b></div>'+(mx?'':'<div class="hv-kv"><span>Дараагийн түвшинд</span><b class="hv-nx">+'+pct(x.L+1)+'%</b></div>'):'')+
      ac+(o?'<div class="hv-stl">'+stoneImg()+' Ид шидийн чулуу: <b>'+stnN()+'</b></div>'+(o&&op&&!mx&&!atCap?stnLack(c):''):''); }

  function fit(root){ const W=innerWidth, Hh=innerHeight, rot=Hh>W, w=rot?Hh:W, h=rot?W:Hh, sc=h/540, wr=root.querySelector('.hv-wrap'), cv=root.querySelector('.hv-cv');
    wr.style.width=w+'px'; wr.style.height=h+'px'; wr.style.transformOrigin='0 0'; wr.style.transform=rot?'translateX('+W+'px) rotate(90deg)':'none';
    cv.style.width=(w/sc)+'px'; cv.style.transform='scale('+sc+')'; return w/sc; }

  function render(anim){
    const root=document.getElementById('hs'); if(!root||!root.classList.contains('hv2')) return;
    try{ heroMig(); }catch(e){}
    if(!HV.sel||!HEROES.find(x=>x.id===HV.sel)){ const l=ord(); HV.sel=(l[0]||HEROES[0]).id; }
    if(!root.querySelector('.hv-cv')) root.innerHTML='<div class="hv-wrap"><div class="hv-cv"></div></div>';
    const CW=fit(root), cv=root.querySelector('.hv-cv'), sc=cv.querySelector('.hv-sc'), stp=sc?sc.scrollTop:0, id=HV.sel, x=H(id), o=own(id), r=RAR[x.s]||RAR[1];
    const RPW=Math.min(400,Math.max(340,CW*0.32)), heroL=212, heroR=CW-RPW;
    const s=o?starOf(id):0, mx=s>=STMAX, c=o?(mx?1:stcOf(id,s)):0, h=o?shN(id):0, R=46, C=2*Math.PI*R, fr=o?(mx?1:Math.min(1,h/c)):0, L=skL(id), lv=o?hlv(id):1;
    const nOwn=HEROES.filter(q=>own(q.id)).length, full=(typeof HFULL!=='undefined'&&HFULL.indexOf(id)>=0), sp=SPRDATA['hp_'+id];
    const art=full?'<img class="hv-art'+(o?'':' no')+'" src="hf/'+id+'.webp?v=2" alt="">':(sp?'<img class="hv-art pt'+(o?'':' no')+'" src="'+sp[0]+'" alt="">':'');
    cv.innerHTML=
      '<button class="hs-bk hv-bk" onclick="hsClose()" aria-label="Буцах">'+IC.back+'</button><div class="hv-ttl"><b>Баатар</b></div>'+
      '<div class="hv-lst"><div class="hv-lh"><span class="hv-cnt">'+IC.hero+nOwn+'</span><div class="hv-flt"><button data-hv="dd">'+(HV.rf?RAR[HV.rf].n+' зэрэг':'Зэрэглэл')+'</button>'+
        (HV.dd?'<div class="hv-dd">'+[0,5,4,3,2,1].map(k=>'<button data-hv-rf="'+k+'"'+(HV.rf===k?' class="on"':'')+'>'+(k?RAR[k].n+' зэрэг':'Бүгд')+'</button>').join('')+'</div>':'')+'</div></div>'+
        '<div class="hv-sc">'+listHTML()+'</div><label class="hv-rd"><input type="checkbox" class="hv-red"'+(HV.red?' checked':'')+'>Ахиулж болох</label></div>'+
      '<div class="hv-hero" style="left:'+heroL+'px;width:'+Math.max(200,heroR-heroL-100)+'px">'+art+(o?'<div class="hv-lvb">Lv '+lv+'<span class="hv-st">'+stR(s)+'</span></div>':'')+'</div>'+(o?'<div class="hv-pw">⚔ '+f2(pw(id))+'</div>':'')+
      '<button class="hv-rb" data-hv="stats" style="left:'+(heroR-90)+'px;top:70px"><span class="c">'+IC.stat+'</span><small>Үзүүлэлт</small></button>'+
      (o?'<button class="hv-rb" data-hv="stats" style="left:'+(heroR-90)+'px;top:162px">'+(canLv(id)?'<i class="hv-dot"></i>':'')+'<span class="c i2">'+IC.up+'</span><small>Lv '+lv+(lv<HLMAX?' → '+(lv+1):'')+'</small></button>'+
        '<button class="hv-rb" data-hv="gear" style="left:'+(heroR-90)+'px;top:254px"><span class="c i3">'+IC.det+'</span><small>Хэрэгсэл</small></button>':'')+
      '<div class="hv-rp" style="width:'+RPW+'px">'+
        '<div class="hv-nm"><i class="r grk g'+x.s+'" style="--g:'+r.g+'">'+r.n+'</i><b>'+x.n+'</b></div>'+
        '<div class="hv-tags"><span>'+(id==='chinggis'?IC.crown+'Хаадын хаан':(IC.cls[cls(id)]||IC.cls.cav)+(TNAME[cls(id)]||''))+'</span><span>'+IC.row+(TROW[htype(id)]||'')+'</span>'+(fac(id)?'<span>'+IC.fac+fac(id)+'</span>':'')+'</div>'+
        '<div class="hv-lb">Ур чадвар</div><div class="hv-sks">'+L.map(k=>{ const lk=!skOk(id,k); return '<button class="hv-sk'+(lk?' lock':'')+(k.i===3?' aw':'')+'" data-hv-sk="'+k.i+'">'+(canSk(id,k)?'<i class="hv-dot"></i>':'')+'<span class="ic"><img src="'+skImg(id,k)+'" alt="">'+(lk?'<span class="lk">'+IC.lock+'</span>':'')+'</span>'+(lk?'':'<i class="l">'+k.L+'</i>')+'<small>'+(k.i===3?'Сэрэлт':'Lv '+k.lv)+'</small></button>'; }).join('')+'</div>'+
        '<div class="hv-ring" style="--f:'+(fr*100).toFixed(1)+'%"><svg viewBox="0 0 112 112"><circle cx="56" cy="56" r="'+R+'" fill="none" stroke="#0009" stroke-width="12"/><circle cx="56" cy="56" r="'+R+'" fill="none" stroke="url(#hvgg)" stroke-width="12" stroke-linecap="round" stroke-dasharray="'+(C*fr).toFixed(1)+' '+C.toFixed(1)+'"/><defs><linearGradient id="hvgg"><stop offset="0" stop-color="#ffd24a"/><stop offset="1" stop-color="#e06a1a"/></linearGradient></defs></svg><img src="'+thumb(id)+'" alt=""><span class="pz">'+IC.pz+'</span></div>'+
        '<div class="hv-c2">'+(!o?'<em>Түгжээтэй</em>':mx?'MAX':(h<c?'<em>'+h+'</em>':h)+'/'+c)+'</div><div class="hv-shl">'+x.n+' · хэлтэрхий</div>'+
        (o?(mx?(h>0?'<button class="hv-go" data-hv="shx">Илүү хэлтэрхий · '+h+'</button>':'<button class="hv-go" disabled>Дээд од</button>'):(h>=c?'<button class="hv-go" data-hv="star">★ Од нэмэх</button>':'<button class="hv-go" onclick="hsGo(\'summon\')">★ Од нэмэх</button>')):(id==='yesukhei'&&window.obOpen&&obIs()?'<button class="hv-go" onclick="obOpen()">❄ Өвлийн баяраар</button>':'<button class="hv-go" onclick="hsGo(\'summon\')">Дуудах</button>'))+
      '</div>'+
      (HV.md!=null?'<div class="hv-md" data-hv="close"><div class="hv-bx'+(HV.md==='gear'?' wide':'')+'"><button class="hv-x" data-hv="close" aria-label="Хаах">✕</button>'+(HV.md==='stats'?statsBox(id):HV.md==='gear'?gearBox(id):HV.md==='shx'?shxBox(id):skillBox(id,+HV.md))+'</div></div>':'');
    const n=cv.querySelector('.hv-sc'); if(n) n.scrollTop=stp;
  }
  /* ---- Хэрэгсэл: сахиус (3 нүд) + хуяг (5 тоноглол). Нүд дээр дарахад эзэмшдэг бүхнээс сонгоно ---- */
  const G2=()=>{ try{ return (window.balHg2&&window.balHg2()&&window.__g2)?window.__g2:null; }catch(e){ return null; } };
  const gIco=(it,sz)=>{ const g=G2(), sl=g&&g.G2.sl.find(x=>x[0]===it.s)||['','','?']; return '<img src="rts/it_g5_'+it.s+'_'+it.r+'.webp?v=1" style="width:'+sz+'px;height:'+sz+'px" alt="" onerror="this.outerHTML=\'<span style=&quot;font-size:'+Math.round(sz*0.7)+'px&quot;>'+sl[2]+'</span>\'">'; };
  const gVal=(it,hid)=>{ const g=G2(); if(!g||!it) return 0; let v=g.G2.v[it.r]*(1+g.G2.stM*((it.st||1)-1)); if(it.h&&it.h===hid) v+=g.G2.hb; return v; };
  const gStars=n=>{ let h=''; for(let i=1;i<=5;i++) h+='<i style="font-style:normal;color:'+(i<=n?'#ffd23f':'#5a4630')+'">★</i>'; return h; };
  const gCost=it=>{ const g=G2(); if(!g||it.st>=5) return 0; try{ return g.G2.up[it.st]*g.G2.upM[it.r]; }catch(e){ return 0; } };
  const wIco=(w,lv,sz)=>{ let d=null; try{ d=SPRDATA['wp_'+w.k+Math.max(1,Math.min(5,Math.ceil(lv/2)))]; }catch(e){} return d?'<img src="'+d[0]+'" style="width:'+sz+'px;height:'+sz+'px" alt="">':'<b>'+w.e+'</b>'; };
  const relAv=r=>{ try{ return (S.relics[r.id]||0)-relWorn(r.id); }catch(e){ return 0; } };
  function gearBox(id){
    let L=[]; try{ relMig(); L=S.heq[id]||[]; }catch(e){}
    const g=G2(), gs=g?g.S():null, eq=gs?(gs.eq[id]||{}):{}, pk=HV.pk;
    let left='<div class="hv-gl"><img src="'+thumb(id)+'" alt=""><b>'+H(id).n+'</b>';
    try{ const rm=relicMul(id); left+='<div class="hv-kv"><span>Цохилт</span><b>+'+Math.round((rm.a-1)*100)+'%</b></div><div class="hv-kv"><span>Бие</span><b>+'+Math.round((rm.h-1)*100)+'%</b></div>'; }catch(e){}
    let hasBio=false; try{ hasBio=!!(typeof HBIO!=='undefined'&&HBIO[id]); }catch(e){}
    left+=(hasBio?'<button class="hv-btn sm2" data-hv="bio">📜 Түүх</button>':'')+'</div>';
    let right='';
    if(!pk){
      try{ right+='<div class="hv-gh">Зэвсэг</div><div class="hv-gs">'+WPN.map(w=>{ const lv=hwl(id,w.k); return '<button class="hv-rs'+(lv?' on':'')+'" data-hv="pk" data-t="w" data-i="'+w.k+'">'+wIco(w,lv,44)+'<small>'+w.n+' · Lv '+lv+'</small></button>'; }).join('')+'</div>'; }catch(e){}
      right+='<div class="hv-gh">Сахиус</div><div class="hv-gs">';
      for(let q=0;q<3;q++){ const r=L[q]&&RELICS.find(z=>z.id===L[q]); right+='<button class="hv-rs'+(r?' on':'')+'" data-hv="pk" data-t="r" data-i="'+q+'">'+(r?ico(r.ic,46):'<b>+</b>')+'<small>'+(r?r.n:'Хоосон')+'</small></button>'; }
      right+='</div>';
      if(g){ right+='<div class="hv-gh">Хуяг</div><div class="hv-gs g5">';
        g.G2.sl.forEach(x=>{ const it=eq[x[0]]&&gs.it.find(y=>y.id===eq[x[0]]); right+='<button class="hv-rs'+(it?' on':'')+'" data-hv="pk" data-t="g" data-i="'+x[0]+'" style="'+(it?'--rc:'+g.G2.col[it.r]:'')+'">'+(it?gIco(it,44):'<span style="opacity:.32;filter:grayscale(1);line-height:0">'+gIco({s:x[0],r:1},44)+'</span>')+'<small>'+x[1]+'</small></button>'; });
        right+='</div>'; }
      right+='<div class="hv-stl">Нүд дээр дарж сонгоно</div>';
    } else if(pk.t==='w'){
      const w=WPN.find(x=>x.k===pk.i), lv=hwl(id,w.k), mx=lv>=WMAX, g=(lv+1)*200, st=(lv+1)*2, ok=!mx&&S.res.gold>=g&&stnN()>=st;
      right+='<div class="hv-gh">'+w.n+'</div><div class="hv-it">'+wIco(w,lv,48)+'<div><b>'+w.n+' · Lv '+lv+(mx?'':' → <u class="hv-nx">'+(lv+1)+'</u>')+' / '+WMAX+'</b><small>'+(w.st==='a'?'Цохилт':'Бие')+' +'+(w.v*lv)+'%'+(mx?'':' → <u class="hv-nx">+'+(w.v*(lv+1))+'%</u>')+'</small></div><span></span></div>'+
        (mx?'<div class="hv-need">Дээд түвшин</div>':'<button class="hv-btn" data-hv="wup" data-r="'+w.k+'"'+(ok?'':' disabled')+'>⬆ Ахиулах · '+f2(g)+' зоос + '+st+' '+stoneImg()+'</button>')+
        '<div class="hv-stl">'+stoneImg()+' Ид шидийн чулуу: <b>'+stnN()+'</b> · Зоос: <b>'+f2(S.res.gold)+'</b></div>'+(mx?'':stnLack(st))+'<div class="hv-gb"><span></span><button class="hv-btn dk" data-hv="pkx">‹ Буцах</button></div>';
    } else if(pk.t==='r'){
      const cur=L[pk.i]&&RELICS.find(z=>z.id===L[pk.i]);
      right+='<div class="hv-gh">Сахиус сонгох</div><div class="hv-gli">';
      if(cur) right+='<div class="hv-it">'+ico(cur.ic,40)+'<div><b>'+cur.n+'</b><small>'+(cur.st==='atk'?'Цохилт':'Бие')+' +'+cur.v+'% · өмссөн</small></div><button data-hv="run" data-i="'+pk.i+'" class="off">Тайлах</button></div>';
      const av=RELICS.filter(r=>relAv(r)>0).sort((a,b)=>b.s-a.s||b.v-a.v);
      right+=av.length?av.map(r=>'<div class="hv-it">'+ico(r.ic,40)+'<div><b>'+r.n+' <span style="color:#ffd35a">'+'★'.repeat(r.s)+'</span></b><small>'+(r.st==='atk'?'Цохилт':'Бие')+' +'+r.v+'% · '+relAv(r)+' ширхэг</small></div><button data-hv="req" data-r="'+r.id+'">Зүүх</button></div>').join(''):'<div class="hv-need">Чөлөөт сахиус алга.</div>';
      right+='</div><div class="hv-gb"><button class="hv-btn" onclick="hsGo(\'rbox\')">Сахиус дуудах</button><button class="hv-btn dk" data-hv="pkx">‹ Буцах</button></div>';
    } else if(g){
      const s=pk.i, sl=g.G2.sl.find(x=>x[0]===s), curId=eq[s], cur=curId&&gs.it.find(y=>y.id===curId);
      const av=gs.it.filter(y=>y.s===s&&y.id!==curId).sort((a,b)=>gVal(b,id)-gVal(a,id));
      const who=iid=>{ try{ const w=g.Who(iid); return w?((HEROES.find(x=>x.id===w)||{}).n||''):''; }catch(e){ return ''; } };
      right+='<div class="hv-gh">'+sl[1]+' сонгох</div><div class="hv-gli">';
      if(cur) right+='<div class="hv-it">'+gIco(cur,40)+'<div><b style="color:'+g.G2.col[cur.r]+'">'+g.G2.rn[cur.r]+' '+g.Name(cur)+'</b><small>'+gStars(cur.st)+' +'+Math.round(gVal(cur,id)*100)+'% · өмссөн</small></div><button data-hv="goff" data-i="'+s+'" class="off">Тайлах</button></div>'+
        (cur.st<5?'<div class="hv-it up"><div class="hv-upt">'+gStars(cur.st)+' → '+gStars(cur.st+1)+'<small>+'+Math.round(gVal(cur,id)*100)+'% → <u class="hv-nx">+'+Math.round(gVal({r:cur.r,st:cur.st+1,h:cur.h},id)*100)+'%</u></small></div><span></span><button data-hv="gup" data-r="'+cur.id+'"'+(stnN()>=gCost(cur)?'':' disabled')+'>★ '+gCost(cur)+' '+stoneImg()+'</button></div>':'<div class="hv-stl">Дээд од (5★)</div>')+
        '<div class="hv-stl">'+stoneImg()+' Ид шидийн чулуу: <b>'+stnN()+'</b></div>'+(cur&&cur.st<5?stnLack(gCost(cur)):'');
      right+=av.length?av.map(it=>'<div class="hv-it">'+gIco(it,40)+'<div><b style="color:'+g.G2.col[it.r]+'">'+g.G2.rn[it.r]+' '+g.Name(it)+'</b><small>'+gStars(it.st)+' +'+Math.round(gVal(it,id)*100)+'%'+(who(it.id)?' · '+who(it.id)+' өмссөн':'')+'</small></div><button data-hv="geq" data-r="'+it.id+'">Өмсгөх</button></div>').join(''):'<div class="hv-need">Энэ төрлийн хуяг алга. Тулаан, хайрцагнаас унана.</div>';
      right+='</div><div class="hv-gb"><button class="hv-btn" data-hv="bag">Хуягны агуулах</button><button class="hv-btn dk" data-hv="pkx">‹ Буцах</button></div>';
    }
    return '<h3>Хэрэгсэл</h3><div class="hv-gw">'+left+'<div class="hv-gr">'+right+'</div></div>'; }
  /* баатрын хажууд 3 сахиусны нүд: хоосон бол сонгох цонх, зүүсэн бол тайлах цонх (хуучин дэлгэрэнгүйн функцээр) */
  function relSlots(id,x0){ let L=[]; try{ relMig(); L=S.heq[id]||[]; }catch(e){}
    let h='<div class="hv-rel" style="left:'+(x0+16)+'px"><small>Сахиус</small>';
    for(let q=0;q<3;q++){ const r=L[q]&&RELICS.find(z=>z.id===L[q]); h+='<button class="hv-rs'+(r?' on':'')+'" data-hv="rel" data-i="'+q+'">'+(r?(typeof ico==='function'?ico(r.ic,44):'✦'):'<b>+</b>')+'</button>'; }
    return h+'</div>'; }
  /* тоглоомын функц (өмсгөх, ахиулах …) ажиллуулаад дэлгэцийг шинэчилнэ */
  function quiet(fn){ try{ fn(); }catch(e){ console.error(e); } render(); }
  function pick(id){ HV.sel=id; HV.md=null; try{ if(S.newH&&S.newH[id]){ delete S.newH[id]; save(); } }catch(e){} try{ HSEL=id; }catch(e){} render(true); }

  document.addEventListener('click',e=>{
    const root=document.getElementById('hs'); if(!root||!root.classList.contains('hv2')||!root.contains(e.target)) return;
    const t=e.target.closest('button,[data-hv]');
    if(!t){ if(HV.dd){ HV.dd=false; render(); } return; }
    if(t.hasAttribute('onclick')) return;
    const d=t.dataset;
    if(d.hvId) return pick(d.hvId);
    if(d.hvSk!=null){ HV.md=d.hvSk; return render(); }
    if(d.hvRf!=null){ HV.rf=+d.hvRf; HV.dd=false; const l=ord(); if(l.length&&!l.some(q=>q.id===HV.sel)) HV.sel=l[0].id; return render(true); }
    const a=d.hv, id=HV.sel;
    if(a==='close'){ if(t.classList.contains('hv-md')&&e.target.closest('.hv-bx')) return; HV.md=null; HV.pk=null; return render(); }
    if(a==='dd'){ HV.dd=!HV.dd; return render(); }
    if(a==='stats'){ HV.md='stats'; return render(); }
    if(a==='bio'){ try{ heroBio(id); }catch(x){} return; }
    if(a==='gear'){ HV.md='gear'; HV.pk=null; return render(); }
    if(a==='pk'&&d.t==='g'&&window.G5) return window.G5.hero(id,d.i);
    if(a==='pk'){ HV.pk={t:d.t,i:d.t==='r'?+d.i:d.i}; return render(); }
    if(a==='bag'){ try{ if(!(localStorage.getItem('dxx_bagoff')==='1')){ S.bagTab='eq'; hsGo('bag'); } else hsGo('shop'); }catch(x){ hsGo('shop'); } return; }
    if(a==='wup'){ return quiet(()=>hwUp(id,d.r)); }
    if(a==='pkx'){ HV.pk=null; return render(); }
    if(a==='req'){ const q=HV.pk&&HV.pk.i, r=d.r; return quiet(()=>{ const L=S.heq[id]||(S.heq[id]=[]); if(q!=null&&L[q]) relUn(id,q); relEq(id,r); HV.pk=null; }); }
    if(a==='run'){ return quiet(()=>{ relUn(id,+d.i); HV.pk=null; }); }
    if(a==='geq'){ return quiet(()=>{ window.balG2Eq(id,+d.r); HV.pk=null; }); }
    if(a==='gup'){ return quiet(()=>{ window.balG2Up(+d.r); }); }
    if(a==='goff'){ return quiet(()=>{ window.balG2Off(id,d.i); HV.pk=null; }); }
    if(a==='rel'){ HV.md='gear'; HV.pk={t:'r',i:+d.i}; return render(); }
    if(a==='lv') return quiet(()=>hlUp(id));
    if(a==='shx'){ HV.md='shx'; return render(); }
    if(a==='shst') return quiet(()=>{ shStone(id,+d.n); if(shSur(id)<1) HV.md=null; });
    if(a==='shmv') return quiet(()=>{ shMove(id,d.t); if(shSur(id)<1) HV.md=null; });
    if(a==='star') return quiet(()=>starUp(id));
    if(a==='skup') return quiet(()=>skUp(id,+d.i));
    if(a==='war'){ try{ hsGo('dain'); }catch(x){} return; }
    if(a==='sbuy'){ const p=stPk()[+d.k]; if(!p) return; if((S.res.alt||0)<p.a){ try{ say('Алт хүрэхгүй байна'); sfx('err'); }catch(x){} return; }
      S.res.alt-=p.a; stnGain(p.n); try{ sfx('ok'); }catch(x){} try{ say('+'+p.n+' Ид шидийн чулуу авлаа'); }catch(x){} try{ save(); }catch(x){} try{ refresh(); }catch(x){} return render(); }
  });
  document.addEventListener('change',e=>{ if(e.target&&e.target.classList&&e.target.classList.contains('hv-red')){ HV.red=e.target.checked; const l=ord(); if(l.length&&!l.some(q=>q.id===HV.sel)) HV.sel=l[0].id; render(true); } });
  let rz=0; addEventListener('resize',()=>{ clearTimeout(rz); rz=setTimeout(()=>render(),150); });

  /* нээх / сонгох / дэлгэрэнгүйгээс буцах */
    window.hsOpen=function(){
    let o=document.getElementById('hs'); if(!o){ o=document.createElement('div'); o.id='hs'; document.body.appendChild(o); }
    o.className='hv2'; o.innerHTML='';
    if(!HV.sel||!HEROES.find(x=>x.id===HV.sel)){ try{ const ids=heroOrder(); HV.sel=(typeof HSEL!=='undefined'&&HSEL&&S.heroes[HSEL])?HSEL:(ids[0]||null); }catch(e){} }
    HV.md=null; HV.dd=false;
    try{ S.nt=S.nt||{}; S.nt.f=S.nt.f||{}; if(!S.nt.f.h_end){ S.nt.f.h_end=1; save(); } }catch(e){}
    if(!LAND.on){ LAND.on=1; LAND.bl=window.BT_LAND; window.BT_LAND=1; }
    render(true);
  };
  window.hsPick=pick;
  /* баатрын цонх нээх бүх дуудлага энд ирнэ. Цэргийн хуарангүй тоглогчид ч нээгдэнэ (HV_ANY) */
  heroInfo=function(id,pk,tab){
    const isOn=()=>{ const o=document.getElementById('hs'); return !!(o&&o.classList.contains('hv2')); };
    const was=isOn();
    if(!was){ window.HV_ANY=1; try{ openM('baatar'); }catch(e){ console.error(e); } window.HV_ANY=0; if(!isOn()) return; HV.md=null; HV.pk=null; }
    if(id&&HEROES.find(x=>x.id===id)) HV.sel=id;
    if(pk&&own(HV.sel)){ HV.md='gear'; let n=0; try{ n=(S.heq[HV.sel]||[]).length; }catch(e){} HV.pk={t:'r',i:Math.min(2,n)}; }
    render(!was);
  };
  /* хэвтээ дэлгэц нээлттэй байхад «утсаа босоо барь» сануулга гаргахгүй; хаагдахад буцаана */
  const LAND={on:0,bl:0};
  setInterval(()=>{ try{ if(LAND.on&&!(document.getElementById('hs')&&document.getElementById('hs').classList.contains('hv2'))){ LAND.on=0; window.BT_LAND=LAND.bl||0; } }catch(e){} },500);
  window.HV2={render:render,state:HV};
})();
