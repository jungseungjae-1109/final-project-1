extends Node

var pair_count: int = 10
var sfx_volume: float = 1.0
var brightness: float = 1.0
var unlocked_relics: Array[bool] = [false, false, false, false, false, false, false, false, false, false]
var best_time: Dictionary = {"easy": INF, "normal": INF, "hard": INF}

func start_new_game() -> void:
	# ✅ 설정에서 쌍 수 가져오기
	var total = GameSettings.pair_count

	var id_pool: Array = []
	for i in range(total):
		id_pool.append(i)
		id_pool.append(i)
	id_pool.shuffle()
	
func unlock_relic(id: int) -> void:
	if id >= 0 and id < unlocked_relics.size():
		unlocked_relics[id] = true

func get_difficulty_key() -> String:
	match pair_count:
		6: return "easy"
		8: return "normal"
		_: return "hard"

func try_save_best_time(time: float) -> bool:
	var key = get_difficulty_key()
	if time < best_time[key]:
		best_time[key] = time
		return true  # 신기록!
	return false
