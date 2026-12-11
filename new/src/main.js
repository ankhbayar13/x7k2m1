// Тал нутгийн хаан — Phaser шинэ хувилбар. Утас босоо байвал тайзыг 90° эргүүлж үргэлж хэвтээ харуулна.
import { WorldMap } from './scenes/WorldMap.js';
import { VIEW } from './view.js';

const stage = document.getElementById('stage');

function layout() {
  const iw = innerWidth, ih = innerHeight;
  VIEW.rot = ih > iw;
  VIEW.w = VIEW.rot ? ih : iw;
  VIEW.h = VIEW.rot ? iw : ih;
  Object.assign(stage.style, VIEW.rot
    ? { width: VIEW.w + 'px', height: VIEW.h + 'px', left: iw + 'px', top: '0px', transformOrigin: '0 0', transform: 'rotate(90deg)' }
    : { width: iw + 'px', height: ih + 'px', left: '0px', top: '0px', transform: 'none' });
}

layout();
const game = new Phaser.Game({
  type: Phaser.AUTO,
  parent: 'stage',
  width: VIEW.w,
  height: VIEW.h,
  backgroundColor: '#1b3a5c',
  input: { mouse: false, touch: false, keyboard: false },   // оролтыг бид өөрсдөө (эргүүлсэн үед зөв ажиллахаар) хийнэ
  scale: { mode: Phaser.Scale.NONE },
  render: { antialias: true, pixelArt: false },
  scene: [WorldMap],
});
addEventListener('resize', () => { layout(); game.scale.resize(VIEW.w, VIEW.h); });
