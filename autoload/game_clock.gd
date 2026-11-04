extends Node
## The day clock. Its only job is morning/afternoon/evening/night.
## It drives NPC schedules and nothing else: the season (reservoir level)
## lives in WorldState and never advances with this clock.

## Emitted after both `day` and `time_of_day` hold their new values.
signal time_of_day_changed(period: TimeOfDay)
## Emitted when night rolls over into a new morning, just before
## time_of_day_changed, so listeners never see a half-updated clock.
signal day_changed(new_day: int)

enum TimeOfDay { MORNING, AFTERNOON, EVENING, NIGHT }

## Real seconds per period. Short on purpose for testing; the real value
## gets set once we know how long a schedule needs to feel lived-in.
@export var seconds_per_period: float = 30.0

var day: int = 1
var time_of_day: TimeOfDay = TimeOfDay.MORNING

var _elapsed: float = 0.0


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= seconds_per_period:
		advance_period()


## Resting skips to the start of the next period. Always free, never
## blocked, because the drought moves on story beats and not on time.
func rest() -> void:
	advance_period()


func advance_period() -> void:
	_elapsed = 0.0
	var next: int = (time_of_day + 1) % TimeOfDay.size()
	if next == TimeOfDay.MORNING:
		day += 1
		time_of_day = TimeOfDay.MORNING
		day_changed.emit(day)
	else:
		time_of_day = next as TimeOfDay
	time_of_day_changed.emit(time_of_day)
