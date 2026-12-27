@tool
class_name ActionButton
extends Button
## 技のボタン

signal action_button_up(act: ActionData) ## [ActionButton]が押された時に発行されます

var _tween: Tween
var _current_element_index: int = 0

@export var action: ActionData:
	set(act):
		if action == act:
			return
			
		action = act
		
		if not is_node_ready():
			return
		
		if _tween and _tween.is_running():
			_tween.kill()
			_current_element_index = 0
			_element_texture.self_modulate.a = 1.0
		
		_update_ui()

@onready var _element_texture := %Element as TextureRect
@onready var _background_texture := %Background as TextureRect

func _ready() -> void:
	button_up.connect(_on_button_up)
	_update_ui()

## 既存の[signal BaseButton.button_up]を中継し[signal action_button_up]を発行します
func _on_button_up() -> void:
	action_button_up.emit(action)

## [member action]が変更された時、UIを更新します
func _update_ui() -> void:
	_background_texture.texture = _background_texture.texture.duplicate(true)
	var gradient: Gradient = _background_texture.texture.gradient ## 背景のグラデーション
	if not action:
		text = ""
		_element_texture.hide()
		gradient.colors = PackedColorArray([Color.BLACK])
		return
	
	text = action.name
	_element_texture.texture = action.element[0].icon
	_element_texture.show()
	
	var element_count: int = action.element.size()
	if element_count <= 1: # 複数属性ではない時
		gradient.colors = PackedColorArray([action.element[0].color.darkened(0.5), action.element[0].color])
		gradient.offsets = PackedFloat32Array([1.0 / 3.0, 2.0 / 3.0])
	else:
		var gradient_colors := PackedColorArray()
		gradient_colors.resize(element_count)
		for i in element_count:
			gradient_colors[i] = action.element[i].color
		
		gradient.colors = gradient_colors
		
		var offsets: PackedFloat32Array ## 属性数によって算出される[member Gradient.offsets]
		offsets.resize(element_count)
		for i in element_count:
			offsets[i] = (i + 1.0) / (element_count + 1.0)
		gradient.offsets = offsets
		
		_start_element_blink()

## 技が複数の属性を持つ場合にのみ呼ばれ、属性アイコンを点滅させながら切り替えるアニメーションを再生します
func _start_element_blink() -> void:
	_tween = _element_texture.create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUINT)
	_tween.set_loops()
	_tween.tween_property(_element_texture, ^"self_modulate:a", 0.0, 1.0)
	_tween.tween_callback(_advance_element_icon)
	_tween.tween_property(_element_texture, ^"self_modulate:a", 1.0, 1.0)

## アイコンを次の属性のものに切り替えます
func _advance_element_icon() -> void:
	_current_element_index = (_current_element_index + 1) % action.element.size()
	_element_texture.texture = action.element[_current_element_index].icon
