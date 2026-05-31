extends TextureButton
class_name GameCard

signal card_clicked(card_node)

var card_id: int
var front_texture: Texture2D
var back_texture: Texture2D
var is_flipped: bool = false
var is_matched: bool = false
var is_animating: bool = false  # ✅ 추가

func setup_card(id: int, front: Texture2D, back: Texture2D) -> void:
	card_id = id
	front_texture = front
	back_texture = back
	texture_normal = back_texture

func _pressed() -> void:
	if is_flipped or is_matched or is_animating:  # ✅ is_animating 추가
		return
	card_clicked.emit(self)

# ✅ 애니메이션 있는 뒤집기
func flip_card():
	is_animating = true
	var tween = create_tween()
	tween.tween_property(self, "scale:x", 0.0, 0.1).set_ease(Tween.EASE_IN)
	tween.tween_callback(func(): texture_normal = front_texture)
	tween.tween_property(self, "scale:x", 1.1, 0.1).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale:x", 1.0, 0.05)
	await tween.finished
	is_flipped = true
	is_animating = false

func flip_back():
	is_animating = true
	var tween = create_tween()
	tween.tween_property(self, "scale:x", 0.0, 0.1).set_ease(Tween.EASE_IN)
	tween.tween_callback(func(): texture_normal = back_texture)
	tween.tween_property(self, "scale:x", 1.0, 0.1).set_ease(Tween.EASE_OUT)
	await tween.finished
	is_flipped = false
	is_animating = false

func mark_as_matched() -> void:
	is_matched = true
	disabled = true
	var tween = create_tween().set_parallel(true)
	tween.tween_property(self, "modulate:a", 0.5, 0.3)
	tween.tween_property(self, "scale", Vector2(0.95, 0.95), 0.3)
