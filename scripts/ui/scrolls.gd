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


func _on_unit_button_down(unit_id: int) -> void:
	var sprite_on_mouse: Sprite2D = get_parent().get_parent().get_node("SpriteOnMouse")
	var rock: TextureRect = get_parent().get_parent().get_node("Rock")
	sprite_on_mouse.texture = UnitsID.units_id.get(unit_id)[1]
	rock.modulate = Color(1.5, 1.5, 1.5)

func _on_unit_button_up(unit_id: int) -> void:
	var sprite_on_mouse: Sprite2D = get_parent().get_parent().get_node("SpriteOnMouse")
	var rock: TextureRect = get_parent().get_parent().get_node("Rock")
	
	if rock.m_inside_drop_zone:
		print(sprite_on_mouse.texture)
		rock.add_unit(unit_id: int)
	
	sprite_on_mouse.texture = null
	rock.modulate = Color(1.0, 1.0, 1.0)
