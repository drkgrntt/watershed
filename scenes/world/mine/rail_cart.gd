class_name RailCart
extends CharacterBody2D
## An ore cart. It only moves along its rail axis (horizontal or vertical),
## is shoved by the player walking into it, and then rolls on its own
## until friction stops it. Momentum is the point: a barricade only breaks
## if the cart arrives fast enough, so a run-up matters.
##
## Where the rail turns is not the cart's business. A TrackSwitch calls
## redirect() as the cart crosses it, so the cart never looks at the track.

## How hard a shove speeds the cart up (pixels/sec squared) while the
## player is pushing it.
@export var push_acceleration: float = 260.0
## Top speed in pixels per second.
@export var max_speed: float = 140.0
## How quickly a rolling cart slows down (pixels/sec squared). Lower
## rolls farther, which makes a longer run to a barricade possible.
@export var roll_friction: float = 35.0
## How squarely the player must meet the cart along its rail to count as
## pushing. 1.0 is dead-on; lower forgives walking into a corner.
@export_range(0.5, 1.0) var push_alignment: float = 0.7
## Speed added by one staff strike along the rail (pixels/sec). This is
## what lets a cart outrun walking pace.
@export var strike_speed_gain: float = 90.0
## Top speed after strikes. Pushing alone never exceeds `max_speed`, but a
## cart already faster than that from a strike is not slowed by pushing.
@export var strike_max_speed: float = 230.0
## The fastest that slopes alone can make the cart go (pixels/sec).
## Strikes can still take it past this.
@export var terminal_speed: float = 200.0
## While riding: how fast the cart speeds up under the rider's own
## push (pixels/sec squared), and the top speed that gets it to.
@export var ride_acceleration: float = 200.0
@export var ride_max_speed: float = 90.0
## The line the cart runs on. Only the axis matters (RIGHT and LEFT are
## the same rail).
@export var axis: Vector2 = Vector2.RIGHT

## Emitted when the player climbs on, and when they climb off.
signal rider_boarded
signal rider_left

var _player: CharacterBody2D
# Gravity gathered this frame from any RailSlopes the cart is on.
var _pull: Vector2 = Vector2.ZERO
# Real speed over the last few physics frames, newest last.
var _recent_speeds: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _rider: Player
# A point on the rail the cart is on. Collisions (the rider stepping off, a
# wall) can nudge the cart sideways, so each frame it is put back on the line
# through this point. Set whenever the axis is locked.
var _rail_origin: Vector2 = Vector2.ZERO
var _hurtbox: Hurtbox
# Physics frames to ignore pushing after the rider steps off. The player's
# last slide collisions are stale while riding (no move_and_slide runs), so
# without this the old shove from before boarding would nudge the cart.
var _push_ignore_frames: int = 0


func _ready() -> void:
	_lock_axis(axis)
	_add_hurtbox()
	_add_interactable()
	# Deferred: the player may not be in its group yet.
	_ignore_player.call_deferred()


# The cart never reacts to the player's body itself (pushing is done by
# reading the player's slide collisions). Otherwise the cart's own collision
# recovery, when the player steps off beside it, nudges it off the rail
# position by a fraction of a pixel: enough to drop off a pressure plate.
func _ignore_player() -> void:
	var player: PhysicsBody2D = get_tree().get_first_node_in_group("player") as PhysicsBody2D
	if player != null:
		add_collision_exception_with(player)


func speed() -> float:
	return velocity.length()


## How fast the cart is really moving, from the distance it actually
## covered last frame. Unlike speed(), a cart shoved against a wall reads
## zero here, however hard it is pushed. Use this for anything that cares
## about an impact or about being at rest.
func actual_speed() -> float:
	return get_real_velocity().length()


## The fastest real speed over the last few frames (about 70 ms). A fast
## cart can go from full speed to stopped inside one frame when it hits
## something, so anything that asks "how hard did it hit?" must use this,
## not actual_speed(), which by then already reads the stop.
func recent_speed() -> float:
	return _recent_speeds.max()


## Whether the player is riding this cart.
func has_rider() -> bool:
	return _rider != null


## The direction of travel, or ZERO when (nearly) at rest.
func heading() -> Vector2:
	if velocity.length() < 1.0:
		return Vector2.ZERO
	return velocity.normalized()


## Adds a downhill pull for this frame (pixels/sec squared). Called by a
## RailSlope each physics frame the cart is on it.
func apply_pull(acceleration: Vector2) -> void:
	_pull += acceleration


## Turns the cart onto a new rail heading, keeping its speed. Called by
## a TrackSwitch.
func redirect(direction: Vector2) -> void:
	velocity = direction.normalized() * velocity.length()
	_lock_axis(direction)


