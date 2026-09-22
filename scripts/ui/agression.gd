extends TextureRect

@onready var res_agression0: Texture2D = load("uid://454apkv7q3me")
@onready var res_agression1: Texture2D = load("uid://dwglifgy0iaqv")
@onready var res_agression2: Texture2D = load("uid://12wv3c6lo1e7")
@onready var res_agression3: Texture2D = load("uid://g65v3fysmhsp")
@onready var res_agression4: Texture2D = load("uid://c1fsat8vg72s5")

var ui: CanvasLayer

func _ready() -> void:
	ui = get_parent().get_parent()

func _on_h_slider_value_changed(value: float):
	if ui.selected_unit:
		ui.selected_unit.aggression = int(value)
	match value:
		0.0:
			texture = res_agression0
		1.0:
			texture = res_agression1
		2.0:
			texture = res_agression2
		3.0:
			texture = res_agression3
		4.0:
			texture = res_agression4
