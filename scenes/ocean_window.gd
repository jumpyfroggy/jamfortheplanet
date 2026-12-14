extends Control

@export var stage_textures: Array[Texture2D] = [
	preload("res://Equipments/stage1.png"),
	preload("res://Equipments/stage2.png"),
	preload("res://Equipments/stage3.png"),
	preload("res://Equipments/stage4.png"),
]

@export_range(0.0, 1.0, 0.01) var pollution: float = 0.0:
	set(value):
		pollution = clampf(value, 0.0, 1.0)
		_apply_pollution()

@export var clean_sky_color: Color = Color(0.68, 0.88, 0.96, 1.0)
@export var polluted_sky_color: Color = Color(0.38, 0.36, 0.30, 1.0)

@onready var _sky_bg: ColorRect = $SkyBg
@onready var _ocean_rect: TextureRect = $OceanRect


func _ready() -> void:
	_apply_pollution()


func set_pollution(value: float) -> void:
	pollution = value


func _apply_pollution() -> void:
	if not is_node_ready():
		return

	if _sky_bg:
		_sky_bg.color = clean_sky_color.lerp(polluted_sky_color, pollution)

	if _ocean_rect == null or stage_textures.is_empty():
		return

	var max_idx := stage_textures.size() - 1
	var scaled := pollution * float(max_idx)
	var idx := clampi(int(floor(scaled)), 0, max_idx)
	var next_idx := mini(idx + 1, max_idx)
	var blend_val := scaled - float(idx)

	_ocean_rect.texture = stage_textures[idx]
	if _ocean_rect.material is ShaderMaterial:
		var mat := _ocean_rect.material as ShaderMaterial
		mat.set_shader_parameter("next_texture", stage_textures[next_idx])
		mat.set_shader_parameter("blend", blend_val)
