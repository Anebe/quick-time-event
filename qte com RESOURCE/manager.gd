class_name Manager extends Node

@export var qte: QuickTimeEventResource
@export var autoStart = false

func _ready() -> void:
	property_list_changed.connect(bb)

func _input(event: InputEvent) -> void:
	qte.check_input(event)

func _process(delta: float) -> void:
	qte.update(delta)

func when_success():
	print(1)

func aaa():
	if qte != null:
		print(3)
		qte.success.connect(when_success)
		qte.start()

func bb():
	print(5)
