extends Node2D

const FISH_SCRIPT := preload("res://scenes/fish.gd")

@export var fish_count: int = 5
@export var fish_scale: Vector2 = Vector2(1.3, 1.3)
@export var fish_rotation_degrees: float = 48.0
@export var fish_folders: PackedStringArray = PackedStringArray([
	"res://assets/Freshwater Fish",
	"res://assets/Saltwater Fish",
])
@export var padding: Vector2 = Vector2(14.0, 12.0)


func _ready() -> void:
	spawn_random_fish()


func spawn_random_fish() -> void:
	for child in get_children():
		child.queue_free()

	var texture_paths := _collect_fish_textures()
	if texture_paths.is_empty():
		push_warning("FishSpawner: Tidak ada gambar ikan ditemukan di folder fish_folders.")
		return

	texture_paths.shuffle()

	var area_size := Vector2(170.0, 90.0)
	if get_parent() is Control:
		area_size = (get_parent() as Control).size

	# Kompensasi scale parent (Aquarium = 1.7) supaya ukuran ikan di layar tepat sesuai fish_scale (1.3)
	var parent_scale := get_global_transform().get_scale()
	var effective_scale := Vector2(
		fish_scale.x / maxf(absf(parent_scale.x), 0.001),
		fish_scale.y / maxf(absf(parent_scale.y), 0.001)
	)

	var bounds := Rect2(
		padding,
		Vector2(
			maxf(10.0, area_size.x - padding.x * 2.0),
			maxf(10.0, area_size.y - padding.y * 2.0)
		)
	)

	var count := mini(fish_count, texture_paths.size())
	for i in range(count):
		var tex := load(texture_paths[i]) as Texture2D
		if tex == null:
			continue

		var fish := Node2D.new()
		fish.set_script(FISH_SCRIPT)
		fish.name = "Fish_%d" % (i + 1)
		add_child(fish)
		fish.setup(tex, bounds, effective_scale, fish_rotation_degrees)


func _collect_fish_textures() -> Array[String]:
	var paths: Array[String] = []
	for folder in fish_folders:
		var dir := DirAccess.open(folder)
		if dir == null:
			continue
		dir.list_dir_begin()
		var file_name := dir.get_next()
		while file_name != "":
			if not dir.current_is_dir():
				var clean_name := file_name.trim_suffix(".remap")
				if clean_name.ends_with(".png"):
					var full_path := folder.path_join(clean_name)
					if not paths.has(full_path):
						paths.append(full_path)
			file_name = dir.get_next()
		dir.list_dir_end()
	return paths
