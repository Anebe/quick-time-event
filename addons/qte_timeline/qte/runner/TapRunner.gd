class_name TapRunner
extends QTEComponentRunner

var data: TapMechanic
var util: Util = Util.new()
var keys_pressed_state: Dictionary = {}


func _init(mechanic_data: TapMechanic, on_init: Callable, on_success: Callable, on_fail: Callable) -> void:
	data = mechanic_data
	for action in data.action_names:
		keys_pressed_state[action] = false
		
	id = data.id
	on_init.call(self)
	success.connect(on_success.bind(self))
	fail.connect(on_fail.bind(self))
func check_input(event: InputEvent) -> void:
	if is_stop: return
	
	var is_target_action = false
	
	for action in data.action_names:
		if event.is_action_pressed(action):
			keys_pressed_state[action] = true
			is_target_action = true
		elif event.is_action_released(action):
			keys_pressed_state[action] = false
			is_target_action = true # Ignoramos o 'release' para não dar fail à toa
			
	# Se o evento pertence à nossa lista de teclas alvo
	if is_target_action:
		if _are_all_keys_pressed():
			if data.stop_on_success:
				is_stop = true
			success.emit()
		return
		
	# Se apertou qualquer outra tecla do teclado que não está na lista
	if event.is_pressed():
		if data.fail_on_wrong_input and not util._should_ignore_input(event, data.filter):
			if data.stop_on_fail:
				is_stop = true
			fail.emit()
			
func get_expected_actions() -> Array[StringName]:
	return data.action_names.duplicate()
	
func _are_all_keys_pressed() -> bool:
	for action in keys_pressed_state:
		if keys_pressed_state[action] == false:
			return false
	return true

func update(_delta: float) -> void: pass

func reset() -> void:
	is_stop = false
