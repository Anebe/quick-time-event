class_name Sequence extends QuickTimeEventResource

@export var qte: Array[QuickTimeEventResource]

var active = false
var actual_qte_index := 0

func check_input(event: InputEvent):
	qte[actual_qte_index].check_input(event)

func start():
	for i in qte:
		i.success.connect(when_success)
		i.start()
	active = true

func update(delta: float):
	qte[actual_qte_index].update(delta)

func when_success():
	if actual_qte_index == qte.size() - 1:
		active = false
		success.emit()
	else:
		actual_qte_index += 1
	
