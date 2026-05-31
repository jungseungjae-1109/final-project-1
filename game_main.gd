extends Control

@onready var game_timer = $GameTimer
@onready var score_label = $UI/HBoxContainer/ScoreLabel
@onready var time_label = $UI/HBoxContainer/TimeLabel
@onready var hint_button: Button = $UI/HBoxContainer/HintButton
@export var card_scene: PackedScene
@export var front_textures: Array[Texture2D]
@export var back_texture: Texture2D
@onready var bgm: AudioStreamPlayer = $BGM

var TOTAL_PAIRS: int = 10
var card_list: Array = []
var turned_cards: Array = []
var is_processing: bool = false
var matched_pairs_count: int = 0
var elapsed_time: float = 0.0
var is_game_active: bool = false  # ✅ 미리보기 중엔 클릭 막기
var hint_count: int = 3  


func _ready() -> void:
	# 배경 생성
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.size = get_viewport_rect().size	
	bg.color = Color(0.1, 0.05, 0.25)  # 짙은 남보라
	add_child(bg)
	move_child(bg, 0)  # 맨 뒤로
	

	bgm.volume_db = linear_to_db(GameSettings.sfx_volume)
	start_new_game()

func _process(delta: float) -> void:
	if is_game_active:
		elapsed_time += delta
		var minutes = int(elapsed_time) / 60
		var seconds = int(elapsed_time) % 60
		time_label.text = "시간: %02d:%02d" % [minutes, seconds]

func start_new_game() -> void:
	TOTAL_PAIRS = GameSettings.pair_count  # ✅ 이 줄 추가 (함수 맨 위에)
	for card in card_list:
		card.queue_free()
	card_list.clear()
	turned_cards.clear()
	is_processing = false
	is_game_active = false
	matched_pairs_count = 0
	elapsed_time = 0.0

	var id_pool: Array = []
	for i in range(TOTAL_PAIRS):
		id_pool.append(i)
		id_pool.append(i)
	id_pool.shuffle()

	var cols: int
	if TOTAL_PAIRS <= 6:
		cols = 4
	elif TOTAL_PAIRS <= 8:
		cols = 4
	else:
		cols = 5
	var cell_w = 210.0
	var cell_h = 150.0
	var start_x = 100.0
	var start_y = 0.0
	var pos_jitter = 8.0
	var rot_jitter = 5.0

	for i in range(id_pool.size()):
		var new_card = card_scene.instantiate()
		add_child(new_card)

		var card_id = id_pool[i]
		new_card.setup_card(card_id, front_textures[card_id], back_texture)

		var col = i % cols
		var row = i / cols
		var base_pos = Vector2(start_x + col * cell_w, start_y + row * cell_h)
		var random_pos = Vector2(randf_range(-pos_jitter, pos_jitter), randf_range(-pos_jitter, pos_jitter))

		new_card.position = base_pos + random_pos
		new_card.rotation_degrees = randf_range(-rot_jitter, rot_jitter)

		new_card.card_clicked.connect(_on_card_clicked)
		card_list.append(new_card)

	# ✅ 미리보기 시작
	await _preview_cards()	

func _preview_cards() -> void:
	# 모든 카드 앞면 공개
	for card in card_list:
		card.texture_normal = card.front_texture
		card.is_flipped = true  # 클릭 못 하게

	await get_tree().create_timer(2.5).timeout

	# 다시 뒷면으로
	for card in card_list:
		card.texture_normal = card.back_texture
		card.is_flipped = false

	is_game_active = true  # 게임 시작!

func _on_card_clicked(clicked_card) -> void:
	if not is_game_active:
		return
	clicked_card.move_to_front()
	clicked_card.scale = Vector2(1.1, 1.1)
	if is_processing or clicked_card.is_flipped or clicked_card.is_matched:
		return

	clicked_card.flip_card()
	turned_cards.append(clicked_card)

	if turned_cards.size() == 2:
		is_processing = true
		await get_tree().create_timer(0.6).timeout
		check_match()

func check_match() -> void:
	var card1 = turned_cards[0]
	var card2 = turned_cards[1]

	if card1.card_id == card2.card_id:
		matched_pairs_count += 1
		GameSettings.unlock_relic(card1.card_id)
		card1.mark_as_matched()
		card2.mark_as_matched()

		if matched_pairs_count >= TOTAL_PAIRS:
			is_game_active = false
			await get_tree().create_timer(0.5).timeout
			show_game_clear_ui()
	else:
		card1.flip_back()
		card2.flip_back()

	turned_cards.clear()
	is_processing = false
	
# ✅ 클리어 화면
func show_game_clear_ui() -> void:
	var minutes = int(elapsed_time) / 60
	var seconds = int(elapsed_time) % 60
	var ms = int(fmod(elapsed_time, 1.0) * 100)
	var is_new_record = GameSettings.try_save_best_time(elapsed_time)

	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.7)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)

	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(vbox)

	var title = Label.new()
	title.text = "🎉 게임 클리어!"
	title.add_theme_font_size_override("font_size", 48)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var time_result = Label.new()
	time_result.text = "클리어 타임: %02d:%02d.%02d" % [minutes, seconds, ms]  # ms 추가
	time_result.add_theme_font_size_override("font_size", 36)
	time_result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(time_result)

	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 30)
	vbox.add_child(spacer)

	var btn_retry = Button.new()
	btn_retry.text = "다시 하기"
	btn_retry.custom_minimum_size = Vector2(200, 50)
	btn_retry.pressed.connect(func(): get_tree().change_scene_to_file("res://GameMain.tscn"))
	vbox.add_child(btn_retry)

	var btn_title = Button.new()
	btn_title.text = "타이틀로"
	btn_title.custom_minimum_size = Vector2(200, 50)
	btn_title.pressed.connect(func(): get_tree().change_scene_to_file("res://title_screen.tscn"))
	vbox.add_child(btn_title)

	# 페이드인
	overlay.modulate.a = 0
	vbox.modulate.a = 0
	var tween = create_tween().set_parallel(true)
	tween.tween_property(overlay, "modulate:a", 1.0, 0.4)
	tween.tween_property(vbox, "modulate:a", 1.0, 0.4)
	
	if is_new_record:
		var record_label = Label.new()
		record_label.text = "🏆 신기록!"
		record_label.add_theme_font_size_override("font_size", 32)
		record_label.modulate = Color(1.0, 0.85, 0.1)
		record_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(record_label)

	# 기존 최고 기록 표시
	var key = GameSettings.get_difficulty_key()
	var best = GameSettings.best_time[key]
	if best != INF and not is_new_record:
		var bm = int(best) / 60
		var bs = int(best) % 60
		var bms = int(fmod(best, 1.0) * 100)
		var best_label = Label.new()
		best_label.text = "최고 기록: %02d:%02d.%02d" % [bm, bs, bms]
		best_label.add_theme_font_size_override("font_size", 24)
		best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(best_label)
	

func _on_hint_button_pressed() -> void:
	if hint_count <= 0 or is_processing or not is_game_active:
		return
	hint_count -= 1
	hint_button.text = "힌트 (%d)" % hint_count
	# 미매칭 카드 중 랜덤 하나 선택
	var unmatched = card_list.filter(func(c): return not c.is_matched and not c.is_flipped)
	if unmatched.is_empty():
		return
	var hint_card = unmatched[randi() % unmatched.size()]
	# 잠깐 앞면 보여주고 다시 숨기기

	is_processing = true
	hint_card.texture_normal = hint_card.front_texture
	await get_tree().create_timer(0.8).timeout
	hint_card.texture_normal = hint_card.back_texture
	is_processing = false
