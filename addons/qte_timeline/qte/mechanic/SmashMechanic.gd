@tool
class_name SmashMechanic
extends ButtonMechanic

@export var target: float = 10.0
@export var increase: float = 2.0
@export var decrease: float = 0.1

@export var component: QTEComponent

@export_group("Advanced")
@export var fail_on_wrong_input: bool = true
@export var fail_on_zero_progress: bool = true

func create_runner(on_init: Callable, on_success: Callable, on_fail: Callable) -> QTEComponentRunner:
	return SmashRunner.new(self, on_init, on_success, on_fail)
