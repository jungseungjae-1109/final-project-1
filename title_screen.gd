extends Control

@export var encyclopedia_scene: PackedScene

@onready var button_start: Button = %Button_Start
@onready var button_encyclopedia: Button = %Button_Encyclopedia
@onready var button_settings: Button = %Button_Settings
@onready var button_quit: Button = %Button_Quit

func _ready() -> void:
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.size = get_viewport_rect().size
	bg.color = Color(4.748, 4.266, 4.266, 1.0)  
	add_child(bg)
	move_child(bg, 0)	
	button_start.pressed.connect(_on_start_button_pressed)
	button_encyclopedia.pressed.connect(_on_encyclopedia_button_pressed)
	button_settings.pressed.connect(_on_settings_button_pressed)
	button_quit.pressed.connect(_on_quit_button_pressed)

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://GameMain.tscn")

func _on_encyclopedia_button_pressed() -> void:
	get_tree().change_scene_to_file("res://encyclopedia (1).tscn")

func _on_settings_button_pressed() -> void:
	_show_settings_popup()

func _on_quit_button_pressed() -> void:
	_show_quit_confirm()

func _show_settings_popup() -> void:
	var canvas = CanvasLayer.new()
	add_child(canvas)

	# 전체 화면 크기의 Control로 감싸기
	var root_ctrl = Control.new()
	root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(root_ctrl)

	var overlay = ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.6)
	root_ctrl.add_child(overlay)

	var panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.custom_minimum_size = Vector2(460, 320)
	root_ctrl.add_child(panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	margin.add_child(vbox)

	var title = Label.new()
	title.text = "⚙️  게임 설정"
	title.add_theme_font_size_override("font_size", 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	vbox.add_child(HSeparator.new())

	var lbl_diff = Label.new()
	lbl_diff.text = "난이도 (카드 쌍 수)"
	lbl_diff.add_theme_font_size_override("font_size", 17)
	vbox.add_child(lbl_diff)

	var hbox_diff = HBoxContainer.new()
	hbox_diff.add_theme_constant_override("separation", 10)
	vbox.add_child(hbox_diff)

	var difficulties = [["쉬움 (6쌍)", 6], ["보통 (8쌍)", 8], ["어려움 (10쌍)", 10]]
	for d in difficulties:
		var btn = Button.new()
		btn.text = d[0]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 44)
		btn.add_theme_font_size_override("font_size", 15)
		if d[1] == GameSettings.pair_count:
			btn.modulate = Color(1.0, 1.0, 0.4)
		var pair_val = d[1]
		btn.pressed.connect(func():
			GameSettings.pair_count = pair_val
			canvas.queue_free()
			_show_settings_popup()
		)
		hbox_diff.add_child(btn)

	vbox.add_child(HSeparator.new())

	var lbl_sound = Label.new()
	lbl_sound.text = "🔊  효과음 볼륨"
	lbl_sound.add_theme_font_size_override("font_size", 17)
	vbox.add_child(lbl_sound)

	var slider_sound = HSlider.new()
	slider_sound.min_value = 0.0
	slider_sound.max_value = 1.0
	slider_sound.step = 0.05
	slider_sound.value = GameSettings.sfx_volume
	slider_sound.custom_minimum_size = Vector2(0, 32)
	slider_sound.value_changed.connect(_on_sound_changed)
	vbox.add_child(slider_sound)

	var lbl_bright = Label.new()
	lbl_bright.text = "☀️  화면 밝기"
	lbl_bright.add_theme_font_size_override("font_size", 17)
	vbox.add_child(lbl_bright)

	var slider_bright = HSlider.new()
	slider_bright.min_value = 0.3
	slider_bright.max_value = 1.0
	slider_bright.step = 0.05
	slider_bright.value = GameSettings.brightness
	slider_bright.custom_minimum_size = Vector2(0, 32)
	slider_bright.value_changed.connect(func(val):
		GameSettings.brightness = val
		$Texture_Background.modulate = Color(val, val, val)
	)
	vbox.add_child(slider_bright)

	vbox.add_child(HSeparator.new())

	var btn_close = Button.new()
	btn_close.text = "닫기"
	btn_close.custom_minimum_size = Vector2(0, 48)
	btn_close.add_theme_font_size_override("font_size", 17)
	btn_close.pressed.connect(func(): canvas.queue_free())
	vbox.add_child(btn_close)
	
func _on_sound_changed(val: float) -> void:
	GameSettings.sfx_volume = val
	AudioServer.set_bus_volume_db(0, linear_to_db(val))

func _on_brightness_changed(val: float) -> void:
	GameSettings.brightness = val
	$Texture_Background.modulate = Color(val, val, val)

func _show_quit_confirm() -> void:
	var canvas = CanvasLayer.new()
	add_child(canvas)

	var root_ctrl = Control.new()
	root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(root_ctrl)

	var overlay = ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.6)
	root_ctrl.add_child(overlay)

	var panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.custom_minimum_size = Vector2(360, 200)
	root_ctrl.add_child(panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	margin.add_child(vbox)

	var lbl = Label.new()
	lbl.text = "정말 종료하시겠습니까?"
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(lbl)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	vbox.add_child(hbox)

	var btn_yes = Button.new()
	btn_yes.text = "종료"
	btn_yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_yes.custom_minimum_size = Vector2(0, 48)
	btn_yes.add_theme_font_size_override("font_size", 18)
	btn_yes.pressed.connect(func(): get_tree().quit())
	hbox.add_child(btn_yes)

	var btn_no = Button.new()
	btn_no.text = "취소"
	btn_no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_no.custom_minimum_size = Vector2(0, 48)
	btn_no.add_theme_font_size_override("font_size", 18)
	btn_no.pressed.connect(func(): canvas.queue_free())
	hbox.add_child(btn_no)

func _make_overlay() -> ColorRect:
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.6)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 10
	add_child(overlay)
	return overlay
