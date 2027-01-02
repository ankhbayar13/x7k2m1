# Богино кино: бүлгийн төгсгөл (docs/ZOHIOL.txt 9, 10; эзэн 2027-01-01 «Галын дэргэд»). "wake" сэргэсэн ойд Хонгор сэрэх, "fire" ойн захын галын дэргэд, Савар. D = demo.gd
# Кино хэв маяг: хар зурвас, жижиг хадмал, хайрцаг, товч, нэр байхгүй; мөр өөрөө солигдоно (SAY: дууны урт), дарвал дараагийн мөр. Хэн ч зүгээр зогсохгүй: DO нь хүн бүрийн хийх зүйл.
# Мөр: [хэн, бичвэр, сэтгэл, кадрын нэр, хугацаа]: чимээгүй мөрд хугацаа нь бүтэн урт, үгтэй мөрд дууны дараах амьсгаа. Кадр: CAM нэр -> зүсэлтүүд [эхлэх сек, нүд, хараа, линз, нүд, хараа, линз]; o (гал)-оос метрээр, x зүүн баруун, z урагш +
extends "res://scene.gd"
const Horse := preload("res://horse.gd")
const GAL := Vector2(-1.0, -294.3)
const N2 := "float gh(vec2 q){ q = mod(q, 64.); return fract(sin(dot(q, vec2(12.71, 31.17))) * 437.585); } float gn(vec2 q){ vec2 i = floor(q); vec2 f = q - i; f = f * f * (3. - 2. * f); return mix(mix(gh(i), gh(i + vec2(1., 0.)), f.x), mix(gh(i + vec2(0., 1.)), gh(i + vec2(1.)), f.x), f.y); } "
const WAKE := [
	["hush", "", {"h": "calm", "j": "calm", "m": "happy"}, "grass", 4.0],
	["hush", "", {"h": "calm"}, "petal", 3.3],
	["h", "Аан?! Хаана байна тэр? …Дуусчихсан юм уу?", {"h": "wow", "j": "smile", "m": "happy"}, "aan", .35],
	["j", "Дууссан. Чи хэвтэж бай.", {"h": "wow", "j": "smile", "m": "laugh"}, "over", .25],
	["h", "Үгүй, би ард үлдсэн хэдрүүгээ явлаа. Гэрт нь хүргэж өгөхгүй бол миний сэтгэл амрахгүй нь. Та хоёр яваад байж бай!", {"h": "bold", "j": "calm", "m": "wow"}, "ard", .2],
	["hush", "", {"h": "calm", "j": "calm", "m": "wow"}, "isgeree", 2.3],
	["hush", "", {"h": "bold", "j": "smile", "m": "happy"}, "mord", 6.4]]
const FIRE := [
	["hush", "", {"s": "calm", "j": "calm", "m": "calm"}, "wide", 5.6],
	["hush", "", {}, "pour", 3.2],
	["s", "Хоёулаа ирчихэж. Цай ч яг буцаллаа. Суу, суу.", {"s": "happy", "j": "smile", "m": "happy"}, "inv", .5],
	["hush", "", {"j": "kind", "m": "happy", "s": "happy"}, "give", 2.8],
	["hush", "", {"j": "calm", "m": "calm", "s": "calm"}, "sip", 6.0],
	["m", "Бид гурвуулаа шүү дээ. Яагаад таван аяга байгаа юм?", {"m": "wow", "j": "calm", "s": "calm"}, "five", .7],
	["s", "Нэгнийх нь эзэн зам дээрээ явна. Нөгөөх нь… их хол явна даа.", {"s": "wise", "m": "wow", "j": "calm"}, "own", .9],
	["hush", "", {"s": "happy", "m": "wow", "j": "wow", "h": "bold"}, "hoof", 3.9],
	["hush", "", {"h": "angry", "m": "wow", "j": "smile", "s": "happy"}, "gulp", 3.0],
	["h", "Өө, амьд гарлаа. За, ярь! Тэр чинь ямар учиртай мангас байсан юм бэ?", {"h": "bold", "m": "happy", "j": "smile", "s": "happy"}, "alive", .15],
	["m", "Мангас биш байсан! Ойн сахиул байсан юм. Хар хүчинд автаад л тийм болчихсон байж. Бид хоёр цэвэрлэсэн чинь хэвэндээ орчихсон!", {"m": "angry", "h": "wow", "j": "smile", "s": "calm"}, "guard", .2],
	["h", "Сахиул аа?! …Тэгээд би сахиулыг хоёр сэлмээрээ цавчаад байсан юм уу?", {"h": "wow", "m": "happy", "j": "smile", "s": "happy"}, "shock", .4],
	["m", "Тэр ч бас таныг шидчихсэн шүү дээ. Тэнцсэн!", {"m": "bold", "h": "shy", "j": "smile", "s": "happy"}, "even", .1],
	["j", "(инээнэ)", {"j": "laugh", "m": "laugh", "h": "laugh", "s": "laugh"}, "laugh", 1.1],
	["j", "Чиний бие яаж байна?", {"j": "kind", "m": "calm", "h": "smile", "s": "calm"}, "body", .35],
	["h", "Зүгээр, зүгээр! …Ёо. Зүгээр ээ.", {"h": "bold", "j": "calm", "m": "happy", "s": "calm"}, "chest", .5],
	["j", "Тосгоныхныг хүргэчихсэн үү?", {"j": "calm", "h": "calm", "m": "calm", "s": "calm"}, "vill", .2],
	["h", "Тийм, бүгд эсэн мэнд гэртээ хүрсэн!", {"h": "smile", "j": "smile", "m": "happy", "s": "happy"}, "home", .3],
	["h", "Өвгөн чинь эдгэж байгаа. Чамайг асуусан.", {"h": "kind", "j": "wow", "m": "happy", "s": "calm"}, "old", .5],
	["j", "…Баярлалаа.", {"j": "kind", "h": "smile", "m": "calm", "s": "calm"}, "thanks", 1.3],
	["s", "Бусад нь тэр хадны цаана байгаа байх аа. Хонгор, чи биеэ дээрдэхээр араас нь яваарай.", {"s": "calm", "j": "calm", "m": "wow", "h": "calm"}, "rock", .3],
	["h", "Би одоо ч явж чадна! …Маргааш явъя.", {"h": "bold", "j": "smile", "m": "happy", "s": "happy"}, "walk", .7],
	["s", "Уулын аманд нэг хүн чамайг хүлээж байгаа. Гар нь жаахан завгүй.", {"s": "wise", "j": "wow", "m": "wow", "h": "calm"}, "man", .4],
	["j", "Би түүнийг яаж таних вэ?", {"j": "doubt", "s": "calm", "m": "calm", "h": "calm"}, "know", .3],
	["s", "Анзаарахгүй өнгөрөхөд хэцүү дээ.", {"s": "happy", "j": "calm", "m": "doubt", "h": "calm"}, "hard", .4],
	["hush", "", {"s": "calm", "j": "wow", "m": "scared", "h": "wow"}, "ripple", 3.6],
	["hush", "", {"s": "calm", "j": "bold", "m": "scared", "h": "angry"}, "turn", 3.4],
	["hush", "", {}, "gate", 6.0],
	["hush", "", {}, "knee", 6.2]]
const SAY := {   # хэлсэн үг -> [дууны урт (сек), [хадмал хэзээ гарах, хадмал], ...]
	"Аан?! Хаана байна тэр? …Дуусчихсан юм уу?": [2.82, [0.00, "Аан?! Хаана байна тэр?"], [1.85, "…Дуусчихсан юм уу?"]],
	"Дууссан. Чи хэвтэж бай.": [2.38, [0.00, "Дууссан. Чи хэвтэж бай."]],
	"Үгүй, би ард үлдсэн хэдрүүгээ явлаа. Гэрт нь хүргэж өгөхгүй бол миний сэтгэл амрахгүй нь. Та хоёр яваад байж бай!": [6.74, [0.00, "Үгүй, би ард үлдсэн хэдрүүгээ явлаа."], [2.75, "Гэрт нь хүргэж өгөхгүй бол миний сэтгэл амрахгүй нь."], [5.55, "Та хоёр яваад байж бай!"]],
	"Хоёулаа ирчихэж. Цай ч яг буцаллаа. Суу, суу.": [4.49, [0.00, "Хоёулаа ирчихэж."], [1.65, "Цай ч яг буцаллаа. Суу, суу."]],
	"Бид гурвуулаа шүү дээ. Яагаад таван аяга байгаа юм?": [3.16, [0.00, "Бид гурвуулаа шүү дээ."], [1.60, "Яагаад таван аяга байгаа юм?"]],
	"Нэгнийх нь эзэн зам дээрээ явна. Нөгөөх нь… их хол явна даа.": [4.96, [0.00, "Нэгнийх нь эзэн зам дээрээ явна."], [2.55, "Нөгөөх нь… их хол явна даа."]],
	"Өө, амьд гарлаа. За, ярь! Тэр чинь ямар учиртай мангас байсан юм бэ?": [5.88, [1.30, "Өө, амьд гарлаа."], [2.85, "За, ярь!"], [3.85, "Тэр чинь ямар учиртай мангас байсан юм бэ?"]],
	"Мангас биш байсан! Ойн сахиул байсан юм. Хар хүчинд автаад л тийм болчихсон байж. Бид хоёр цэвэрлэсэн чинь хэвэндээ орчихсон!": [7.34, [0.00, "Мангас биш байсан! Ойн сахиул байсан юм."], [2.55, "Хар хүчинд автаад л тийм болчихсон байж."], [4.95, "Бид хоёр цэвэрлэсэн чинь хэвэндээ орчихсон!"]],
	"Сахиул аа?! …Тэгээд би сахиулыг хоёр сэлмээрээ цавчаад байсан юм уу?": [5.20, [1.00, "Сахиул аа?!"], [2.40, "…Тэгээд би сахиулыг хоёр сэлмээрээ цавчаад байсан юм уу?"]],
	"Тэр ч бас таныг шидчихсэн шүү дээ. Тэнцсэн!": [3.34, [0.00, "Тэр ч бас таныг шидчихсэн шүү дээ."], [2.40, "Тэнцсэн!"]],
	"(инээнэ)": [3.47],
	"Чиний бие яаж байна?": [1.49, [0.00, "Чиний бие яаж байна?"]],
	"Зүгээр, зүгээр! …Ёо. Зүгээр ээ.": [3.76, [0.00, "Зүгээр, зүгээр!"], [1.90, "…Ёо."], [2.90, "Зүгээр ээ."]],
	"Тосгоныхныг хүргэчихсэн үү?": [1.85, [0.00, "Тосгоныхныг хүргэчихсэн үү?"]],
	"Тийм, бүгд эсэн мэнд гэртээ хүрсэн!": [2.69, [0.00, "Тийм, бүгд эсэн мэнд гэртээ хүрсэн!"]],
	"Бусад нь тэр хадны цаана байгаа байх аа. Хонгор, чи биеэ дээрдэхээр араас нь яваарай.": [6.56, [0.00, "Бусад нь тэр хадны цаана байгаа байх аа."], [3.30, "Хонгор, чи биеэ дээрдэхээр араас нь яваарай."]],
	"Би одоо ч явж чадна! …Маргааш явъя.": [2.80, [0.00, "Би одоо ч явж чадна!"], [1.75, "…Маргааш явъя."]],
	"Өвгөн чинь эдгэж байгаа шүү! Чамайг асуугаад л байна лээ!": [3.16, [0.00, "Өвгөн чинь эдгэж байгаа шүү!"], [1.60, "Чамайг асуугаад л байна лээ!"]],
	"…Баярлалаа, Хонгор.": [1.44, [0.00, "…Баярлалаа, Хонгор."]],
	"Уулын аманд нэг хүн чамайг хүлээж байгаа. Гар нь… жаахан завгүй.": [6.35, [0.00, "Уулын аманд нэг хүн чамайг хүлээж байгаа."], [4.15, "Гар нь… жаахан завгүй."]],
	"Би түүнийг яаж таних юм?": [1.57, [0.00, "Би түүнийг яаж таних юм?"]],
	"Хө хө. Анзаарахгүй өнгөрөхөд хэцүү дээ, тэр чинь.": [5.69, [0.00, "Хө хө."], [2.45, "Анзаарахгүй өнгөрөхөд хэцүү дээ, тэр чинь."]]}
