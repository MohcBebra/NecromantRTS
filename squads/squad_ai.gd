extends Node2D
class_name SquadAi

@onready var squad: Squad = self.get_parent()
@onready var units: Array

@onready var conditions: Dictionary[String, bool] = {
	"enemy_is_near": false,
	"has_old_enemy_position": false
}

@onready var goals: Array = [FindEnemy.new()]

var current_action: GoapSquadAction = null
var current_goal: GoapSquadGoal = null
var goal_action_list: Array
var action_turn: int = 0

var spotted_enemies: Dictionary[CharacterBody2D, bool]

func _ready():
	await  get_tree().physics_frame
	units = squad.get_units()
	
	for u: CharacterBody2D in units:
		var ed: Area2D = u.get_node("EnemyDetector")
		ed.body_entered.connect(Callable(unit_detect_enemy))
		ed.body_exited.connect(Callable(unit_undetect_enemy))
	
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
		priority_list.append(g.get_priority())
	var highest_priority_goal: GoapSquadGoal = goals[priority_list.find(priority_list.max())]
	return highest_priority_goal

func switch_action(new_action: GoapSquadAction):
	if current_action != null:
		current_action._failed()
	current_action = new_action
	current_action._enter(squad, self)

func next_action_in_goal():
	if current_action == null:
		if action_turn <= len(goal_action_list):
			self.switch_action(goal_action_list[action_turn].new())

##################### ЗАВЕРШЕНИЯ ДЕЙСТВИЙ И ЦЕЛЕЙ ######################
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
		conditions[cond] = value
	current_goal = null
	action_turn = 0
	self.choose_goal()

#################################### СИГНАЛЫ ###################################
func unit_detect_enemy(body: CharacterBody2D):
	spotted_enemies[body] = true
	print(spotted_enemies)
func unit_undetect_enemy(body: CharacterBody2D):
	spotted_enemies.erase(body)
	spotted_enemies[body] = false
	print(spotted_enemies)

#################################### RETURN ####################################
func get_current_action() -> GoapSquadAction:
	return current_action

func get_spotted_enemies() -> Dictionary:
	return spotted_enemies
