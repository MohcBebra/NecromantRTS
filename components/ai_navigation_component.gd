extends NavigationAgent2D
class_name AiNavigationComponent

@onready var agent: Unit
@onready var squad: Squad = null

var actions: Array
var current_action: GoapAction = null

var conditions: Dictionary[String, bool] = {
	"enemy_is_near": false,
	"squad_has_target": false,
	"squad_has_other_enemies": false
}

func _ready():
	agent = get_parent()
	
	if agent.get_parent().get_parent() is not Squad:
		squad = null
		return
	if agent.get_actions().is_empty():
		return
	actions = agent.get_actions()
	
	squad = agent.get_parent().get_parent()
	squad.squad_target_changed.connect(Callable(squad_target_changed))
	squad.squad_near_enemies_changed.connect(Callable(squad_near_enemies_changed))
	
	await get_tree().physics_frame
	choose_action()

func _physics_process(_delta: float):
	if current_action != null:
		current_action.perform()

############################## ДЕЙСТВИЯ #################################
func choose_action():
	if actions.is_empty() or agent.physic_state == PhysicState.STUN:
		return
	if not is_instance_valid(agent):
		return
	
	if current_action != null:
		current_action._failed()
		current_action = null
	var best_action: GoapAction = choose_best_action()
	if best_action == null:
		print_debug("There are no available UNIT (", agent.name, ") actions that match the current conditions!")
		return
	switch_action(best_action)

func choose_best_action() -> GoapAction:
	var priority_list: Array
	for a: GoapAction in actions:
		var action_conditions: Array = a.get_conditions()
		if check_action_conditions(action_conditions):
			priority_list.append(a)
	if priority_list.is_empty():
		return null
	var highest_priority_action: GoapAction = priority_list[0]
	for a: GoapAction in priority_list:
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

func switch_action(new_action: GoapAction):
	current_action = new_action
	#print(conditions.get("squad_has_target"))
	#print("_ACTION: ", current_action.get_script().resource_path.get_file())
	current_action._enter(self, agent, squad)

######################## ЗАВЕРШЕНИЯ ДЕЙСТВИЙ ###########################
func action_complete():
	current_action = null
	choose_action()
func action_failed():
	current_action = null

################################### CHANGES ####################################
func set_condition(cond: Array):
	conditions.erase(cond[0])
	conditions[cond[0]] = cond[1]

################################### СИГНАЛЫ ####################################
func near_enemies_changed(near_enemies: Array):
	conditions.erase("enemy_is_near")
	if near_enemies.is_empty():
		conditions["enemy_is_near"] = false
	else:
		conditions["enemy_is_near"] = true
	choose_action()

func _health_component_unit_damaged() -> void:
	if agent.physic_state == PhysicState.ATTACK:
		return
	current_action = null

func _on_health_component_unit_died():
	if current_action != null:
		current_action._failed()
	if squad != null:
		squad.unit_died(agent)
	else:
		agent.queue_free()

func squad_target_changed(squad_target: Node2D):
	#print("ai: ", squad_target)
	conditions.erase("squad_has_target")
	if squad_target == null:
		conditions["squad_has_target"] = false
	else:
		conditions["squad_has_target"] = true

func squad_near_enemies_changed(ne: Array):
	if ne.is_empty():
		return
	var squad_near_enemies: Array = ne.duplicate()
	for e: Unit in agent.get_near_enemies():
		if squad_near_enemies.has(e):
			squad_near_enemies.erase(e)
	conditions.erase("squad_has_other_enemies")
	if squad_near_enemies.is_empty():
		conditions["squad_has_other_enemies"] = false
	else:
		conditions["squad_has_other_enemies"] = true
	choose_action()
