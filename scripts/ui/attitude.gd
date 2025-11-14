extends TextureRect

@onready var res_attitude0: Texture2D = preload("res://reses/attitude0.tres")
@onready var res_attitude1: Texture2D = preload("res://reses/attitude1.tres")
@onready var res_attitude2: Texture2D = preload("res://reses/attitude2.tres")
@onready var res_attitude3: Texture2D = preload("res://reses/attitude3.tres")
@onready var res_attitude4: Texture2D = preload("res://reses/attitude4.tres")

func _on_h_slider_value_changed(value: float):
	match value:
		0.0:
			texture = res_attitude0
		1.0:
			texture = res_attitude1
		2.0:
			texture = res_attitude2
		3.0:
			texture = res_attitude3
		4.0:
			texture = res_attitude4
