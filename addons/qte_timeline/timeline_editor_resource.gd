@tool
class_name TimelineEditorResource 
extends Resource

@export var profiles: Dictionary[String, QTEComponent] = {} 

func set_profile(profile_name: String, root_component: QTEComponent) -> void:
	profiles[profile_name] = root_component
	notify_property_list_changed()
	emit_changed()

func get_profile(profile_name: String) -> QTEComponent:
	return profiles.get(profile_name)

func has_profile(profile_name: String) -> bool:
	return profiles.has(profile_name)

func remove(name: String) -> bool:
	var result = profiles.erase(name)
	if result:
		emit_changed()
	return result
#@tool
#class_name TimelineEditorResource 
#extends Resource
#
#signal success
#@export 
#var quick_time_events: Array[QuickTimeEventResource] = []
#
#func add_qte(qte: QuickTimeEventResource):
	#quick_time_events.append(qte)
	#emit_changed() #de alguma forma isso ajuda a executar resource em runtime sem deixar null
