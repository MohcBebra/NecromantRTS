extends Node2D
class_name SquadAi

@onready var squad: Squad = get_parent()
@onready var units: Array
@onready var actions: Array = [SquadWanderAround.new(), SquadChangeTarget.new()]

var current_action: GoapSquadAction = null

var conditions: Dictionary[String, bool] = {
	"enemy_is_near": false,
	"has_old_enemy_position": false
}

func _ready():
	await get_tree().physics_frame
	units = squad.get_units()
	choose_action()

func _physics_process(_delta: float):
	if current_action != null:
		current_action.perform()

############################## ДЕЙСТВИЯ #################################
func choose_action():
	if not squad.is_squad_active():
		print_debug("All units died. The squad stops working from now.")
		return
	
	if current_action != null:
		current_action._failed()
		current_action = null
	var best_action: GoapSquadAction = choose_best_action()
	if best_action == null:
		print_debug("There are no available SQUAD actions that match the current conditions!")
		return
	switch_action(best_action)

func choose_best_action() -> GoapSquadAction:
	var priority_list: Array
	for a: GoapSquadAction in actions:
		var action_conditions: Array = a.get_conditions()
		if check_action_conditions(action_conditions):
			priority_list.append(a)
	if priority_list.is_empty():
		return null
	var highest_priority_action: GoapSquadAction = priority_list[0]
	for a: GoapSquadAction in priority_list:
		if a.get_priority() > highest_priority_action.get_priority():
			highest_priority_action = a
	return highest_priority_action

func check_action_conditions(action_conditions: Array) -> bool:
	if action_conditions.is_empty():
		return true
	var check: bool = true
	for c: Array in action_conditions:
		if conditions.get(c[0]) != c[1]:
			check = false
	return check

func switch_action(new_action: GoapSquadAction):
	current_action = new_action
	#print("_ACTION: ", current_action.get_script().resource_path.get_file())
	current_action._enter(self, squad)

######################## ЗАВЕРШЕНИЯ ДЕЙСТВИЙ ###########################
func action_complete():
	current_action = null
	choose_action()

func action_failed():
	current_action = null

################################### СИГНАЛЫ ####################################
func _on_squad_near_enemies_changed(near_enemies: Array):
	conditions.erase("enemy_is_near")
	if not near_enemies.is_empty():
		conditions["enemy_is_near"] = true
	else:
		conditions["enemy_is_near"] = false
	choose_action()

func _on_squad_old_enemies_coords_changed(old_enemies_coords: Dictionary):
	conditions.erase("has_old_enemy_position")
	if not old_enemies_coords.is_empty():
		conditions["has_old_enemy_position"] = true
	else:
		conditions["has_old_enemy_position"] = false

#################################### RETURN ####################################
func get_current_action() -> GoapSquadAction:
	return current_action
