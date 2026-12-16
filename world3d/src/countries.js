// Улсууд: тоглоомын өгөгдөл (байрлал, хүч, цэрэг, өнгө, хааны зураг) + 3D хотын хэв маяг
import { COUNTRIES } from './world-data.js';

export { COUNTRIES };
export const HOME = { n: 'Миний нутаг', x: 1500, y: 2700, p: 0, ty: 'cav', c: '#ffd770', kg: 'mn', home: 1 };
export const TY = { heavy: 'Хүнд явган', cav: 'Морьт', archer: 'Харваач', foot: 'Явган' };
export const fmt = n => String(Math.round(n)).replace(/\B(?=(\d{3})+(?!\d))/g, ',');

// Хотын хэв маяг (бүс нутгаар)
const STYLE = {
  euro: ['Кастиль', 'Арагон', 'Франц', 'Англи', 'Ариун Ромын', 'Сицили', 'Папын улс', 'Польш', 'Унгар', 'Литва', 'Ливон'],
  nordic: ['Дани', 'Норвег', 'Швед'],
  rus: ['Новгород', 'Владимир-Суздаль', 'Рязань', 'Киев', 'Галич-Волынь'],
  byz: ['Болгар', 'Гүрж', 'Киликийн Армен', 'Трапезунд', 'Никей (Византи)', 'Эфиоп'],
  islam: ['Волгийн Булгар', 'Азербайжан', 'Сэлжүк Рум', 'Аббасид', 'Аюбид (Египет)', 'Аюбид (Сири)', 'Хижаз', 'Йемен', 'Хорезм',
    'Мавераннахр', 'Хорасан', 'Фарс', 'Герат', 'Газни', 'Альмохад', 'Тлемсен', 'Хафсид', 'Дели'],
  alamut: ['Аламут'],
  sahel: ['Мали', 'Канем', 'Нуби'],
  india: ['Бенгал', 'Гуджарат', 'Ядава', 'Пандья'],
  tibet: ['Төвд (Сакья)'],
  seasia: ['Паган', 'Кхмер', 'Чампа'],
  china: ['Дай Вьет', 'Дали', 'Тангуд', 'Алтан улс', 'Корё'],
  japan: ['Япон (Камакура)'],
  oasis: ['Уйгур'],
  khitan: ['Хар Хятан'],
  forest: ['Югра'],
};
const byName = {};
for (const [k, list] of Object.entries(STYLE)) for (const n of list) byName[n] = k;

export const ALL = COUNTRIES.map((c, i) => ({ ...c, id: i, style: byName[c.n] || 'steppe' }));
ALL.push({ ...HOME, id: COUNTRIES.length, style: 'home' });

// Тугны тэмдэг (энгийн хэлбэр)
export const EMBLEM = {
  euro: 'cross', nordic: 'cross', rus: 'cross', byz: 'cross', islam: 'crescent', alamut: 'crescent', sahel: 'crescent',
  india: 'wheel', tibet: 'wheel', seasia: 'wheel', china: 'sun', japan: 'sun', oasis: 'sun', khitan: 'sun', forest: 'tree',
  steppe: 'flame', home: 'flame', homeDf: 'flame',
};

// ---- Тоглоомын (index.html) дэлхийн газрын зургаас: 10 клан (CLN), дээрэмчдийн 20 бааз (wmGen, seed 4242, гэр = Миний нутаг) ----
export const CLANS_SRC = [
  { n: 'Хэнтий', c: '#e0b030', x: 1600, y: 2700 }, { n: 'Онон', c: '#d9534f', x: 2400, y: 2150 }, { n: 'Хэрлэн', c: '#e67e22', x: 2700, y: 2950 },
  { n: 'Хангай', c: '#2e86c1', x: 1500, y: 1500 }, { n: 'Алтай', c: '#8e44ad', x: 700, y: 1900 }, { n: 'Говь', c: '#16a085', x: 700, y: 3000 },
  { n: 'Туул', c: '#95a5a6', x: 1700, y: 3700 }, { n: 'Хөвсгөл', c: '#27ae60', x: 500, y: 900 }, { n: 'Сэлэнгэ', c: '#c0392b', x: 2500, y: 3800 }, { n: 'Орхон', c: '#5dade2', x: 2600, y: 900 }];
