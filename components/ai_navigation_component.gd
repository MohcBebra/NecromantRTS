extends NavigationAgent2D
class_name AiNavigationComponent

@onready var agent: Unit
@onready var squad: Squad

var current_action: GoapAction
var action_is_finished: bool = true

@export var squad_position: Vector2
@export var squad_target: Node2D

func _ready():
	agent = self.get_parent()
	squad = agent.get_parent().get_parent()
	squad.squad_position_changed.connect(Callable(squad_position_changed))
	squad.squad_target_changed.connect(Callable(squad_target_changed))

func _physics_process(_delta: float):
	if not action_is_finished:
		current_action.perform()

############################## ЦЕЛИ И ДЕЙСТВИЯ #################################
func switch_action(new_action: GoapAction):
	if not action_is_finished:
		current_action._failed()
	current_action = new_action
	current_action._enter(self, agent, squad)
	action_is_finished = false

######################## ЗАВЕРШЕНИЯ ДЕЙСТВИЙ И ЦЕЛЕЙ ###########################
func action_complete():
	action_is_finished = true
func action_failed():
	action_is_finished = true

################################### СИГНАЛЫ ####################################
func squad_position_changed(sp: Vector2):
	squad_position = sp
func squad_target_changed(st: Node2D):
	squad_target = st
