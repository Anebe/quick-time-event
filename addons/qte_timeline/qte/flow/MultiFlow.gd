@tool
class_name MultiFlow
extends QTEFlow 

# Pode receber QUALQUER combinação de mecânicas ou fluxos!
@export var children: Array[QTEComponent]

func create_runner(on_init: Callable, on_success: Callable, on_fail: Callable) -> QTEComponentRunner:
	return MultiFlowRunner.new(self, on_init, on_success, on_fail)
