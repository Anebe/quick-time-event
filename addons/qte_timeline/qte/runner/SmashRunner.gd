class_name SmashRunner
extends QTEComponentRunner


var data: SmashMechanic
var is_first_pressed: bool = false
var current_value: float = 0.0 
var child_runner: QTEComponentRunner

func _init(mechanic_data: SmashMechanic, on_init: Callable, on_success: Callable, on_fail: Callable) -> void:
	data = mechanic_data
	
	if data.component:
		child_runner = data.component.create_runner(on_init, on_success, on_fail)
		child_runner.success.connect(_on_child_success)
		child_runner.fail.connect(_on_child_fail)
		child_runner.start.connect(_on_child_start)
		
		id = data.id
		on_init.call(self)
		success.connect(on_success.bind(self))
		fail.connect(on_fail.bind(self))
	else:
		push_error("SmashMechanic precisa de um filho configurado!")

func check_input(event: InputEvent) -> void:
	if is_stop or not child_runner: return
	# Apenas repassa a bola para o filho
	child_runner.check_input(event)

func update(delta: float) -> void:
	if is_stop or not is_first_pressed: return

	child_runner.update(delta)
	
	if data.decrease > 0:
		current_value = maxf(0.0, current_value - (data.decrease * delta))
		
		if current_value <= 0.0 and data.fail_on_zero_progress:
			is_stop = true
			fail.emit()

func reset() -> void:
	is_first_pressed = false
	current_value = 0.0 


func _on_child_success() -> void:
	current_value += data.increase
	
	if current_value >= data.target:
		is_stop = true
		success.emit()
	else:
		# Ainda não acabou? Reseta o filho para ele poder ser apertado de novo!
		child_runner.reset()

func _on_child_fail() -> void:
	# Se o filho falhou (ex: apertou botão errado), o Smash inteiro falha
	
	is_stop = true
	fail.emit()

func _on_child_start() -> void:
	is_first_pressed = true
	start.emit()