# ---- кадрууд
const CAM := {
	"grass": [[0.0, Vector3(-1.25, .50, 1.20), Vector3(-.10, .20, -.10), 31.0, Vector3(-.98, .44, .78), Vector3(-.28, .17, -.05), 28.0]],
	"petal": [[0.0, Vector3(.55, .95, .62), Vector3(-.50, .08, .0), 22.0, Vector3(.28, .78, .46), Vector3(-.58, .08, .0), 19.0]],
	"aan": [[0.0, Vector3(1.15, .42, .95), Vector3(-.22, .44, .0), 27.0, Vector3(.95, .40, .85), Vector3(-.22, .46, .0), 25.0], [1.8, Vector3(-1.05, .78, .75), Vector3(.9, .62, -.15), 34.0, Vector3(-.95, .74, .70), Vector3(.9, .62, -.15), 32.0]],
	"over": [[0.0, Vector3(.30, .26, .62), Vector3(1.16, .68, -.16), 33.0, Vector3(.34, .24, .58), Vector3(1.16, .70, -.16), 31.0]],
	"ard": [[0.0, Vector3(1.5, .55, 1.25), Vector3(-.10, .42, .0), 29.0, Vector3(1.25, .62, 1.15), Vector3(-.05, .62, .0), 27.0], [2.72, Vector3(.85, .66, .80), Vector3(-.02, .74, .02), 21.0, Vector3(.74, .68, .70), Vector3(-.02, .75, .02), 19.0], [5.5, Vector3(-.9, .95, -1.05), Vector3(.75, .66, .25), 32.0, Vector3(-.95, .98, -1.1), Vector3(.75, .66, .25), 31.0]],
	"isgeree": [[0.0, Vector3(.66, .70, .70), Vector3(.00, .79, .02), 23.0, Vector3(.62, .70, .66), Vector3(.00, .79, .02), 22.0], [1.05, Vector3(1.9, .34, 1.9), Vector3(-1.9, .55, -1.5), 34.0, Vector3(1.8, .36, 1.85), Vector3(-.9, .55, -.7), 34.0]],
	"mord": [[0.0, Vector3(2.0, .52, 1.75), Vector3(-.45, .62, -.35), 30.0, Vector3(1.85, .55, 1.65), Vector3(-.45, .66, -.35), 28.0], [3.1, Vector3(.2, .30, 2.1), Vector3(-.5, .72, -.4), 36.0, Vector3(.1, .28, 2.0), Vector3(-.5, .80, -.4), 36.0], [4.5, Vector3(1.9, 1.02, .55), Vector3(-2.0, .55, -2.2), 32.0, Vector3(1.8, 1.05, .6), Vector3(-3.2, .55, -3.3), 30.0]],
	"wide": [[0.0, Vector3(2.75, 1.65, 5.35), Vector3(-.40, .55, -.6), 37.0, Vector3(2.15, 1.15, 4.35), Vector3(-.32, .52, -.4), 33.0]],
	"pour": [[0.0, Vector3(.52, .74, .62), Vector3(-.22, .34, -.06), 25.0, Vector3(.42, .70, .66), Vector3(-.24, .38, -.06), 23.0]],
	"inv": [[0.0, Vector3(.35, .40, .66), Vector3(-.74, .56, -.08), 23.0, Vector3(.28, .42, .62), Vector3(-.74, .57, -.08), 22.0], [1.6, Vector3(-1.45, .92, -.82), Vector3(.42, .56, 1.30), 33.0, Vector3(-1.38, .88, -.78), Vector3(.42, .46, 1.05), 31.0]],
	"give": [[0.0, Vector3(.30, .68, -.26), Vector3(-.43, .49, .52), 24.0, Vector3(.24, .66, -.20), Vector3(-.43, .49, .52), 22.0]],
	"sip": [[0.0, Vector3(.35, .88, -2.75), Vector3(.02, .42, .2), 29.0, Vector3(.15, .84, -2.55), Vector3(.02, .42, .2), 28.0], [2.5, Vector3(-.66, .58, .32), Vector3(.05, .58, .96), 21.0, Vector3(-.62, .58, .30), Vector3(.05, .60, .96), 19.5], [4.4, Vector3(.16, .46, -.18), Vector3(.78, .42, .66), 20.0, Vector3(.18, .46, -.15), Vector3(.78, .43, .66), 19.0]],
	"five": [[0.0, Vector3(.18, .46, -.15), Vector3(.78, .43, .66), 18.5, Vector3(.20, .46, -.13), Vector3(.78, .44, .66), 17.5], [1.55, Vector3(.55, .52, -.30), Vector3(-.10, .12, -.84), 25.0, Vector3(.38, .44, -.28), Vector3(.0, .13, -.86), 21.0]],
	"own": [[0.0, Vector3(.00, .50, .48), Vector3(-.74, .565, -.08), 24.0, Vector3(-.04, .50, .45), Vector3(-.74, .565, -.08), 23.0], [2.5, Vector3(.02, .29, -.36), Vector3(.30, .15, -1.6), 31.0, Vector3(.02, .25, -.38), Vector3(.30, .22, -1.6), 28.0]],
	"hoof": [[0.0, Vector3(-1.5, .80, -1.25), Vector3(.45, .46, .5), 29.0, Vector3(-1.4, .78, -1.2), Vector3(.55, .46, .45), 27.0], [1.05, Vector3(-.55, .20, -2.35), Vector3(4.6, .85, 2.9), 35.0, Vector3(-.65, .30, -2.45), Vector3(2.2, .72, -.85), 36.0]],
	"gulp": [[0.0, Vector3(-.70, .26, -.25), Vector3(.55, .46, -1.0), 36.0, Vector3(-.68, .25, -.27), Vector3(.45, .58, -1.0), 35.0], [1.12, Vector3(-.52, .74, -1.50), Vector3(.36, .78, -.98), 27.0, Vector3(-.46, .72, -1.46), Vector3(.36, .80, -.98), 24.0]],
	"alive": [[0.0, Vector3(-.36, .60, -.42), Vector3(.36, .76, -1.0), 23.0, Vector3(-.32, .60, -.44), Vector3(.36, .76, -1.0), 21.0], [2.75, Vector3(-1.05, .88, 1.05), Vector3(.60, .46, -.30), 31.0, Vector3(-.92, .82, 1.00), Vector3(.66, .44, -.30), 27.0]],
	"guard": [[0.0, Vector3(.06, .50, -.10), Vector3(.78, .44, .66), 24.0, Vector3(.10, .50, -.06), Vector3(.78, .45, .66), 22.0], [2.5, Vector3(1.55, .84, -1.02), Vector3(.55, .44, .62), 28.0, Vector3(1.48, .82, -.98), Vector3(.60, .44, .62), 26.0], [4.9, Vector3(1.75, .62, 1.28), Vector3(.1, .46, .15), 30.0, Vector3(1.62, .60, 1.22), Vector3(.12, .47, .15), 28.0]],
	"shock": [[0.0, Vector3(.22, .58, .18), Vector3(.98, .58, -.40), 23.0, Vector3(.28, .58, .14), Vector3(.98, .59, -.40), 20.0], [2.35, Vector3(.10, .66, .44), Vector3(.98, .54, -.40), 31.0, Vector3(.12, .64, .42), Vector3(.98, .54, -.40), 28.0]],
	"even": [[0.0, Vector3(.10, .48, .02), Vector3(.78, .43, .66), 23.0, Vector3(.13, .48, .05), Vector3(.78, .44, .66), 21.0]],
	"laugh": [[0.0, Vector3(-.55, .86, -2.35), Vector3(.18, .44, .15), 30.0, Vector3(-.42, .82, -2.2), Vector3(.18, .44, .15), 28.0], [1.45, Vector3(-.42, .52, .16), Vector3(.05, .60, .97), 23.0, Vector3(-.38, .52, .20), Vector3(.05, .61, .97), 20.0]],
	"body": [[0.0, Vector3(-.10, .54, .05), Vector3(.05, .59, .97), 21.0, Vector3(-.08, .54, .08), Vector3(.05, .59, .97), 20.0]],
	"chest": [[0.0, Vector3(.14, .62, .34), Vector3(.98, .56, -.40), 31.0, Vector3(.16, .62, .32), Vector3(.98, .56, -.40), 29.0], [1.85, Vector3(.38, .56, .06), Vector3(.98, .58, -.40), 23.0, Vector3(.40, .56, .05), Vector3(.98, .58, -.40), 22.0]],
	"vill": [[0.0, Vector3(1.38, .78, -.98), Vector3(.05, .56, .97), 24.0, Vector3(1.34, .77, -.95), Vector3(.05, .56, .97), 23.0]],
	"home": [[0.0, Vector3(-.62, .80, 1.34), Vector3(.90, .54, -.40), 25.0, Vector3(-.58, .79, 1.30), Vector3(.90, .54, -.40), 24.0]],
	"old": [[0.0, Vector3(.30, .56, .08), Vector3(.98, .58, -.40), 21.0, Vector3(.33, .56, .06), Vector3(.98, .58, -.40), 20.0], [1.55, Vector3(-.34, .54, .22), Vector3(.05, .59, .97), 20.0, Vector3(-.32, .54, .25), Vector3(.05, .59, .97), 18.5]],
	"thanks": [[0.0, Vector3(-.22, .58, .42), Vector3(.05, .34, .84), 20.0, Vector3(-.21, .56, .43), Vector3(.05, .38, .86), 20.0], [.62, Vector3(-.28, .50, .30), Vector3(.05, .58, .97), 19.0, Vector3(-.25, .50, .33), Vector3(.05, .58, .97), 17.5]],
	"rock": [[0.0, Vector3(.02, .52, .42), Vector3(-.74, .58, -.08), 25.0, Vector3(-.03, .52, .40), Vector3(-.74, .58, -.08), 23.0], [1.25, Vector3(.55, 1.05, 3.5), Vector3(.45, .62, -4.0), 36.0, Vector3(.50, 1.15, 3.2), Vector3(.45, .78, -4.0), 34.0], [3.25, Vector3(-1.45, .84, -.55), Vector3(.85, .50, -.28), 25.0, Vector3(-1.40, .82, -.50), Vector3(.88, .50, -.30), 23.0]],
	"walk": [[0.0, Vector3(-.35, .42, .62), Vector3(.95, .66, -.42), 32.0, Vector3(-.30, .42, .60), Vector3(.95, .60, -.42), 31.0]],
	"man": [[0.0, Vector3(-.08, .46, .40), Vector3(-.74, .58, -.08), 20.0, Vector3(-.13, .46, .36), Vector3(-.74, .59, -.08), 18.0], [3.95, Vector3(-.42, .52, .12), Vector3(.05, .58, .97), 20.0, Vector3(-.39, .52, .16), Vector3(.05, .59, .97), 18.5]],
	"know": [[0.0, Vector3(-1.30, .84, -.62), Vector3(.05, .54, .97), 24.0, Vector3(-1.27, .83, -.60), Vector3(.05, .54, .97), 23.0]],
	"hard": [[0.0, Vector3(-.10, .48, .36), Vector3(-.74, .58, -.08), 20.0, Vector3(-.14, .48, .33), Vector3(-.74, .58, -.08), 18.5], [4.0, Vector3(.62, .40, -.42), Vector3(.17, .12, -.85), 24.0, Vector3(.52, .34, -.46), Vector3(.17, .13, -.85), 20.0]],
	"ripple": [[0.0, Vector3(.40, .30, -.60), Vector3(.17, .125, -.85), 21.0, Vector3(.36, .28, -.63), Vector3(.17, .13, -.85), 18.0], [2.1, Vector3(-.25, .72, -2.45), Vector3(.10, .46, .2), 27.0, Vector3(-.22, .70, -2.3), Vector3(.10, .48, .2), 25.0]],
	"turn": [[0.0, Vector3(.35, .95, 2.6), Vector3(.30, 1.1, -3.5), 36.0, Vector3(.30, 1.75, 1.7), Vector3(.45, 1.75, -4.0), 30.0]]}
const GATE := {   # Саварын кадр: uulam.gd-ийн төвөөс
	"gate": [[0.0, Vector3(-2.2, 2.2, 21.0), Vector3(.1, 4.6, 0), 34.0, Vector3(-1.5, 1.5, 15.5), Vector3(.1, 3.4, 0), 31.0], [3.2, Vector3(2.7, .55, 7.4), Vector3(.0, 1.35, 0), 33.0, Vector3(2.4, .45, 6.6), Vector3(.0, 1.25, 0), 31.0]],
	"knee": [[0.0, Vector3(-1.9, .55, 4.9), Vector3(.0, .95, 0), 27.0, Vector3(-1.7, .55, 4.6), Vector3(.0, .85, 0), 25.0], [2.9, Vector3(.5, 1.0, 8.6), Vector3(.0, 1.9, 0), 32.0, Vector3(.2, 1.1, 11.5), Vector3(.0, 2.9, 0), 33.0]]}
