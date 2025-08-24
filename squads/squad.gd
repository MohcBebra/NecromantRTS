extends Node2D
class_name Squad

signal squad_position_changed(squad_position: Vector2)
signal squad_target_changed(squad_target: Node2D)
signal squad_near_enemies_changed(near_enemies: Array)
signal squad_old_enemies_coords_changed(old_enemies_coords: Dictionary)

@onready var units: Array = $Units.get_children()

enum SquadTeam {RED, BLUE}
@export var squad_team := SquadTeam.RED

var squad_position: Vector2
var squad_target: Node2D

var near_enemies: Array
var old_enemies_coords: Dictionary[Vector2, int]

var squad_is_active: bool = true

func _ready(): #начальная настройка юнитов
	for u: Unit in units:
		var hitbox: HitboxComponent = u.get_hitbox()
		var ed: Area2D = u.get_enemy_detector()
		var sprite: Sprite2D = u.get_node("Sprite2D")
		var team_circle: Sprite2D = u.get_node("team_circle")
		team_circle.scale.x = roundf(float(sprite.texture.get_width()) / float(sprite.hframes) / 20.0)
		ed.body_entered.connect(Callable(unit_detect_enemy))
		ed.body_exited.connect(Callable(unit_undetect_enemy))
		if squad_team == 0:
			team_circle.modulate = Color(1, 0.3, 0.3, 1)
			u.set_collision_layer_value(3, true)
			hitbox.set_collision_layer_value(3, true)
			ed.set_collision_mask_value(4, true)
			if u.has_node("AttackComponent"):
				u.get_attack_component().set_collision_mask_value(4, true)
		else:
			team_circle.modulate = Color(0.3, 0.3, 1, 1)
			u.set_collision_layer_value(4, true)
			hitbox.set_collision_layer_value(4, true)
			ed.set_collision_mask_value(3, true)
			if u.has_node("AttackComponent"):
				u.get_attack_component().set_collision_mask_value(3, true)
		
		u.global_position += Vector2(randi_range(-10,10), randi_range(-10,10))
	
	squad_position = self.global_position

func  _physics_process(_delta: float):
	if is_instance_valid(squad_target) and squad_is_active:
		$squad_target.global_position = squad_target.global_position

################################### CHANGES ####################################
func change_squad_position(coords: Vector2): #движение отряда
	squad_position = coords
	emit_signal("squad_position_changed", squad_position)
	$squad_pos.global_position = squad_position
func change_squad_target(new_target: Node2D):
	if is_instance_valid(new_target):
		squad_target = new_target
	else:
		squad_target = null
	emit_signal("squad_target_changed", squad_target)

func unit_died(dead_unit: Unit):
	units.erase(dead_unit)
	if units.is_empty():
		squad_is_active = false

################################### СИГНАЛЫ ####################################
func unit_detect_enemy(body: Unit):
	if near_enemies.has(body):
		return
	near_enemies.append(body)
	emit_signal("squad_near_enemies_changed", near_enemies)
func unit_undetect_enemy(body: Unit):
	if not near_enemies.has(body):
		return
	near_enemies.erase(body)
	emit_signal("squad_near_enemies_changed", near_enemies)
	if not near_enemies.has(squad_target):
		squad_target = null
		emit_signal("squad_target_changed", squad_target)
	await get_tree().physics_frame
	if not is_instance_valid(body):
		return
	old_enemies_coords[body.global_position] = 100
	emit_signal("squad_old_enemies_coords_changed", old_enemies_coords)

#################################### RETURN ####################################
func get_units() -> Array:
	return units

func get_squad_position() -> Vector2:
	return squad_position

func get_squad_target() -> Node2D:
	return squad_target

func get_near_enemies() -> Array:
	return near_enemies

func is_squad_active() -> bool:
	return squad_is_active
