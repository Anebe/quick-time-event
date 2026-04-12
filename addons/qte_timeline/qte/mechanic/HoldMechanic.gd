@tool
class_name HoldMechanic
extends ButtonMechanic # É uma mecânica final, não tem filhos!

# Em vez de um botão, ele pode pedir um Array de botões!
@export var action_names: Array[StringName] = [&"ui_accept"] 
@export var total: float = 1.0
@export var increase: float = 2.0
@export var decrease: float = 1.0

@export_group("Advanced")
@export var fail_on_zero_progress: bool = true
@export var fail_on_wrong_input: bool = false
@export var stop_on_fail: bool = false
@export var stop_on_success: bool = false
@export var filter: Filter


func create_runner(on_init: Callable, on_success: Callable, on_fail: Callable) -> QTEComponentRunner:
	return HoldRunner.new(self, on_init, on_success, on_fail)