const DUSK := {"wide": .12, "sip": .22, "hoof": .34, "guard": .44, "laugh": .52, "home": .60, "rock": .72, "man": .82, "ripple": .92, "turn": 1.0}   # алтан гэрлээс хүйтэн хөх рүү
# ---- гарын байрлал (яс -> өнцөг). cup аягаа хоёр гардаж, sip уух, gulp нэг амьсгаагаар хөмрөх; нэрийн ард "1" бол зүүн гар нь аягаа барьсан хэвээр
const HANDS := {
	"cup": {"uarmL": Vector3(-14, -60, 22), "farmL": Vector3(-58, 0, 0), "handL": Vector3(-10, 50, 0), "uarmR": Vector3(-14, 60, -22), "farmR": Vector3(-58, 0, 0), "handR": Vector3(-10, -50, 0)},
	"sip": {"uarmL": Vector3(-44, -58, 30), "farmL": Vector3(-98, 0, 0), "handL": Vector3(-20, 50, 0), "uarmR": Vector3(-44, 58, -30), "farmR": Vector3(-98, 0, 0), "handR": Vector3(-20, -50, 0), "head": Vector3(-8, 0, 0)},
	"gulp": {"uarmL": Vector3(-46, -60, 26), "farmL": Vector3(-100, 0, 0), "handL": Vector3(-24, 50, 0), "uarmR": Vector3(-46, 60, -26), "farmR": Vector3(-100, 0, 0), "handR": Vector3(-24, -50, 0), "head": Vector3(-22, 0, 0), "chest": Vector3(-16, 0, 0)},
	"give": {"uarmL": Vector3(-64, -18, 4), "farmL": Vector3(-34, 0, 0), "handL": Vector3(-10, 50, 0), "uarmR": Vector3(-64, 18, -4), "farmR": Vector3(-34, 0, 0), "handR": Vector3(-10, -50, 0), "chest": Vector3(8, 0, 0)},
	"stir": {"uarmR": Vector3(-58, 14, -8), "farmR": Vector3(-34, 0, 0), "handR": Vector3(-10, 0, 0), "uarmL": Vector3(-26, 0, 14), "farmL": Vector3(-46, 0, 0), "chest": Vector3(8, -8, 0)},
	"come": {"uarmR": Vector3(-52, 20, -14), "farmR": Vector3(-64, 0, 0), "handR": Vector3(24, 0, 0), "uarmL": Vector3(-26, 0, 14), "farmL": Vector3(-46, 0, 0), "chest": Vector3(4, 8, 0)},
	"no1": {"uarmR": Vector3(-46, 0, -34), "farmR": Vector3(-72, 0, 0), "handR": Vector3(20, 0, 0), "chest": Vector3(6, 0, 0)},
	"out1": {"uarmR": Vector3(-66, 0, -26), "farmR": Vector3(-30, 0, 0), "handR": Vector3(14, 0, 0), "chest": Vector3(4, 0, 0)},
	"up1": {"uarmR": Vector3(-136, 0, -24), "farmR": Vector3(-30, 0, 0), "chest": Vector3(-4, 0, 0)},
	"self1": {"uarmR": Vector3(-18, 52, -12), "farmR": Vector3(-104, 0, 0)},
	"north1": {"uarmR": Vector3(-80, 34, -6), "farmR": Vector3(-14, 0, 0), "chest": Vector3(0, 10, 0)},
	"north": {"uarmL": Vector3(-82, 30, 16), "farmL": Vector3(-12, 0, 0), "uarmR": Vector3(-26, 0, -14), "farmR": Vector3(-46, 0, 0), "chest": Vector3(0, 12, 0)},
	"wipe": {"uarmR": Vector3(-62, 48, -44), "farmR": Vector3(-118, 0, 0), "handR": Vector3(-10, 0, 0), "uarmL": Vector3(-20, 0, 16), "farmL": Vector3(-40, 0, 0)},
	"palms": {"uarmL": Vector3(-46, -10, 14), "farmL": Vector3(-74, 0, 0), "handL": Vector3(-34, 0, 0), "uarmR": Vector3(-46, 10, -14), "farmR": Vector3(-74, 0, 0), "handR": Vector3(-34, 0, 0), "head": Vector3(18, 0, 0)},
	"back": {"uarmR": Vector3(-150, 10, -30), "farmR": Vector3(-112, 0, 0), "handR": Vector3(-20, 0, 0), "uarmL": Vector3(-30, 0, 14), "farmL": Vector3(-60, 0, 0), "chest": Vector3(-4, -8, 0)},
	"shy": {"uarmR": Vector3(-64, 0, -58), "farmR": Vector3(-116, 0, 0), "handR": Vector3(-10, 0, 0), "chest": Vector3(6, 4, 0)},
	"thump": {"uarmR": Vector3(-28, 56, -16), "farmR": Vector3(-112, 0, 0), "uarmL": Vector3(-20, 0, 22), "farmL": Vector3(-36, 0, 0), "chest": Vector3(-8, 0, 0)},
	"raise": {"uarmR": Vector3(-64, 20, -40), "farmR": Vector3(-88, 0, 0), "uarmL": Vector3(-20, 0, 22), "farmL": Vector3(-36, 0, 0), "chest": Vector3(-10, 0, 0)},
	"ow": {"uarmR": Vector3(-20, 58, -14), "farmR": Vector3(-100, 0, 0), "uarmL": Vector3(-20, -56, 14), "farmL": Vector3(-92, 0, 0), "chest": Vector3(20, 0, 0), "belly": Vector3(10, 0, 0), "head": Vector3(8, 0, 0)},
	"laugh": {"uarmR": Vector3(-20, 52, -14), "farmR": Vector3(-84, 0, 0), "uarmL": Vector3(-34, 0, 12), "farmL": Vector3(-30, 0, 0), "chest": Vector3(-8, 0, 0), "head": Vector3(-12, 0, 0)},
	"knees": {"uarmL": Vector3(-34, 0, 12), "farmL": Vector3(-30, 0, 0), "uarmR": Vector3(-34, 0, -12), "farmR": Vector3(-30, 0, 0)},
	"hilt": {"uarmR": Vector3(-26, 52, -14), "farmR": Vector3(-46, 0, 0), "uarmL": Vector3(14, 0, 14), "farmL": Vector3(-60, 0, 0), "chest": Vector3(8, 0, 0)},
	"lean": {"uarmR": Vector3(-50, 12, -10), "farmR": Vector3(-30, 0, 0), "handR": Vector3(130, 0, 0), "uarmL": Vector3(4, -30, 16), "farmL": Vector3(-84, 0, 0), "chest": Vector3(18, 0, 0), "belly": Vector3(10, 0, 0), "head": Vector3(-16, 0, 0)},
	"lean2": {"uarmR": Vector3(-30, 10, -14), "farmR": Vector3(-26, 0, 0), "handR": Vector3(136, 0, 0), "uarmL": Vector3(6, 0, 18), "farmL": Vector3(-20, 0, 0), "chest": Vector3(6, 0, 0)},
	"swear": {"uarmR": Vector3(-30, 10, -14), "farmR": Vector3(-26, 0, 0), "handR": Vector3(136, 0, 0), "uarmL": Vector3(-24, -52, 12), "farmL": Vector3(-98, 0, 0), "chest": Vector3(0, 0, 0)},
	"bye": {"uarmR": Vector3(-30, 10, -14), "farmR": Vector3(-26, 0, 0), "handR": Vector3(136, 0, 0), "uarmL": Vector3(-70, 24, 20), "farmL": Vector3(-34, 0, 0), "handL": Vector3(18, 0, 0)},
	"whistle": {"uarmL": Vector3(-58, -52, 36), "farmL": Vector3(-112, 0, 0), "handL": Vector3(-30, 0, 0), "uarmR": Vector3(-20, 0, -14), "farmR": Vector3(-30, 0, 0), "chest": Vector3(-6, 0, 0), "head": Vector3(-6, 0, 0)},
	"mount": {"uarmL": Vector3(-96, 0, 10), "farmL": Vector3(-40, 0, 0), "uarmR": Vector3(-106, 0, -12), "farmR": Vector3(-36, 0, 0), "thighL": Vector3(-96, 0, 10), "shinL": Vector3(88, 0, 0), "chest": Vector3(6, 0, 0)},
	"wave": {"uarmL": Vector3(-158, 0, 26), "farmL": Vector3(-24, 0, 0), "handL": Vector3(0, 0, 14)}}
# ---- хэн юу хийх: кадр -> хүн -> [[сек, гар, сэтгэл ("" хэвээр)], ...]. Энд байхгүй хүн аягатай бол ээлжлэн уугаад, аягагүй бол "knees"
const DO := {
	"aan": {"j": [[0, ""]], "m": [[0, ""], [1.2, "cheer"]]},
	"over": {"j": [[0, "open"], [1.1, ""]], "m": [[0, ""]]},
	"ard": {"j": [[0, ""], [1.6, "open"], [2.7, ""]], "m": [[0, ""]]},
	"pour": {"s": [[0, "stir"]]}, "wide": {"s": [[0, "stir"]]},
	"inv": {"s": [[0, "come"], [1.5, "stir"], [3.3, "come"]]},
	"give": {"s": [[0, "give"]], "j": [[0, "give"]], "m": [[0, ""]]},
	"sip": {"s": [[0, "cup"], [.5, "sip"], [2.4, "cup"]], "j": [[0, "cup"], [1.2, "sip"], [2.5, "sip"], [3.9, "cup"]], "m": [[0, "sip"], [1.6, "cup"], [3.4, "sip"], [4.9, "cup", "wow"]]},
	"five": {"m": [[0, "cup"], [1.5, "out1", "wow"]], "s": [[0, "cup"]], "j": [[0, "cup"]]},
	"own": {"s": [[0, "cup"], [1.0, "no1"], [2.4, "cup", "calm"]], "m": [[0, "cup"]], "j": [[0, "cup"]]},
	"hoof": {"j": [[0, "cup"]], "m": [[0, "cup"], [.7, "up1", "happy"]], "s": [[0, "cup"]]},
	"gulp": {"h": [[0, ""], [.75, "give"], [1.15, "gulp"]], "m": [[0, "cup", "wow"]], "j": [[0, "cup"]], "s": [[0, "cup"]]},
	"alive": {"h": [[0, "wipe", "happy"], [1.25, "wipe", "laugh"], [2.0, "knees", "bold"], [3.9, "palms", "calm"], [4.5, "knees", "wow"]], "m": [[0, "cup"], [2.9, "self1", "bold"]]},
	"guard": {"m": [[0, "no1", "angry"], [1.15, "up1", "wow"], [2.5, "self1", "sad"], [3.7, "out1", "sad"], [4.95, "up1", "happy"], [6.2, "out1", "laugh"]], "h": [[0, "cup", "wow"], [3.6, "cup", "sad"], [5.2, "cup", "wow"]], "j": [[0, "cup"], [3.0, "sip"], [5.1, "cup", "smile"]], "s": [[0, "cup"], [1.5, "sip"], [3.0, "cup"]]},
	"shock": {"h": [[0, "cup", "wow"], [.35, "knees", "wow"], [2.45, "palms", "sad"], [3.7, "back", "sad"], [4.6, "shy", "shy"]], "m": [[0, "cup", "happy"]], "j": [[0, "cup"]]},
	"even": {"m": [[0, "out1", "bold"], [1.7, "self1", "bold"], [2.35, "up1", "laugh"]], "h": [[0, "shy"]], "j": [[0, "cup", "smile"]], "s": [[0, "cup", "happy"]]},
	"laugh": {"j": [[0, "laugh"]], "m": [[0, "laugh"]], "h": [[0, "laugh"]], "s": [[0, "cup"]]},
	"body": {"j": [[0, "cup"]], "h": [[0, "laugh", "smile"], [.9, "knees", "calm"]], "m": [[0, "sip"]], "s": [[0, "cup"]]},
	"chest": {"h": [[0, "raise", "bold"], [1.42, "thump", "bold"], [1.85, "ow", "sad"], [2.85, "ow", "smile"]], "m": [[0, "cup"], [1.9, "cup", "wow"], [2.9, "cup", "laugh"]], "j": [[0, "cup"]], "s": [[0, "cup"]]},
	"vill": {"j": [[0, "cup"]], "h": [[0, "ow", "calm"], [.8, "knees"]], "s": [[0, "stir"]]},
	"home": {"h": [[0, "up1", "smile"], [1.3, "self1", "happy"]], "s": [[0, "stir"]], "m": [[0, "sip"]], "j": [[0, "cup"]]},
	"old": {"h": [[0, "self1", "kind"], [1.6, "out1", "smile"]], "j": [[0, "cup"]], "m": [[0, "cup"]], "s": [[0, "stir"]]},
	"thanks": {"j": [[0, "cup"]], "h": [[0, "knees", "smile"]], "m": [[0, "cup"]], "s": [[0, "stir"]]},
	"rock": {"s": [[0, "north"], [2.6, "cup"], [3.3, "come"], [5.0, "cup"]], "h": [[0, "knees"]], "m": [[0, "cup"]], "j": [[0, "cup"]]},
	"walk": {"h": [[0, "knees", "bold"], [.2, "raise", "bold"], [1.15, "ow", "sad"], [1.9, "ow", "sad"], [2.6, "shy", "shy"]], "m": [[0, "cup", "wow"], [1.7, "cup", "laugh"]], "j": [[0, "cup"], [.6, "out1"], [1.6, "cup", "smile"]], "s": [[0, "cup"]]},
	"man": {"s": [[0, "cup"], [1.2, "north"], [3.9, "cup", "sly"]], "j": [[0, "cup"]], "m": [[0, "sip"], [2.0, "cup", "wow"]], "h": [[0, "knees"]]},
	"know": {"j": [[0, "cup"]], "s": [[0, "cup"]], "m": [[0, "cup"]], "h": [[0, "knees"]]},
	"hard": {"s": [[0, "cup", "laugh"], [2.3, "sip", "sly"], [3.2, "cup", "happy"]], "j": [[0, "cup"]], "m": [[0, "cup"]], "h": [[0, "knees"]]},
	"ripple": {"j": [[0, "cup"], [2.5, "hilt", "bold"]], "m": [[0, "cup"]], "s": [[0, "cup"]], "h": [[0, "knees"], [2.3, "back", "angry"]]},
	"turn": {"j": [[0, "hilt"]], "m": [[0, "cup"]], "s": [[0, "cup"]], "h": [[0, "back"]]}}
