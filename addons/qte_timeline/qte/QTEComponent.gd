@abstract
@tool
class_name QTEComponent
extends Resource

@export var id: String = ""

@abstract
func create_runner(on_init: Callable, on_success: Callable, on_fail: Callable) -> QTEComponentRunner
