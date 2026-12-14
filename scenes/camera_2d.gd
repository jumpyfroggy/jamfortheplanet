extends Camera2D

signal zoom_changed(zoomed: bool)

@export var aquarium_zoom: Vector2 = Vector2(3.0, 3.0)
@export var aquarium_position: Vector2 = Vector2(-34.0, 274.0)
@export var zoom_duration: float = 0.5

var is_zoomed: bool = false

var _default_zoom: Vector2
var _default_position: Vector2
var _tween: Tween


func _ready() -> void:
	_default_zoom = zoom
	_default_position = position


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_P:
		_toggle_aquarium_zoom()


func _toggle_aquarium_zoom() -> void:
	is_zoomed = not is_zoomed
	zoom_changed.emit(is_zoomed)
	var target_zoom: Vector2 = aquarium_zoom if is_zoomed else _default_zoom
	var target_position: Vector2 = aquarium_position if is_zoomed else _default_position

	if _tween and _tween.is_running():
		_tween.kill()

	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "zoom", target_zoom, zoom_duration)
	_tween.tween_property(self, "position", target_position, zoom_duration)