# ---- хэн хаашаа харах: нэр нь хүн, эсвэл AT-ийн цэг. Байхгүй бол ярьж буй хүн рүү, чимээгүйд гал руу
const AT := {"gal": Vector3(0, .25, 0), "bowl": Vector3(.05, .15, -.85), "uul": Vector3(1.5, 2.2, -14.0), "east": Vector3(8.0, .6, -.6), "tea": Vector3.INF, "sky": Vector3(.5, 5.0, -3.0)}
const LOOKS := {
	"aan": [[0, "h", "east"], [.9, "h", "uul"], [1.9, "h", "j"]], "over": [[0, "j", "h"], [0, "h", "j"], [0, "m", "h"]], "ard": [[0, "h", "tea"], [1.6, "h", "uul"], [2.8, "h", "j"], [5.6, "h", "m"]], "isgeree": [[0, "h", "uul"]],
	"wide": [[0, "s", "gal"], [2.5, "s", "j"], [0, "j", "gal"], [0, "m", "gal"], [3.4, "m", "j"]], "inv": [[0, "s", "j"], [1.5, "s", "gal"], [3.3, "s", "m"], [0, "j", "s"], [0, "m", "s"]], "give": [[0, "s", "tea"], [0, "j", "tea"], [0, "m", "bowl"]],
	"sip": [[0, "s", "gal"], [0, "j", "tea"], [3.9, "j", "gal"], [0, "m", "tea"], [4.9, "m", "bowl"]], "five": [[0, "m", "j"], [.8, "m", "s"], [1.5, "m", "bowl"], [0, "s", "m"], [2.0, "j", "bowl"]], "own": [[0, "s", "m"], [1.0, "s", "east"], [2.3, "s", "uul"], [3.0, "j", "uul"], [3.2, "m", "uul"]],
	"hoof": [[0, "j", "gal"], [.35, "j", "east"], [.2, "m", "east"], [.55, "s", "east"]], "gulp": [[0, "h", "bowl"], [1.1, "h", "sky"], [0, "j", "h"], [0, "m", "h"], [0, "s", "h"]], "alive": [[0, "h", "gal"], [2.0, "h", "j"], [3.8, "h", "m"], [4.9, "h", "j"]],
	"guard": [[0, "m", "h"], [2.6, "m", "tea"], [3.6, "m", "h"], [4.9, "m", "j"], [5.9, "m", "h"], [5.0, "j", "m"]], "shock": [[0, "h", "m"], [2.45, "h", "tea"], [3.7, "h", "j"], [4.5, "h", "gal"]], "even": [[0, "m", "h"]], "laugh": [[0, "j", "m"], [1.6, "j", "h"], [0, "m", "j"], [0, "h", "j"], [0, "s", "h"]],
	"body": [[0, "j", "h"], [0, "h", "m"], [.5, "h", "j"], [0, "m", "tea"], [0, "s", "gal"]], "chest": [[0, "h", "j"], [1.85, "h", "tea"], [2.9, "h", "j"]], "vill": [[0, "j", "h"], [0, "s", "gal"]], "home": [[0, "h", "j"], [1.9, "h", "m"], [0, "s", "gal"]], "old": [[0, "h", "j"], [0, "s", "gal"]], "thanks": [[0, "j", "tea"], [1.0, "j", "h"], [0, "s", "gal"]],
	"rock": [[0, "s", "j"], [.6, "s", "uul"], [3.0, "s", "h"], [.9, "j", "uul"], [1.1, "m", "uul"], [1.0, "h", "uul"], [3.3, "h", "s"], [3.8, "j", "h"], [3.8, "m", "h"]], "walk": [[0, "h", "uul"], [1.3, "h", "tea"], [2.2, "h", "j"]], "man": [[0, "s", "j"], [1.2, "s", "uul"], [3.9, "s", "j"]], "know": [[0, "j", "s"]], "hard": [[0, "s", "j"], [2.3, "s", "tea"], [3.4, "s", "bowl"], [3.8, "j", "bowl"]],
	"ripple": [[0, "j", "bowl"], [0, "m", "bowl"], [0, "s", "bowl"], [0, "h", "bowl"], [2.35, "j", "uul"], [2.5, "m", "uul"], [2.2, "s", "uul"], [2.3, "h", "uul"]], "turn": [[0, "j", "uul"], [0, "m", "uul"], [0, "s", "uul"], [0, "h", "uul"]]}
var o := Vector3.ZERO                # үзэгдлийн төв (гал, эсвэл Хонгорын хэвтсэн газар)
var bar := 0.0; var fade := 0.0; var did := {}; var part := {}; var lens := 24.0; var sharp := 2.0; var deep := 1.0; var quake := 0.0; var clock := 0.0
var built := false; var set_ := Node3D.new(); var camp := false; var grey: Node3D; var cups: Array = []; var own := {}; var tilt_ := [0.0, 0.0, 0.0, 0.0, 0.0]; var pot: Node3D; var scoop: Node3D; var rod: Node3D; var stream: MeshInstance3D; var lamp := OmniLight3D.new()
var petal: MeshInstance3D; var tone := ColorRect.new(); var beat := 0; var from_ := Vector3.ZERO; var lit := false   # lit: PC, жинхэнэ гэрэлтэй (бүрийн өнгийг дэлгэцэнд биш гэрэлд өгнө)
const SEATS := {"j": [Vector2(.05, .98), 180.0], "m": [Vector2(.78, .66), -130.0], "h": [Vector2(.98, -.40), -66.0], "s": [Vector2(-.74, -.08), 84.0]}
const LAIR := F.AVARGA_SPOT + Vector2(-2.9, 1.9)   # аварга Хонгорыг шидсэн газар
const TABLE := Vector2(-.10, -.85)
const SLOT := [-.33, -.19, -.05, .09, .27]   # аяганууд ширээн дээр; сүүлийнх нь эзэнгүй

func who_is(k: String) -> Node3D: return {"j": D.hero, "m": D.munkh.body, "h": D.hongor.body, "s": D.tseej.body}.get(k)
func cast() -> Array: return [D.hero, D.munkh.body, D.hongor.body] + ([D.tseej.body] if scene == "fire" else [])
func rel(q: Vector2) -> Vector3: return Vector3(o.x + q.x, F.height(o.x + q.x, o.z + q.y), o.z + q.y)
func _ready() -> void: add_child(set_); set_.visible = false; tone.mouse_filter = Control.MOUSE_FILTER_IGNORE; tone.visible = false

# ---- галын буудал: гал, тогоо, ширээ, таван аяга, суудал, саарал морь. Ойн зах руу ойртоход анх удаа босгоно (road.gd)
static func lathe(P: Array, C: Array, n := 24, wob := 0.0) -> ArrayMesh:   # P: [радиус, өндөр], C: хэсэг бүрийн өнгө
	var V := PackedVector3Array(); var K := PackedColorArray(); var I := PackedInt32Array()
	for i in P.size() - 1:
		for j in n:
			var a := j * TAU / n; var b := (j + 1) * TAU / n; var s := V.size()
			for w in [[a, i], [b, i], [b, i + 1], [a, i + 1]]: var r: float = P[w[1]][0] * (1.0 + wob * sin(w[0] * 3.0)); V.append(Vector3(cos(w[0]) * r, P[w[1]][1], sin(w[0]) * r)); K.append(C[mini(i, C.size() - 1)])
			I.append_array([s, s + 1, s + 2, s, s + 2, s + 3])
	return mk(V, K, I)
static func mk(V: PackedVector3Array, K: PackedColorArray, I: PackedInt32Array) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for i in I: st.set_color(K[i]); st.add_vertex(V[i])
	st.index(); st.generate_normals(); return st.commit()
static func desk(c: Color, gold: Color, leg: Color) -> ArrayMesh:   # намхан монгол ширээ: улаан нүүр, алтан хөвөө, ногоон хөл
	var V := PackedVector3Array(); var K := PackedColorArray(); var I := PackedInt32Array()
	for w in [[Vector3(-.46, .078, -.20), Vector3(.46, .096, .20), c], [Vector3(-.47, .070, -.21), Vector3(.47, .081, .21), gold], [Vector3(-.43, .040, -.17), Vector3(.43, .072, .17), leg], [Vector3(-.43, -.03, -.17), Vector3(-.35, .05, -.10), c], [Vector3(.35, -.03, -.17), Vector3(.43, .05, -.10), c], [Vector3(-.43, -.03, .10), Vector3(-.35, .05, .17), c], [Vector3(.35, -.03, .10), Vector3(.43, .05, .17), c], [Vector3(-.42, .096, -.165), Vector3(.42, .0975, -.155), gold], [Vector3(-.42, .096, .155), Vector3(.42, .0975, .165), gold], [Vector3(-.42, .096, -.16), Vector3(-.41, .0975, .16), gold], [Vector3(.41, .096, -.16), Vector3(.42, .0975, .16), gold]]:
		var a: Vector3 = w[0]; var b: Vector3 = w[1]
		for f in [[Vector3(a.x, b.y, a.z), Vector3(b.x, b.y, a.z), Vector3(b.x, b.y, b.z), Vector3(a.x, b.y, b.z)], [Vector3(a.x, a.y, b.z), Vector3(a.x, b.y, b.z), Vector3(b.x, b.y, b.z), Vector3(b.x, a.y, b.z)], [Vector3(b.x, a.y, a.z), Vector3(b.x, b.y, a.z), Vector3(a.x, b.y, a.z), Vector3(a.x, a.y, a.z)], [Vector3(b.x, a.y, b.z), Vector3(b.x, b.y, b.z), Vector3(b.x, b.y, a.z), Vector3(b.x, a.y, a.z)], [Vector3(a.x, a.y, a.z), Vector3(a.x, b.y, a.z), Vector3(a.x, b.y, b.z), Vector3(a.x, a.y, b.z)]]:
			var s := V.size(); for p in f: V.append(p); K.append(w[2])
			I.append_array([s, s + 1, s + 2, s, s + 2, s + 3])
	return mk(V, K, I)
static func bars(L: Array) -> ArrayMesh:   # [эхлэл, төгсгөл, зузаан, өнгө]: зургаан талт саваа
	var V := PackedVector3Array(); var K := PackedColorArray(); var I := PackedInt32Array()
	for w in L:
		var d: Vector3 = (w[1] - w[0]).normalized(); var x := d.cross(Vector3.UP if absf(d.y) < .9 else Vector3.RIGHT).normalized(); var y := x.cross(d); var n := 7
		for j in n: for e in 2: var a := j * TAU / n; V.append((w[1] if e else w[0]) + (x * cos(a) + y * sin(a)) * w[2] * (.86 if e else 1.0)); K.append(w[3])
		var s := V.size() - n * 2
		for j in n: var q := (j + 1) % n; I.append_array([s + j * 2, s + q * 2 + 1, s + j * 2 + 1, s + j * 2, s + q * 2, s + q * 2 + 1])
		for e in 2: V.append(w[1] if e else w[0]); K.append(w[3].lightened(.25)); for j in n: var q := (j + 1) % n; I.append_array([V.size() - 1, s + (j if e else q) * 2 + e, s + (q if e else j) * 2 + e])
	return mk(V, K, I)
