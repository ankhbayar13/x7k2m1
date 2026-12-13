extends Node
signal chapter_unlocked(chapter: int)
const CHAPTERS := [
	{"id":1,"name":"Монголын нэгдэл","region":"Хэрлэн гол"},
	{"id":2,"name":"Тангудын аян","region":"Тангуд улс"},
	{"id":3,"name":"Алтан улсын аян","region":"Хойд Хятад"},
	{"id":4,"name":"Хорезмын аян","region":"Төв Ази"},
	{"id":5,"name":"Өрнө зүгийн аян","region":"Евразийн тал"}
]
func is_unlocked(chapter_id: int) -> bool:
	return GameState.unlocked_chapters.has(chapter_id)
func complete_chapter(chapter_id: int) -> void:
	var next_id := chapter_id + 1
	if not GameState.unlocked_chapters.has(next_id) and next_id <= CHAPTERS.size():
		GameState.unlocked_chapters.append(next_id)
		chapter_unlocked.emit(next_id)
	GameState.completed_quests.append("chapter_%d" % chapter_id)
	GameState.save_game()
