class_name Spawner
extends StaticBody2D

@onready var label_energy: Label = $LabelEnergy

@export var energy := 0:
	set = set_energy
@export var rocks: Array[Rock] = []
@export var team = Squad.TEAM.RED

func _ready() -> void:
	energy = 500

func _on_select_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event.is_action_pressed("left_click"):
		get_tree().call_group("ui", "spawner_selected", self)

func set_energy(new_energy: int):
	energy = new_energy
	label_energy.text = str(energy)
