/* Local save adapter for the 3D client. Existing game's save data is never overwritten. */
const KEY = 'tnk3d.save.v1';
const EMPTY = Object.freeze({
  version: 1,
  selectedChapter: 1,
  completedChapters: [],
  unlockedHeroes: [],
  completedBattles: [],
  settings: { quality: 'auto', music: true, sound: true }
});

export function loadSave() {
  try {
    const parsed = JSON.parse(localStorage.getItem(KEY) || 'null');
    if (!parsed || parsed.version !== 1) return structuredClone(EMPTY);
    return { ...structuredClone(EMPTY), ...parsed,
      settings: { ...EMPTY.settings, ...(parsed.settings || {}) } };
  } catch {
    return structuredClone(EMPTY);
  }
}

export function writeSave(next) {
  const safe = { ...structuredClone(EMPTY), ...next, version: 1 };
  localStorage.setItem(KEY, JSON.stringify(safe));
  return safe;
}

export function reset3DSave() {
  localStorage.removeItem(KEY);
  return structuredClone(EMPTY);
}
