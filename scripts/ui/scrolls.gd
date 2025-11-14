extends HBoxContainer

@onready var button_skeleton: TextureButton
@onready var skeleton_scrolls: TextureRect
@onready var button_golem: TextureButton
@onready var golem_scrolls: TextureRect
@onready var button_armor: TextureButton
@onready var armor_scrolls: TextureRect
@onready var button_plant: TextureButton
@onready var plant_scrolls: TextureRect

func _ready() -> void:
	button_skeleton = $Skeleton
	skeleton_scrolls = $Skeleton/SkeletonScrolls
	button_golem = $Golem
	golem_scrolls = $Golem/GolemScrolls
	button_armor = $Armor
	armor_scrolls = $Armor/ArmorScrolls
	button_plant = $Plant
	plant_scrolls = $Plant/PlantScrolls


func _on_skeleton_pressed() -> void:
	if skeleton_scrolls.visible == true:
		skeleton_scrolls.visible = false
	else:
		skeleton_scrolls.visible = true

func _on_golem_pressed() -> void:
	if golem_scrolls.visible == true:
		golem_scrolls.visible = false
	else:
		golem_scrolls.visible = true

func _on_armor_pressed() -> void:
	if armor_scrolls.visible == true:
		armor_scrolls.visible = false
	else:
		armor_scrolls.visible = true

func _on_plant_pressed() -> void:
	if plant_scrolls.visible == true:
		plant_scrolls.visible = false
	else:
		plant_scrolls.visible = true
