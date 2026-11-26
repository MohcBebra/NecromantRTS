extends CanvasLayer

@onready var rock_container: VBoxContainer = $RockContainer
@onready var rock_buttons: HSplitContainer = $RockContainer/RockButtons
@onready var sprite_on_mouse: Sprite2D = $SpriteOnMouse
@onready var unit_settings: VBoxContainer = $UnitSettings
@onready var aggression: TextureRect = $UnitSettings/Aggression

const SQUAD := "uid://degkp2y61hy8l"
@export var spawner: Spawner

@export var selected_unit: Unit

func spawner_selected(_spawner: Spawner):
	spawner = _spawner
	rock_container.show()
	
	if rock_container.get_child_count() > 1: ## clear except add button
		for c: Control in rock_container.get_children():
			if c != rock_buttons:
				rock_container.remove_child(c)
	
	for r: Rock in spawner.rocks:
		rock_buttons.add_sibling(r)
		if not r.texture_rect_clicked.is_connected(_rock_unit_clicked):
			r.texture_rect_clicked.connect(_rock_unit_clicked)
	
	rock_container.pivot_offset.y = 20 * spawner.rocks.size() + rock_buttons.size.y

func _add_rock_button_button_down() -> void:
	if not spawner: return
	
	if spawner.energy - Constants.ROCK_COSTS.get(0) < 0:
		return
	spawner.energy -= Constants.ROCK_COSTS.get(0)
	
	var rock := Rock.new()
	rock.rock_idx = 0
	spawner.rocks.append(rock)
	rock_buttons.add_sibling(rock)
	rock.texture_rect_clicked.connect(_rock_unit_clicked)
	#rock_container.pivot_offset.y = 20 * spawner.rocks.size() + rock_buttons.size.y
	
	var squad_scene: PackedScene = load(SQUAD)
	var squad: Squad = squad_scene.instantiate()
	squad.global_position = spawner.global_position
	squad.team = spawner.team
	rock.squad = squad
	get_tree().call_group("main_scene", "add_squad", squad)
	#get_tree().call_group("main_scene", "add_squad", 0, spawner.global_position)

func _del_rock_button_button_down() -> void:
	if not spawner: return
	
	var del_rock: Rock = rock_container.get_child(1)
	del_rock.squad.queue_free()
	
	for u_id: int in del_rock.units:
		spawner.energy += Constants.UNIT_COSTS.get(u_id)
	spawner.energy += Constants.ROCK_COSTS.get(del_rock.rock_idx)
	
	del_rock.texture_rect_clicked.disconnect(_rock_unit_clicked)
	spawner.rocks.erase(del_rock)
	del_rock.queue_free()
	#rock_container.pivot_offset.y = 20 * spawner.rocks.size() + rock_buttons.size.y

## unit (in scrolls) buttons
func _on_unit_button_down(unit_id: int, texture_button: TextureButton) -> void:
	sprite_on_mouse.texture = load(Constants.UNIT_BUTTON_TEXTURES[unit_id])
	rock_container.modulate = Color(1.5, 1.5, 1.5)
	texture_button.modulate = Color(0.5, 0.5, 0.5)

func _on_unit_button_up(unit_id: int, texture_button: TextureButton) -> void:
	sprite_on_mouse.texture = null
	rock_container.modulate = Color(1.0, 1.0, 1.0)
	texture_button.modulate = Color(1.0, 1.0, 1.0)
	
	if rock_container.get_child_count() <= 1:
		return
	if spawner.energy - Constants.UNIT_COSTS.get(unit_id) < 0: ## если нет энергии
		return
	
	var texture_rect := Rect2(texture_button.global_position, texture_button.texture_normal.get_size() * 3)
	if texture_rect.has_point(get_viewport().get_mouse_position()):
		var c: Control = rock_container.get_child(1)
		spawner.energy -= Constants.UNIT_COSTS.get(unit_id)
		c.add_unit(unit_id)
		return
	
	for c: Control in rock_container.get_children():
		if c is Rock:
			if c.m_inside_drop_zone:
				spawner.energy -= Constants.UNIT_COSTS.get(unit_id)
				c.add_unit(unit_id)

func _rock_unit_clicked(clicked_rock: Rock, unit: Unit):
	selected_unit = unit
	unit_settings.show()
	aggression.get_child(0).value = selected_unit.aggression
	for c: Control in rock_container.get_children(): ## очистка визуальных выделений на других камнях
		if (c is Rock) and (c != clicked_rock):
			c.clear_last_texture_rect()


func _on_start_button_up() -> void:
	get_tree().call_group("main_scene", "activate_all_squads")
	## по хорошему должны скрыться все камни и настройки юнитов
