extends ColorRect

signal cleanliness_changed(ratio: float)
signal cleaned

@export var sponge_texture: Texture2D = preload("res://assets/sponge.png")
@export var sponge_scale: Vector2 = Vector2(0.1, 0.1)
@export var camera_path: NodePath = ^"../../../Camera2D"
@export var sponge_cursor_path: NodePath = ^"../../../SpongeCursor"
@export var only_clean_when_zoomed: bool = true
@export_range(0.5, 1.0, 0.01) var clean_threshold: float = 0.95

var mask: Image
var mask_texture: ImageTexture
var eraser_image: Image
var cleanliness: float = 0.0

var _camera: Node
var _sponge_cursor: Sprite2D
var _is_cleaned: bool = false
var _was_scrubbing: bool = false
var _last_local_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	_camera = get_node_or_null(camera_path)
	_sponge_cursor = get_node_or_null(sponge_cursor_path) as Sprite2D

	if _sponge_cursor:
		_sponge_cursor.texture = sponge_texture
		_sponge_cursor.scale = sponge_scale
		_sponge_cursor.visible = not only_clean_when_zoomed

	if _camera and _camera.has_signal("zoom_changed"):
		_camera.zoom_changed.connect(_on_camera_zoom_changed)

	_init_mask()
	_init_eraser()


func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _init_mask() -> void:
	var w := maxi(1, int(round(size.x)))
	var h := maxi(1, int(round(size.y)))
	mask = Image.create(w, h, false, Image.FORMAT_RGBA8)
	mask.fill(Color(1.0, 1.0, 1.0, 1.0))
	mask_texture = ImageTexture.create_from_image(mask)
	if material is ShaderMaterial:
		(material as ShaderMaterial).set_shader_parameter("mask", mask_texture)


func _init_eraser() -> void:
	if sponge_texture == null:
		return

	var img := sponge_texture.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)

	var parent_scale: Vector2 = get_global_transform().get_scale()
	var target_w := maxi(1, roundi(img.get_width() * sponge_scale.x / maxf(absf(parent_scale.x), 0.001)))
	var target_h := maxi(1, roundi(img.get_height() * sponge_scale.y / maxf(absf(parent_scale.y), 0.001)))
	img.resize(target_w, target_h, Image.INTERPOLATE_NEAREST)

	# Ubah siluet sponge menjadi hitam agar blend_rect menghapus channel R pada mask
	for y in range(target_h):
		for x in range(target_w):
			var px := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(0.0, 0.0, 0.0, px.a))

	eraser_image = img


func _can_clean() -> bool:
	if not only_clean_when_zoomed:
		return true
	return _camera != null and _camera.get("is_zoomed") == true


func _on_camera_zoom_changed(zoomed: bool) -> void:
	if _sponge_cursor:
		_sponge_cursor.visible = zoomed or not only_clean_when_zoomed
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN if zoomed else Input.MOUSE_MODE_VISIBLE)
	if not zoomed:
		_was_scrubbing = false


func _process(_delta: float) -> void:
	var active := _can_clean()

	if _sponge_cursor:
		_sponge_cursor.visible = active
		if active:
			_sponge_cursor.global_position = get_global_mouse_position()

	if not active or eraser_image == null:
		_was_scrubbing = false
		return

	var scrubbing := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if scrubbing:
		var local_pos := get_local_mouse_position()
		var dirty := false

		if _was_scrubbing:
			dirty = _erase_line(_last_local_pos, local_pos)
		else:
			dirty = _erase_at(local_pos)

		if dirty:
			mask_texture.update(mask)

		if _sponge_cursor:
			_sponge_cursor.rotation = sin(Time.get_ticks_msec() * 0.025) * 0.14

		_last_local_pos = local_pos
		_was_scrubbing = true
	else:
		if _was_scrubbing:
			_was_scrubbing = false
			if _sponge_cursor:
				_sponge_cursor.rotation = 0.0
			_update_cleanliness()


func _erase_line(from_pos: Vector2, to_pos: Vector2) -> bool:
	var dist := from_pos.distance_to(to_pos)
	var step := maxf(1.0, minf(eraser_image.get_width(), eraser_image.get_height()) * 0.25)
	var steps := maxi(1, ceili(dist / step))
	var changed := false
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		if _erase_at(from_pos.lerp(to_pos, t)):
			changed = true
	return changed


func _erase_at(local_pos: Vector2) -> bool:
	var eraser_size := eraser_image.get_size()
	var bounds := Rect2(Vector2.ZERO, size).grow(maxf(eraser_size.x, eraser_size.y))
	if not bounds.has_point(local_pos):
		return false

	var dst := Vector2i(
		roundi(local_pos.x - eraser_size.x * 0.5),
		roundi(local_pos.y - eraser_size.y * 0.5)
	)
	mask.blend_rect(eraser_image, Rect2i(Vector2i.ZERO, eraser_size), dst)
	return true


func _update_cleanliness() -> void:
	var total := mask.get_width() * mask.get_height()
	if total <= 0:
		return

	var clean_pixels := 0
	for y in range(mask.get_height()):
		for x in range(mask.get_width()):
			if mask.get_pixel(x, y).r < 0.2:
				clean_pixels += 1

	cleanliness = float(clean_pixels) / float(total)
	cleanliness_changed.emit(cleanliness)

	if not _is_cleaned and cleanliness >= clean_threshold:
		_is_cleaned = true
		cleaned.emit()


func reset_dirt() -> void:
	_is_cleaned = false
	cleanliness = 0.0
	mask.fill(Color(1.0, 1.0, 1.0, 1.0))
	mask_texture.update(mask)
	cleanliness_changed.emit(0.0)
