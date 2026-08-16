extends HBoxContainer

@onready var button_skeleton: TextureButton = $Skeleton
@onready var skeleton_scrolls: TextureRect = $Skeleton/SkeletonScrolls
@onready var button_armor: TextureButton = $Armor
@onready var armor_scrolls: TextureRect = $Armor/ArmorScrolls
@onready var button_plant: TextureButton = $Plant
@onready var plant_scrolls: TextureRect = $Plant/PlantScrolls
@onready var button_golem: TextureButton = $Golem
@onready var golem_scrolls: TextureRect = $Golem/GolemScrolls


func _on_skeleton_pressed() -> void:
	if skeleton_scrolls.visible == true: skeleton_scrolls.visible = false
	else: skeleton_scrolls.visible = true
func _on_golem_pressed() -> void:
	if golem_scrolls.visible == true: golem_scrolls.visible = false
	else: golem_scrolls.visible = true
func _on_armor_pressed() -> void:
	if armor_scrolls.visible == true: armor_scrolls.visible = false
	else: armor_scrolls.visible = true
func _on_plant_pressed() -> void:
	if plant_scrolls.visible == true: plant_scrolls.visible = false
	else: plant_scrolls.visible = true


func _on_unit_button_down(texture_button: TextureButton) -> void:
	var sprite_on_mouse: Sprite2D = get_parent().get_parent().get_node("SpriteOnMouse")
	sprite_on_mouse.texture = texture_button.texture_normal

func _on_unit_button_up() -> void:
	var sprite_on_mouse: Sprite2D = get_parent().get_parent().get_node("SpriteOnMouse")
	sprite_on_mouse.texture = null
