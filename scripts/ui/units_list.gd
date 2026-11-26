extends MarginContainer

@onready var v_box_container: VBoxContainer = $ScrollContainer/VBoxContainer

enum Race {GOLEM, SKELETON, ARMOR, PLANT}
@export var race := Race.GOLEM:
	set = set_race

func _ready() -> void:
	race = race

func set_race(new_race: Race):
	race = new_race
	match race:
		Race.GOLEM:
			var units_ids := [0]
			add_buttons_to_container(units_ids)
		Race.SKELETON:
			pass
		Race.ARMOR:
			pass
		Race.PLANT:
			pass

func add_buttons_to_container(units_ids: Array):
	if v_box_container.get_children():
		for c: Node2D in v_box_container.get_children():
			c.queue_free()
	
	var i := 0
	for idx: int in units_ids:
		var texture_button := TextureButton.new()
		texture_button.custom_minimum_size = Vector2(33, 24)
		texture_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		texture_button.toggle_mode = true
		texture_button.texture_normal = load(Constants.UNIT_BUTTON_TEXTURES[idx])
		if is_instance_valid(get_parent().get_parent().get_parent()):
			var ui: CanvasLayer = get_parent().get_parent().get_parent().get_parent().get_parent()
			texture_button.button_down.connect(ui._on_unit_button_down.bind(units_ids[i], texture_button))
			texture_button.button_up.connect(ui._on_unit_button_up.bind(units_ids[i], texture_button))
		v_box_container.add_child(texture_button)
		i += 1
