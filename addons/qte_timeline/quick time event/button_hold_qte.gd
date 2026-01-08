class_name HoldQTE extends QuickTimeEventResource

@export var total: float = 10.0
@export var increase: float = 0.2
@export var decrease: float = 0.1
@export var action_name: String = "ui_accept"

var progress := 0.0
var is_first_pressed = false

var active: bool = false

func start():
	active = true
	
func check_input(event: InputEvent):
	if not active:
		return
		
	if event.is_action_pressed(action_name, true):
		progress = minf(total, progress+increase)
		is_first_pressed = true
	elif is_first_pressed:
		progress = maxf(0.0, progress-decrease)
	
	if progress == total:
		success.emit()
		active = false
	elif progress == 0 and is_first_pressed:
		fail.emit()
		active = false

func update(delta: float):
	if is_first_pressed and active:
		progress = maxf(0, progress - decrease)
	pass
