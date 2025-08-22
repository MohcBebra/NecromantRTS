extends Node2D
class_name Squad

signal squad_position_changed(squad_position: Vector2)
signal squad_target_changed(squad_target: Node2D)
signal squad_enemies_info_changed(near_enemies: Array, old_enemies_coords: Dictionary)

@onready var units: Array = self.get_node("Units").get_children()

enum SquadTeam {RED, BLUE}
@export var squad_team := SquadTeam.RED

var squad_position: Vector2
var squad_target: Node2D

var near_enemies: Array
var old_enemies_coords: Dictionary[Vector2, int]

func _ready(): #начальная настройка юнитов
	for u: Unit in units:
		var hitbox: HitboxComponent = u.get_hitbox()
		var ed: Area2D = u.get_enemy_detector()
		var sprite: Sprite2D = u.get_node("Sprite2D")
		var team_circle: Sprite2D = u.get_node("team_circle")
		team_circle.scale.x = roundf(sprite.texture.get_width() / sprite.hframes / 30 * 3)
		ed.body_entered.connect(Callable(unit_detect_enemy))
		ed.body_exited.connect(Callable(unit_undetect_enemy))
		if squad_team == 0:
			team_circle.modulate = Color(1, 0.2, 0.2)
			u.set_collision_layer_value(3, true)
			hitbox.set_collision_layer_value(3, true)
			ed.set_collision_mask_value(4, true)
			if u.get_attack_component():
				u.get_attack_component().set_collision_mask_value(4, true)
		else:
			team_circle.modulate = Color(0.2, 0.2, 1)
			u.set_collision_layer_value(4, true)
			hitbox.set_collision_layer_value(4, true)
			ed.set_collision_mask_value(3, true)
			if u.get_attack_component():
				u.get_attack_component().set_collision_mask_value(3, true)
		
		u.global_position += Vector2(randi_range(-10,10), randi_range(-10,10))
	
	squad_position = self.global_position

func  _physics_process(_delta: float):
	if is_instance_valid(squad_target):
		$squad_target.global_position = squad_target.global_position

################################### CHANGES ####################################
func change_squad_position(coords: Vector2): #движение отряда
	squad_position = coords
	emit_signal("squad_position_changed", squad_position)
	$squad_pos.global_position = squad_position
func change_squad_target(new_target: Node2D):
	squad_target = new_target
	emit_signal("squad_target_changed", squad_target)

################################### СИГНАЛЫ ####################################
func unit_detect_enemy(body: Unit):
	near_enemies.append(body)
	emit_signal("squad_enemies_info_changed", near_enemies, old_enemies_coords)
func unit_undetect_enemy(body: Unit):
	near_enemies.erase(body)
	old_enemies_coords[body.global_position] = 100
	emit_signal("squad_enemies_info_changed", near_enemies, old_enemies_coords)

#################################### RETURN ####################################
func get_units() -> Array:
	return units

func get_squad_position() -> Vector2:
	return squad_position

func get_squad_target() -> Node2D:
	return squad_target

func get_near_enemies() -> Array:
	return near_enemies
