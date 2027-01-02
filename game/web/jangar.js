  // ---- Тоглоом ба хуудасны холбоо: дуу, хадгалалт. Godot талд duu.gd, save.gd. tools/page.py хуудсанд оруулна
  const jangar = window.jangar = (() => {
    const DUU = @DUU@;          // {sfx: {нэр: [эхлэх, урт, чанга]}, loops: {нэр: [файл, давтах эхлэл, төгсгөл, чанга, 1 бол хөгжим]}}. Хөгжим файлын эхнээс эхлээд давтах хэсгээ эргэнэ
    // ---- дуу: бүх богино дуу нэг файлд (duu.mp3), хөгжим тус тусдаа. Godot-ийн дуу тоглуулагч iPhone дээр чимээгүй горимд дуугардаггүй, цохилт бүрд дууг хуулдаг тул ашиглаагүй
    const AC = window.AudioContext || window.webkitAudioContext, OC = window.OfflineAudioContext || window.webkitOfflineAudioContext;
    let ctx = null, sfx = null, bus = {}, live = false, title = false, seen = false, still_ = false, busy = 0, amount = { hogjim: .7, duu: .9, yaria: .9 };
    const loops = {};
    const raw = {}, get_ = (file) => (raw[file] = raw[file] || again(async () => { const r = await realFetch(file); if (!r.ok) throw new Error(file + ' ' + r.status); return r.arrayBuffer(); }).catch((e) => { raw[file] = null; throw e; }));   // шахсан хэвээр нь санана: дараа нь дахин татахгүй
    const load = async (file, rate) => { const b = await get_(file); return new OC(1, 1, rate).decodeAudioData(b.slice(0)); };
    const soon = (n) => { const m = DUU.loops[n]; if (ctx && m) get_(m[0]).catch(() => {}); };
    // хүн дарсан агшинд л дуудна: iPhone түүнээс өмнө дуу гаргуулахгүй
    const wake = () => {
      if (!AC || !(live || title || seen)) return;
      try {
        if (!ctx) {
          try { if (navigator.audioSession) navigator.audioSession.type = 'playback'; } catch (e) {}   // утас чимээгүй горимд байсан ч дуугарна
          if (set && typeof set.music === 'number') amount = { hogjim: set.music ** 2, duu: (set.sfx ?? .9) ** 2, yaria: (set.voice ?? set.sfx ?? .9) ** 2 };   // хадгалсан чангаар: нэрийн дэлгэц ч дагана
          ctx = new AC({ latencyHint: 'interactive' }); const lim = ctx.createDynamicsCompressor(); lim.threshold.value = -10; lim.ratio.value = 6; lim.attack.value = .004; lim.release.value = .16; lim.connect(ctx.destination);
          for (const k of ['hogjim', 'duu', 'yaria']) { bus[k] = ctx.createGain(); bus[k].gain.value = amount[k]; bus[k].connect(lim); }
          load('duu.mp3', 32000).then((b) => { sfx = b; }).catch((e) => console.error(e));
          for (const n in loops) spin(n);
        }
        if (ctx.state !== 'running' && !document.hidden) ctx.resume().catch(() => {});
      } catch (e) { console.error(e); }
    };
    const rest = () => { live = false; };
    // кино үзэж байхад зөвхөн богино дуу (сэлэм); still_: киноны дууны төгсгөл дуустал тоглоомын хөгжим хүлээнэ
    const see = (on) => { if (seen === on) return; seen = on; if (on) wake(); for (const n in loops) spin(n); };
    const quiet = (on) => { if (still_ === on) return; still_ = on; for (const n in loops) { if (!on) loops[n].fade = 3; spin(n); } };
    // нэрийн дэлгэцийн хөгжим: асаахад тоглоомын давтагдах дуунууд намдаж, унтраахад буцаж ирнэ
    const ner = (on, fade = 1.2) => { if (on) seen = false; if (title === on) return; title = on; Object.assign(loops['@ner'] = loops['@ner'] || {}, { v: 1, fade, of: 'tuulch' }); if (on) wake(); for (const n in loops) spin(n); if (!on) setTimeout(() => { if (ctx && !title && !live && !seen) ctx.suspend().catch(() => {}); }, fade * 1000 + 100); };
    for (const k of ['touchend', 'pointerup', 'keydown']) window.addEventListener(k, wake, true);   // утас дуугарсны дараа ч сэргээнэ
    const play = (n, v, p, w) => {
      const m = DUU.sfx[n]; if (!ctx || !sfx || !m || ctx.state !== 'running' || busy > 18) return;
      const s = ctx.createBufferSource(), g = ctx.createGain(); s.buffer = sfx; s.playbackRate.value = p; g.gain.value = v * m[2]; s.connect(g); g.connect(bus.duu); busy++;
      const t0 = ctx.currentTime + Math.max(0, w), t1 = t0 + m[1] / p; g.gain.setValueAtTime(v * m[2], Math.max(t0, t1 - .03)); g.gain.linearRampToValueAtTime(0, t1);
      s.onended = () => { busy--; g.disconnect(); }; s.start(t0, m[0], m[1]);
    };
    // давтагдах дуу: чанга 0 болоход аажим намдаж, хөгжмийн задалсан санах ойг чөлөөлнө (газрын хөгжим зогссон газраасаа үргэлжилнэ, тулааных эхнээсээ)
    const pos = (t, m) => (t < m[2] ? t : m[1] + (t - m[1]) % (m[2] - m[1]));
    const spin = async (n) => {
      const L = loops[n], m = DUU.loops[L.of || n], loud = () => ((n === '@ner') === title && !seen && !(still_ && m[4]) ? L.v : 0); if (!ctx || !m || L.wait) return;
      if (loud() > 0 && !L.src) {
        L.wait = true; try { L.buf = L.buf || await load(m[0], m[4] ? 32000 : 24000); } catch (e) { console.error(e); } L.wait = false; if (!L.buf || loud() <= 0 || L.src) return;
        L.g = ctx.createGain(); L.g.gain.value = 0; L.g.connect(bus[m[4] ? 'hogjim' : 'duu']); const at = m[4] ? L.at || 0 : m[1];
        L.src = ctx.createBufferSource(); L.src.buffer = L.buf; L.src.loop = true; L.src.loopStart = m[1]; L.src.loopEnd = m[2]; L.src.connect(L.g); L.t0 = ctx.currentTime - at; L.src.start(0, at);
      }
      if (!L.src) return;
      const t = ctx.currentTime, g = L.g.gain, v = loud(); g.cancelScheduledValues(t); g.setValueAtTime(g.value, t); g.linearRampToValueAtTime(v * m[3], t + L.fade); clearTimeout(L.off);
      if (v <= 0) L.off = setTimeout(() => { if (loud() > 0 || !L.src) return; L.at = n === 'fight' || n === 'boss' ? 0 : pos(ctx.currentTime - L.t0, m); L.src.stop(); L.src.disconnect(); L.g.disconnect(); L.src = null; if (m[4]) L.buf = null; }, L.fade * 1000 + 200);
    };
    const loop = (n, v, fade) => { const L = loops[n] = loops[n] || {}; L.v = v; L.fade = fade; spin(n); };
    // дүрийн яриа: нэг дор нэг л хүн. n '' бол зогсооно; next дараагийн мөрийн дууг урьдчилж татна. Файл нь yaria/нэр.mp3, байхгүй бол бичвэр л гарна
    const YARIA = @YARIA@; let voice = null, turn = 0;
    const talk = (n, next) => {
      const my = ++turn; if (voice) { const o = voice; voice = null; const t = ctx.currentTime; o.g.gain.setValueAtTime(1, t); o.g.gain.linearRampToValueAtTime(0, t + .06); o.s.stop(t + .08); }
      if (!ctx) return; const f = (q) => 'yaria/' + q + '.mp3';
      if (YARIA.includes(n)) load(f(n), 32000).then((b) => {
        if (my !== turn || ctx.state !== 'running') return;
        const s = ctx.createBufferSource(), g = ctx.createGain(); s.buffer = b; g.gain.value = 1; s.connect(g); g.connect(bus.yaria); const v = voice = { s, g };
        s.onended = () => { g.disconnect(); if (voice === v) voice = null; }; s.start(0);
      }).catch((e) => console.error(e));
      if (YARIA.includes(next)) get_(f(next)).catch(() => {});
    };
    const levels = (h, d, y = d) => { amount = { hogjim: h * h, duu: d * d, yaria: y * y }; for (const k in bus) bus[k].gain.setTargetAtTime(amount[k], ctx.currentTime, .03); };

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
      if (c.set && !set) { set = c.set; if (ctx && typeof set.music === 'number') levels(set.music, set.sfx ?? .9, set.voice ?? set.sfx ?? .9); }
      read = true; ok = s.exists; tell(); if (dirty || rec && (!c.rec || c.rec.at < rec.at)) push(true);
    };
    cloud().catch((e) => console.error(e));
    const save = (text) => { game = game || String(Date.now()); rec = { text, at: Date.now(), game }; ls = put(KEY, rec) && ls; push(); };
    const flush = () => { if (!live) return; if (godot) godot('save'); push(true); };
    document.addEventListener('visibilitychange', () => { if (document.hidden) { flush(); if (ctx) ctx.suspend().catch(() => {}); } else if ((live || title || seen) && ctx) ctx.resume().catch(() => {}); });
    window.addEventListener('pagehide', flush);
    return {
      play, loop, soon, talk, ner, see, quiet, levels, save, title: () => {}, shown: () => {},
      bind: (f) => { godot = f; }, settings: () => (set ? JSON.stringify(set) : ''), saveSettings: (t) => { set = JSON.parse(t); put(SET, set); push(); },
      where: () => (ok ? 'cloud' : ls ? 'local' : 'none'),
      // хуудасны тал
      has: () => !!rec, onsave: (f) => { tell = f; }, live: () => { live = true; see(false); wake(); }, rest,
      start: (how) => { if (how === 'load') { game = rec.game || String(rec.at); godot('load', rec.text); } else { game = String(Date.now()); rec = null; godot(how); } },
      ready: () => !!godot,
    };
  })();
