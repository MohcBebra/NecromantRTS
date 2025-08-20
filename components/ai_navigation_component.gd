extends NavigationAgent2D
class_name AiNavigationComponent

@onready var agent: Unit
@onready var squad: Squad

var actions: Array = [MoveToSquadArea.new()]
var current_action: GoapAction

var near_enemies: Array

@export var squad_position: Vector2
@export var squad_target: Node2D

var conditions: Dictionary[String, bool] = {
	"enemy_is_near": false,
	"squad_has_other_enemies": false
}

func _ready():
	agent = self.get_parent()
	squad = agent.get_parent().get_parent()
	squad.squad_position_changed.connect(Callable(squad_position_changed))
	squad.squad_target_changed.connect(Callable(squad_target_changed))
	squad.squad_enemies_info_changed.connect(Callable(squad_enemies_info_changed))
	self.choose_action()

func _physics_process(_delta: float):
	if current_action != null:
		current_action.perform()

############################## ЦЕЛИ И ДЕЙСТВИЯ #################################
func choose_action():
	var best_action = choose_best_action()
	self.switch_action(best_action)

func choose_best_action() -> GoapAction:
	var priority_list: Array
	for a: GoapAction in actions:
		var action_conditions: Array = a.get_conditions()
		if self.check_action_conditions(action_conditions):
			priority_list.append(a.get_priority())
	var highest_priority_action: GoapAction = actions[priority_list.find(priority_list.max())]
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
	if current_action != null:
		current_action._failed()
	current_action = new_action
	current_action._enter(self, agent, squad)

######################## ЗАВЕРШЕНИЯ ДЕЙСТВИЙ И ЦЕЛЕЙ ###########################
func action_complete():
	current_action = null
	self.choose_action()
func action_failed():
	current_action = null
	self.choose_action()

################################### СИГНАЛЫ ####################################
func squad_position_changed(sp: Vector2):
	squad_position = sp
func squad_target_changed(st: Node2D):
	squad_target = st
func squad_enemies_info_changed(ne: Array, _oec: Dictionary):
	if ne.is_empty():
		return
	var squad_near_enemies: Array = ne
	for e in near_enemies:
		if squad_near_enemies.has(e):
			squad_near_enemies.erase(e)
	conditions.erase("squad_has_other_enemies")
	if squad_near_enemies.is_empty():
		conditions["squad_has_other_enemies"] = false
	else:
		conditions["squad_has_other_enemies"] = true

func _enemy_detector_body_entered(body: Unit):
	near_enemies.append(body)
	conditions["enemy_is_near"] = true
func _enemy_detector_body_exited(body: Unit):
	near_enemies.erase(body)
	if near_enemies.is_empty():
		conditions.erase("enemy_is_near")
		conditions["enemy_is_near"] = false
