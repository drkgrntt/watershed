class_name ClockHud
extends CanvasLayer
## Shows the day and time of day. Placeholder text for now; the design
## calls for icons over text, so this becomes a sun/moon icon later.

const PERIOD_NAMES: Dictionary = {
	GameClock.TimeOfDay.MORNING: "Morning",
	GameClock.TimeOfDay.AFTERNOON: "Afternoon",
	GameClock.TimeOfDay.EVENING: "Evening",
	GameClock.TimeOfDay.NIGHT: "Night",
}

@onready var _label: Label = $Label


func _ready() -> void:
	GameClock.time_of_day_changed.connect(_on_time_of_day_changed)
	_refresh()


func _on_time_of_day_changed(_period: GameClock.TimeOfDay) -> void:
	_refresh()


func _refresh() -> void:
	_label.text = "Day %d, %s" % [GameClock.day, PERIOD_NAMES[GameClock.time_of_day]]
