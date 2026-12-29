  // ---- Тоглоом ба хуудасны холбоо: дуу, хадгалалт. Godot талд duu.gd, save.gd. tools/page.py хуудсанд оруулна
  const jangar = window.jangar = (() => {
    const DUU = @DUU@;          // {sfx: {нэр: [эхлэх, урт, чанга]}, loops: {нэр: [файл, эхлэх, төгсөх, чанга]}}
    // ---- дуу: бүх богино дуу нэг файлд (duu.mp3), хөгжим тус тусдаа. Godot-ийн дуу тоглуулагч iPhone дээр чимээгүй горимд дуугардаггүй, цохилт бүрд дууг хуулдаг тул ашиглаагүй
    const AC = window.AudioContext || window.webkitAudioContext, OC = window.OfflineAudioContext || window.webkitOfflineAudioContext;
    let ctx = null, sfx = null, bus = {}, live = false, busy = 0, amount = { hogjim: .7, duu: .9 };
    const loops = {};
    const load = async (file, rate) => { const b = await again(async () => { const r = await realFetch(file); if (!r.ok) throw new Error(file + ' ' + r.status); return r.arrayBuffer(); }); return new OC(1, 1, rate).decodeAudioData(b); };
    // хүн дарсан агшинд л дуудна: iPhone түүнээс өмнө дуу гаргуулахгүй
    const wake = () => {
      if (!AC || !live) return;
      try {
        if (!ctx) {
          try { if (navigator.audioSession) navigator.audioSession.type = 'playback'; } catch (e) {}   // утас чимээгүй горимд байсан ч дуугарна
          ctx = new AC({ latencyHint: 'interactive' }); const lim = ctx.createDynamicsCompressor(); lim.threshold.value = -10; lim.ratio.value = 6; lim.attack.value = .004; lim.release.value = .16; lim.connect(ctx.destination);
          for (const k of ['hogjim', 'duu']) { bus[k] = ctx.createGain(); bus[k].gain.value = amount[k]; bus[k].connect(lim); }
          load('duu.mp3', 32000).then((b) => { sfx = b; }).catch((e) => console.error(e));
          for (const n in loops) spin(n);
        }
        if (ctx.state !== 'running' && !document.hidden) ctx.resume().catch(() => {});
      } catch (e) { console.error(e); }
    };
    const rest = () => { live = false; if (ctx) ctx.suspend().catch(() => {}); };
    for (const k of ['touchend', 'pointerup', 'keydown']) window.addEventListener(k, wake, true);   // утас дуугарсны дараа ч сэргээнэ
    const play = (n, v, p, w) => {
      const m = DUU.sfx[n]; if (!ctx || !sfx || !m || ctx.state !== 'running' || busy > 18) return;
      const s = ctx.createBufferSource(), g = ctx.createGain(); s.buffer = sfx; s.playbackRate.value = p; g.gain.value = v * m[2]; s.connect(g); g.connect(bus.duu); busy++;
      s.onended = () => { busy--; g.disconnect(); }; s.start(ctx.currentTime + Math.max(0, w), m[0], m[1]);
    };
    // давтагдах дуу: v 0 болоход аажим намдаж, хөгжмийн санах ойг чөлөөлнө (ойн хөгжим байрандаа үлдэж, зогссон газраасаа үргэлжилнэ)
    const spin = async (n) => {
      const L = loops[n], m = DUU.loops[n]; if (!ctx || !m || L.wait) return;
      if (L.v > 0 && !L.src) {
        L.wait = true; try { L.buf = L.buf || await load(m[0], 24000); } catch (e) { console.error(e); } L.wait = false; if (!L.buf || L.v <= 0 || L.src) return;
        L.g = ctx.createGain(); L.g.gain.value = 0; L.g.connect(bus[n === 'calm' || n === 'fight' || n === 'boss' ? 'hogjim' : 'duu']);
        L.src = ctx.createBufferSource(); L.src.buffer = L.buf; L.src.loop = true; L.src.loopStart = m[1]; L.src.loopEnd = m[2]; L.src.connect(L.g); L.t0 = ctx.currentTime - (L.at || 0); L.src.start(0, m[1] + (L.at || 0));
      }
      if (!L.src) return;
      const t = ctx.currentTime, g = L.g.gain; g.cancelScheduledValues(t); g.setValueAtTime(g.value, t); g.linearRampToValueAtTime(L.v * m[3], t + L.fade); clearTimeout(L.off);
      if (L.v <= 0) L.off = setTimeout(() => { if (L.v > 0 || !L.src) return; L.at = n === 'calm' ? (ctx.currentTime - L.t0) % (m[2] - m[1]) : 0; L.src.stop(); L.src.disconnect(); L.g.disconnect(); L.src = null; if (n === 'fight' || n === 'boss') L.buf = null; }, L.fade * 1000 + 200);
    };
    const loop = (n, v, fade) => { const L = loops[n] = loops[n] || {}; L.v = v; L.fade = fade; spin(n); };
    const levels = (h, d) => { amount = { hogjim: h * h, duu: d * d }; for (const k in bus) bus[k].gain.setTargetAtTime(amount[k], ctx.currentTime, .03); };

    // ---- хадгалалт: энэ хөтөчид (localStorage) ба claude.ai бүртгэлд (db). iPhone Safari энд хөтөчийнхийг хаагдмагц арчдаг тул бүртгэлийнх нь үндсэн
    const KEY = 'jangar.yavts', SET = 'jangar.tohiruulga'; let rec = null, set = null, ls = false, doc = null, old = null, read = false, ok = false, dirty = false, pushing = false, pushed = 0, timer = 0, game = '', tell = () => {}, godot = null;
    const get = (k) => { try { const s = localStorage.getItem(k); return s ? JSON.parse(s) : null; } catch (e) { return null; } };
    const put = (k, v) => { try { localStorage.setItem(k, JSON.stringify(v)); return true; } catch (e) { return false; } };
    const good = (r) => r && typeof r.text === 'string' && typeof r.at === 'number';
    ls = put('jangar.shalgalt', 1); rec = get(KEY); if (!good(rec)) rec = null; set = get(SET);
    const push = async (now) => {   // бүртгэлд бичих: зэрэг хоёр биш, 15 секундээс ойр биш
      dirty = true; clearTimeout(timer); if (!doc || !read || pushing) return;
      const w = pushed + 15000 - Date.now(); if (!now && w > 0) { timer = setTimeout(push, w); return; }
      pushing = true; dirty = false; pushed = Date.now();
      try { await doc.set({ rec, set }); ok = true; } catch (e) { console.error(e); dirty = true; if (e && ['not_granted', 'revoked', 'invalid_argument', 'capability_disabled'].includes(e.code)) { doc = null; ok = false; } }
      pushing = false; if (dirty) push();
    };
    const cloud = async () => {
      if (!window.claude || !window.claude.use) return;
      const [db, user] = await Promise.all([window.claude.use('db'), window.claude.use('user')]); const id = db && user && await user.id(); if (!id) return;
      const d = db.doc('data/users/' + id + '/jangar'); let s;
      for (let n = 0; ; n++) try { s = await d.get(); if (!s.metadata || !s.metadata.fromCache || n > 3) break; await wait(1500); } catch (e) { if (n > 3) throw e; await wait(2000 * (n + 1)); }
      doc = d; const c = s.exists ? s.data() : {};
      if (good(c.rec)) {
        if (game) { if (c.rec.game !== game) old = db.doc('data/users/' + id + '/jangar_umnuh'), await old.set({ rec: c.rec }).catch(() => {}); }   // бүртгэл уншигдахаас өмнө шинээр эхэлчихсэн: хуучныг нь алдахгүй
        else if (!rec || c.rec.at > rec.at) { rec = c.rec; put(KEY, rec); }
      }
      if (c.set && !set) set = c.set;
      read = true; ok = s.exists; tell(); if (dirty || rec && (!c.rec || c.rec.at < rec.at)) push(true);
    };
    cloud().catch((e) => console.error(e));
    const save = (text) => { game = game || String(Date.now()); rec = { text, at: Date.now(), game }; ls = put(KEY, rec) && ls; push(); };
    const flush = () => { if (!live) return; if (godot) godot('save'); push(true); };
    document.addEventListener('visibilitychange', () => { if (document.hidden) { flush(); if (ctx) ctx.suspend().catch(() => {}); } else if (live && ctx) ctx.resume().catch(() => {}); });
    window.addEventListener('pagehide', flush);
    return {
      play, loop, levels, save, title: () => {}, shown: () => {},
      bind: (f) => { godot = f; }, settings: () => (set ? JSON.stringify(set) : ''), saveSettings: (t) => { set = JSON.parse(t); put(SET, set); push(); },
      where: () => (ok ? 'cloud' : ls ? 'local' : 'none'),
      // хуудасны тал
      has: () => !!rec, onsave: (f) => { tell = f; }, live: () => { live = true; wake(); }, rest,
      start: (how) => { if (how === 'load') { game = rec.game || String(rec.at); godot('load', rec.text); } else { game = String(Date.now()); rec = null; godot(how); } },
      ready: () => !!godot,
    };
  })();
