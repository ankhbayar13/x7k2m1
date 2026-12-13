extends Node
signal herd_changed(animal_id: String, count: int)
var herds := {"horse":75,"sheep":120,"cattle":30,"camel":12,"goat":80}
const PURCHASE_COST := {"horse":80,"sheep":25,"cattle":55,"camel":100,"goat":20}
func get_count(animal_id: String) -> int:
	return int(herds.get(animal_id, 0))
func purchase(animal_id: String, count: int = 1) -> bool:
	if count <= 0 or not PURCHASE_COST.has(animal_id):
		return false
	if not GameState.spend_resource("coins", int(PURCHASE_COST[animal_id]) * count):
		return false
	herds[animal_id] = get_count(animal_id) + count
	herd_changed.emit(animal_id, int(herds[animal_id]))
	return true
func sell(animal_id: String, count: int = 1) -> bool:
	if count <= 0 or get_count(animal_id) < count:
		return false
	herds[animal_id] = get_count(animal_id) - count
	GameState.add_resource("coins", int(PURCHASE_COST.get(animal_id, 0) * count * 0.6))
	herd_changed.emit(animal_id, int(herds[animal_id]))
	return true
