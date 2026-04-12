@tool
class_name TapMechanic
extends ButtonMechanic

@export var action_names: Array[StringName] = [&"ui_accept"]

@export_group("Advanced")
@export var fail_on_wrong_input: bool = true
@export var stop_on_success: bool = false
@export var stop_on_fail: bool = false
@export var filter: Filter

func create_runner(on_init: Callable, on_success: Callable, on_fail: Callable) -> QTEComponentRunner:
	return TapRunner.new(self, on_init, on_success, on_fail)
