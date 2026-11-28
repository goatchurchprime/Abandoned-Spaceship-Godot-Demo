extends SceneTree


const LIGHTMAP_PATH := "res://Scenes/Hangar.lmbake"
const HANGAR_PREFIX := "../SpaceCraftHangar/"


func _initialize() -> void:
	var data := load(LIGHTMAP_PATH) as LightmapGIData
	if data == null:
		push_error("Unable to load %s" % LIGHTMAP_PATH)
		quit(1)
		return
	var users: Array = data.call("_get_user_data")
	var migrated := 0
	for index in range(0, users.size(), 4):
		var old_path := String(users[index])
		if not old_path.begins_with(HANGAR_PREFIX):
			continue
		var node_name := old_path.get_file()
		var duplicate_suffix := node_name.right(3)
		if not duplicate_suffix.is_valid_int() or node_name.ends_with("_" + duplicate_suffix):
			continue
		var new_name := node_name.left(-3) + "_" + duplicate_suffix
		users[index] = NodePath(old_path.get_base_dir().path_join(new_name))
		migrated += 1
	if migrated == 0:
		print("Baked lightmap paths are already current")
		quit()
		return
	data.call("_set_user_data", users)
	var error := ResourceSaver.save(data, LIGHTMAP_PATH)
	if error != OK:
		push_error("Unable to save %s: %s" % [LIGHTMAP_PATH, error_string(error)])
		quit(1)
		return
	print("Migrated %d baked lightmap paths" % migrated)
	quit()
