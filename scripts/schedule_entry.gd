class_name ScheduleEntry
extends Resource
## One row of an NPC schedule: where they are, and what they are doing,
## during one period of the day.

@export var time_of_day: GameClock.TimeOfDay = GameClock.TimeOfDay.MORNING
## Which scene they are in during this period, as a path to its .tscn.
## Empty means "wherever this character is placed", which is right for
## anyone who never leaves their scene.
@export_file("*.tscn") var scene: String = ""
## Position to stand at, in that scene's coordinates. Plain coordinates
## for now; see decisions.md.
@export var location: Vector2 = Vector2.ZERO
## Not used yet. Reserved for animations and dialogue once those exist.
@export var activity: StringName = &""


## Whether this entry puts the character in the scene at `scene_path`.
func is_in_scene(scene_path: String) -> bool:
	return scene.is_empty() or scene == scene_path