func _fx(c: String, q: Mesh, to: Node3D, p := Vector3.ZERO, pri := 0) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = q; n.material_override = D._mat(c); n.material_override.render_priority = pri; n.position = p; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.extra_cull_margin = 2.0; to.add_child(n); return n
func _quad(x: float, y: float, c := Vector3.ZERO) -> QuadMesh: var q := QuadMesh.new(); q.size = Vector2(x, y); q.center_offset = c; return q
const BILL := "void vertex(){ POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(0., VERTEX.y, 0., 1.) + vec4(VERTEX.x, 0., 0., 0.)); } "
const FLAME := "shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled; uniform float s = 0.; " + N2 + BILL + "void fragment(){ vec2 p = vec2(UV.x * 2. - 1., 1. - UV.y); float t = TIME * 1.15 + s * 7.; float n = gn(vec2(p.x * 2.2 + s * 3., p.y * 2.6 - t * 2.4)) - .5; float n2 = gn(vec2(p.x * 5. + 7. + s, p.y * 6. - t * 4.2)) - .5; float w = pow(1. - p.y, .8) * (.50 + .40 * sin(min(p.y * 4.2, 1.57))) ; float d = abs(p.x + (n * 1.3 + n2 * .5) * p.y) / max(w, .02) + p.y * .30 + n2 * .35; float a = smoothstep(1., .42, d) * smoothstep(0., .10, p.y); vec3 c = mix(vec3(.95, .20, .02), vec3(1., .56, .10), smoothstep(.95, .55, d)); c = mix(c, vec3(1., .90, .52), smoothstep(.55, .08, d + p.y * .25)); ALBEDO = c * a * .92; }"
const STEAM := "shader_type spatial; render_mode unshaded, depth_draw_never, cull_disabled, fog_disabled; uniform float k = .30; uniform vec3 hue = vec3(1., .97, .92); uniform float s = 0.; " + N2 + BILL + "void fragment(){ vec2 p = vec2(UV.x * 2. - 1., 1. - UV.y); float t = TIME * .45 + s * 5.; p.x += (gn(vec2(p.y * 2.2 - t * 1.4, s * 9.)) - .5) * 1.1 * p.y; float n = gn(vec2(p.x * 2.4 + s * 3., p.y * 2.0 - t * 1.7)) * .6 + gn(vec2(p.x * 5. + s, p.y * 4.4 - t * 2.6)) * .4; ALBEDO = hue; ALPHA = k * smoothstep(.34, .72, n) * smoothstep(.62, .10, abs(p.x) / (.42 + .58 * p.y)) * smoothstep(0., .14, p.y) * smoothstep(1., .42, p.y); }"
const TEA := "shader_type spatial; render_mode unshaded; uniform float ring = 0.; uniform vec3 light = vec3(1.); " + N2 + "varying vec2 q; void vertex(){ q = VERTEX.xz; } void fragment(){ float r = length(q) / .060; float w = sin(r * 15. - TIME * 17.) * ring * smoothstep(1.05, .2, r) + (gn(q * 130. + TIME * .5) - .5) * .25; vec3 c = mix(vec3(.80, .58, .38), vec3(.66, .43, .25), smoothstep(.55, 1., r)); c += vec3(.95, .80, .60) * max(0., w) * .40 - vec3(.24) * max(0., -w); c += vec3(1., .86, .66) * smoothstep(.15, .0, length(q / .060 - vec2(-.35, -.30) + w * .05)) * .28; ALBEDO = c * light; }"
func build() -> void:
	if built: return
	built = true; o = at(GAL); set_.position = o; var M: Dictionary = mesh_of("seer"); var T: Dictionary = D.field.meshes(); var IRON := Color(.17, .16, .18); var WOOD := Color(.52, .33, .20)
	kit["kino"] = {
		"togoo": lathe([[.0, .0], [.09, .015], [.135, .06], [.150, .115], [.146, .135], [.160, .142], [.160, .152], [.140, .150], [.132, .09], [.07, .035]], [IRON, IRON, IRON, IRON, Color(.30, .28, .29), Color(.36, .33, .33), IRON]),
		"tulga": bars([[Vector3(.20, -.03, 0), Vector3(.145, .20, 0), .012, IRON], [Vector3(-.10, -.03, .173), Vector3(-.072, .20, .125), .012, IRON], [Vector3(-.10, -.03, -.173), Vector3(-.072, .20, -.125), .012, IRON]] + range(12).map(func(i: int) -> Array: return [Vector3(cos(i * TAU / 12), 0, sin(i * TAU / 12)) * .150 + Vector3(0, .195, 0), Vector3(cos((i + 1) * TAU / 12), 0, sin((i + 1) * TAU / 12)) * .150 + Vector3(0, .195, 0), .010, IRON])),
		"ayaga": lathe([[.0, .0], [.030, .0], [.030, .010], [.044, .020], [.060, .042], [.066, .060], [.0655, .063], [.061, .060], [.052, .038], [.0, .018]], [WOOD, WOOD.darkened(.25), WOOD, WOOD, Color(.66, .66, .70), Color(.78, .78, .82), Color(.66, .66, .70), WOOD.lightened(.15)], 28),
		"shanaga": lathe([[.0, .0], [.030, .006], [.042, .026], [.044, .034], [.038, .030], [.026, .012], [.0, .008]], [WOOD, WOOD, WOOD.lightened(.1), WOOD.darkened(.2)], 16),
		"shiree": desk(Color(.66, .20, .12), Color(.93, .70, .28), Color(.16, .40, .38)),
		"ish": bars([[Vector3(0, 0, .03), Vector3(0, 0, .46), .0085, WOOD]]),
		"tuleeshild": bars([[Vector3(-.25, .03, .07), Vector3(.10, .10, -.03), .030, Color(.34, .22, .15)], [Vector3(.22, .03, .14), Vector3(-.06, .11, -.02), .028, Color(.30, .20, .14)], [Vector3(.05, .03, -.26), Vector3(.0, .11, .04), .030, Color(.36, .24, .16)], [Vector3(-.13, .03, -.20), Vector3(.05, .10, .03), .024, Color(.26, .18, .13)]] + range(5).map(func(i: int) -> Array: return [Vector3(-1.18 - .02 * (i % 2), .035 + .062 * float(i > 2), -.62 + .085 * (i % 3) + .04 * float(i > 2)), Vector3(-1.62, .035 + .062 * float(i > 2), -.66 + .085 * (i % 3) + .04 * float(i > 2)), .034, Color(.42, .29, .19)]))}
	D.field._prop(M.gal, Vector3.ZERO, "step", set_); thing("tuleeshild", set_, "kino"); thing("tulga", set_, "kino"); pot = thing("togoo", set_, "kino"); pot.position = Vector3(0, .165, 0)
	var disk := CylinderMesh.new(); disk.top_radius = .134; disk.bottom_radius = .134; disk.height = .002; disk.radial_segments = 24; var tea := _fx(TEA.replace(".060", ".134"), disk, pot, Vector3(0, .112, 0)); part.soup = tea
	var tb := thing("shiree", set_, "kino", .004); tb.position = Vector3(TABLE.x - .02, 0, TABLE.y)
	var d2 := CylinderMesh.new(); d2.top_radius = .060; d2.bottom_radius = .060; d2.height = .001; d2.radial_segments = 22
	for i in 5: var b := thing("ayaga", set_, "kino", .0028); cups.append(b); b.set_meta("tea", _fx(TEA, d2, b, Vector3(0, .050, 0))); b.set_meta("steam", _fx(STEAM, _quad(.11, .20, Vector3(0, .10, 0)), b, Vector3(0, .05, 0), 2)); b.get_meta("steam").material_override.set_shader_parameter("s", i * .37); b.get_meta("steam").material_override.set_shader_parameter("k", .10 if lit else .26); own[i] = ""
	scoop = thing("shanaga", set_, "kino", .003); rod = thing("ish", set_, "kino", .003); var sm := CylinderMesh.new(); sm.top_radius = .008; sm.bottom_radius = .005; sm.height = 1.0; sm.radial_segments = 8; stream = _fx("shader_type spatial; render_mode unshaded; void fragment(){ ALBEDO = mix(vec3(.84, .64, .44), vec3(1., .88, .70), .5 + .5 * sin(UV.y * 30. + TIME * 40.)); }", sm, set_)
	for i in 6: var a := i * TAU / 6.0 + .3; var hh: float = [.30, .24, .33, .26, .31, .22][i]; var f := _fx(FLAME, _quad(hh * .95, hh, Vector3(0, hh / 2, 0)), set_, Vector3(cos(a) * .135, .03, sin(a) * .135), 1); f.material_override.set_shader_parameter("s", i * .31); part["f%d" % i] = f
	var pq := PlaneMesh.new(); pq.size = Vector2(4.2, 4.2); part.glow = _fx("shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, fog_disabled; uniform float k = .5; void fragment(){ float r = length(UV * 2. - 1.); ALBEDO = vec3(.46, .20, .05) * k * pow(max(0., 1. - r), 1.7) * (.85 + .15 * sin(TIME * 9.) * sin(TIME * 5.3)); }", pq, set_, Vector3(0, .05, 0))
	var sk_ := _fx(STEAM, _quad(1.2, 3.6, Vector3(0, 1.8, 0)), set_, Vector3(0, .45, 0), 2); sk_.material_override.set_shader_parameter("k", .05 if lit else .15); sk_.material_override.set_shader_parameter("hue", Vector3(.80, .80, .84)); part.smoke = sk_
	part.boil = _fx(STEAM, _quad(.34, .55, Vector3(0, .27, 0)), set_, Vector3(0, .29, 0), 2); part.boil.material_override.set_shader_parameter("k", .13 if lit else .32)
	_embers(); lamp.position = Vector3(0, .42, 0); lamp.light_color = Color(1.0, .64, .34); lamp.omni_range = 4.6; lamp.omni_attenuation = 1.3; lamp.light_energy = 0.0; lamp.shadow_enabled = false; set_.add_child(lamp)
	for w in [["j", .47, 92.0], ["m", .35, 46.0]]: var l: Node3D = D.field._prop(T.log, Vector3(SEATS[w[0]][0].x, -.02, SEATS[w[0]][0].y) + Vector3(0, 0, .0), "step", set_); l.scale = Vector3(w[1] * .86, w[1] * .74, w[1] * .74); l.rotation_degrees.y = SEATS[w[0]][1] + (4.0 if w[0] == "j" else 0.0)
	var st: Node3D = D.field._prop(T.step, Vector3(SEATS.h[0].x, .05, SEATS.h[0].y), "step", set_); st.scale = Vector3(.92, 1.5, .92); st.rotation_degrees.y = 40.0
	grey = Horse.new(); set_.add_child(grey); grey.position = Vector3(-2.75, 0, -1.15); grey.rotation_degrees.y = 62.0; grey._uni("tint", Vector3(1.55, 1.75, 2.1)); grey.gait = "graze"
	for i in 5: _home_cup(i)
	tone.color = Color.WHITE; var tm: ShaderMaterial = D._mat("shader_type canvas_item; render_mode blend_mul; uniform vec3 tint = vec3(1.); uniform vec2 fire = vec2(.5); uniform float big = .3; uniform float ar = 2.; uniform float k = 0.; void fragment(){ float r = length((UV - fire) * vec2(ar, 1.)) / max(big, .01); COLOR = vec4(mix(tint, vec3(1., .92, .80), k * smoothstep(1., .12, r)), 1.); }"); tone.material = tm; var cl: Node = D.ui.get_parent(); cl.add_child(tone); cl.move_child(tone, 0)
	D.field._block(GAL, .34, .5, false); D.field._block(GAL + TABLE, .30, .3, false); D.field._block(GAL + SEATS.s[0], .30, 1.0, false); D.field._block(GAL + Vector2(-2.75, -1.15), .45, 2.0, false); D.field._block(GAL + SEATS.h[0], .24, .4, false)
func _embers() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 5; var V := PackedVector3Array(); var U := PackedVector2Array(); var W := PackedVector2Array(); var I := PackedInt32Array()
	for i in 26:
		var p := Vector3(r.randf_range(-.12, .12), .12, r.randf_range(-.12, .12)); var w := Vector2(r.randf(), r.randf()); for u in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]: V.append(p); U.append(u); W.append(w)
		for j in [0, 1, 2, 0, 2, 3]: I.append(i * 4 + j)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_TEX_UV2] = W; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	part.ember = _fx("shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled; varying float a; void vertex(){ float t = fract(TIME * (.20 + .22 * UV2.x) + UV2.y); vec3 o = VERTEX; o.y += t * (1.1 + 1.2 * UV2.x); o.x += sin(t * 7. + UV2.y * 20.) * .10 * (.3 + t) + t * .18; o.z += cos(t * 6. + UV2.x * 20.) * .10 * t; a = (1. - t) * smoothstep(0., .06, t) * (.6 + .4 * sin(TIME * 30. * UV2.x + UV2.y * 9.)); vec4 e = MODELVIEW_MATRIX * vec4(o, 1.); POSITION = PROJECTION_MATRIX * (e + vec4((UV - .5) * (.011 + .010 * UV2.y), 0., 0.)); } void fragment(){ ALBEDO = vec3(1., .52, .16) * a * step(length(UV - .5), .5); }", m, set_); part.ember.extra_cull_margin = 4.0
