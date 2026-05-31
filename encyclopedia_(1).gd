extends Control

@onready var vbox_list: VBoxContainer = $Panel/MarginContainer/VBox_Main/HBox_Content/ScrollContainer/VBox_List
@onready var texture_artifact: TextureRect = $Panel/MarginContainer/VBox_Main/HBox_Content/VBox_Detail/Texture_Artifact
@onready var label_name: Label = $Panel/MarginContainer/VBox_Main/HBox_Content/VBox_Detail/Label_Name
@onready var label_period: Label = $Panel/MarginContainer/VBox_Main/HBox_Content/VBox_Detail/Label_Period
@onready var label_desc: Label = $Panel/MarginContainer/VBox_Main/HBox_Content/VBox_Detail/Label_Desc
@onready var button_close: Button = $Panel/MarginContainer/VBox_Main/HBox_Title/Button_Close

var relic_database: Dictionary = {
	0: {
		"name": "계명대학교 본관", "period": "성서캠퍼스",
		"desc": "캠퍼스의 상징이자 대학 행정의 중심 역할을 수행하는 공간입니다. 영화 및 드라마 촬영지로 매우 유명합니다.",
		"image": "res://image/front_0_bongwan.png"
	},
	1: {
		"name": "행소박물관", "period": "성서캠퍼스",
		"desc": "선사시대부터 근대까지의 유물을 전시하며, 대학의 역사와 문화적 가치를 보존하고 지역사회와 소통하는 복합 문화 공간입니다.",
		"image": "res://image/front_1_haengso.png"
	},
	2: {
		"name": "아담스채플", "period": "성서캠퍼스",
		"desc": "캠퍼스 가장 높은 언덕 위에 위치한 아름다운 교회입니다. 내부의 거대한 파이프오르간과 영롱한 스테인드글라스가 상징입니다.",
		"image": "res://image/front_2_adams.png"
	},
	3: {
		"name": "동산도서관", "period": "성서캠퍼스",
		"desc": "학생들의 학구열이 불타오르는 거대한 도서관입니다. 밤이 되면 켜지는 경관 조명이 캠퍼스의 아름다운 야경을 만들어냅니다.",
		"image": "res://image/front_3_dongsan.png"
	},
	4: {
		"name": "오산관", "period": "성서캠퍼스",
		"desc": "계명대학교 설립 정신을 기리는 유서 깊은 건물로, 캠퍼스 내 역사적 공간 중 하나입니다.",
		"image": "res://image/front_4_osan.png"
	},
	5: {
		"name": "노천강당", "period": "성서캠퍼스",
		"desc": "자연과 어우러진 야외 공연장으로, 축제나 각종 대규모 행사를 통해 학생들의 낭만과 추억이 만들어지는 열린 광장입니다.",
		"image": "res://image/front_5_nocheon.png"
	},
	6: {
		"name": "명교 생활관", "period": "성서캠퍼스",
		"desc": "학업에 매진하는 학생들에게 안락한 주거와 공동체 생활의 편의를 제공하는 대학 내 현대식 기숙사입니다.",
		"image": "res://image/front_6_meyonggyo.png"
	},
	7: {
		"name": "계명한학촌", "period": "성서캠퍼스",
		"desc": "전통 기와집의 멋을 살려 한국 전통문화의 정취를 느낄 수 있는 곳으로, 캠퍼스 속에서 여유와 정신적 휴식을 찾는 장소입니다.",
		"image": "res://image/front_7_hanhack.png"
	},
	8: {
		"name": "계명아트센터", "period": "성서캠퍼스",
		"desc": "예술과 문화가 살아 숨쉬는 복합 문화 공간입니다. 크고 작은 공연과 전시가 열려 캠퍼스에 활기를 더합니다.",
		"image": "res://image/front_8_artcenter.png"
	},
	9: {
		"name": "동산병원", "period": "성서캠퍼스",
		"desc": "계명대학교 동산병원은 127년의 역사를 자랑하는 지역 대표 의료기관으로서, 최첨단 스마트 시스템과 수준 높은 의료 서비스를 통해 환자 중심의 치유 환경을 제공하는 거점 병원입니다.",
		"image": "res://image/front_9_hospital.png"
	}
}

# 테스트: 전부 해금 상태 (게임 연동 후 false로 바꿀 것)
var unlocked_relics: Array[bool]:
	get: return GameSettings.unlocked_relics

var selected_id: int = 0

func _ready() -> void:
	button_close.pressed.connect(func(): get_tree().change_scene_to_file("res://title_screen.tscn"))
	_generate_relic_list()
	_show_relic_detail(0)

func _generate_relic_list() -> void:
	# 기존 버튼 제거
	for child in vbox_list.get_children():
		child.queue_free()

	for id in relic_database.keys():
		var data = relic_database[id]
		var btn = Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 40)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_size_override("font_size", 15)
		btn.clip_text = true

		if unlocked_relics[id]:
			btn.text = "  ✅  " + data["name"]
			btn.pressed.connect(_on_btn_pressed.bind(id))
		else:
			btn.text = "  🔒  ???"
			btn.disabled = true

		vbox_list.add_child(btn)

func _on_btn_pressed(id: int) -> void:
	selected_id = id
	_show_relic_detail(id)
	# 선택된 버튼 강조
	for i in vbox_list.get_child_count():
		var btn = vbox_list.get_child(i)
		if i == id:
			btn.modulate = Color(1.0, 1.0, 0.5)
		else:
			btn.modulate = Color(1.0, 1.0, 1.0)

func _show_relic_detail(id: int) -> void:
	if not relic_database.has(id):
		return
	var data = relic_database[id]
	if unlocked_relics[id]:
		label_name.text = data["name"]
		label_period.text = "📍  " + data["period"]
		label_desc.text = "\n" + data["desc"]
		var tex = load(data["image"])
		if tex:
			texture_artifact.texture = tex
	else:
		label_name.text = "???"
		label_period.text = ""
		label_desc.text = "게임에서 이 카드의 짝을 맞추면 해금됩니다!"
		texture_artifact.texture = null

func set_unlocked(id: int) -> void:
	if id >= 0 and id < unlocked_relics.size():
		unlocked_relics[id] = true
		_generate_relic_list()
