@tool
class_name SequenceFlow
extends QTEFlow # Herda da sua classe base de Fluxos

@export var children: Array[QTEComponent] 

func create_runner(on_init: Callable, on_success: Callable, on_fail: Callable) -> QTEComponentRunner:
	return SequenceRunner.new(self, on_init, on_success, on_fail)
