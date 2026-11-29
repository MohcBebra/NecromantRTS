extends Node2D
class_name Squad

signal squad_position_changed(squad_position: Vector2)
signal squad_target_changed(squad_target: Node2D)
signal squad_near_enemies_changed(near_enemies: Array)
signal squad_old_enemies_coords_changed(old_enemies_coords: Dictionary)

@onready var units := $Units
@onready var squad_ai: SquadAi = $SquadAi

enum TEAM {RED, BLUE}
@export var team := TEAM.RED

@export var pre_units: Array[PreUnitMeta] ## сюда ресурсы юнитов сувать

var squad_position: Vector2
var squad_target: Node2D

var near_enemies: Array
var old_enemies_coords: Dictionary[Vector2, int]

var is_active: bool = false:
	set = set_is_active

func _ready():
	squad_position = self.global_position
	## если есть пре_юниты то добавить в реальных юнитов сквада, это для удобства тестов
	for unit_meta: PreUnitMeta in pre_units:
		add_unit(unit_meta.unit_id, unit_meta.agression, unit_meta.position)

func set_is_active(new_value: bool):
	is_active = new_value
	squad_ai.choose_action()
	for u: Unit in units.get_children():
		u.get_node("AiNavigationComponent").choose_action()

func  _physics_process(_delta: float):
	if not is_active:
		return
	
	if is_instance_valid(squad_target):
		$squad_target.global_position = squad_target.global_position
	if squad_target != null:
		if squad_target.is_queued_for_deletion() or squad_target.physic_state == PhysicState.DEATH:
			squad_target = null
			emit_signal("squad_target_changed", squad_target)

func add_unit(unit_id: int, agression: int = 0, pos: Vector2 = Vector2.ZERO):
	var unit_scene: PackedScene = load(Constants.UNIT_SCENES.get(unit_id))
	var unit: Unit = unit_scene.instantiate()
	
	if pos:
		unit.global_position += pos
	else:
		unit.global_position += Vector2(randi_range(-10,10), 30.0)
	units.add_child(unit)
	if agression:
		unit.aggression = agression
	
	var ed: Area2D = unit.get_enemy_detector()
	ed.body_entered.connect(Callable(unit_detect_enemy))
	ed.body_exited.connect(Callable(unit_undetect_enemy))

################################### CHANGES ####################################
func change_squad_position(coords: Vector2): #движение отряда
	squad_position = coords
	emit_signal("squad_position_changed", squad_position)
	$squad_pos.global_position = squad_position
func change_squad_target(new_target):
	if is_instance_valid(new_target):
		squad_target = new_target
		$squad_target.visible = true
	else:
		squad_target = null
	emit_signal("squad_target_changed", squad_target)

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
	if squad_target == body:
		squad_target = null
		emit_signal("squad_target_changed", squad_target)
	
	await get_tree().physics_frame
	if not is_instance_valid(body): return
	old_enemies_coords[body.global_position] = 100
	emit_signal("squad_old_enemies_coords_changed", old_enemies_coords)

func unit_died(_dead_unit: Unit):
	#units.erase(dead_unit)
	if units.get_child_count() == 0:
		is_active = false
		$squad_target.visible = false
		$squad_pos.visible = false
		print_debug("All units died. The SQUAD (", name, ") stops working from now.")

#################################### RETURN ####################################
func get_units() -> Array:
	return units.get_children()

func get_squad_position() -> Vector2:
	return squad_position

func get_squad_target() -> Node2D:
	return squad_target

func get_near_enemies() -> Array:
	return near_enemies
