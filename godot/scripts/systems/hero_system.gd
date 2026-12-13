extends Node
signal hero_selected(hero_id: String)
const HEROES := {
	"chinggis":{"name":"Чингис хаан","role":"Хүнд морин цэрэг","power":100},
	"subutai":{"name":"Сүбээдэй","role":"Морин цэрэг","power":92},
	"jelme":{"name":"Зэлмэ","role":"Хүнд морин цэрэг","power":88},
	"muqali":{"name":"Мухулай","role":"Жанжин","power":90},
	"zev":{"name":"Зэв","role":"Нумт морин цэрэг","power":89}
}
func select_hero(hero_id: String) -> bool:
	if not HEROES.has(hero_id):
		return false
	GameState.selected_hero = str(HEROES[hero_id].name)
	hero_selected.emit(hero_id)
	return true
func get_hero_list() -> Dictionary:
	return HEROES.duplicate(true)
