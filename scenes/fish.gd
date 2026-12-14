extends Node2D

const FISH_SWIM_SHADER := preload("res://scenes/fish_swim.gdshader")

var swim_bounds: Rect2 = Rect2(16.0, 14.0, 138.0, 62.0)
var base_speed: float = 24.0
var facing_right: bool = true

var _sprite: Sprite2D
var _shader_mat: ShaderMaterial
var _target: Vector2
var _velocity: Vector2 = Vector2.ZERO
var _pause_timer: float = 0.0
var _time: float = 0.0
var _swim_phase: float = 0.0
var _bob_speed: float = 3.0
var _bob_amount: float = 1.2


func setup(tex: Texture2D, bounds: Rect2, fish_scale: Vector2, base_rotation_deg: float) -> void:
	swim_bounds = bounds
	base_speed = randf_range(16.0, 32.0)
	_time = randf_range(0.0, TAU)
	_swim_phase = randf_range(0.0, TAU)
	_bob_speed = randf_range(2.2, 3.8)

	_shader_mat = ShaderMaterial.new()
	_shader_mat.shader = FISH_SWIM_SHADER
	_shader_mat.set_shader_parameter("sprite_rotation_deg", base_rotation_deg)
	_shader_mat.set_shader_parameter("swim_phase", _swim_phase)
	_shader_mat.set_shader_parameter("wave_frequency", randf_range(9.0, 12.5))
	_shader_mat.set_shader_parameter("wave_amplitude", 0.06)

	_sprite = Sprite2D.new()
	_sprite.texture = tex
	_sprite.rotation_degrees = base_rotation_deg
	_sprite.scale = fish_scale
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.material = _shader_mat
	add_child(_sprite)

	position = _random_point_in_bounds()
	facing_right = randf() > 0.5
	scale.x = 1.0 if facing_right else -1.0
	_pick_new_target()


func _process(delta: float) -> void:
	_time += delta

	if _pause_timer > 0.0:
		_pause_timer -= delta
		_velocity = _velocity.lerp(Vector2.ZERO, clampf(delta * 4.0, 0.0, 1.0))
		position += _velocity * delta
		if _pause_timer <= 0.0:
			_pick_new_target()
	else:
		var to_target := _target - position
		var dist := to_target.length()

		if dist < 4.0:
			_pause_timer = randf_range(0.3, 1.6)
		else:
			var desired_vel := to_target.normalized() * base_speed
			_velocity = _velocity.lerp(desired_vel, clampf(delta * 3.0, 0.0, 1.0))
			position += _velocity * delta

			if absf(_velocity.x) > 2.0:
				facing_right = _velocity.x > 0.0
				scale.x = 1.0 if facing_right else -1.0

	# Clamp agar ikan selalu di dalam area akuarium
	position.x = clampf(position.x, swim_bounds.position.x, swim_bounds.end.x)
	position.y = clampf(position.y, swim_bounds.position.y, swim_bounds.end.y)

	# Gerakan naik-turun halus & kecepatan swiggle mengikuti kecepatan renang
	if _sprite:
		_sprite.position.y = sin(_time * _bob_speed) * _bob_amount
		var speed_factor := clampf(_velocity.length() / maxf(base_speed, 1.0), 0.0, 1.0)
		_swim_phase += delta * lerpf(4.5, 13.0, speed_factor)
		if _shader_mat:
			_shader_mat.set_shader_parameter("swim_phase", _swim_phase)
			_shader_mat.set_shader_parameter("wave_amplitude", lerpf(0.035, 0.07, speed_factor))


func _pick_new_target() -> void:
	_target = _random_point_in_bounds()
	# Pastikan target cukup jauh biar berenangnya natural
	if position.distance_to(_target) < 25.0:
		_target = _random_point_in_bounds()


func _random_point_in_bounds() -> Vector2:
	return Vector2(
		randf_range(swim_bounds.position.x, swim_bounds.end.x),
		randf_range(swim_bounds.position.y, swim_bounds.end.y)
	)
