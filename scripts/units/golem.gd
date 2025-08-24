extends Unit

@onready var attack_component: AttackComponent = $AttackComponent

enum PhysicState {IDLE, MOVE, ATTACK}

func _ready():
	$AttackComponent/CollisionShape2D.disabled = true
	physic_state = PhysicState.IDLE

func get_actions() -> Array:
	return [MoveToSquadPosition.new(), AttackEnemy.new(), MoveToSquadTarget.new()]

func _process(_delta: float):
	match physic_state:
		PhysicState.IDLE:
			anim_tree["parameters/conditions/is_idle"] = true
			anim_tree["parameters/conditions/is_walk"] = false
			anim_tree["parameters/conditions/is_attack"] = false
		PhysicState.MOVE:
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_walk"] = true
			anim_tree["parameters/conditions/is_attack"] = false
			anim_tree["parameters/walk/blend_position"] = self.velocity.x
		PhysicState.ATTACK:
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_walk"] = false
			anim_tree["parameters/conditions/is_attack"] = true

func change_state(state: int):
	physic_state = state
	if state == 2:
		$AttackComponent/CollisionShape2D.disabled = false
	else:
		$AttackComponent/CollisionShape2D.disabled = true

func get_attack_component() -> AttackComponent:
	return attack_component
