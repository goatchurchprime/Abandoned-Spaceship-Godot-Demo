extends SceneTree


var _failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://World/WorldFrame.tscn") as PackedScene
	_assert(packed != null, "WorldFrame.tscn loads")
	if packed == null:
		quit(1)
		return
	var world := packed.instantiate()
	root.add_child(world)
	await process_frame
	var outside := world.get_node_or_null("Outside")
	_assert(outside != null, "WorldFrame contains the authored forest and exterior")
	if outside:
		_assert(outside.get_node_or_null("Ground") != null, "exterior contains its near ground")
		_assert(outside.get_node_or_null("DistantGround") != null, "exterior contains its distant ground")
		_assert(outside.get_node_or_null("Trees") != null, "exterior contains its forest")
		_assert(outside.get_node_or_null("Ferns") != null, "exterior contains its ground vegetation")
	var lightmap := world.get_node("LightmapGI") as LightmapGI
	_assert(lightmap.max_texture_size == 4096, "final lightmap bake uses 4096-pixel atlas pages")
	_assert(lightmap.quality == LightmapGI.BAKE_QUALITY_ULTRA, "combined lightmap uses the final Ultra profile")
	_assert(lightmap.bounces == 3, "final bake uses three indirect bounces")
	_assert(is_equal_approx(lightmap.texel_scale, 1.0), "final bake uses full texel density")
	_assert(lightmap.directional and lightmap.use_denoiser, "final bake stores directional denoised lighting")
	_assert(lightmap.supersampling and is_equal_approx(lightmap.supersampling_factor, 2.0), "final bake uses 2x supersampling")
	_assert(lightmap.generate_probes_subdiv == LightmapGI.GENERATE_PROBES_SUBDIV_16, "final bake generates detailed avatar light probes")
	_assert(not lightmap.interior, "combined lightmap includes sky illumination")
	_assert(world.get_node_or_null("Hangar/LightmapGI") == null, "hangar has no overlapping regional lightmap")
	_assert(world.get_node_or_null("Outside/LightmapGI") == null, "outside has no overlapping regional lightmap")
	var data := lightmap.light_data
	_assert(data != null, "combined lightmap data loads")
	if data != null:
		var hangar_users := 0
		var outside_users := 0
		var missing_paths: Array[NodePath] = []
		for index in data.get_user_count():
			var user_path := data.get_user_path(index)
			var user_path_text := str(user_path)
			if user_path_text.contains("Hangar/"):
				hangar_users += 1
			elif user_path_text.contains("Outside/"):
				outside_users += 1
			if lightmap.get_node_or_null(user_path) == null:
				missing_paths.append(user_path)
		_assert(data.get_user_count() == 669, "combined bake contains all 669 static mesh users")
		_assert(hangar_users == 267 and outside_users == 402, "combined bake covers Hangar and Outside")
		_assert(missing_paths.is_empty(), "all combined lightmap paths resolve: %s" % [missing_paths])
	var environment_node := world.get_node("WorldEnvironment") as WorldEnvironment
	var environment := environment_node.environment
	_assert(environment.ssao_enabled, "beauty environment enables SSAO")
	_assert(environment.ssil_enabled, "beauty environment enables SSIL")
	_assert(environment.glow_enabled, "beauty environment enables glow")
	_assert(environment.volumetric_fog_enabled, "beauty environment enables volumetric fog")
	_assert(ProjectSettings.get_setting("rendering/anti_aliasing/quality/use_taa"), "desktop beauty enables TAA")
	_assert(ProjectSettings.has_setting("rendering/anti_aliasing/quality/use_taa.steam_frame"), "Steam Frame has a TAA override")
	_assert(not ProjectSettings.get_setting("rendering/anti_aliasing/quality/use_taa.steam_frame"), "Steam Frame disables TAA")
	var vegetation := load("res://Materials/Vegetation/Vegetation.tres") as BaseMaterial3D
	_assert(vegetation.alpha_antialiasing_mode == BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE, "foliage uses alpha-to-coverage")
	var particles := world.get_node("Hangar/DustParticles") as GPUParticles3D
	_assert(particles.amount == 10000, "beauty environment keeps all 10,000 dust particles")
	var fill_light := world.get_node("Sun") as DirectionalLight3D
	_assert(fill_light.light_bake_mode == Light3D.BAKE_STATIC, "the single world sun bakes direct and indirect lighting")
	_assert(world.find_children("*", "DirectionalLight3D", true, false).size() == 1, "WorldFrame contains exactly one sun")
	_assert(fill_light.shadow_enabled, "beauty environment enables the directional shadow")
	_assert(fill_light.directional_shadow_mode == DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS, "desktop light uses four shadow cascades")
	_assert(fill_light.directional_shadow_blend_splits, "desktop shadow cascades blend smoothly")
	_assert(is_equal_approx(fill_light.directional_shadow_max_distance, 60.0), "desktop shadow range preserves texel density")
	_assert(is_equal_approx(fill_light.light_volumetric_fog_energy, 8.0), "directional light restores moderated sunlight shafts")
	_assert(is_zero_approx(fill_light.light_angular_distance), "desktop light avoids variable-width PCSS penumbrae")
	_assert(is_equal_approx(fill_light.shadow_blur, 1.0), "desktop light avoids an oversized noisy filter kernel")
	_assert(ProjectSettings.get_setting("rendering/lights_and_shadows/soft_shadow_filter_quality") == 4, "desktop soft-shadow filtering is high quality")
	_assert(ProjectSettings.get_setting("rendering/reflections/reflection_probes/resolution") == 512, "beauty reflection probes render at 512 pixels")
	var probes := world.get_node("WorldEnvironment")
	for probe in probes.get_children():
		if probe is ReflectionProbe:
			_assert(probe.enable_shadows, "%s captures shadows" % probe.name)
	var lights := world.get_node("Hangar/Lights")
	_assert((lights.get_node("FloorLamp/OmniFloor") as OmniLight3D).shadow_enabled, "floor lamp has one shadow caster")
	_assert(not (lights.get_node("FloorLamp/OmniFloor2") as OmniLight3D).shadow_enabled, "floor lamp fill lights do not overlap shadows")
	_assert((lights.get_node("DoorLamp/OmniDoor3") as OmniLight3D).shadow_enabled, "door lamp has one shadow caster")
	_assert(is_zero_approx((lights.get_node("DoorLamp/OmniDoor3") as OmniLight3D).light_size), "door shadow caster avoids contact hardening")
	var sun_spot := lights.get_node("SunSpot") as SpotLight3D
	_assert(sun_spot.shadow_enabled, "sun spot shadow confines the high-energy authored sunlight")
	_assert(is_equal_approx(sun_spot.light_size, 2.0), "sun spot retains its authored soft source size")
	_assert(is_equal_approx(sun_spot.light_energy, 100.0), "sun spot uses its migrated runtime intensity")
	var blockers := world.get_node("Hangar/Blockers") as Node3D
	_assert(blockers.visible, "shadow-only ivy blockers are visible")
	var controls := world.get_node("ControlsViewport") as SubViewport
	_assert(controls.is_in_group(&"xr_hand_panels"), "world controls publish an XR hand panel")
	_assert((controls.get_node("Background/Margin/Rows/PresetOption") as OptionButton).item_count == 3, "world controls expose three quality presets")
	_assert(controls.get_node("Background/Margin/Rows/AmbientDetailToggle") != null, "world controls expose ambient detail")
	_assert(controls.get_node("Background/Margin/Rows/DynamicShadowsToggle") != null, "world controls expose dynamic shadows")
	_assert(controls.get_node("Background/Margin/Rows/Stats/FPSValue") != null, "world controls expose live FPS")
	controls.call("_on_preset_selected", 2)
	_assert(not environment.ssao_enabled and not environment.ssil_enabled, "performance preset disables ambient detail")
	_assert(not environment.glow_enabled and not environment.volumetric_fog_enabled, "performance preset disables expensive atmosphere")
	_assert(not fill_light.shadow_enabled and not blockers.visible, "performance preset disables dynamic shadows")
	_assert(not particles.emitting, "performance preset disables dust")
	_assert(is_equal_approx(root.scaling_3d_scale, 0.70), "performance preset renders at 70 percent")
	controls.call("_on_preset_selected", 0)
	_assert(environment.ssao_enabled and environment.ssil_enabled, "beauty preset restores ambient detail")
	_assert(environment.glow_enabled and environment.volumetric_fog_enabled, "beauty preset restores atmosphere")
	_assert(fill_light.shadow_enabled and blockers.visible, "beauty preset restores dynamic shadows")
	_assert(particles.emitting, "beauty preset restores dust")
	if not _failed:
		print("WorldFrame validation passed")
	world.queue_free()
	quit(1 if _failed else 0)


func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	push_error(message)
	_failed = true
