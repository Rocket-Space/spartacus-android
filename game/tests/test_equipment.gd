extends SceneTree

func _initialize() -> void:
	var model_path := "res://recursos/modelos/reconstruidos/weapon_wood_gladius.glb"
	assert(ResourceLoader.exists(model_path), "Wood Gladius GLB missing")
	var packed := load(model_path) as PackedScene
	assert(packed != null, "Wood Gladius GLB did not import as PackedScene")
	var model := packed.instantiate()
	assert(model is Node3D, "Imported weapon root is not Node3D")
	root.add_child(model)
	print("EQUIPMENT_SMOKE_TEST_OK: Blender GLB imported and instantiated")
	quit(0)
