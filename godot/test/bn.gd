extends SceneTree
# test: the lasting effects by the new sums equal the tables the heroes had before; laws, wonders and the council add to them
func _init() -> void:
	Assets.open(); GS.load_all(); HU.load_all(null); HC.open(); var bad := 0; var n := 0
	for id in HU.D.ef:
		GS.tal.l = {id: 3}; GS.ver += 1; var a := BN.r("mil_atk"); var h := BN.r("mil_hp"); GS.tal.l = {}; GS.ver += 1; a -= BN.r("mil_atk"); h -= BN.r("mil_hp")
		var o: Array = HS.D.rs.get(id, [0.0, 0.0]); n += 1; if absf(a - o[0] * 3) > 1e-6 or absf(h - o[1] * 3) > 1e-6: bad += 1; print(id, " ", a, " ", h, " ", o)
	print("studies ", n, " different ", bad); print("base ", BN.r("mil_all"), " ", BN.r("eco_sell"), " cap ", GS.cap(), " sell ", GS.sell_mult())
	for l in HU.D.law: if l.id in ["z1", "z5"]: BN.toggle(l)
	print("laws ", BN.used(), "/", BN.budget(), " sell ", GS.sell_mult(), " atk ", BN.r("mil_atk")); HC.hr = {a = 2, u = GS.now() + 100}; GS.ver += 1; print("council atk ", BN.r("mil_atk"))
	for k in 3: print("festival ", BN.WST[k][0], " ", Time.get_datetime_string_from_unix_time(int(BN.wev(k)[0]) + 28800), " to ", Time.get_datetime_string_from_unix_time(int(BN.wev(k)[1]) + 28800))
	print("season ", BN.sno(), " left ", BN.days(BN.sleft())); quit()
