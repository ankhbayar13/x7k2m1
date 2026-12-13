/* Tal Nutgiin Khaan 3D — campaign data adapter.
   Reads the existing historical source without modifying it. */
const SOURCE_URL = '../hf/nt.json';

export async function loadCampaign() {
  const response = await fetch(SOURCE_URL, { cache: 'no-cache' });
  if (!response.ok) throw new Error(`Түүхийн өгөгдөл ачаалж чадсангүй: HTTP ${response.status}`);
  const raw = await response.json();
  if (!raw || !Array.isArray(raw.ch)) throw new Error('hf/nt.json-ийн ch бүлгийн бүтэц олдсонгүй.');
  return {
    intro: raw.intro || '',
    chapters: raw.ch.map((chapter, index) => ({
      id: index + 1,
      title: String(chapter.n || `Бүлэг ${index + 1}`),
      section: String(chapter.s || ''),
      period: String(chapter.y || ''),
      paragraphs: Array.isArray(chapter.p) ? chapter.p.map(String) : []
    }))
  };
}

export function chapterProgress(chapters, completedIds = []) {
  const completed = new Set(completedIds);
  return {
    completed: chapters.filter(ch => completed.has(ch.id)).length,
    total: chapters.length,
    percent: chapters.length ? Math.round(chapters.filter(ch => completed.has(ch.id)).length / chapters.length * 100) : 0
  };
}
