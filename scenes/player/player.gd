class_name Player
extends CharacterBody2D
## Top-down player movement with acceleration and deceleration.
## Movement is the first thing the game is judged on, so these values
## are all exported for tuning while the game is running.

## Top speed in pixels per second.
@export var max_speed: float = 110.0
## How quickly the player reaches top speed (pixels/sec squared).
@export var acceleration: float = 900.0
## How quickly the player stops when no input is held (pixels/sec squared).
## Kept separate from acceleration so a snappy stop doesn't need a slow start.
@export var deceleration: float = 1100.0
## Fraction of top speed while using the staff (swinging or hooking).
## Committing to an action makes it matter; zero would feel like being
## rooted to the spot.
@export_range(0.0, 1.0) var strike_move_factor: float = 0.3
## Fraction of top speed while bracing. Higher than the strike because
## bracing exists to be carried through a gap, not stood still in.
@export_range(0.0, 1.0) var brace_move_factor: float = 0.5

# Cardinal only, like A Link to the Past: easy to read, and it makes
# the strike direction predictable.
var _facing: Vector2 = Vector2.DOWN

@onready var _interact_sensor: Area2D = $InteractSensor
@onready var _lantern: Lantern = $Lantern
@onready var _staff: Staff = $Staff
@onready var _hook: Hook = $Hook
@onready var _body: Sprite2D = $Body
@onready var _facing_marker: Polygon2D = $FacingMarker
@onready var _dust: CPUParticles2D = $DustPuffs

# Dust only appears above this speed, so a nudge or a stop doesn't puff.
const DUST_MIN_SPEED: float = 20.0
# Distance from the player's centre to the facing marker.
const MARKER_DISTANCE: float = 12.0
# How fast the walking hop cycles per pixel of speed. Pure feel.
const HOP_RATE: float = 0.2

# Advances only while moving, so the hop pauses mid-stride on stopping
# rather than snapping, and restarts from the same point.
var _hop_time: float = 0.0

# The staff's probe and brace, built in code so the player scene stays as is.
var _probe: Probe = Probe.new()
var _brace: Brace = Brace.new()
# Tells the lantern about bad air.
var _air_sense: AirSense = AirSense.new()
# Shows what the staff button would do special right now.
var _staff_prompt: StaffPrompt = StaffPrompt.new()

# Floats over whatever _try_interact would act on right now.
var _prompt: InteractPrompt = InteractPrompt.new()

# What the player is riding (an ore cart), if anything. While riding, the
# vehicle decides where the player is; the player just goes along.
var _mount: Node2D
var _walk_layer: int = 0
var _walk_mask: int = 0


func _ready() -> void:
	# The camera finds its target by group, so nothing has to be wired up.
	add_to_group("player")
	add_child(_prompt)
	add_child(_probe)
	add_child(_brace)
	add_child(_staff_prompt)
	_air_sense.lantern = _lantern
	add_child(_air_sense)


## Resting happens at beds (RestSpot). The rest key stays as a dev shortcut
## in debug builds only, so testing doesn't mean walking back to the inn.
func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event.is_action_pressed("rest"):
		GameClock.rest()
	elif event.is_action_pressed("tool"):
		# The lantern is the only tool so far. A selected-tool slot comes
		# with the sling.
		_lantern.toggle()
	elif event.is_action_pressed("staff"):
		_use_staff()
	elif event.is_action_released("staff"):
		_brace.release()
	elif event.is_action_pressed("interact") and _try_interact():
		# Stop the same press from also reaching the dialogue box.
		get_viewport().set_input_as_handled()


## Climbs onto `vehicle` and stays on it until dismount(). No collision
## while riding, so a cart can carry the player over a gap and the cart
## doesn't bump its own rider.
func mount(vehicle: Node2D) -> void:
	_mount = vehicle
	_walk_layer = collision_layer
	_walk_mask = collision_mask
	collision_layer = 0
	collision_mask = 0
	velocity = Vector2.ZERO


## Gets off at `spot` and walks again.
func dismount(spot: Vector2) -> void:
	_mount = null
	global_position = spot
	collision_layer = _walk_layer
	collision_mask = _walk_mask


## Whether the lantern is lit right now (a lamp asks before it catches).
func has_lit_lantern() -> bool:
	return _lantern.is_on


func is_riding() -> bool:
	return _mount != null


