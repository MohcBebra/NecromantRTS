extends Area2D
class_name DOTAreaComponent

@onready var timer: Timer = $Timer

@export var damage: int = 1
@export var is_stunning: bool = false
@export var cycle_duration: float = 0.5:
	set = set_cycle_duration

var hitboxes_in_area: Array[HitboxComponent]

func set_cycle_duration(new_cycle_duration):
	cycle_duration = new_cycle_duration
	if timer:
		timer.wait_time = cycle_duration

func _ready() -> void:
	timer.wait_time = cycle_duration

func _on_area_shape_entered(_area_rid: RID, hitbox: HitboxComponent, _area_shape_index: int, _local_shape_index: int) -> void:
	hitboxes_in_area.append(hitbox)
	if timer.is_stopped():
		timer.start()
		_on_timer_timeout()
func _on_area_shape_exited(_area_rid: RID, hitbox: HitboxComponent, _area_shape_index: int, _local_shape_index: int) -> void:
	hitboxes_in_area.erase(hitbox)
	if hitboxes_in_area.is_empty():
		timer.stop()

func _on_timer_timeout() -> void:
	var attack: Attack = Attack.new()
	attack.type = Attack.AttackType.UNDIRECTED
	attack.damage = damage
	attack.knockback_force = 0.
	attack.is_stunning = is_stunning
	attack.attack_position = self.global_position
	
	for hitbox: HitboxComponent in hitboxes_in_area:
		hitbox.take_attack(attack)
