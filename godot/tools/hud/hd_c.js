// what the live game got on 12-24: gift tabs, item pictures, profile buttons, numbers' pictures, the green arrow
for(const k of ['d7','cal','lv','dq','wh','fr','vip']) put('gt_'+k,'hf/gh/t_'+k+'.webp','gift',104,96);
for(const k of ['ch_war','ch_conq','ch_base','ch_clan','ch_leg','ls','med','pay','sum','title','frame','eagle']) put('it_'+k,'hf/it/'+k+'.webp','item',112,112);
for(const k of ['me','st','hr','se','ti']) put('pi_'+k,'hf/pf/i_'+k+'.webp','prof',84,84); for(const k of ['im','lk','vl','gr','0']) put('pb_'+k,'hf/pf/b_'+k+'.webp','prof',120,120); put('pr1','hf/pf/r1.webp','prof',184,184);
for(const k of ['m5','m2','e10','mA','c1','mB','c5','c4']) put('rs_'+k,'hf/rs/rs_'+k+'.webp','prof',88,88); put('rs_w2','hf/rs/rs_w2.webp','prof',160,160);
for(const k of ['gift','chest2','war','map']) put('ob_'+k,'hf/ob/'+k+'.webp','item',170,170);
{ const q=ev('SPR.arrow.img'); a.fs.writeFileSync('/tmp/god/hs/arrow.img',q.toBuffer?await q.toBuffer('png'):Buffer.from(q.toDataURL().split(',')[1],'base64')); }
