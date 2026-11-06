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
## The line the cart runs on. Only the axis matters (RIGHT and LEFT are
## the same rail).
@export var axis: Vector2 = Vector2.RIGHT

var _player: CharacterBody2D


func _ready() -> void:
	_lock_axis(axis)
	_add_hurtbox()


func speed() -> float:
	return velocity.length()


## The direction of travel, or ZERO when (nearly) at rest.
func heading() -> Vector2:
	if velocity.length() < 1.0:
		return Vector2.ZERO
	return velocity.normalized()


## Turns the cart onto a new rail heading, keeping its speed. Called by
## a TrackSwitch.
func redirect(direction: Vector2) -> void:
	velocity = direction.normalized() * velocity.length()
	_lock_axis(direction)


func _physics_process(delta: float) -> void:
	var push: Vector2 = _push_direction()
	if push != Vector2.ZERO:
		# Never pull a struck, faster-than-max cart back down to max_speed.
		var limit: float = maxf(max_speed, velocity.length())
		velocity += push * push_acceleration * delta
		velocity = velocity.limit_length(limit)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, roll_friction * delta)
	# Whatever happened, a cart on rails can only go along the rails.
	velocity = axis * velocity.dot(axis)
	move_and_slide()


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
		if absf(along) >= push_alignment:
			return axis * signf(along)
	return Vector2.ZERO


# The staff only hits Hurtboxes. Built here so the cart scene needs no
# extra nodes; slightly larger than the body so a swing at it lands.
func _add_hurtbox() -> void:
	var hurtbox: Hurtbox = Hurtbox.new()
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


func _lock_axis(direction: Vector2) -> void:
	axis = Vector2(absf(direction.x), absf(direction.y)).normalized()
