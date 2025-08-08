extends Node2D
class_name SquadAi

@onready var squad: Squad = self.get_parent()
@onready var units: Array

@onready var goals: Array = [SquadFindEnemy.new(), SquadFocusEnemy.new()]

var current_action: GoapSquadAction = null
var current_goal: GoapSquadGoal = null
var goal_action_list: Array
var action_turn: int = 0

var conditions: Dictionary[String, bool] = {
	"enemy_is_near": false,
	"has_old_enemy_position": false
}

func _ready():
	await  get_tree().physics_frame
	units = squad.get_units()
	
	self.choose_goal()

func _physics_process(_delta: float):
	if current_goal != null:
		current_goal.check_goal_is_complete()
	if current_action != null:
		current_action.perform()

############################## ЦЕЛИ И ДЕЙСТВИЯ #################################
func choose_goal():
	current_goal = choose_best_goal()
	current_goal._enter(squad, self)
	goal_action_list = current_goal.get_action_list()
	self.switch_action(goal_action_list[action_turn].new())

func choose_best_goal() -> GoapSquadGoal:
	var priority_list: Array
	for g: GoapSquadGoal in goals:
		var goal_conditions: Array = g.get_conditions()
		if self.check_goal_conditions(goal_conditions):
			priority_list.append(g.get_priority())
	var highest_priority_goal: GoapSquadGoal = goals[priority_list.find(priority_list.max())]
	return highest_priority_goal

func check_goal_conditions(goal_conditions: Array) -> bool:
	if goal_conditions.is_empty():
		return true
	var check: bool = true
	for c: Array in goal_conditions:
		if conditions.get(c[0]) != c[1]:
			check = false
	return check

func switch_action(new_action: GoapSquadAction):
	if current_action != null:
		current_action._failed()
	current_action = new_action
	current_action._enter(squad, self)

func next_action_in_goal():
	if current_action == null:
		if action_turn <= len(goal_action_list):
			self.switch_action(goal_action_list[action_turn].new())

######################## ЗАВЕРШЕНИЯ ДЕЙСТВИЙ И ЦЕЛЕЙ ###########################
func action_pre_complete():
	current_action = null

func action_complete():
	current_action = null
	action_turn += 1
	self.next_action_in_goal()

func action_failed():
	current_action = null
	action_turn += 1
	self.next_action_in_goal()

func goal_achieved(cond: String = "", value: bool = false):
	if not cond.is_empty():
		conditions.erase(cond)
		conditions[cond] = value
	current_goal = null
	action_turn = 0
	self.choose_goal()

################################### СИГНАЛЫ ####################################
func _squad_near_enemies_changed(near_enemies: Array, old_enemies_coords: Dictionary) -> void:
	conditions.erase("enemy_is_near")
	if not near_enemies.is_empty():
		conditions["enemy_is_near"] = true
	else:
		conditions["enemy_is_near"] = false
	conditions.erase("has_old_enemy_position")
	if not old_enemies_coords.is_empty():
		conditions["has_old_enemy_position"] = true
	else:
		conditions["has_old_enemy_position"] = false
	print(near_enemies)

#################################### RETURN ####################################
func get_current_action() -> GoapSquadAction:
	return current_action
