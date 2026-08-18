extends TextureRect

const ROCK_0 = preload("res://resources/rock0.tres")
const ROCK_1 = preload("res://resources/rock1.tres")
const ROCK_2 = preload("res://resources/rock2.tres")
const ROCK_3 = preload("res://resources/rock3.tres")

@export var m_inside_drop_zone: bool = false
const rocks_textures := [ROCK_0, ROCK_1, ROCK_2, ROCK_3]
const rocks_size := [4, 6, 8, 10]
var units_in_rock := []
var m_enter_drop_zone := 0
var m_exit_drop_zone := 0

@export var rock_idx := 0:
	set = set_rock_idx

func _ready() -> void:
	rock_idx = 0

func set_rock_idx(new_rock_idx: int):
	rock_idx = new_rock_idx
	texture = rocks_textures[rock_idx]

func add_unit(unit_id: int):
	if units_in_rock.size() >= rocks_size[rock_idx]: return
	
	units_in_rock.append(unit_id)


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
