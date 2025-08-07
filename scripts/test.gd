extends Node2D

@onready var navigation_region: NavigationRegion2D = $NavigationRegion2D

func _ready():
	navigation_region.bake_navigation_polygon()
