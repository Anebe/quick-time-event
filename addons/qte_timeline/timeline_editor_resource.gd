@tool
class_name TimelineEditorResource 
extends Resource

signal success
@export 
var quick_time_events: Array[QuickTimeEventResource] = []

func add_qte(qte: QuickTimeEventResource):
	quick_time_events.append(qte)
	emit_changed() #de alguma forma isso ajuda a executar resource em runtime sem deixar null
