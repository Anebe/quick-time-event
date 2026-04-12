class_name MultiFlowRunner
extends QTEComponentRunner

var data: MultiFlow
var active_runners: Array[QTEComponentRunner] = []
var success_count: int = 0
var expected_successes: int = 0

func _init(flow_data: MultiFlow, on_init: Callable, on_success: Callable, on_fail: Callable) -> void:
	data = flow_data
	on_init.call(self)
	success.connect(on_success.bind(self))
	fail.connect(on_fail.bind(self))
	
	for child in data.children:
		if child != null:
			var runner = child.create_runner(on_init, on_success, on_fail)
			
			runner.success.connect(_on_child_success)
			runner.fail.connect(_on_child_fail)
			active_runners.append(runner)
			
	expected_successes = active_runners.size()
	
	if expected_successes == 0:
		push_error("MultiFlow não possui filhos válidos configurados!")
		is_stop = true
		fail.emit()

func update(delta: float) -> void:
	if is_stop: return
	
	# Repassa o relógio apenas para os filhos que ainda não terminaram
	for runner in active_runners:
		if not runner.is_stop:
			runner.update(delta)

	
func check_input(event: InputEvent) -> void:
	if is_stop: return
	
	# Distribui o teclado/mouse para todos os filhos vivos
	for runner in active_runners:
		if not runner.is_stop:
			runner.check_input(event)

func _on_child_success() -> void:
	success_count += 1
	
	# Só vence o MultiFlow se TODO MUNDO vencer
	if success_count >= expected_successes:
		
		is_stop = data.stop_on_success
		success.emit()

func _on_child_fail() -> void:
	if data.fail_on_child_fail:
		fail.emit()
		if data.stop_on_fail:
			is_stop = true

# E aqui está a propagação da sua ideia de reset!
func reset() -> void:
	is_stop = false
	success_count = 0
	for runner in active_runners:
		runner.reset()
