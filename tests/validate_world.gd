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
	_assert(ProjectSettings.get_setting("rendering/anti_aliasing/quality/use_taa"), "desktop beauty enables TAA")
	_assert(ProjectSettings.has_setting("rendering/anti_aliasing/quality/use_taa.steam_frame"), "Steam Frame has a TAA override")
	_assert(not ProjectSettings.get_setting("rendering/anti_aliasing/quality/use_taa.steam_frame"), "Steam Frame disables TAA")
	var vegetation := load("res://Materials/Vegetation/Vegetation.tres") as BaseMaterial3D
	_assert(vegetation.alpha_antialiasing_mode == BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE, "foliage uses alpha-to-coverage")
	var particles := world.get_node("Hangar/DustParticles") as GPUParticles3D
	_assert(particles.amount == 1200, "XR dust budget is 1,200 particles")
	var fill_light := world.get_node("Hangar/DirectionalLight3D") as DirectionalLight3D
	_assert(not fill_light.shadow_enabled, "XR avatar fill light disables shadows")
	_assert(fill_light.directional_shadow_mode == DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS, "desktop light uses four shadow cascades")
	_assert(fill_light.directional_shadow_blend_splits, "desktop shadow cascades blend smoothly")
	_assert(is_equal_approx(fill_light.directional_shadow_max_distance, 60.0), "desktop shadow range preserves texel density")
	_assert(is_zero_approx(fill_light.light_angular_distance), "desktop light avoids variable-width PCSS penumbrae")
	_assert(is_equal_approx(fill_light.shadow_blur, 1.0), "desktop light avoids an oversized noisy filter kernel")
	_assert(ProjectSettings.get_setting("rendering/lights_and_shadows/soft_shadow_filter_quality") == 4, "desktop soft-shadow filtering is high quality")
	var lights := world.get_node("Hangar/Lights")
	_assert((lights.get_node("FloorLamp/OmniFloor") as OmniLight3D).shadow_enabled, "floor lamp has one shadow caster")
	_assert(not (lights.get_node("FloorLamp/OmniFloor2") as OmniLight3D).shadow_enabled, "floor lamp fill lights do not overlap shadows")
	_assert((lights.get_node("DoorLamp/OmniDoor3") as OmniLight3D).shadow_enabled, "door lamp has one shadow caster")
	_assert(is_zero_approx((lights.get_node("DoorLamp/OmniDoor3") as OmniLight3D).light_size), "door shadow caster avoids contact hardening")
	_assert(not (lights.get_node("SunSpot") as SpotLight3D).shadow_enabled, "legacy sun spot does not duplicate directional shadows")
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
