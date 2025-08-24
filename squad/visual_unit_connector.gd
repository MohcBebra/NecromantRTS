extends Line2D

@onready var squad: Squad

func _ready():
	squad = get_parent()
	if squad.squad_team == 0:
		texture.gradient.colors[1] = Color(1, 0.3, 0.3, 1)
		texture.gradient.colors[2] = Color(1, 0.3, 0.3, 0)
	else:
		texture.gradient.colors[1] = Color(0.3, 0.3, 1, 1)
		texture.gradient.colors[2] = Color(0.3, 0.3, 1, 0)

func _process(_delta: float):
	var units: Array = squad.get_units().duplicate(true)
	if units.is_empty() or units.size() == 1:
		clear_points()
		return
	
	var units_positions: PackedVector2Array = get_units_positions(units)
	points = units_positions

func get_units_positions(units: Array) -> PackedVector2Array:
	var units_positions: Array
	for u: Unit in units:
		units_positions.append(u.position + Vector2(0, -5))
	units_positions = PackedVector2Array(units_positions)
	units_positions = Geometry2D.convex_hull(units_positions)
	return units_positions
