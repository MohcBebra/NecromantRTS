extends MarginContainer

@onready var v_box_container: VBoxContainer = $ScrollContainer/VBoxContainer

const GOLEM_BUTTON = preload("res://resources/golem_button.tres")
const SKELETON_BUTTON = preload("res://resources/skeleton_button.tres")

enum Race {GOLEM, SKELETON, ARMOR, PLANT}
@export var race := Race.GOLEM:
	set = set_race

func _ready() -> void:
	race = race

func set_race(new_race: Race):
	race = new_race
	match race:
		Race.GOLEM:
			var units_sprites := [GOLEM_BUTTON]
			add_buttons_to_container(units_sprites)
		Race.SKELETON:
			pass
		Race.ARMOR:
			pass
		Race.PLANT:
			pass

func add_buttons_to_container(units_sprites: Array):
	if v_box_container.get_children():
		for c: Node2D in v_box_container.get_children():
			c.queue_free()
	for sprite: Texture2D in units_sprites:
		var texture_button := TextureButton.new()
		texture_button.stretch_mode = TextureButton.STRETCH_KEEP_CENTERED
		texture_button.toggle_mode = true
		texture_button.texture_normal = sprite
		if is_instance_valid(get_parent().get_parent().get_parent()):
			var scrolls: Control = get_parent().get_parent().get_parent()
			texture_button.button_down.connect(scrolls._on_unit_button_down.bind(texture_button))
			texture_button.button_up.connect(scrolls._on_unit_button_up)
		v_box_container.add_child(texture_button)
