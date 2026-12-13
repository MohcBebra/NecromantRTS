extends NavigationAgent2D
class_name AiNavigationComponent

@onready var agent: Unit
@onready var squad: Squad = null

var actions: Array[GoapAction]
var current_action: GoapAction = null

var conditions: Dictionary[String, bool] = {
	"enemy_is_near": false,
	"enemy_in_attack_area": false,
	"squad_has_target": false,
	"squad_has_other_enemies": false,
	"ability_is_ready": true
}

func _ready():
	agent = get_parent()
	agent.near_enemies_changed.connect(near_enemies_changed)
	agent.enemies_in_attack_area_changed.connect(_unit_enemies_in_attack_area_changed)
	
	if agent.get_parent().get_parent() is not Squad:
		squad = null
		return
	#if agent.get_actions().is_empty():
		#return
	#actions = agent.get_actions()
	#for a: GoapAction in actions:
		#a._set_own_parameters()
	
	squad = agent.get_parent().get_parent()
	squad.squad_target_changed.connect(squad_target_changed)
	squad.squad_near_enemies_changed.connect(squad_near_enemies_changed)
	
	await get_tree().physics_frame
	choose_action()

func _physics_process(_delta: float):
	if current_action != null:
		current_action.perform()

############################## ДЕЙСТВИЯ #################################
func choose_action():
	if not squad.is_active:
		return
	if not is_instance_valid(agent) or actions.is_empty():
		return
	if agent.physic_state == PhysicState.STUN or agent.physic_state == PhysicState.DEATH or agent.physic_state == PhysicState.ABILITY:
		return
	
	if current_action != null:
		current_action._failed()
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
	var availables_actions_info: Dictionary[GoapAction, float] ## для info label
	var highest_priority_action: GoapAction = priority_list[0]
	for a: GoapAction in priority_list:
		#var real_priority: float = float(a.priority) + (agent.aggression * a.k_agression)
		availables_actions_info[a] = a.priority ## для info label
		set_info_label(availables_actions_info) ## для info label
		#if real_priority > (float(highest_priority_action.priority) + (agent.aggression * a.k_agression)):
		#	highest_priority_action = a
		if a.priority > highest_priority_action.priority:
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
	#print("\n", conditions.get("enemy_is_close"), " ", conditions.get("ability_is_ready"))
	#print("_ACTION: ", current_action.get_script().resource_path.get_file())
	current_action._enter(self, agent, squad)

######################## ЗАВЕРШЕНИЯ ДЕЙСТВИЙ ###########################
func action_complete():
	current_action = null
	await get_tree().physics_frame
	choose_action()
func action_failed():
	current_action = null
	agent.info_label.text = ""

################################### CHANGES ####################################
func add_condition(cond: String):
	conditions[cond] = false

func set_condition(cond: Array):
	conditions.erase(cond[0])
	conditions[cond[0]] = cond[1]

func set_action_priority(i: int, new_priority: int):
	actions[i].priority = new_priority

func set_info_label(dict: Dictionary): ## лейбл с инфом про действия
	var keys := dict.keys()
	keys.sort_custom(func(a, b): return dict[a] > dict[b])
	var sort_dict: Dictionary[GoapAction, float]
	for key in keys:
		sort_dict[key] = dict[key]
	var result_text: String = ""
	var i: int = 0
	for key in sort_dict:
		var key_name: String = str(key.get_script().get_global_name())
		if i:
			result_text += "[p]" + key_name + ": " + str(dict[key]) + "[/p]"
		else:
			result_text += "[p][color=#00d5ff]" + key_name + ": " + str(dict[key]) + "[/color][/p]"
		i += 1
	agent.info_label.text = result_text
	if sort_dict.size() > 3:
		agent.info_label.size.y = 70. + (sort_dict.size() - 3) * 8.
		agent.info_label.position.y = -55. - (sort_dict.size() - 3) * 8.

################################### СИГНАЛЫ ####################################
func near_enemies_changed(near_enemies: Array):
	conditions.erase("enemy_is_near")
	if near_enemies.is_empty():
		conditions["enemy_is_near"] = false
	else:
		conditions["enemy_is_near"] = true
	choose_action()

func _unit_enemies_in_attack_area_changed(enemies_in_attack_area: Array):
	conditions.erase("enemy_in_attack_area")
	if enemies_in_attack_area.is_empty():
		conditions["enemy_in_attack_area"] = false
	else:
		conditions["enemy_in_attack_area"] = true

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

func _on_ability_timer_timeout():
	conditions.erase("ability_is_ready")
	conditions["ability_is_ready"] = true
