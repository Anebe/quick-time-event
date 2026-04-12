#class_name SingleFlowRunner
#extends QTEComponentRunner
#
#
#var _mechanic_runner: RefCounted # A variável que vai segurar o TapRunner, HoldRunner, etc.
#
## Ele nasce recebendo os dados do SingleFlow
#func _init(flow_data: SingleFlow) -> void:
	#if flow_data.mechanic and flow_data.mechanic.has_method("create_runner"):
		#_mechanic_runner = flow_data.mechanic.create_runner()
		#
		#_mechanic_runner.success.connect(func(): success.emit())
		#_mechanic_runner.fail.connect(func(): fail.emit())
	#else:
		#push_error("SingleFlow não possui uma mecânica válida!")
#
## O Manager chama isso no QTEBlockRunner, que repassa para cá
#func update(delta: float) -> void:
	#if _mechanic_runner and _mechanic_runner.has_method("update"):
		#_mechanic_runner.update(delta)
#
## Repassa o controle do jogador para a mecânica real
#func check_input(event: InputEvent) -> void:
	#if _mechanic_runner and _mechanic_runner.has_method("check_input"):
		#_mechanic_runner.check_input(event)
#
#func reset() -> void:
	#is_stop = false
