extends Node2D
class_name AiComponent

@onready var agent: Unit
@onready var squad: Squad

var current_action: GoapAction
var action_is_complete: bool = false

func _ready():
	agent = self.get_parent()
	squad = agent.get_parent()
	squad.squad_move_position_changed.connect(squad_move)

func _physics_process(_delta: float):
	if not action_is_complete:
		current_action.perform()

func switch_action(new_action: GoapAction):
	current_action = new_action
	current_action.enter(self, agent, squad)

func action_complete():
	action_is_complete = true

func squad_move():
	switch_action(MoveToSquadArea.new())
