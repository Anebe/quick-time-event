@tool
@abstract
class_name QuickTimeEventResource extends Resource

@warning_ignore("unused_signal")
signal success
@warning_ignore("unused_signal")
signal fail

@export var start_at: float = 0.0:
	set(value):
		if value >= 0.0:
			start_at = value
			emit_changed()

@export var limit_to_finish: float = 2.0:
	set(value):
		if value > 0.05:# limite do Node Timer
			limit_to_finish = value
			emit_changed()

#@export var filter: Filter
@abstract
func check_input(event: InputEvent)

@abstract
func start()

@abstract
func update(delta: float)
