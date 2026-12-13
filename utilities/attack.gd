class_name Attack

enum AttackType {DIRECTED, UNDIRECTED}
var type: AttackType = AttackType.DIRECTED
var damage: int
var knockback_force: float
var is_stunning: bool
var attack_position: Vector2