func _home_cup(i: int) -> void: own[i] = ""; cups[i].position = Vector3(TABLE.x + SLOT[i], .097, TABLE.y + .02 * sin(i * 2.3)); cups[i].rotation = Vector3.ZERO; tilt_[i] = 0.0; cups[i].get_meta("tea").visible = true; cups[i].get_meta("steam").visible = true
func seat(k: String) -> void: var n: Node3D = who_is(k); n.position = rel(SEATS[k][0]); n.rotation_degrees = Vector3(0, SEATS[k][1], 0); n.vel = 0.0; n.turn = 0.0; n.lift = 0.0; n.duck = 0.0; n.tip = Vector3.ZERO; if k != "s": n.place("suu", 99.0) if n.sit != "suu" else null
func pitch_() -> void:   # буудал босох: Алтанцээж галынхаа дэргэд
	build(); camp = true; var S: Node3D = D.tseej.body; D.tseej.gone = true; if S.get_parent() != self: S.reparent(self, false)
	S.seat = true; S.armed = false; S.gesture(HANDS.stir); S.part.bowl.visible = false; D.tseej.glow.visible = false; S.land = F.height; seat("s"); S.spr.clear(); S.face.mood = "calm"; S.visible = true; set_.visible = true; grey.land = Callable()
func strike(far_off: bool) -> void:   # холдоход зурахгүй
	set_.visible = not far_off; D.tseej.body.visible = not far_off
func wait_(d: float, h: Vector3) -> void:   # тоглогч ойр хэсэж явахад: цайгаа самарна. Бүлэг дууссаны дараа Хонгор ч энд
	var off: bool = Vector2(h.x - o.x, h.z - o.z).length() > 15.0; strike(off); var H: Node3D = D.hongor.body; var he: bool = D.road.ended and D.hongor.lent; if he: H.visible = not off; D.hongor.horse.visible = not off
	if off: return
	clock += d; var S: Node3D = D.tseej.body; S.vel = 0.0; _look(S, h + Vector3(0, .6, 0) if S.position.distance_to(h) < 5.0 else o + AT.gal, d); S.step(d); grey.step(d); _stir(d, 0.0)
	if he: _look(H, h + Vector3(0, .6, 0) if H.position.distance_to(h) < 4.0 else o + AT.gal, d); H.vel = 0.0; H.step(d); D.hongor.horse.vel = 0.0; D.hongor.horse.step(d)
	_cups(d); _fire(d)
func _fire(_d: float) -> void:
	var fl := .86 + .10 * sin(clock * 11.0) * sin(clock * 6.1) + .05 * sin(clock * 23.0); var k: float = D.field.dusk; lamp.light_energy = fl * (.7 + 2.6 * k); part.glow.material_override.set_shader_parameter("k", .35 + .75 * k)

# ---- хэсэг эхлэх
func start(n: String) -> void:
	clock = 0.0; did = {}; bar = 0.0; fade = 1.0; quake = 0.0; beat = 0; D.nums.clear(); D.sparks.clear(); var H: Node3D = D.hero; var M: Node3D = D.munkh.body; var G: Node3D = D.hongor; var B: Node3D = G.body
	G.gone = true; G.away = false; G.lent = true; B.ride = false; G.ride = 0.0; B.rush = 0.0; B.armed = false; B.act_name = ""; B.lift = 0.0; B.duck = 0.0; B.vel = 0.0; B.spr.clear(); B.land = F.height; B.tip = Vector3.ZERO; B.gesture({}); G.horse.land = F.height; G.horse.gait = "idle"; G.horse.vel = 0.0; G.horse.rotation = Vector3.ZERO; for f in G.folk: f.visible = false
	begin(n, WAKE if n == "wake" else FIRE)
func begin(n: String, L: Array) -> void:
	scene = n; var G: Node3D = D.hongor; var B: Node3D = G.body
	if n == "wake":
		o = at(LAIR); _lawn(); B.position = o; B.rotation_degrees = Vector3(0, 90, 0); B.visible = true; B.place("lie", 99.0); B.face.mood = "calm"; B.face.snap(); B.face.shut = true; G.horse.visible = false
		if petal == null: petal = _fx("shader_type spatial; render_mode unshaded, cull_disabled; void fragment(){ vec2 p = UV * 2. - 1.; float r = length(p * vec2(1.35, 1.)) + .25 * p.y; if (r > .82) discard; ALBEDO = mix(vec3(1., .62, .78), vec3(1., .90, .94), smoothstep(.0, .8, r)); }", _quad(.075, .085), self)
		petal.visible = false; _put("j", Vector2(3.3, -1.3), -90.0); _put("m", Vector2(3.6, -.2), -90.0)
	else:
		o = at(GAL); if not camp: pitch_()
		B.visible = false; G.horse.visible = false; D.road.uul.visible = true; D.road.gate.veil = 1.0; D.field.vast = 125.0; for i in 5: _home_cup(i)
		_put("j", Vector2(1.75, 4.3), 205.0); _put("m", Vector2(2.35, 3.9), 205.0); for a in D.road.wild: a.visible = a.visible and a.kind == "tuulai"; D.field.dusk = 0.0
	super(n, L); focus = o + Vector3(0, .5, 0)
var lawn: Array = []
func _lawn() -> void:   # Хонгорын хэвтсэн газар: өтгөн өвс, цэцэг
	if not lawn.is_empty(): return
	var r := RandomNumberGenerator.new(); r.seed = 21
	for w in [["grass", 210, .22, 2.6, .9, 1.5], ["flower", 46, .42, 2.4, 1.1, 1.8], ["fern", 9, 1.3, 2.5, .6, .9]]:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = D.field.veg[D.field.veg.find_custom(func(v): return v[0] == w[0])][3].mesh; m.instance_count = w[1]
		for i in int(w[1]):
			var q := Vector2.ZERO
			while true:
				var a := r.randf() * TAU; var l: float = lerpf(w[2], w[3], sqrt(r.randf())); q = Vector2(cos(a), sin(a)) * l
				if absf(q.y) > .22 or q.x < -.95 or q.x > .75: if q.distance_to(Vector2(1.12, -.32)) > .22 and q.distance_to(Vector2(1.22, .36)) > .2: break
			m.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(w[4], w[5])), rel(q)))
		var g := MultiMeshInstance3D.new(); g.multimesh = m; g.material_override = D.field._plant(w[0], "small"); g.custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; D.field.add_child(g); lawn.append(g)
func _put(k: String, q: Vector2, y: float) -> void: var n: Node3D = who_is(k); n.position = rel(q); n.rotation_degrees = Vector3(0, y, 0); n.spr.clear(); n.vel = 0.0; n.place("", 99.0)
func key() -> String: return play[line][3] if talking() else ""
func dur() -> float: var l: Array = play[line]; return (SAY[l[1]][0] + l[4]) if SAY.has(l[1]) else l[4]
func next() -> void:
	if line >= 0: _after_(key())
	line += 1; t = 0.0; full = false; said = -1; beat = 0; if line >= play.size(): finish(); return
	var l := L_(); for n in cast(): n.face.hush()
	for k in l[2]: who_is(k).face.mood = l[2][k]
	_enter_(l[3]); D.ui.queue_redraw()
func finish() -> void:
	var n := scene; for c in cast(): c.face.hush(); c.tip = Vector3.ZERO; c.gesture({})
	line = -1; play = []; quake = 0.0; D.cam.fov = D.FOV; tone.visible = false; D.hero.hand = [0, 0]; D.hero.hands(); D.hero.face.mood = "calm"; D.munkh.body.face.mood = "happy"; focus = Vector3.INF; bar = 0.0
	if n == "wake":
		petal.visible = false; D.hongor.body.place("", 99.0); D.hongor.body.visible = false; D.hongor.horse.visible = false; D.hongor.body.ride = false; D.hongor.ride = 0.0; D.hongor.gone = true; D.hongor.lent = false; D.munkh.trail = []; leave(); D._camera(1.0); D.bag.say("", "Ойн зах руу гарах зам нээгдлээ"); D.save.now()
	else: on = false; scene = ""; D.coda.start()
func home() -> void:   # coda.gd дууссаны дараа: гал хэвээр, Алтанцээж, Хонгор хоёр үлдэнэ
	D.field.dusk = .55; D.hero.place("", 99.0); D.munkh.body.place("", 99.0); for i in [0, 1]: _home_cup(i)
	_host()
func _host() -> void:   # бүлэг дууссан: Хонгор галын дэргэд
	if not camp: pitch_()
	var G: Node3D = D.hongor; var B: Node3D = G.body; G.gone = true; G.away = false; G.lent = true; B.ride = false; G.ride = 0.0; B.rush = 0.0; B.armed = false; B.land = F.height; B.visible = true; seat("h"); B.gesture(HANDS.knees); B.face.mood = "smile"; G.horse.land = F.height; G.horse.gait = "graze"; G.horse.position = rel(Vector2(2.45, -1.0)); G.horse.rotation_degrees = Vector3(0, -118, 0); G.horse.visible = true; D.tseej.body.gesture(HANDS.stir)
func tap(_p: Vector2) -> void: if talking() and t > .25 and st > .8: next()   # дарвал дараагийн мөр: товч байхгүй
func act(d: float) -> void:
	t += d; st += d; clock += d; D.v = Vector3.ZERO; D.punch = 0.0; bar = minf(1.0, bar + d * 2.2); fade = maxf(0.0, fade - d * 1.6)
	if t >= dur(): next()
	if not on or not talking(): return
	_words(); _beats(d); stage(d); if not on or not talking(): return
	for n in cast(): if n.visible: n.step(d)
	if key() == "give": _hand_over()
	if scene == "fire": for a in D.road.wild: if a.visible: a.step(d)
	if scene == "fire": grey.step(d); _stir(d, .30 if key() == "pour" else 0.0); _cups(d); _fire(d); D.field.dusk = move_toward(D.field.dusk, _dusk(), d * .05)
	if D.hongor.horse.visible: D.hongor.horse.step(d); if D.hongor.body.ride: D.hongor.horse.seat(D.hongor.body)
	_camera(d); _tone(); D.ui.queue_redraw()
func _dusk() -> float:
	var v := 0.0; for i in line + 1: v = DUSK.get(play[i][3], v)
	return v
var said := -1
func _words() -> void:   # хадмал, ам: өгүүлбэр бүр дуутайгаа хамт
	var l := L_(); if not SAY.has(l[1]): return
	var S: Array = SAY[l[1]]; var n := -1; for i in range(1, S.size()): if t >= S[i][0]: n = i
	if l[1].begins_with("("): if said < 0: said = 0; who_is(l[0]).face.speak("ха ха ха ха, ха ха ха ха ха ха")
	if n > said: said = n; who_is(l[0]).face.speak(S[n][1])
func _beats(d: float) -> void:
	var k := key(); var Q: Dictionary = DO.get(k, {})
	for w in ["j", "m", "h", "s"]:
		var n: Node3D = who_is(w); if not n in cast() or not n.visible: continue
		var g := ""; var mood := ""; var id := k
		if Q.has(w):
			for i in Q[w].size(): if t >= Q[w][i][0]: id = k + str(i); g = Q[w][i][1]; mood = Q[w][i][2] if Q[w][i].size() > 2 else ""
		elif scene == "fire": g = ("sip" if fposmod(st * .13 + w.unicode_at(0) * .37, 1.0) < .22 else "cup") if has(w) >= 0 else "knees"; id = k + g
		if did.get(w, "") != id:
			did[w] = id; if mood != "": n.face.mood = mood
			if n.sit != "" and scene == "wake" and g == "": n.gesture({})
			elif g == "": n.gesture({})
			else:
				var X: Dictionary = HANDS.get(g, D.munkh.GEST.get(g, {})).duplicate(); if g.ends_with("1") and has(w) >= 0: for b in ["uarmL", "farmL", "handL"]: X[b] = HANDS.cup[b]
				n.gesture(X)
			if w == "j": n.hand = [2, 0 if g == "hilt" else 2] if g != "" else [0, 0]; n.hands()
		# хараа
		var to := ""; for L in LOOKS.get(k, []): if L[1] == w and t >= L[0]: to = L[2]
		if to == "": to = L_()[0] if L_()[0] != "hush" and L_()[0] != w else "gal"
		_look(n, Vector3.INF if to == "tea" else (o + AT[to] if AT.has(to) else head(who_is(to))), d)
func head(n: Node3D) -> Vector3: return n.sk.global_transform * (n.sk.get_bone_global_pose(n.rest.head) * Vector3(0, .10, .02))
func _look(n: Node3D, p: Vector3, d: float) -> void:
	var v := Vector3(20, 0, 0)
	if p != Vector3.INF:
		var w := p - head(n); v = Vector3(clampf(-rad_to_deg(atan2(w.y, Vector2(w.x, w.z).length())), -22.0, 24.0), clampf(wrapf(rad_to_deg(atan2(w.x, w.z)) - n.global_rotation_degrees.y, -180, 180), -64.0, 64.0), 0)
	v += Vector3(1.2 * sin(clock * .9 + n.zoom * 9.0), 1.6 * sin(clock * .61 + n.zoom * 17.0), 0); n.tip = n.tip.lerp(v, 1.0 - exp(-d * 5.0))
func has(w: String) -> int:   # гарт нь байгаа аяга
	for i in own: if own[i] == w: return i
	return -1
