extends SceneTree


var _failed := false


func _initialize() -> void:
	var packed := load("res://World/WorldFrame.tscn") as PackedScene
	_assert(packed != null, "WorldFrame.tscn loads")
	if packed == null:
		quit(1)
		return
	var world := packed.instantiate()
	root.add_child(world)
	var lightmap := world.get_node("Hangar/LightmapGI") as LightmapGI
	var data := lightmap.light_data
	_assert(data != null, "baked lightmap data loads")
	_assert(data.get_user_count() == 267, "all 267 baked lightmap users remain")
	var missing_paths: Array[NodePath] = []
	for index in data.get_user_count():
		var user_path := data.get_user_path(index)
		if lightmap.get_node_or_null(user_path) == null:
			missing_paths.append(user_path)
	_assert(missing_paths.is_empty(), "all baked lightmap paths resolve: %s" % [missing_paths])
	var environment_node := world.get_node("Hangar/WorldEnvironment") as WorldEnvironment
	var environment := environment_node.environment
	_assert(not environment.ssao_enabled, "XR environment disables SSAO")
	_assert(not environment.ssil_enabled, "XR environment disables SSIL")
	_assert(not environment.glow_enabled, "XR environment disables glow")
	_assert(not environment.volumetric_fog_enabled, "XR environment disables volumetric fog")
	var particles := world.get_node("Hangar/DustParticles") as GPUParticles3D
	_assert(particles.amount == 1200, "XR dust budget is 1,200 particles")
	var fill_light := world.get_node("Hangar/DirectionalLight3D") as DirectionalLight3D
	_assert(not fill_light.shadow_enabled, "XR avatar fill light disables shadows")
	var blockers := world.get_node("Hangar/Blockers") as Node3D
	_assert(not blockers.visible, "shadow-only ivy blockers are hidden")
	var camera := world.get_node("Hangar/FreeLookCamera") as Camera3D
	_assert(camera.process_mode == Node.PROCESS_MODE_DISABLED, "desktop camera processing is disabled")
	if not _failed:
		print("WorldFrame validation passed")
	world.queue_free()
	quit(1 if _failed else 0)


func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	push_error(message)
	_failed = true
