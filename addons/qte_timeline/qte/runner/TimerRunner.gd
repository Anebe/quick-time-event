class_name TimerRunner
extends QTEComponentRunner


var data: QTETimer
var time_left: float

var _mechanic_runner: QTEComponentRunner 

func _init(event_data: QTETimer, on_init: Callable, on_success: Callable, on_fail: Callable) -> void:
	data = event_data
	time_left = data.limit_to_finish
	id = data.id
	# Pede para a mecânica interna (ex: TapMechanic) criar o operário dela
	if data.component and data.component.has_method("create_runner"):
		_mechanic_runner = data.component.create_runner(on_init, on_success, on_fail)
		_mechanic_runner.success.connect(_on_mechanic_success)
		_mechanic_runner.fail.connect(_on_mechanic_fail)
		
		success.connect(on_success)
		fail.connect(on_fail)
	else:
		push_error("QTETimer não possui uma mecânica válida configurada!")
		is_stop = true
	on_init.call(self)

func update(delta: float) -> void:
	if is_stop: return
	
	time_left -= delta
	if time_left <= 0.0:
		is_stop = data.stop_on_fail
		fail.emit(self)
		return
		
	# Se a mecânica interna precisar do delta (como no HoldQTE), repassa pra ela
	if _mechanic_runner and _mechanic_runner.has_method("update"):
		_mechanic_runner.update(delta)

# O Manager repassa o input para cá
func check_input(event: InputEvent) -> void:
	if is_stop: return
	
	if _mechanic_runner and _mechanic_runner.has_method("check_input"):
		_mechanic_runner.check_input(event)

func get_expected_actions() -> Array[StringName]:
	return []

func _on_mechanic_success():
	is_stop = data.stop_on_success
	success.emit(self)

func _on_mechanic_fail():
	if data.fail_on_child_fail:
		is_stop = data.stop_on_fail
		fail.emit(self)


	
func reset() -> void:
	is_stop = false
