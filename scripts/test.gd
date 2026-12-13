extends Node2D

@onready var navigation_region: NavigationRegion2D = $NavigationRegion2D
@onready var squads: Node2D = $Squads

func _ready():
	
	navigation_region.bake_navigation_polygon()

func add_squad(squad: Squad):
	#var squad := Squad.new()
	#squad.global_position = squad_pos
	#match team:
		#0: ## RED
			#squad.team = 0
		#1: ## BLUE
			#squad.team = 1
	squads.add_child(squad)

func activate_all_squads():
	for s: Squad in squads.get_children():
		s.is_active = true

func delete_squad(_squad: Squad): ## пока не придумал
	pass
