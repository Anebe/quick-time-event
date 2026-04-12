@tool
class_name TimelineFlow
extends QTEFlow

## O tempo total que essa cena/flow vai durar
@export var time_limit: float = 10.0

## Dicionário onde a Chave é o Tempo (float) e o Valor é o QTEComponent
@export var children_by_time: Dictionary[float, QTEComponent] = {}:
	set(value):
		children_by_time = value
		notify_property_list_changed()

func create_runner(on_init: Callable, on_success: Callable, on_fail: Callable) -> QTEComponentRunner:
	return TimelineRunner.new(self, on_init, on_success, on_fail)
