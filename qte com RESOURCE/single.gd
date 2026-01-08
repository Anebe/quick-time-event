class_name Single extends Quick_Time_Event

@export var qte: QuickTimeEventResource

func _input(event: InputEvent) -> void:
	qte.check_input(event)
	
func _ready() -> void:
	qte.success.connect(one_qte_success)
	qte.start()

func one_qte_success():
	print(1)

func _process(delta: float) -> void:
	qte.update(delta)