func _palm(n: Node3D, h: String) -> Vector3: return n.sk.global_transform * (n._gp(n.rest[h]) * Vector3(0, -.050, .022))
func _cups(d: float) -> void:   # аяга: хоёр алганы дунд, эсвэл зүүн алган дээр
	for i in own:
		if own[i] == "": continue
		var n: Node3D = who_is(own[i]); if not n.visible: continue
		var a := _palm(n, "handL"); var b := _palm(n, "handR"); var two: bool = a.distance_to(b) < .24 * n.zoom; var p := ((a + b) / 2.0 if two else a + Vector3(0, .012, 0)) - Vector3(0, .018, 0); var g: float = did.get(own[i], ""). length(); var to: float = 0.0
		if n.hold_on and n.hold.has("farmL"): to = {98: 34.0, 100: 74.0}.get(absi(int(n.hold.farmL.x)), 0.0)
		tilt_[i] = lerpf(tilt_[i], to, 1.0 - exp(-d * 6.0)); cups[i].position = cups[i].position.lerp(p - set_.global_position, 1.0 if cups[i].has_meta("in") else 1.0 - exp(-d * 9.0)); cups[i].rotation = Vector3(-deg_to_rad(tilt_[i]), n.rotation.y, 0); cups[i].get_meta("steam").visible = cups[i].get_meta("tea").visible and tilt_[i] < 12.0
func _stir(d: float, up: float) -> void:   # шанага: баруун гар иштэй нь IK-аар хамт явна. up > 0: цайгаа самарна
	var S: Node3D = D.tseej.body; var w := clock * 2.1; var g: bool = S.hold_on and S.hold.has("farmR") and S.hold.farmR.x == HANDS.stir.farmR.x and S.hold.uarmR.x == HANDS.stir.uarmR.x; var c := Vector3(cos(w) * .05, .262, sin(w) * .05); var pour := 0.0
	if up > 0.0: var f := fposmod(clock * .62, 1.0); var h := smoothstep(.0, .42, f) * (1.0 - smoothstep(.86, 1.0, f)); pour = smoothstep(.44, .52, f) * (1.0 - smoothstep(.76, .84, f)); c = Vector3(-.03, .255 + up * h, .01)
	if not g: c = Vector3(-.085, .275, .03)
	scoop.position = c; scoop.rotation = Vector3(0, 0, -1.2 * pour); stream.visible = pour > .05; if stream.visible: var y := c.y - .275; stream.position = c + Vector3(.040, -y / 2.0, 0); stream.scale = Vector3(pour, maxf(.01, y), pour)
	var to := (S.position - set_.global_position - c) * Vector3(1, 0, 1); var hnd := c + to.normalized() * .33 + Vector3(0, .22 - .30 * maxf(0.0, c.y - .27), .02)
	if g:
		var k: Transform3D = S.sk.global_transform.affine_inverse() * Transform3D(Basis(), set_.global_position + hnd); var G_: Transform3D = S._gp(S.rest.handR); S._reach("R", Transform3D(G_.basis, k.origin + G_.basis * Vector3(0, .050, -.022)), smoothstep(0.0, 1.0, S.hold_w)); hnd = _palm(S, "handR") - set_.global_position
	else: hnd = c + Vector3(-.17, .26, .06)
	var z := (hnd - c).normalized(); rod.transform = Transform3D(Basis.looking_at(-z, Vector3.UP), c)

func _hand_over() -> void:   # Алтанцээж аягаа хоёр гардан өгч, Жангар хоёр гардан авна: дөрвөн алга аягандаа яг хүрнэ
	var S: Node3D = D.tseej.body; var H: Node3D = D.hero; var P := o + Vector3(-.49, .405, .44).lerp(Vector3(-.40, .445, .60), smoothstep(.1, 1.1, t)); var f := (H.position - S.position).normalized(); var x := Vector3(f.z, 0, -f.x)
	if t > 1.75: P += Vector3(.03, .0, .09) * smoothstep(1.75, 2.8, t)
	for w in [[S, 1.0 - smoothstep(1.25, 1.75, t), -1.0], [H, smoothstep(.15, .9, t), 1.0]]:
		for h in ["L", "R"]:
			var n: Node3D = w[0]; var s: float = (1.0 if h == "L" else -1.0) * float(w[2]) * -1.0; var p: Vector3 = P + x * s * .052 + f * float(w[2]) * .030 + Vector3(0, -.006, 0); var g: Transform3D = n._gp(n.rest["hand" + h]); var q: Vector3 = n.sk.global_transform.affine_inverse() * p; n._reach(h, Transform3D(g.basis, q + g.basis * Vector3(0, .050, -.022)), w[1])
	cups[0].position = P - set_.global_position - Vector3(0, .016, 0); cups[0].rotation = Vector3.ZERO; own[0] = ""

# ---- кадр эхлэх, дуусах (дарж алгассан ч байдал нь зөв үлдэнэ)
func _take(i: int, w: String) -> void: own[i] = w
func _enter_(k: String) -> void:
	var G: Node3D = D.hongor; var B: Node3D = G.body; var H: Node3D = D.hero; var M: Node3D = D.munkh.body
	match k:
		"petal": petal.visible = true; D.duu.play("leaf", .3, 1.4)
		"ard": B.sit_v = 1.4
		"isgeree": G.horse.position = rel(Vector2(-6.4, -5.6)); G.horse.visible = true; G.horse.gait = "trot"
		"give":   # ойрын кадр: хоёулаа аяганд ойртоно
			_take(0, "s"); cups[0].position = Vector3(-.5, .44, .4); H.place("", 99.0); H.position = rel(Vector2(-.28, .90)); H.rotation_degrees.y = yaw_to(H.position, rel(Vector2(-.60, .12))); H.spr.clear(); D.tseej.body.position = rel(Vector2(-.60, .12)); D.tseej.body.rotation_degrees.y = yaw_to(D.tseej.body.position, H.position)
		"sip": D.tseej.body.rotation_degrees.y = SEATS.s[1]
		"hoof": B.visible = true; B.ride = true; B.place("", 99.0); B.rush = 1.0; G.horse.visible = true; G.horse.gait = "gallop"; G.horse.position = rel(Vector2(7.4, 8.6)); G.horse.rotation_degrees.y = 207.0; D.duu.play("neigh", .5, 1.0, .5)
		"ripple": D.duu.play("fog", .5, .6); D.duu.song = "none"   # хөгжим зогсож, зөвхөн гал, салхи
		"gate": D.road.gate.drama(0); D.duu.play("door", .9, .6); D.duu.play("boulder", .8, .7, 1.4)
		"knee": D.road.gate.drama(1); D.duu.play("creak", 1.0, .5); D.duu.play("slam", .8, .6, 1.2)
func _after_(k: String) -> void:
	var G: Node3D = D.hongor; var B: Node3D = G.body
	match k:
		"grass": _put("j", Vector2(1.12, -.32), -78.0); _put("m", Vector2(1.22, .36), -105.0)
		"petal": petal.visible = false; B.face.shut = false; B.place("up", 7.0); B.face.mood = "wow"
		"ard": B.place("", 99.0)
		"isgeree": G.horse.position = rel(Vector2(-.70, -.62)); G.horse.gait = "idle"; G.horse.vel = 0.0; G.horse.rotation_degrees.y = 70.0
		"wide": _put("j", Vector2(.95, 2.45), 200.0); _put("m", Vector2(1.65, 2.1), 210.0)
		"inv": seat("m"); _take(1, "m")
		"give": own[0] = "j"; _take(2, "s"); seat("j"); D.tseej.body.position = rel(SEATS.s[0]); D.tseej.body.rotation_degrees.y = SEATS.s[1]
		"hoof": B.ride = false; G.ride = 0.0; B.lift = 0.0; B.rush = 0.0; _put("h", Vector2(1.55, -.95), -90.0); G.horse.position = rel(Vector2(2.45, -1.0)); G.horse.gait = "idle"; G.horse.vel = 0.0; G.horse.rotation_degrees.y = -95.0
		"gulp": _take(3, "h"); cups[3].get_meta("tea").visible = false; _put("h", Vector2(.40, -1.02), -40.0)
		"alive": seat("h"); cups[3].get_meta("tea").visible = true
		"shock": if has("h") == 3: own[3] = ""; cups[3].position = Vector3(1.05, .012, -.02); cups[3].rotation = Vector3.ZERO
		"walk": seat("h")
func snap() -> void: pass
func _sitdown(w: String, t0: float, d: float) -> void:   # суудал руугаа алхаад, эргэж сууна
	var n: Node3D = who_is(w); var p := rel(SEATS[w][0]); var y: float = SEATS[w][1]; var f := Vector3(sin(deg_to_rad(y)), 0, cos(deg_to_rad(y)))
	if t < t0: go(n, p + f * .20, y, d, 1.25)
	elif n.sit == "": n.place("suu", 1.7); D.duu.play("cloth", .5, .9)
	if t >= t0: n.vel = 0.0; n.turn = 0.0; n.position = n.position.lerp(p, 1.0 - exp(-d * 6.0)); n.rotation.y = lerp_angle(n.rotation.y, deg_to_rad(y), 1.0 - exp(-d * 8.0))
