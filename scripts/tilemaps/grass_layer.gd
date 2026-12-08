extends TileMapLayer

const BLADES_TEXTURES: Array[String] = ["uid://bo451xy0cebxg",
										"uid://d4egxhx7w5fji",
										"uid://deh26wp5orf3"]


func _ready() -> void:
	for cell_pos: Vector2 in get_used_cells():
		var multimeshinstance := MultiMeshInstance2D.new()
		multimeshinstance.texture = load(BLADES_TEXTURES[0])
		
		var mesh := QuadMesh.new()
		mesh.size = Vector2(10., -10.)
		
		var multimesh := MultiMesh.new()
		multimesh.instance_count = 3
		multimesh.mesh = mesh
		
		multimeshinstance.multimesh = multimesh
		multimeshinstance.global_position = cell_pos * 24.
		
		for i: int in range(multimesh.instance_count):
			var rand_pos := Vector2(randf_range(0., 24.), randf_range(0., 24.))
			var tform := Transform2D(0., rand_pos)
			multimesh.set_instance_transform_2d(i, tform)
		
		add_child(multimeshinstance)
