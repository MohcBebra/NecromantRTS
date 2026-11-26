class_name Rock
extends TextureRect

signal texture_rect_clicked(clicked_rock: Rock, unit: Unit)

var ROCK_0: Texture2D = load("uid://cgt5lxd1sdcxu")
var ROCK_1: Texture2D = load("uid://p8hvxg6e234a")
var ROCK_2: Texture2D = load("uid://dgsdu65owpne7")
var ROCK_3: Texture2D = load("uid://b48vg2pmlmq2k")

@export var m_inside_drop_zone: bool = false
var rocks_textures := [ROCK_0, ROCK_1, ROCK_2, ROCK_3]
const rocks_size := [4, 6, 8, 10]
var m_enter_drop_zone := 0
var m_exit_drop_zone := 0
var last_clicked_texture_rect: TextureRect

@export var units: Array[int] = []
@export var rock_idx := 0:
	set = set_rock_idx

var margin_container: MarginContainer
var grid_container: GridContainer
var squad: Squad

func _ready() -> void:
	custom_minimum_size = Vector2(231.0, 60.0)
	
	## создаем важных детишек
	margin_container = MarginContainer.new()
	margin_container["theme_override_constants/margin_left"] = 51
	margin_container["theme_override_constants/margin_top"] = 3
	add_child(margin_container)
	grid_container = GridContainer.new()
	grid_container.columns = 4
	grid_container["theme_override_constants/h_separation"] = 3
	margin_container.add_child(grid_container)
	
	rock_idx = 0
	mouse_entered.connect(_on_drop_zone_mouse_entered)
	mouse_exited.connect(_on_drop_zone_mouse_exited)

func set_rock_idx(new_rock_idx: int):
	rock_idx = new_rock_idx
	texture = rocks_textures[rock_idx]
	
	if not grid_container:
		return
	match rock_idx:
		0:
			grid_container.columns = 4
		1:
			grid_container.columns = 5
		2:
			grid_container.columns = 5
		3:
			grid_container.columns = 5

func add_unit(unit_id: int) -> bool:
	if units.size() >= rocks_size[rock_idx]:
		return false
	
	var texture_rect := TextureRect.new()
	texture_rect.texture = load(Constants.UNIT_BUTTON_TEXTURES.get(unit_id))
	texture_rect.custom_minimum_size = Vector2(33, 24)
	grid_container.add_child(texture_rect)
	
	units.append(unit_id)
	
	texture_rect.gui_input.connect(_texture_rect_clicked.bind(texture_rect))
	
	squad.add_unit(unit_id)
	return true

func _texture_rect_clicked(input: InputEvent, texture_rect: TextureRect):
	if input.is_action_pressed("left_click"):
		if not is_instance_valid(squad.units.get_child(texture_rect.get_index())):
			texture_rect.queue_free()
			return
		
		var unit_in_squad: Unit = squad.units.get_child(texture_rect.get_index())
		emit_signal("texture_rect_clicked", self, unit_in_squad)
		if last_clicked_texture_rect:
			last_clicked_texture_rect.self_modulate = Color(1.0, 1.0, 1.0)
		
		last_clicked_texture_rect = texture_rect
		texture_rect.self_modulate = Color(2.0, 2.0, 2.0)

func clear_last_texture_rect():
	if last_clicked_texture_rect:
		last_clicked_texture_rect.self_modulate = Color(1.0, 1.0, 1.0)
	last_clicked_texture_rect = null

func _on_drop_zone_mouse_entered() -> void:
	m_enter_drop_zone += 1
	mouse_hover_drop_zone()
func _on_drop_zone_mouse_exited() -> void:
	m_exit_drop_zone += 1
	mouse_hover_drop_zone()

func mouse_hover_drop_zone():
	if m_enter_drop_zone == m_exit_drop_zone:
		m_inside_drop_zone = false
	else:
		m_inside_drop_zone = true
