@tool
class_name QTETimer
extends QTEFlow

@export var limit_to_finish: float = 2.0

@export var component: QTEComponent 

func create_runner(on_init: Callable, on_success: Callable, on_fail: Callable) -> QTEComponentRunner:
	return TimerRunner.new(self, on_init, on_success, on_fail)
