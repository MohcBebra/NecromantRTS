extends TileMapLayer

@onready var visual_layers: Array[Node] = self.get_children()

@onready var corners_to_tile_source: Dictionary[Array, Vector2i] = {[0,1,0,0] : Vector2i(0,0),
																	[0,0,1,1] : Vector2i(1,0),
																	[1,1,0,1] : Vector2i(2,0),
																	[0,1,0,1] : Vector2i(3,0),
																	[1,0,0,1] : Vector2i(0,1),
																	[0,1,1,1] : Vector2i(1,1),
																	[1,1,1,1] : Vector2i(2,1),
																	[1,1,1,0] : Vector2i(3,1),
																	[0,0,1,0] : Vector2i(0,2),
																	[1,0,1,0] : Vector2i(1,2),
																	[1,0,1,1] : Vector2i(2,2),
																	[1,1,0,0] : Vector2i(3,2),
																	[0,0,0,1] : Vector2i(1,3),
																	[0,1,1,0] : Vector2i(2,3),
																	[1,0,0,0] : Vector2i(3,3),}

func _ready():
	var noise_tex := NoiseTexture2D.new()
	noise_tex.seamless = true
	var noise := FastNoiseLite.new()
	noise.fractal_lacunarity = 2.81
	noise.fractal_gain = 0.605
	noise.fractal_weighted_strength = 0.17
	noise.seed = randi()
	noise_tex.noise = noise
	
	$GrassLayer.material.set_shader_parameter("noise_texture1", noise_tex)
	
	var world_tiles_data: Array[Array]
	for i: int in len(visual_layers):
		world_tiles_data.append([Vector2i(i,0), visual_layers[i]])
	
	for world_tile in world_tiles_data:
		var world_cells := self.get_used_cells_by_id(0, world_tile[0], 0)
		if not world_cells.is_empty():
			for cell_coord in world_cells:
				place_visual_tile(cell_coord, world_tile[0], world_tile[1])
	
	
	#self.clear()

func place_visual_tile(cell_coords: Vector2i, world_tile_atlas_coords: Vector2i, visual_layer: TileMapLayer):
	for x: int in range(2):
		for y: int in range(2):
			var corners: Array = get_tile_corners(cell_coords + Vector2i(x,y), world_tile_atlas_coords)
			var atlas_coords: Vector2i = corners_to_tile_source.get(corners)
			visual_layer.set_cell(cell_coords + Vector2i(x,y), 0, atlas_coords, 0)

func get_tile_corners(coords: Vector2i, world_tile_atlas_coords):
	var corners := [0,0,0,0]
	var i := 0
	for x: int in range(2):
		for y: int in range(2):
			var neighbor = self.get_cell_atlas_coords(coords - Vector2i(1,1) + Vector2i(x,y))
			if (neighbor == world_tile_atlas_coords) or (neighbor == world_tile_atlas_coords + Vector2i(1,0)):
				corners[i] = 1
			else:
				corners[i] = 0
			i += 1
	return(corners)
