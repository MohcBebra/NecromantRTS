extends MultiMeshInstance2D

func _ready() -> void:
	for i: int in range(multimesh.instance_count):
		var random_pos := Vector2(randf_range(0., 300.), randf_range(0., 300.))
		var tform := Transform2D(0., random_pos)
		multimesh.set_instance_transform_2d(i, tform)
