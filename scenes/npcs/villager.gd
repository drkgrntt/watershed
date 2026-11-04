class_name Villager
extends CharacterBody2D
## Walks to wherever its schedule says it should be.
## Straight-line movement only; there is no pathfinding yet.

@export var schedule: NpcSchedule
@export var walk_speed: float = 60.0
## Key into WorldState's per-character trust. Each NPC needs a unique one.
@export var character_id: StringName = &""
@export var dialogue: Dialogue

var _target: Vector2

@onready var _interactable: Interactable = $Interactable


func _ready() -> void:
	_target = global_position
	# Start in the right place for the current time so the world is
	# already "in progress" when the scene loads.
	var entry: ScheduleEntry = _entry_for(GameClock.time_of_day)
	if entry:
		global_position = entry.location
		_target = entry.location
	GameClock.time_of_day_changed.connect(_on_time_of_day_changed)
	_interactable.interacted.connect(_on_interacted)


## Temporary dev hook until trust has real sources (keepsakes, deeds).
## Raises trust for every villager so the dialogue tiers can be tested.
func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event.is_action_pressed("debug_trust_up"):
		WorldState.add_trust(character_id, 1)
		print("Trust with %s: %d" % [character_id, WorldState.get_trust(character_id)])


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


func _on_interacted() -> void:
	if dialogue == null:
		return
	DialogueBox.show_lines(dialogue.get_lines(WorldState.get_trust(character_id)))
