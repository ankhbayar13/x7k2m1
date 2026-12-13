extends Node
signal building_updated(building_id: String, level: int)
signal build_failed(reason: String)
const DEFINITIONS := {
	"ger":{"name":"Гэр","cost":{"wood":120,"food":80},"max_level":10},
	"storehouse":{"name":"Агуулах","cost":{"wood":250,"stone":100},"max_level":10},
	"barracks":{"name":"Цэргийн хүрээ","cost":{"wood":300,"brick":150},"max_level":10},
	"stable":{"name":"Морины жүчээ","cost":{"wood":220,"food":100},"max_level":10},
	"blacksmith":{"name":"Дархны газар","cost":{"stone":180,"brick":120},"max_level":10}
}
var levels: Dictionary = {}
func get_level(building_id: String) -> int:
	return int(levels.get(building_id, 0))
func build_or_upgrade(building_id: String) -> bool:
	if not DEFINITIONS.has(building_id):
		build_failed.emit("Ийм барилга бүртгэгдээгүй.")
		return false
	var definition: Dictionary = DEFINITIONS[building_id]
	var current := get_level(building_id)
	if current >= int(definition.max_level):
		build_failed.emit("Барилгын дээд түвшинд хүрсэн.")
		return false
	var cost: Dictionary = definition.cost
	for resource_id in cost:
		if int(GameState.resources.get(resource_id, 0)) < int(cost[resource_id]):
			build_failed.emit("Нөөц хүрэлцэхгүй.")
			return false
	for resource_id in cost:
		GameState.spend_resource(resource_id, int(cost[resource_id]))
	levels[building_id] = current + 1
	building_updated.emit(building_id, current + 1)
	GameState.kingdom_changed.emit()
	return true
