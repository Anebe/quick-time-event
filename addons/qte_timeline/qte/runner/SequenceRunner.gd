class_name SequenceRunner
extends QTEComponentRunner

var data: SequenceFlow
var current_index: int = 0
var current_child_runner: RefCounted


var on_init: Callable
var on_success: Callable
var on_fail: Callable

func _init(flow_data: SequenceFlow, on_init: Callable, on_success: Callable, on_fail: Callable) -> void:
	data = flow_data
	
	if data.children.size() > 0:
		id = data.id
		self.on_success = on_success
		self.on_fail = on_fail
		self.on_init = on_init
		on_init.call(self)
		_start_current_child()
	else:
		push_error("SequenceFlow não possui filhos configurados!")
		is_stop = true
		fail.emit()

# Função que puxa a próxima peça da fila e bota pra rodar
func _start_current_child() -> void:
	var child_data = data.children[current_index]
	
	if child_data != null:
		current_child_runner = child_data.create_runner(on_init, on_success, on_fail)
		
		current_child_runner.success.connect(_on_child_success)
		current_child_runner.fail.connect(_on_child_fail)
	else:
		push_error("Componente nulo encontrado no SequenceFlow no índice " + str(current_index))
		is_stop = true
		fail.emit()

func update(delta: float) -> void:
	if is_stop: return
	
	# Passa o tempo para o filho que está rodando agora
	if current_child_runner:
		current_child_runner.update(delta)

func get_expected_actions() -> Array[StringName]:
	if current_child_runner and not current_child_runner.is_finished:
		return current_child_runner.get_expected_actions()
	return []
	
func check_input(event: InputEvent) -> void:
	if is_stop: return
	
	# Passa o teclado/mouse para o filho que está rodando agora
	if current_child_runner:
		current_child_runner.check_input(event)

# --- GERENCIAMENTO DA FILA ---

func _on_child_success() -> void:
	# Desconecta os sinais do filho antigo por segurança (boas práticas para Garbage Collection)
	current_child_runner.success.disconnect(_on_child_success)
	current_child_runner.fail.disconnect(_on_child_fail)
	
	current_index += 1 # Vai para o próximo
	
	if current_index >= data.children.size():
		# Acabou a lista! O jogador venceu a sequência inteira.
		if data.stop_on_success:
			is_stop = true
		success.emit()
	else:
		# Ainda tem coisa na lista. Inicia o próximo da fila!
		_start_current_child()

func _on_child_fail() -> void:
	# Errou no meio da sequência? A sequência inteira falha na hora.
	if data.fail_on_child_fail:
		fail.emit()
		if data.stop_on_fail:
			is_stop = true

func reset() -> void:
	is_stop = false
	current_index = 0
	_start_current_child()
	
