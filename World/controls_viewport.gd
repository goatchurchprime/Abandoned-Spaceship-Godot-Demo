extends SubViewport

const STATS_UPDATE_SECONDS := 0.25

@onready var fps_value: Label = %FPSValue
@onready var frame_time_value: Label = %FrameTimeValue
@onready var preset_option: OptionButton = %PresetOption
@onready var ambient_detail_toggle: CheckButton = %AmbientDetailToggle
@onready var glow_toggle: CheckButton = %GlowToggle
@onready var volumetric_fog_toggle: CheckButton = %VolumetricFogToggle
@onready var dynamic_shadows_toggle: CheckButton = %DynamicShadowsToggle
@onready var dust_toggle: CheckButton = %DustToggle
@onready var render_state_value: Label = %RenderStateValue

var _stats_elapsed := 0.0
var _environment: Environment
var _dust: GPUParticles3D
var _blockers: Node3D
var _lights: Array[Light3D] = []
var _light_shadow_defaults: Dictionary = {}
var _probes: Array[ReflectionProbe] = []


func _ready() -> void:
	_bind_world()
	preset_option.add_item("Beauty")
	preset_option.add_item("Balanced")
	preset_option.add_item("Performance")
	preset_option.select(0)
	preset_option.item_selected.connect(_on_preset_selected)
	ambient_detail_toggle.toggled.connect(_on_ambient_detail_toggled)
	glow_toggle.toggled.connect(_on_glow_toggled)
	volumetric_fog_toggle.toggled.connect(_on_volumetric_fog_toggled)
	dynamic_shadows_toggle.toggled.connect(_on_dynamic_shadows_toggled)
	dust_toggle.toggled.connect(_on_dust_toggled)
	_sync_controls_from_world()
	_update_stats()


func _process(delta: float) -> void:
	_stats_elapsed += delta
	if _stats_elapsed >= STATS_UPDATE_SECONDS:
		_stats_elapsed = 0.0
		_update_stats()


func _bind_world() -> void:
	var world := get_parent()
	var hangar := world.get_node("Hangar")
	_environment = (hangar.get_node("WorldEnvironment") as WorldEnvironment).environment
	_dust = hangar.get_node("DustParticles") as GPUParticles3D
	_blockers = hangar.get_node("Blockers") as Node3D
	for node in hangar.find_children("*", "Light3D", true, false):
		var light := node as Light3D
		_lights.append(light)
		_light_shadow_defaults[light] = light.shadow_enabled
	for node in hangar.get_node("WorldEnvironment").get_children():
		if node is ReflectionProbe:
			_probes.append(node as ReflectionProbe)


func _sync_controls_from_world() -> void:
	ambient_detail_toggle.set_pressed_no_signal(_environment.ssao_enabled and _environment.ssil_enabled)
	glow_toggle.set_pressed_no_signal(_environment.glow_enabled)
	volumetric_fog_toggle.set_pressed_no_signal(_environment.volumetric_fog_enabled)
	dynamic_shadows_toggle.set_pressed_no_signal(_has_authored_shadows())
	dust_toggle.set_pressed_no_signal(_dust.emitting)


func _on_preset_selected(index: int) -> void:
	match index:
		0:
			_apply_rendering(1.0, Viewport.MSAA_4X, true, true, true, true, true)
		1:
			_apply_rendering(0.85, Viewport.MSAA_2X, true, true, false, true, false)
		2:
			_apply_rendering(0.70, Viewport.MSAA_DISABLED, false, false, false, false, false)


func _apply_rendering(
	render_scale: float,
	msaa: Viewport.MSAA,
	ambient_detail: bool,
	glow: bool,
	volumetric_fog: bool,
	dynamic_shadows: bool,
	dust: bool,
) -> void:
	var world_viewport := get_tree().root
	world_viewport.scaling_3d_scale = render_scale
	world_viewport.msaa_3d = msaa
	ambient_detail_toggle.set_pressed_no_signal(ambient_detail)
	glow_toggle.set_pressed_no_signal(glow)
	volumetric_fog_toggle.set_pressed_no_signal(volumetric_fog)
	dynamic_shadows_toggle.set_pressed_no_signal(dynamic_shadows)
	dust_toggle.set_pressed_no_signal(dust)
	_on_ambient_detail_toggled(ambient_detail)
	_on_glow_toggled(glow)
	_on_volumetric_fog_toggled(volumetric_fog)
	_on_dynamic_shadows_toggled(dynamic_shadows)
	_on_dust_toggled(dust)
	_update_stats()


func _on_ambient_detail_toggled(enabled: bool) -> void:
	_environment.ssao_enabled = enabled
	_environment.ssil_enabled = enabled


func _on_glow_toggled(enabled: bool) -> void:
	_environment.glow_enabled = enabled


func _on_volumetric_fog_toggled(enabled: bool) -> void:
	_environment.volumetric_fog_enabled = enabled


func _on_dynamic_shadows_toggled(enabled: bool) -> void:
	for light in _lights:
		light.shadow_enabled = enabled and bool(_light_shadow_defaults[light])
	_blockers.visible = enabled
	for probe in _probes:
		probe.enable_shadows = enabled
	_refresh_reflection_probes()


func _on_dust_toggled(enabled: bool) -> void:
	_dust.emitting = enabled


func _has_authored_shadows() -> bool:
	for light in _lights:
		if bool(_light_shadow_defaults[light]) and not light.shadow_enabled:
			return false
	return _blockers.visible


func _refresh_reflection_probes() -> void:
	for probe in _probes:
		probe.update_mode = ReflectionProbe.UPDATE_ALWAYS
	_finish_reflection_probe_refresh.call_deferred()


func _finish_reflection_probe_refresh() -> void:
	await RenderingServer.frame_post_draw
	for probe in _probes:
		probe.update_mode = ReflectionProbe.UPDATE_ONCE


func _update_stats() -> void:
	var fps := Engine.get_frames_per_second()
	fps_value.text = "%d" % fps
	frame_time_value.text = "%.1f ms" % (1000.0 / maxf(float(fps), 1.0))
	var world_viewport := get_tree().root
	render_state_value.text = "%d%% render scale, %s" % [
		roundi(world_viewport.scaling_3d_scale * 100.0),
		_msaa_name(world_viewport.msaa_3d),
	]


func _msaa_name(msaa: Viewport.MSAA) -> String:
	match msaa:
		Viewport.MSAA_2X:
			return "2x MSAA"
		Viewport.MSAA_4X:
			return "4x MSAA"
		Viewport.MSAA_8X:
			return "8x MSAA"
		_:
			return "MSAA off"
