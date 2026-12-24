import re
s=open('/tmp/war/src/main.gd').read()
s=re.sub(r'(?<=\w):= ',' := ',s)
parts=re.split(r'(?m)^(?=func |static func |class )',s)
drop='''_ready _debug_shots _shot_fight _save_shot _make_materials _prop _make_env _make_ground _make_water _scatter _make_props _make_tall_grass _make_camps _make_base _smoke _read_cfg _make_units _mm _process _layout _patrol _fig_face _push_figs _kill_figs _corpse _settle_dead _render_units _spawn_arrow _update_projectiles _dust _finish _flash _apply_camera _start_camera _over_ui _unhandled_input _pinch_reset _toggle_demo_siege _next_map _next_view _sb _lbl _btn _bar _make_engine_bars _place_bar _update_engine_bars _panel _make_ui _report _make_commander_panel _make_order_panel _refresh_sel _short _toast _update_ui _drop _update_drops _prop_in _castle_prop _make_castle _update_castle_fx _fling _puff _make_hero _render_hero _dust_material _dust_emitter _update_cav_dust _place_ladders _fit_figs'''.split()
head=parts[0]; out=[]; got=set()
for p in parts[1:]:
    n=re.match(r'(?:static )?func (\w+)',p); n=n.group(1) if n else 'class'
    if n in drop: got.add(n); 
    else: out.append((n,re.sub(r'\n{3,}','\n\n',p)))
print('missing',set(drop)-got); print([n for n,_ in out])
open('/tmp/god/war/keep.gd','w').write(re.sub(r'\n{3,}','\n\n',head)+'\n'.join(p.rstrip()+'\n' for _,p in out))
