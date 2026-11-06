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
# Someone who moves between scenes (Mattie: bakery, then the square) has a
# copy of this node in each scene she can be in. Only the one whose scene
# her current schedule entry names is "present"; the others hide.
var _present: bool = true
var _scene_path: String = ""

@onready var _interactable: Interactable = $Interactable
@onready var _collision: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_target = global_position
	# The scene file this node was placed in (its owner is that scene's root).
	_scene_path = owner.scene_file_path if owner != null else ""
	# Start in the right place for the current time so the world is
	# already "in progress" when the scene loads.
	_apply_entry(_entry_for(GameClock.time_of_day), true)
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
	_apply_entry(_entry_for(period), false)


# Sends the character where the entry says. If it is in another scene, they
# just disappear from this one; if they were away and arrive here, they
# appear in place (no walking through doors yet; see decisions.md).
func _apply_entry(entry: ScheduleEntry, snap: bool) -> void:
	if entry == null:
		return
	if not entry.is_in_scene(_scene_path):
		_set_present(false)
		return
	if not _present:
		snap = true
	_set_present(true)
	_target = entry.location
	if snap:
		global_position = entry.location


# Hidden means gone: no sprite, no body to bump into, nothing to talk to.
func _set_present(present: bool) -> void:
	_present = present
	visible = present
	_collision.set_deferred("disabled", not present)
	_interactable.set_deferred("monitorable", present)
	set_physics_process(present)


func _entry_for(period: GameClock.TimeOfDay) -> ScheduleEntry:
	if schedule == null:
		return null
	return schedule.get_entry(period)


func _on_interacted() -> void:
	if dialogue == null:
		return
	DialogueBox.show_lines(dialogue.get_lines(WorldState.get_trust(character_id)))
