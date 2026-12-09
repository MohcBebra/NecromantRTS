extends Node2D

const BLADES_TEXTURES: Array[String] = ["uid://bc6hx5ee42chb",
										"uid://36d2rwnsh7yw",
										"uid://jiregfqm687d"]
const SHADER_SCRIPT: String = "uid://b60whc85yxi77"

@export var world_layer: TileMapLayer

func _ready() -> void:
	generate_grass_carpet()

func generate_grass_carpet():
	var shader_material := ShaderMaterial.new()
	shader_material.shader = load("uid://b60whc85yxi77")
	
	var noise_tex := NoiseTexture2D.new()
	noise_tex.seamless = true
	var noise := FastNoiseLite.new()
	noise.seed = randi()
	noise.fractal_lacunarity = 2.81
	noise.fractal_gain = 0.605
	noise.fractal_weighted_strength = 0.17
	noise_tex.noise = noise
	
	var noise_tex1 := NoiseTexture2D.new()
	noise_tex1.seamless = true
	var noise1 := FastNoiseLite.new()
	noise1.seed = randi()
	noise1.frequency = 0.0072
	noise1.fractal_lacunarity = 2.96
	noise1.fractal_gain = 0.52
	noise1.fractal_weighted_strength = 0.08
	noise_tex1.noise = noise1
	
	var noise_tex2 := NoiseTexture2D.new()
	noise_tex2.seamless = true
	var noise2 := FastNoiseLite.new()
	noise2.seed = randi()
	noise_tex2.noise = noise2
	
	var mesh := QuadMesh.new()
	mesh.size = Vector2(10., -10.)
	
	shader_material.set_shader_parameter("noise_texture1", noise_tex)
	shader_material.set_shader_parameter("noise_texture2", noise_tex1)
	shader_material.set_shader_parameter("noise_texture3", noise_tex2)
	
	for cell_pos: Vector2 in world_layer.get_used_cells_by_id(0):
		var multimeshinstance := MultiMeshInstance2D.new()
		multimeshinstance.texture = load(BLADES_TEXTURES[randi_range(0, 2)])
		#multimeshinstance.texture = load(BLADES_TEXTURES[0])
		
		multimeshinstance.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		multimeshinstance.material = shader_material
		multimeshinstance.z_index = 2
		multimeshinstance.z_as_relative = false
		multimeshinstance.y_sort_enabled = true
		
		var multimesh := MultiMesh.new()
		multimesh.instance_count = 20
		multimesh.mesh = mesh
		multimeshinstance.multimesh = multimesh
		var tile_size_x: float = world_layer.tile_set.tile_size.x
		multimeshinstance.global_position = cell_pos * tile_size_x + world_layer.tile_set.tile_size / 2.
		
		for i: int in range(20):
			var rand_pos := Vector2(randf_range(-tile_size_x / 2., tile_size_x / 2.), randf_range(-tile_size_x / 2., tile_size_x / 2.,))
			var tform := Transform2D(0., rand_pos)
			multimeshinstance.multimesh.set_instance_transform_2d(i, tform)
		
		add_child(multimeshinstance)
