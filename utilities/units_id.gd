class_name UnitsID

const GOLEM = preload("res://scenes/units/golem.tscn")
const GOLEM_BUTTON = preload("res://resources/golem_button.tres")
#const DUMMY = preload("res://scenes/units/dummy.tscn")
#const SKELETON_BUTTON = preload("res://resources/skeleton_button.tres")

const units_id: Dictionary[int, Array] = {
	0: [GOLEM, GOLEM_BUTTON, 25],
	#1: SKELETON,
	#67: DUMMY
}
