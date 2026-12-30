@tool
class_name StatusBar
extends HBoxContainer

const UNITS_PER_PX: PackedFloat32Array = [20, 0.25, 0.25, 1, 5, 5, 5, 5] ## 棒グラフの長さ1px辺りが表すステータス量

## 全ての[member MonsterData.evolution_fotm]のステータス[br]
## 各形態のステータスは[PackedInt32Array]として扱います
@export var all_form_status: Array[PackedInt32Array]
@export var preview_form: Monster.Form: ## 表示するモンスターの形態
	set(value):
		if not all_form_status:
			return
		
		preview_form = mini(value, all_form_status.size()) as Monster.Form
		
		_update_status_value()
		_update_status_bar()

var show_bar: bool = true: ## ステータスの数値に比例する棒グラフを表示するかどうか
	set(value):
		show_bar = value
		_update_status_bar()

@onready var status_value_container := %StatusValueContainer as VBoxContainer
@onready var status_bar_container := %StatusBarContainer as VBoxContainer

## 現在の形態におけるステータスを表示します
func _update_status_value() -> void:
	for i in status_value_container.get_child_count():
		var label := status_value_container.get_child(i) as RichTextLabel
		label.text = "%4d" % all_form_status[preview_form][i]

## 現在の形態におけるステータスを棒グラフで表示します
func _update_status_bar() -> void:
	for i in status_bar_container.get_child_count():
		var bar_container := status_bar_container.get_child(i) as HBoxContainer
		
		for bar in bar_container.get_children() as Array[TextureRect]:
			bar.hide()
		
		if not show_bar:
			return
		
		var previous_status: int = 0 ## 前の形態のステータス
		for j in preview_form + 1:
			if bar_container.get_child_count() <= j: # bar_containerに現在の形態数分のbarが不足している時、新たに生成する
				var current_bar := bar_container.get_child(-1) as TextureRect ## 既に生成されているノードの中で最新の棒グラフ
				var next_form_bar: TextureRect = _create_next_form_bar(current_bar) ## 新たに生成する棒グラフ
				bar_container.add_child(next_form_bar)
			
			var bar := bar_container.get_child(j) as TextureRect ## 次の形態の棒グラフ
			var status_diff: int = all_form_status[j][i] - previous_status ## 次の形態と前の形態のステータスの差
			bar.custom_minimum_size.x = status_diff / UNITS_PER_PX[i]
			bar.show()
			
			previous_status = all_form_status[j][i]
	
## [member TextureRect.texture]に[GradientTexture2D]を持つ[TextureRect]を引数として、少し色を暗くした同様の[TextureRect]を生成して返します
func _create_next_form_bar(current_bar: TextureRect) -> TextureRect:
	var next_form_bar := current_bar.duplicate(0) as TextureRect ## 新たに生成するbar
	var next_form_bar_texture := current_bar.texture.duplicate(true) as GradientTexture2D
	var next_form_bar_color := next_form_bar_texture.gradient.get_color(1)
	next_form_bar_texture.gradient.set_color(1, next_form_bar_color.darkened(0.25))
	next_form_bar.texture = next_form_bar_texture
	return next_form_bar
