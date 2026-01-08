class_name Smash extends Quick_Time_Event

signal when_fail
signal when_success

@export var auto_start = false
@export var total: float = 10.0
@export var increase: float = 2.0
@export var decrease: float = 0.1

@export var actionName: StringName

var actual_value := 0.0
var is_first_pressed = false
var is_running = false

func _ready() -> void:
	if auto_start:
		start()

func _input(event: InputEvent) -> void:
	if not is_running:
		return
	
	if event.is_action(actionName) and event.is_action_pressed(actionName):
		actual_value = minf(total, actual_value+increase)
		is_first_pressed = true
	
	if actual_value == total:
		when_success.emit()
		stop()
	pass

func _process(_delta: float) -> void:
	if not is_running:
		return
		
	if is_first_pressed:
		actual_value = maxf(0.0, actual_value-decrease)
		
	if actual_value == 0 and is_first_pressed:
		when_fail.emit()
		stop()
	pass


func start():
	is_running = true

func stop():
	is_running = false