// Хэнтий кланы буудал Миний нутагтай давхцахгүйн тулд бага зэрэг зөөсөн (бүсийн төв хэвээр)
const CLAN_SHIFT = { 'Хэнтий': [1680, 2640] };
export const CAMPS_SRC = [{"x":1939,"y":332,"lv":5,"p":1762},{"x":921,"y":2704,"lv":2,"p":257},{"x":833,"y":3577,"lv":3,"p":603},{"x":1478,"y":921,"lv":5,"p":1762},{"x":1894,"y":1401,"lv":4,"p":1103},{"x":945,"y":1870,"lv":3,"p":603},{"x":1963,"y":1680,"lv":3,"p":603},{"x":1950,"y":4086,"lv":4,"p":1103},{"x":1208,"y":3796,"lv":3,"p":603},{"x":2844,"y":202,"lv":5,"p":1762},{"x":1457,"y":3273,"lv":2,"p":257},{"x":516,"y":741,"lv":5,"p":1762},{"x":1727,"y":851,"lv":4,"p":1103},{"x":2392,"y":579,"lv":5,"p":1762},{"x":2696,"y":583,"lv":5,"p":1762},{"x":2565,"y":3035,"lv":3,"p":603},{"x":2065,"y":3242,"lv":2,"p":257},{"x":1979,"y":544,"lv":5,"p":1762},{"x":2370,"y":1127,"lv":5,"p":1762},{"x":1280,"y":2776,"lv":1,"p":60}];
let _id = ALL.length;
export const CLANS = CLANS_SRC.map(k => { const s = CLAN_SHIFT[k.n]; return { ...k, zx: k.x, zy: k.y, x: s ? s[0] : k.x, y: s ? s[1] : k.y, kind: 'clan', style: 'clan', id: _id++ }; });
export const CAMPS = CAMPS_SRC.map(k => ({ ...k, n: 'Дээрэмчдийн бааз', c: '#1c1814', kind: 'camp', style: 'camp', id: _id++ }));
// ---- Бусад тоглогчдын хот (демо): live тоглоомд Firestore 'lb' жагсаалтаас ирдэг (нэр n, хүч p, клан cl, түвшин l).
// Энд хэдэн тоглогчийг янз бүрийн түвшинтэй дуурайлгав. Хот нь тухайн тоглогчийн өөрийн түвшнээс хамаарч томорно.
export const PLAYERS_SRC = [
  { n: 'Бат-Эрдэнэ', l: 3, cl: 'Онон' }, { n: 'Сарнай', l: 7, cl: 'Хэрлэн' }, { n: 'Ганзориг', l: 12, cl: 'Хангай' },
  { n: 'Номин', l: 19, cl: 'Туул' }, { n: 'Төмөр-Очир', l: 28, cl: 'Алтай' }, { n: 'Хулан', l: 45, cl: 'Сэлэнгэ' }];
export const playerTier = l => l >= 25 ? 3 : l >= 10 ? 2 : 1;
export const TIER_NAME = { 1: 'Гэр хороо', 2: 'Хэрэмт хот', 3: 'Их ордон' };
export const PLAYERS = PLAYERS_SRC.map((k, i) => { const cl = CLANS.find(c => c.n === k.cl) || CLANS[0], a = i * 2.4 + 0.7;
  return { ...k, lv: k.l, p: Math.round(400 + k.l * k.l * 55), c: cl.c, x: cl.x + Math.cos(a) * 190, y: cl.y + Math.sin(a) * 190, kind: 'player', style: 'player', id: _id++ }; });
export const ALLX = ALL.concat(CLANS, CAMPS, PLAYERS);
EMBLEM.clan = 'flame'; EMBLEM.camp = 'skull'; EMBLEM.player = 'flame';
// ---- Тоглоомд суулгасан горим: тоглоомын бодит өгөгдлөөр солих (parent.W3D.data()) ----
// Газрын зургийн хил 75 улсын дарааллаар бэлдсэн тул ALL[0..75]-ын дараалал хэвээр; бусад улс араас нэмэгдэнэ.
export function applyGame(G) {
  const home = ALL.find(c => c.home);
  home.x = HOME.x = G.C.x; home.y = HOME.y = G.C.y; home.gid = 'city';
  home.df = (G.me && G.me.df) || [0, 0, 0]; home.lv = Math.max(1, (G.me && G.me.lv) | 0); home.style = 'player'; { const mc = (G.clans || []).find(q => q.my); if (mc && mc.c) home.c = mc.c; } // бусад тоглогчийн адил түвшнээр // өөрийн хамгаалалтын түвшин (цамхаг, хэрэм, цайз)
  const used = new Set();
  for (const e of G.ents) {
    if (e.t !== 'kingdom') continue;
    const c = ALL.find(q => !q.home && q.gid == null && q.n === e.n && Math.hypot(q.x - e.x, q.y - e.y) < 160);
    if (c) { c.gid = e.id; c.p = e.p; if (e.ty) c.ty = e.ty; used.add(e.id); }
  }
  // Тоглоомд байхгүй (эсвэл өөр газар байгаа) хуучин улсыг 3D-д барихгүй — давхар хот гарахгүй.
  for (const c of ALL) if (!c.home && c.gid == null) c.skip = 1;
  for (const e of G.ents) {
    if (e.t !== 'kingdom' || used.has(e.id)) continue;
    ALL.push({ n: e.n, x: e.x, y: e.y, p: e.p, ty: e.ty, c: e.c || '#c0392b', kg: 'a', id: ALL.length, style: byName[e.n] || 'steppe', gid: e.id });
  }
  let id = ALL.length;
  CLANS.length = 0;
  for (const q of G.clans) CLANS.push({ n: q.n, c: q.c, zx: q.x, zy: q.y, x: q.hx, y: q.hy, kind: 'clan', style: 'clan', ci: q.i, my: !!q.my, id: id++ });
  CAMPS.length = 0;
  for (const e of G.ents) if (e.t === 'camp' && !e.hq) CAMPS.push({ x: e.x, y: e.y, lv: e.lv || 1, p: e.p, n: 'Дээрэмчдийн бааз', c: '#1c1814', kind: 'camp', style: 'camp', gid: e.id, id: id++ });
  PLAYERS.length = 0; // демо тоглогчид live-д байхгүй: жинхэнэ тоглогчид bridge-ээс (G.pls) ирнэ
  ALLX.length = 0; ALLX.push(...ALL.filter(c => !c.skip), ...CLANS, ...CAMPS);
}
