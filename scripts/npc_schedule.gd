class_name NpcSchedule
extends Resource
## A character's whole day, as data. Edit the .tres file in the
## Inspector; no schedule logic belongs in code.

@export var entries: Array[ScheduleEntry] = []


## Returns the entry for a period, or null if the schedule has none.
## Callers treat null as "stay where you are".
func get_entry(period: GameClock.TimeOfDay) -> ScheduleEntry:
	for entry: ScheduleEntry in entries:
		if entry.time_of_day == period:
			return entry
	return null