func hit_(x: float, d: float) -> bool: return t >= x and t - d < x
func stage(d: float) -> void:
	var G: Node3D = D.hongor; var B: Node3D = G.body; var H: Node3D = D.hero; var M: Node3D = D.munkh.body; quake = maxf(0.0, quake - d * .5); var k := key()
	match k:
		"grass": go(H, rel(Vector2(1.12, -.32)), -78.0, d, .95); go(M, rel(Vector2(1.22, .36)), -105.0, d, 1.05); if fmod(t, .9) < d: D.fx.add("leaf", o + Vector3(randf_range(-1, 1), 1.3, randf_range(-.6, .6)), Vector3(.2, -.1, .1), .8)
		"petal":   # цэцгийн дэлбээ хамар дээр нь бууна, найтаана
			var nose: Vector3 = head(B) + B.sk.global_basis * (B.sk.get_bone_global_pose(B.rest.head).basis * Vector3(0, -.02, .125)); var f := smoothstep(0.0, 1.75, t); var w := (1.0 - f); petal.position = nose + Vector3(sin(t * 3.1) * .30 * w + .10 * w, .95 * w + .012, cos(t * 2.3) * .22 * w); petal.rotation = Vector3(-PI / 2 + sin(t * 4.0) * .9 * w, t * 1.4 * w, 0)
			if t > 1.95 and t < 2.55: B.tip += Vector3(-3.0 * sin((t - 1.95) * 5.2), 0, 2.0 * sin(t * 26.0)); B.face.mood = "sad" if fmod(t, .3) < .15 else "angry"
			if hit_(2.55, d): B.place("up", 6.0); B.face.shut = false; B.face.mood = "angry"; B.face.snap(); D.duu.play("leaf", .8, 1.5); D.duu.play("cloth", .8, 1.3); D.fx.dust(o + Vector3(-.5, 0, 0), 5, .7, 3)
			if t > 2.55: petal.position = o + Vector3(-.35 + (t - 2.55) * 1.6, .55 + .5 * (t - 2.55), .1); if t > 2.8: B.face.mood = "wow"
		"ard":   # ёолон босоод сэлмээ тулна
			if hit_(.15, d): B.armed = true; B.part.swordL.visible = false; B.part.hiltL.visible = true; B.place("", 1.1); B.gesture(HANDS.lean); D.duu.play("cloth", .7, .8); B.face.mood = "angry"
			if hit_(1.5, d): B.face.mood = "bold"
			if hit_(2.3, d): B.gesture(HANDS.lean2)
			if hit_(3.4, d): B.gesture(HANDS.swear); B.face.mood = "sad"
			if hit_(5.0, d): B.gesture(HANDS.lean2); B.face.mood = "bold"
			if hit_(5.7, d): B.gesture(HANDS.bye); B.face.mood = "smile"
			if t > .15 and t < 1.6: B.tip += Vector3(0, 0, 3.0 * sin(t * 9.0))
		"isgeree":
			if hit_(.05, d): B.armed = false; B.gesture(HANDS.whistle); D.duu.play("sheath", .5)
			if hit_(.35, d): D.duu.play("whistle", .9, .9); B.face.mood = "bold"
			if hit_(1.05, d): B.gesture({}); B.face.mood = "smile"; B.place("", 99.0)
			if t > .7: _ride(Vector2(-.70, -.62), 4.6, d, 70.0)
		"mord":   # эхний удаа мултарч, хоёр дахь дээрээ мордоно
			var side := rel(Vector2(-.66, -.24)); if t < 3.0: go(B, side, 176.0, d, 1.5) if t < .9 else null
			if hit_(.95, d): B.gesture(HANDS.mount); B.vel = 0.0; B.face.mood = "angry"; D.duu.play("cloth", .6)
			if t > .95 and t < 1.75: B.lift = .17 * sin(clampf((t - 1.0) / .7, 0.0, 1.0) * PI)
			if hit_(1.45, d): B.gesture(HANDS.ow); B.face.mood = "sad"; D.duu.play("land", .6)
			if t > 1.45 and t < 1.8: B.position += Vector3(.0, 0, .55) * d
			if hit_(1.5, d): H.face.mood = "wow"; M.face.mood = "wow"; H.gesture(D.munkh.GEST.open)
			if hit_(2.25, d): B.gesture(HANDS.mount); B.face.mood = "angry"; H.gesture({})
			if t > 2.3 and t < 2.85: var f := (t - 2.3) / .55; B.position = B.position.lerp(side, 1.0 - exp(-d * 9.0)); B.lift = .42 * smoothstep(0.0, 1.0, f)
			if hit_(2.85, d): B.lift = 0.0; B.ride = true; B.gesture({}); B.face.mood = "bold"; D.duu.play("land", .5, 1.2)
			if hit_(3.15, d): G.horse.gait = "rear"; D.duu.play("neigh", .9); M.face.mood = "laugh"; H.face.mood = "smile"; B.gesture(HANDS.wave)
			if hit_(4.3, d): G.horse.gait = "gallop"; B.rush = 1.0; M.gesture(D.munkh.GEST.cheer); H.gesture(HANDS.wave)
			if t > 4.3: _ride(Vector2(-7.5, -8.5), 6.5, d)
			if hit_(5.2, d): B.gesture({})
			for n in [H, M]: n.rotation.y = lerp_angle(n.rotation.y, deg_to_rad(yaw_to(n.position, B.position)), 1.0 - exp(-d * 4.0))
		"wide": go(H, rel(Vector2(.95, 2.45)), 200.0, d, .46); go(M, rel(Vector2(1.65, 2.1)), 210.0, d, .46)
		"pour": go(H, rel(Vector2(.95, 2.45)), 200.0, d, .62)
		"inv": _sitdown("m", 2.95, d); if t < 1.9: go(H, rel(Vector2(.42, 1.75)), 200.0, d, .8)
		elif true: go(H, rel(Vector2(.10, 1.35)), 215.0, d, .8)
		"give":
			H.duck = .50
			if hit_(1.15, d): D.duu.play("tick", .25, .8)
			if t > 1.75: H.position += Vector3(.3, 0, .8) * .12 * d
		"hoof":
			if t < 2.35: _ride(Vector2(2.45, -1.0), 7.8 if t < 1.5 else 5.5, d, -95.0)
			if hit_(2.3, d): G.horse.gait = "rear"; D.duu.play("neigh", .8); D.duu.play("land", .6, .8); D.fx.dust(G.horse.position, 12, 1.6, 4)
			if hit_(2.75, d): G.horse.gait = "idle"; B.ride = false; B.rush = 0.0; from_ = rel(Vector2(2.25, -1.0)); B.rotation_degrees = Vector3(0, -95, 0); D.duu.play("jump", .5)
			if t > 2.75: var f := clampf((t - 2.75) / .42, 0.0, 1.0); B.position = from_.lerp(rel(Vector2(1.55, -.95)), f); B.lift = .42 * (1.0 - f) + .20 * sin(f * PI); B.vel = 0.0
			if hit_(3.17, d): D.duu.play("land", .8); D.fx.dust(B.position, 8, 1.0, 3)
		"gulp":
			if t < .8: go(B, rel(Vector2(.40, -1.02)), -40.0 if t > .45 else -95.0, d, 2.1)
			else: B.vel = 0.0; B.rotation.y = lerp_angle(B.rotation.y, deg_to_rad(-25.0), 1.0 - exp(-d * 6.0))
			if hit_(.95, d): _take(3, "h"); cups[3].position = _palm(B, "handR") - set_.global_position; D.duu.play("pickup", .4, .7)
			if hit_(2.3, d): cups[3].get_meta("tea").visible = false
		"alive": if t > 2.72: _sitdown("h", 3.25, d)
		"guard": if hit_(2.6, d): cups[3].get_meta("tea").visible = true
		"shock":
			if hit_(.25, d): if has("h") == 3: own[3] = ""; cups[3].position = Vector3(1.02, .012, -.06); cups[3].rotation = Vector3.ZERO; D.duu.play("tick", .5, .6)
			if t > .3 and t < 1.0: B.tip += Vector3(0, 0, 5.0 * sin(t * 30.0) * (1.0 - t))
		"laugh": for n in [H, M, B, D.tseej.body]: var a := sin(clock * (17.0 if n != D.tseej.body else 11.0) + n.zoom * 5.0) * smoothstep(0.0, .35, t) * (1.0 - smoothstep(3.3, 4.2, t)); n.tip += Vector3(a * 2.6 - 3.0, 0, a * .8); n.face.mood = "laugh" if t < 4.2 else "smile"; if n.hold.has("chest") and n.hold_on and n != M: n.hold = n.hold.merged({"chest": Vector3(-8 + a * 3.5, 0, 0)}, true)
		"chest":
			if hit_(1.50, d): D.duu.play("land", .35, 1.3); quake = .05
		"walk":
			if hit_(.15, d): B.place("", 2.4); D.duu.play("cloth", .5)
			if t > .9 and t < 1.6: B.tip += Vector3(0, 0, 4.0 * sin(t * 12.0)); B.position += Vector3(sin(t * 9.0), 0, 0) * .10 * d
			if hit_(1.45, d): B.place("suu", 2.8); D.duu.play("land", .45, .9)
			if t > 1.45: B.position = B.position.lerp(rel(SEATS.h[0]), 1.0 - exp(-d * 6.0))
		"ripple":
			var r := smoothstep(.55, 1.5, t); cups[4].get_meta("tea").material_override.set_shader_parameter("ring", r); quake = maxf(quake, .28 * r); cups[4].position = Vector3(TABLE.x + SLOT[4] + .0016 * r * sin(clock * 61.0), .097, TABLE.y + .0014 * r * sin(clock * 47.0))
			if hit_(.5, d): D.duu.play("boulder", .55, .5); D.duu.play("tread", .5, .6)
			if hit_(2.0, d): D.duu.play("slam", .6, .5); M.face.mood = "scared"
			if hit_(2.4, d): D.duu.play("neigh", .5, .9); G.horse.gait = "rear"
		"turn":
			quake = maxf(quake, .22); D.road.gate.drama(0); D.road.gate.veil = 1.0 - smoothstep(1.3, 3.2, t); if hit_(.3, d): D.duu.play("boulder", .7, .6)
			if hit_(.35, d): for w in ["j", "h"]: who_is(w).place("", 1.6)
			if hit_(.8, d): M.place("", 1.5)
			for n in [H, M, B]: n.rotation.y = lerp_angle(n.rotation.y, deg_to_rad(176.0), (1.0 - exp(-d * 3.0)) * float(t > .5))
			if own[0] == "j" or own[1] == "m": for i in [0, 1]: own[i] = ""; cups[i].position = Vector3([-.20, .62][i], .012, [.72, .42][i]); cups[i].rotation = Vector3.ZERO
			G.horse.gait = "idle"
		"gate", "knee": quake = maxf(quake, .30 if k == "gate" and t < 3.2 else .55); var g: Node3D = D.road.gate; g.veil = 0.0; g.act(t, k, d)
func _ride(q: Vector2, v: float, d: float, y := INF) -> void:
	var h: Node3D = D.hongor.horse; var p := rel(q); var w := p - h.position; w.y = 0.0; var r := w.length()
	if r < .05:
		h.vel = 0.0; if h.gait != "rear": h.gait = "idle"
	else:
		var s := minf(v, r * 2.4 + .4) if y != INF else v; h.position += w / r * minf(s * d, r); h.position.y = F.height(h.position.x, h.position.z); h.vel = s; if h.gait != "rear": h.gait = "gallop" if s > 4.8 else ("trot" if s > 1.8 else "walk")
	if r > .9 or y == INF: h.rotation.y = lerp_angle(h.rotation.y, atan2(w.x, w.z), 1.0 - exp(-d * 8.0))
	else: h.rotation.y = lerp_angle(h.rotation.y, deg_to_rad(y), 1.0 - exp(-d * 5.0))

# ---- камер: зүсэлтүүд, гараар барьсан мэт өчүүхэн хөдөлгөөн, газар доргих
func _camera(_d: float) -> void:
	var k := key(); var gate: bool = GATE.has(k); var C: Array = (GATE if gate else CAM)[k]; var n := 0; for i in C.size(): if t >= C[i][0]: n = i
	var c: Array = C[n]; var e: float = C[n + 1][0] if n + 1 < C.size() else dur(); var u := clampf((t - c[0]) / maxf(e - c[0], .01), 0.0, 1.0); u = lerpf(u, u * u * (3.0 - 2.0 * u), .6)
	var b: Vector3 = o if not gate else D.road.gate.global_position; var eye_: Vector3 = b + (c[1] as Vector3).lerp(c[4], u); var to: Vector3 = b + (c[2] as Vector3).lerp(c[5], u); var z: float = lerpf(c[3], c[6], u); var far_: float = eye_.distance_to(to)
	eye_ += Vector3(sin(clock * .83), sin(clock * 1.07 + 1.0), sin(clock * .71 + 2.0)) * .0035 * far_; var q: float = quake * D.quiver(); to += Vector3(sin(clock * 53.0), sin(clock * 67.0 + 1.0), 0) * q * .030 * minf(far_, 6.0) / 3.0
	if not gate: eye_.y = maxf(eye_.y, F.base(eye_.x, eye_.z) + .07)
	var m: Camera3D = D.cam; z *= 1.20 if z < 27.0 else 1.08; m.fov = z; lens = z; sharp = _focus(eye_, to, far_); deep = 0.0 if gate else 1.0; var w := Basis.looking_at(to - eye_, Vector3.UP); m.position = eye_; m.basis = w * Basis(Vector3.BACK, PI / 2) if D.side else w; D.tilt = 3.0; D.dist = far_; m.near = .06
	D.field.follow(o + Vector3(0, .5, 0) if far_ > 3.4 and not gate else eye_ + (to - eye_).normalized() * .4, eye_); if gate: m.far = 130.0
func _focus(e: Vector3, to: Vector3, far_: float) -> float:   # хурцлах зай: кадрын голд хамгийн ойр нүүр; ойрын эд зүйлд харааны цэг
	if far_ < .95: return far_
	var v := (to - e).normalized(); var best := .955; var out := far_
	for n in cast(): if n.visible: var p: Vector3 = head(n) - e; var q := p.normalized().dot(v); if q > best and p.length() > .5: best = q; out = p.length()
	return out
func leave() -> void: D.cam.near = .3; super()
func _tone() -> void:   # утас: бүрийн өнгө дэлгэцэнд үржигдэнэ, галын орчин дулаан үлдэнэ
	var v: float = D.field.dusk if scene == "fire" else 0.0; var far_: bool = GATE.has(key()); tone.visible = not lit and v > 0.0 and not far_
	var g := smoothstep(0.0, .35, v); var b := smoothstep(.40, 1.0, v); var c := Color.WHITE.lerp(Color(1.0, .84, .64), g).lerp(Color(.42, .50, .80), b); D.road.gate.dusk(c if lit or far_ else Color.WHITE); if not tone.visible: return
	var p: Vector2 = D.at(o + Vector3(0, .35, 0)); var see: bool = not D.cam.is_position_behind(o)
	tone.size = D.size; tone.rotation = D.ui.rotation; tone.position = D.ui.position; for w in [["tint", Vector3(c.r, c.g, c.b)], ["fire", p / D.size], ["ar", D.size.x / D.size.y], ["big", 1.15 / (sharp * tan(deg_to_rad(lens / 2.0)) )], ["k", (b * .9) if see else 0.0]]: tone.material.set_shader_parameter(w[0], w[1])

# ---- зурах: хар зурвас, жижиг хадмал
func draw(ui: Control) -> void: film(ui, bar, _sub(), fade if scene != "fire" or key() != "knee" else maxf(fade, smoothstep(dur() - 1.1, dur() - .1, t)))
func _sub() -> String:
	if not talking(): return ""
	var l := L_(); if not SAY.has(l[1]) or said < 1 or l[1].begins_with("(") or t > SAY[l[1]][0] + .5: return ""
	return SAY[l[1]][said][1]
func film(ui: Control, b: float, s: String, black := 0.0) -> void:   # coda.gd ч хэрэглэнэ
	var S: Vector2 = D.size; var h := S.y * .115 * (1.0 - pow(1.0 - b, 3.0)); if black > 0.0: ui.draw_rect(Rect2(Vector2.ZERO, S), Color(0, 0, 0, black))
	ui.draw_rect(Rect2(0, 0, S.x, h), Color.BLACK); ui.draw_rect(Rect2(0, S.y - h, S.x, h), Color.BLACK); if s == "": return
	var k: float = D.u(); var z: float = 15.5 * minf(D.ts(), 1.25); var w: float = D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * k)).x; D._text(s, Vector2(S.x / 2, S.y - h * .5), z * minf(1.0, (S.x - 60 * k) / w), Color(1, .97, .90))
