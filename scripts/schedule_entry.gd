class_name ScheduleEntry
extends Resource
## One row of an NPC schedule: where they are, and what they are doing,
## during one period of the day.

@export var time_of_day: GameClock.TimeOfDay = GameClock.TimeOfDay.MORNING
## Room position to stand at. Plain coordinates for now; see decisions.md.
@export var location: Vector2 = Vector2.ZERO
## Not used yet. Reserved for animations and dialogue once those exist.
@export var activity: StringName = &""