func _physics_process(delta: float) -> void:
	var direction: Vector2 = Input.get_vector(
		"move_left", "move_right", "move_up", "move_down"
	)
	var using_staff: bool = _is_using_staff()
	if _mount != null:
		# The vehicle moves the player, but facing still follows the keys, so
		# a rider can aim the staff at something beside the track.
		if not using_staff:
			_update_facing(direction)
		_update_feedback(using_staff, delta)
		global_position = _mount.global_position
		_prompt.set_target(_nearest_interactable())
		_update_staff_prompt()
		return
	# The facing is locked during a swing so the hitbox can't be steered.
	if not using_staff:
		_update_facing(direction)
	var factor: float = 1.0
	if _brace.is_busy():
		factor = brace_move_factor
	elif using_staff:
		factor = strike_move_factor
	var speed: float = max_speed * factor
	var rate: float = acceleration if direction != Vector2.ZERO else deceleration
	velocity = velocity.move_toward(direction * speed, rate * delta)
	move_and_slide()
	_update_feedback(using_staff, delta)
	_prompt.set_target(_nearest_interactable())
	_update_staff_prompt()


# Same order as _use_staff, so the icon always shows the verb J will use.
func _update_staff_prompt() -> void:
	if _is_using_staff():
		_staff_prompt.set_target(null, StaffPrompt.Kind.NONE)
		return
	var hook_point: HookPoint = _hook.peek(_facing)
	if hook_point != null:
		_staff_prompt.set_target(hook_point, StaffPrompt.Kind.HOOK)
		return
	var probe_point: ProbePoint = _probe.peek(_facing)
	if probe_point != null and not probe_point.is_found:
		_staff_prompt.set_target(probe_point, StaffPrompt.Kind.PROBE)
		return
	var brace_point: BracePoint = _brace.peek(_facing)
	if brace_point != null:
		_staff_prompt.set_target(brace_point, StaffPrompt.Kind.BRACE)
		return
	_staff_prompt.set_target(null, StaffPrompt.Kind.NONE)


# Stand-ins for animation: the sprite flips to face left or right (it has
# no up or down frames, so the marker carries the facing there), hops while
# walking, and dust kicks up at pace.
func _update_feedback(using_staff: bool, delta: float) -> void:
	if _facing.x != 0.0:
		_body.flip_h = _facing.x < 0.0
	_update_hop(delta)
	_facing_marker.position = _facing * MARKER_DISTANCE
	_facing_marker.rotation = _facing.angle()
	_dust.emitting = not using_staff and velocity.length() > DUST_MIN_SPEED


# One pixel up on alternating half-cycles, never a fraction of a pixel.
func _update_hop(delta: float) -> void:
	var speed: float = velocity.length()
	if speed < DUST_MIN_SPEED:
		_body.position.y = 0.0
		return
	_hop_time += delta * speed * HOP_RATE
	_body.position.y = -1.0 if sin(_hop_time) > 0.0 else 0.0


func _is_using_staff() -> bool:
	return _staff.is_busy() or _hook.is_busy() or _probe.is_busy() or _brace.is_busy()


func _update_facing(direction: Vector2) -> void:
	# On an exact diagonal, keep the current facing instead of flipping.
	if absf(direction.x) > absf(direction.y):
		_facing = Vector2(signf(direction.x), 0.0)
	elif absf(direction.y) > absf(direction.x):
		_facing = Vector2(0.0, signf(direction.y))


## Interacts with the nearest Interactable in reach. Returns whether
## anything was there, so the caller knows if the press was used.
func _try_interact() -> bool:
	var nearest: Interactable = _nearest_interactable()
	if nearest == null:
		return false
	# Hidden at once: the dialogue box pauses the game, so the next
	# physics frame (which would hide it) doesn't run until it closes.
	_prompt.set_target(null)
	nearest.interact()
	return true


## The same pick for the prompt and for the press, so the arrow always
## shows exactly what E will do.
func _nearest_interactable() -> Interactable:
	var nearest: Interactable = null
	var nearest_distance: float = INF
	for area: Area2D in _interact_sensor.get_overlapping_areas():
		var interactable: Interactable = area as Interactable
		if interactable == null:
			continue
		var distance: float = global_position.distance_squared_to(interactable.global_position)
		if distance < nearest_distance:
			nearest = interactable
			nearest_distance = distance
	return nearest


## One button, many verbs. Whatever is lined up decides: something hookable
## just beyond strike reach means hook, something probeable right ahead
## means tap it, something to brace against means hold it up (for as long
## as the button is held), and anything else means swing. Ignored
## mid-action.
func _use_staff() -> void:
	if _is_using_staff():
		return
	if _hook.try_fire(_facing) or _probe.try_probe(_facing) or _brace.try_start(_facing):
		return
	_staff.strike(_facing)
