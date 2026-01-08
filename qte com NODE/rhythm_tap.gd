class_name RhythmTap extends Quick_Time_Event


signal when_fail
signal when_success

@export var auto_start = false
@export var time: float = 1.0
@export var wait_time: float = 1.0
@export var actionName: StringName

var timer:= Timer.new()
var wait_timer:= Timer.new()
var is_running = false

func _ready() -> void:
	_config_timer()
	if auto_start:
		start()
	

func _input(event: InputEvent) -> void:
	if not is_running:
		return
	if event.is_action(actionName) and event.is_action_pressed(actionName) and not timer.is_stopped():
		print("acertou")
		when_success.emit()
		stop()
	elif event.is_pressed():
		when_fail.emit()
		print("errou")

func stop():
	is_running = false
	
func start():
	is_running = true
	wait_timer.start(wait_time)
	
	
func when_wait_timeout():
	print(1)
	timer.start(time)


func when_timeout():
	stop()
	print("falha pelo tempo")
	when_fail.emit()
	
func _config_timer():
	wait_timer.timeout.connect(when_wait_timeout)
	wait_timer.one_shot = true
	timer.one_shot = true
	add_child(timer)
	add_child(wait_timer)
