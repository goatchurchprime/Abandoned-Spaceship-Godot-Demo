extends SceneTree


var _failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await _validate_scene("res://MainSolo.tscn", false)
	await _validate_scene("res://MainNetworking.tscn", true)
	if not _failed:
		print("Abandoned Spaceship solo and networking compositions passed")
	quit(1 if _failed else 0)


func _validate_scene(path: String, expect_networking: bool) -> void:
	var packed := load(path) as PackedScene
	_assert(packed != null, "%s loads" % path)
	if packed == null:
		return
	var main := packed.instantiate()
	root.add_child(main)
	for unused_frame in 3:
		await process_frame
	_assert(main.has_node("XRSystem/XROrigin3D"), "%s mounts the XR origin" % path)
	var avatars := main.get_node_or_null("PlayerAvatars")
	_assert(avatars != null, "%s mounts the shared avatar container" % path)
	if avatars != null:
		_assert(avatars.get_child_count() == 1, "%s mounts one local avatar" % path)
		if avatars.get_child_count() == 1:
			var avatar := avatars.get_child(0)
			_assert(avatar.has_method("PF_processlocalavatarposition"),
				"%s local avatar implements the player-frame contract" % path)
	_assert(main.has_node("WorldFrame/Hangar"), "%s mounts the Abandoned Spaceship world" % path)
	_assert(main.has_node("XRMultiplayerSystem") == expect_networking,
		"%s networking composition matches its role" % path)
	var simulator := main.get_node("XRSystem/XROrigin3D/XRSimulator")
	_assert(simulator.get("enabled"), "%s falls back to XRSimulator without a headset" % path)
	main.queue_free()
	for unused_frame in 3:
		await process_frame


func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	push_error(message)
	_failed = true
