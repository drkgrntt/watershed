class_name MineLamp
extends Node2D
## An old lamp on a post. Lit, it lights a wide patch of the room for good,
## which marks the way on and gives a believable reason for the light.
## Touch it with the lit lantern to light it (`touch_to_light`), or leave
## that off and let the room light it with light() when something happens
## (a vent opens, a wall breaks). Either way it only reports `lit_up`.
## Lamps are the strong light of the mine: far and bright. Bad air at the
## lamp makes it burn smaller and lower, but never puts it out.

signal lit_up

@export var starts_lit: bool = false
## Whether the player can light it by hand. Off means only the room can.
@export var touch_to_light: bool = true
@export var light_energy: float = 1.3
## Size of the pool of light; the lantern is 0.9. A lamp fills most of a screen.
@export var light_scale: float = 2.8
@export var light_color: Color = Color(1.0, 0.8, 0.5)
@export var fade_time: float = 0.4
@export_group("Bad air")
## Fractions of normal size and brightness when the lamp sits in thin or
## dead air.
@export_range(0.1, 1.0) var thin_scale: float = 0.75
@export_range(0.1, 1.0) var thin_energy: float = 0.85
@export_range(0.1, 1.0) var dead_scale: float = 0.5
@export_range(0.1, 1.0) var dead_energy: float = 0.55

var is_lit: bool = false

# Multiplier from the air, eased so a vent opening swells the light.
var _air_factor: float = 1.0
var _air_energy: float = 1.0
var _fade: float = 0.0  # 0 unlit, 1 lit; tweened

var _light: PointLight2D = PointLight2D.new()
var _interactable: Interactable
# Brightness of the flame sprite, 0 to 1, tweened with the light.
var _glow: float = 0.0:
	set(value):
		_glow = value
		queue_redraw()


func _ready() -> void:
	_light.color = light_color
	_light.texture = _make_texture()
	_light.texture_scale = light_scale
	_light.energy = 0.0
	add_child(_light)
	if touch_to_light:
		_add_interactable()
	if starts_lit:
		_set_lit(false)


func _process(delta: float) -> void:
	if not is_lit:
		return
	var scale_goal: float = 1.0
	var energy_goal: float = 1.0
	match AirZone.level_at(get_tree(), global_position):
		AirZone.Level.THIN:
			scale_goal = thin_scale
			energy_goal = thin_energy
		AirZone.Level.DEAD:
			scale_goal = dead_scale
			energy_goal = dead_energy
	_air_factor = lerpf(_air_factor, scale_goal, 4.0 * delta)
	_air_energy = lerpf(_air_energy, energy_goal, 4.0 * delta)
	_light.texture_scale = light_scale * _air_factor
	_light.energy = light_energy * _air_energy * _fade


## Lights the lamp. Safe to call again.
func light() -> void:
	if is_lit:
		return
	_set_lit(true)
	lit_up.emit()


func _set_lit(animate: bool) -> void:
	is_lit = true
	if _interactable != null:
		# Deferred: areas can't change while physics is mid-step.
		_interactable.set_deferred("monitorable", false)
	if animate:
		var tween: Tween = create_tween().set_parallel(true)
		tween.tween_property(self, "_fade", 1.0, fade_time)
		tween.tween_property(self, "_glow", 1.0, fade_time)
	else:
		_fade = 1.0
		_glow = 1.0


func _add_interactable() -> void:
	_interactable = Interactable.new()
	_interactable.collision_layer = 2
	_interactable.collision_mask = 0
	_interactable.prompt_offset = Vector2(0.0, -22.0)
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(26, 26)
	shape.shape = rect
	_interactable.add_child(shape)
	add_child(_interactable)
	_interactable.interacted.connect(_on_interacted)


func _on_interacted() -> void:
	var player: Player = get_tree().get_first_node_in_group("player") as Player
	if player != null and player.has_lit_lantern():
		light()


func _make_texture() -> GradientTexture2D:
	var gradient: Gradient = Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	var texture: GradientTexture2D = GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 256
	texture.height = 256
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


# Stand-in art: a post with a cup, and a flame once lit.
func _draw() -> void:
	draw_rect(Rect2(-1.5, -12.0, 3.0, 14.0), Color(0.3, 0.24, 0.2))
	draw_rect(Rect2(-4.0, -14.0, 8.0, 4.0), Color(0.36, 0.3, 0.26))
	if _glow > 0.0:
		draw_rect(Rect2(-2.5, -19.0, 5.0, 5.0), Color(1.0, 0.85, 0.4, _glow))
