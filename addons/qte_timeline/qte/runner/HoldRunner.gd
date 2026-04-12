class_name HoldRunner
extends QTEComponentRunner

var data: HoldMechanic
var progress: float = 0.0
var is_first_pressed: bool = false

# Um dicionário para rastrear o estado de cada botão exigido
var keys_pressed_state: Dictionary = {}

func _init(mechanic_data: HoldMechanic, on_init: Callable, on_success: Callable, on_fail: Callable) -> void:
	data = mechanic_data
	id = data.id
	# Inicializa todos os botões exigidos como "não pressionados" (false)
	for action in data.action_names:
		keys_pressed_state[action] = false
	
	on_init.call(self)
	success.connect(on_success.bind(self))
	fail.connect(on_fail.bind(self))
func check_input(event: InputEvent) -> void:
	if is_stop: return

	for action in data.action_names:
		if event.is_action_pressed(action):
			keys_pressed_state[action] = true
			is_first_pressed = true
			start.emit()
		elif event.is_action_released(action):
			keys_pressed_state[action] = false
		else:
			if data.fail_on_wrong_input:
				if data.stop_on_fail:
					is_stop = true
				fail.emit()


func update(delta: float) -> void:
	if is_stop or not is_first_pressed: return

	# A barra só sobe se TODOS os botões da lista estiverem pressionados
	if _are_all_keys_held():
		progress = minf(data.total, progress + (data.increase * delta))
	else:
		progress = maxf(0.0, progress - (data.decrease * delta))
		
	# Vitória ou Derrota
	if progress >= data.total:
		is_stop = true
		success.emit()
	elif progress <= 0.0 and data.fail_on_zero_progress:
		if data.stop_on_fail:
			is_stop = true
		fail.emit()

func _are_all_keys_held() -> bool:
	for action in keys_pressed_state:
		if keys_pressed_state[action] == false:
			return false
	return true
	
func reset() -> void:
	progress = 0.0
	is_first_pressed = false
	is_stop = false