func _physics_process(delta: float) -> void:
	var push: Vector2 = Vector2.ZERO
	if _rider != null:
		push = _ride_direction()
	elif _push_ignore_frames > 0:
		_push_ignore_frames -= 1
	else:
		push = _push_direction()
	if push != Vector2.ZERO:
		var top: float = ride_max_speed if _rider != null else max_speed
		var rate: float = ride_acceleration if _rider != null else push_acceleration
		# Never pull a struck, faster-than-top cart back down to top speed.
		var limit: float = maxf(top, velocity.length())
		velocity += push * rate * delta
		velocity = velocity.limit_length(limit)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, roll_friction * delta)
	var speed_before: float = velocity.length()
	velocity += _pull * delta
	_pull = Vector2.ZERO
	if velocity.length() > speed_before:
		# Gravity may speed it up to terminal speed, but never trims a
		# cart that a strike already made faster.
		velocity = velocity.limit_length(maxf(terminal_speed, speed_before))
	# Whatever happened, a cart on rails can only go along the rails.
	velocity = axis * velocity.dot(axis)
	move_and_slide()
	_stay_on_rail()
	_recent_speeds.pop_front()
	_recent_speeds.append(actual_speed())


# The player's move_and_slide() records what it bumped into last frame.
# Reading that means the cart needs no code in the player: being pushed is
# simply "the player is walking into me".
func _push_direction() -> Vector2:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as CharacterBody2D
		if _player == null:
			return Vector2.ZERO
	for i: int in _player.get_slide_collision_count():
		var collision: KinematicCollision2D = _player.get_slide_collision(i)
		if collision.get_collider() != self:
			continue
		var along: float = (-collision.get_normal()).dot(axis)
		if absf(along) >= push_alignment and _player_means_it(axis * signf(along)):
			return axis * signf(along)
	return Vector2.ZERO


# A push only counts if the player is holding a move key that way. Without
# this, anything that merely brings the player against the cart (stepping
# off, being nudged out of a wall) would shove it along the rail.
func _player_means_it(direction: Vector2) -> bool:
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	return input.dot(direction) > 0.5


# The staff only hits Hurtboxes. Built here so the cart scene needs no
# extra nodes; slightly larger than the body so a swing at it lands.
func _add_hurtbox() -> void:
	var hurtbox: Hurtbox = Hurtbox.new()
	_hurtbox = hurtbox
	hurtbox.collision_layer = 4
	hurtbox.collision_mask = 0
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(20, 20)
	shape.shape = rect
	hurtbox.add_child(shape)
	add_child(hurtbox)
	hurtbox.struck.connect(_on_struck)


# A blow along the rail speeds the cart up in that direction; one from the
# side does nothing, since the cart can't move that way.
func _on_struck(direction: Vector2, _force: float) -> void:
	var along: float = direction.dot(axis)
	if absf(along) < push_alignment:
		return
	velocity += axis * signf(along) * strike_speed_gain
	velocity = velocity.limit_length(strike_max_speed)


# A rider steers by leaning along the rail: the move keys, along the axis.
func _ride_direction() -> Vector2:
	var lean: float = Input.get_vector(
		"move_left", "move_right", "move_up", "move_down"
	).dot(axis)
	if absf(lean) < 0.5:
		return Vector2.ZERO
	return axis * signf(lean)


func _add_interactable() -> void:
	var interactable: Interactable = Interactable.new()
	interactable.collision_layer = 2
	interactable.collision_mask = 0
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(24, 24)
	shape.shape = rect
	interactable.add_child(shape)
	add_child(interactable)
	interactable.interacted.connect(_on_interacted)


func _on_interacted() -> void:
	if _rider == null:
		_board()
	else:
		_leave()


func _board() -> void:
	var player: Player = get_tree().get_first_node_in_group("player") as Player
	if player == null:
		return
	_rider = player
	player.mount(self)
	# The rider's own staff mustn't hit the cart they stand in. Deferred:
	# areas can't change while physics is mid-step.
	_hurtbox.set_deferred("monitorable", false)
	rider_boarded.emit()


# Steps off to the nearest free spot beside or along the rail. If every
# spot is wall or gap (mid-chasm), the rider stays on: you can't get off
# over the drop.
func _leave() -> void:
	var side: Vector2 = axis.orthogonal() * 20.0
	for offset: Vector2 in [side, -side, axis * 20.0, -axis * 20.0]:
		if _spot_is_free(global_position + offset):
			# Stepping off parks the cart: otherwise the rider's speed
			# carries it on down the rail, which reads as it shifting.
			velocity = Vector2.ZERO
			_push_ignore_frames = 15
			_rider.dismount(global_position + offset)
			_rider = null
			_hurtbox.set_deferred("monitorable", true)
			rider_left.emit()
			return


func _spot_is_free(spot: Vector2) -> bool:
	var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(12, 12)
	query.shape = rect
	query.transform = Transform2D(0.0, spot)
	# World (1) and gap (8): somewhere to stand means neither is there.
	query.collision_mask = 1 | 8
	query.exclude = [get_rid(), _rider.get_rid()]
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


func _lock_axis(direction: Vector2) -> void:
	axis = Vector2(absf(direction.x), absf(direction.y)).normalized()
	_rail_origin = global_position


# Velocity is already along the axis, but sliding off the rider or a corner
# can still move the cart across it. Without this it could end up off the
# rail with no way back.
func _stay_on_rail() -> void:
	global_position = _rail_origin + axis * (global_position - _rail_origin).dot(axis)
