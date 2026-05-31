extends Node2D

# ── 노드 참조 ──
@onready var logo_label    : Label       = $UI/CenterContainer/VBox/LogoLabel
@onready var title_label   : Label       = $UI/CenterContainer/VBox/TitleLabel
@onready var sub_label     : Label       = $UI/CenterContainer/VBox/SubLabel
@onready var loading_bar   : ProgressBar = $UI/CenterContainer/VBox/LoadingBar
@onready var loading_label : Label       = $UI/CenterContainer/VBox/LoadingLabel
@onready var fade_overlay  : ColorRect   = $UI/FadeOverlay

# 타이틀 화면 경로 (아까 만든 title_screen.tscn 경로가 맞는지 확인 필요!)
const TITLE_SCENE = "res://title_screen.tscn"

# 로딩 메시지 목록 (수정 완료)
var loading_messages := [
	"유물을 꺼내는 중... 🏺",
	"박물관 문을 여는 중... 🚪",
	"조각을 모으는 중... 🧩",
	"전시물을 정리하는 중... 🖼️",
	"거의 다 됐어요! ✨"
]

# ════════════════════════════════
func _ready() -> void:
	_play_splash()


func _play_splash() -> void:
	# 1) 페이드인 (동시 진행)
	var tw_in := create_tween().set_parallel(true)
	tw_in.tween_property(fade_overlay,  "color:a",    0.0,  0.5)
	tw_in.tween_property(logo_label,    "modulate:a", 1.0,  0.6).set_delay(0.3)
	tw_in.tween_property(title_label,   "modulate:a", 1.0,  0.6).set_delay(0.5)
	tw_in.tween_property(sub_label,     "modulate:a", 1.0,  0.6).set_delay(0.7)
	tw_in.tween_property(loading_bar,   "modulate:a", 1.0,  0.5).set_delay(0.9)
	tw_in.tween_property(loading_label, "modulate:a", 1.0,  0.5).set_delay(0.9)
	await tw_in.finished

	# 2) 로고 통통 튀기기 실행
	_bounce_logo()

	# 3) 로딩 바 진행 + 메시지 변경
	await _run_loading_bar()

	# 4) 페이드아웃 후 타이틀 이동
	await get_tree().create_timer(0.3).timeout
	var tw_out := create_tween()
	tw_out.tween_property(fade_overlay, "color:a", 1.0, 0.45)
	await tw_out.finished
	get_tree().change_scene_to_file(TITLE_SCENE)


# 로고 통통 튀기는 반복 애니메이션
func _bounce_logo() -> void:
	# 정렬 컨테이너 안에서 기준점을 정확히 잡기 위해 position 대신 설정
	var base_y = logo_label.position.y
	var tween := create_tween().set_loops()
	
	# 위로 튕기기
	tween.tween_property(logo_label, "position:y", base_y - 12, 0.45)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	# 아래로 떨어지기
	tween.tween_property(logo_label, "position:y", base_y, 0.45)\
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)


# 로딩 바 진행 + 메시지 변경
func _run_loading_bar() -> void:
	var steps := loading_messages.size()
	var step_duration : float = 0.55

	for i in range(steps):
		loading_label.text = loading_messages[i]

		# 프로그레스바 수치 계산 및 연출
		var target := float(i + 1) / steps * 100.0
		var tw := create_tween()
		tw.tween_property(loading_bar, "value", target, step_duration)\
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		await tw.finished
		
