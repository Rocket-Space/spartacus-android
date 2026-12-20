extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://game/scenes/main.tscn") as PackedScene
	assert(packed != null, "Main scene could not be loaded")
	var app := packed.instantiate()
	root.add_child(app)
	await process_frame
	app.call("_show_tab", "arsenal")
	await process_frame
	var preview: Node3D = app.get("preview_model")
	assert(preview != null, "Blender GLB weapon preview did not instantiate")
	assert(ResourceLoader.exists("res://recursos/modelos/reconstruidos/weapon_wood_gladius.glb"), "Wood Gladius GLB missing")
	print("EQUIPMENT_SMOKE_TEST_OK: weapon catalogue and GLB preview loaded")
	app.queue_free()
	quit(0)
