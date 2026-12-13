extends Node
signal battle_started
signal battle_finished(victory: bool, reward: int)
var active := false
var player_power := 0
var enemy_power := 0
func start_battle(army_data: Dictionary, opponent_power: int) -> bool:
	if active or opponent_power <= 0:
		return false
	player_power = int(army_data.get("infantry",0))*2 + int(army_data.get("cavalry",0))*4 + int(army_data.get("archers",0))*3
	enemy_power = opponent_power
	if player_power <= 0:
		GameState.notification.emit("Эхлээд цэргээ бүрдүүлнэ үү.")
		return false
	active = true
	battle_started.emit()
	return true
func resolve_battle() -> bool:
	if not active:
		return false
	var victory := player_power >= enemy_power
	var reward := 250 if victory else 50
	if victory:
		GameState.add_resource("coins", reward)
	active = false
	battle_finished.emit(victory, reward)
	return victory
