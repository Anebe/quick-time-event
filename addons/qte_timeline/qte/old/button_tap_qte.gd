@tool
class_name TapQTE
extends QuickTimeEventResource

@export var action_name: String = "ui_accept"
var active: bool = false

func start():
	active = true
	
func check_input(event: InputEvent):
	if not active:
		return
		
	if event.is_action_pressed(action_name):
		success.emit()
		print("Tap Success")
		active = false
	elif event.is_pressed():# and not filter.filterActionName.has(action_name):
		fail.emit()
		active = false

func update(_delta: float):pass

func _to_string() -> String:
	return "action_name: " + action_name + ", active: " + str(active) + ", start_at: " + str(start_at) + ", limit_to_finish: " + str(limit_to_finish)
