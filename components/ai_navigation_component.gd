extends NavigationAgent2D
class_name AiNavigationComponent

@onready var agent: Unit
@onready var squad: Squad

var current_action: GoapAction
var action_is_finished: bool = true

func _ready():
	agent = self.get_parent()
	squad = agent.get_parent().get_parent()
	squad.squad_position_changed.connect(Callable(squad_move))

func _physics_process(_delta: float):
	if not action_is_finished:
		current_action.perform()

func switch_action(new_action: GoapAction):
	if not action_is_finished:
		current_action._failed()
	current_action = new_action
	current_action._enter(self, agent, squad)
	action_is_finished = false

func action_complete():
	action_is_finished = true
func action_failed():
	action_is_finished = true

func squad_move():
	switch_action(MoveToSquadArea.new())
