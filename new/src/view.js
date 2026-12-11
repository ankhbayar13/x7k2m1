// Дэлгэцийн чиглэл: утас босоо бол тайзыг 90° эргүүлж хэвтээ харуулна
export const VIEW = { rot: false, w: 0, h: 0 };
export function toStage(cx, cy) { return VIEW.rot ? { x: cy, y: innerWidth - cx } : { x: cx, y: cy }; }
