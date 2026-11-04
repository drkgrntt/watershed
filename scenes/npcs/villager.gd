class_name Villager
extends CharacterBody2D
## Walks to wherever its schedule says it should be.
## Straight-line movement only; there is no pathfinding yet.

@export var schedule: NpcSchedule
@export var walk_speed: float = 60.0

var _target: Vector2


func _ready() -> void:
	_target = global_position
	# Start in the right place for the current time so the world is
	# already "in progress" when the scene loads.
	var entry: ScheduleEntry = _entry_for(GameClock.time_of_day)
	if entry:
		global_position = entry.location
		_target = entry.location
	GameClock.time_of_day_changed.connect(_on_time_of_day_changed)


func _physics_process(delta: float) -> void:
	var to_target: Vector2 = _target - global_position
	# Snap on arrival so a fast walk_speed can't overshoot and jitter.
	if to_target.length() <= walk_speed * delta:
		global_position = _target
		velocity = Vector2.ZERO
		return
	velocity = to_target.normalized() * walk_speed
	move_and_slide()


func _on_time_of_day_changed(period: GameClock.TimeOfDay) -> void:
	var entry: ScheduleEntry = _entry_for(period)
	if entry:
		_target = entry.location


func _entry_for(period: GameClock.TimeOfDay) -> ScheduleEntry:
	if schedule == null:
		return null
	return schedule.get_entry(period)
