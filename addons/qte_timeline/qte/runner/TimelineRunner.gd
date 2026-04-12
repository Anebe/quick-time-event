class_name TimelineRunner
extends QTEComponentRunner

var _flow_data: TimelineFlow
var _time_elapsed: float = 0.0

var _unspawned_times: Array[float] = []
var _active_queue: Array[QTEComponentRunner] = []

# Variáveis de controle para o julgamento final
var _total_children: int = 0
var _completed_children: int = 0
var _is_last_child_success: bool = false

var _on_init:Callable
var _on_success: Callable
var _on_fail: Callable

func _init(data: TimelineFlow, on_init: Callable, on_success: Callable, on_fail: Callable) -> void:
	_flow_data = data
	on_init.call(self)
	_on_init = on_init
	_on_success = on_success
	_on_fail = on_fail
	success.connect(on_success.bind(self))
	fail.connect(on_fail.bind(self))
	
	# Extrai as chaves (tempos), coloca em ordem crescente e guarda
	var times = _flow_data.children_by_time.keys()
	times.sort()
	
	for t in times:
		_unspawned_times.append(t)
		
	_total_children = _unspawned_times.size()

func update(delta: float) -> void:
	if is_stop: return
	
	_time_elapsed += delta
	
	# 1. Verifica se deu a hora de spawnar alguém novo
	while _unspawned_times.size() > 0 and _time_elapsed >= _unspawned_times[0]:
		print(_time_elapsed ,"------", _unspawned_times[0])
		var spawn_time = _unspawned_times.pop_front()
		var child_data = _flow_data.children_by_time[spawn_time]
		
		# Cria o filho passando as nossas funções como "telefone"
		var child_runner := child_data.create_runner(
			_on_init, # Pode passar o register_cb se quiser que o usuário veja os filhos isolados
			_on_success,
			_on_fail
		)
		child_runner.success.connect(_on_child_success)
		child_runner.fail.connect(_on_child_fail)
		
		# Entra no final da fila!
		_active_queue.append(child_runner)
		
	# 2. Atualiza APENAS o primeiro da fila (Fila de Prioridade)
	if _active_queue.size() > 0:
		_active_queue[0].update(delta)
		
	# 3. Verifica se o tempo da cena inteira acabou
	if _time_elapsed >= _flow_data.time_limit:
		_evaluate_final_result()

func check_input(event: InputEvent) -> void:
	if is_stop: return
	
	# Repassa o input APENAS para o primeiro da fila
	if _active_queue.size() > 0:
		_active_queue[0].check_input(event)

# ==========================================
# GERENCIAMENTO DA FILA E CALLBACKS
# ==========================================

func _on_child_success() -> void:
	_handle_child_completion(true)

func _on_child_fail() -> void:
	# Falhou? Não importa, o fluxo continua pro próximo da fila!
	_handle_child_completion(false)

func _handle_child_completion(was_success: bool) -> void:
	if _active_queue.is_empty(): return
	
	# Tira o filho que acabou de terminar da frente da fila
	_active_queue.pop_front()
	_completed_children += 1
	
	# Se este era o ÚLTIMO filho de toda a timeline, salvamos o status dele!
	if _completed_children == _total_children:
		_is_last_child_success = was_success

# ==========================================
# O JULGAMENTO FINAL
# ==========================================

func _evaluate_final_result() -> void:
	is_stop = true
	
	if _is_last_child_success:
		success.emit()
	else:
		fail.emit()

func reset() -> void:
	_time_elapsed = 0
	_unspawned_times.clear()
	_active_queue.clear()
	_total_children = 0
	_completed_children = 0
	_is_last_child_success = false
	
	var times = _flow_data.children_by_time.keys()
	times.sort()
	
	for t in times:
		_unspawned_times.append(t)
		
	_total_children = _unspawned_times.size()
