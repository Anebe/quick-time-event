@tool
class_name EditorZoom
extends HSlider

@onready var time_ruler = $"../../Timeline/HBoxContainer/VBoxContainer/TimeRuler"
@onready var scroll_track_group = $"../../Timeline/HBoxContainer/VBoxContainer/ScrollContainer"
func _ready() -> void:
	#value = QteTimelineUtils.pixels_per_second/100
	value = QteTimelineUtils.zoom

func _on_value_changed(value: float) -> void:
	#QteTimelineUtils.pixels_per_second = value*100
	QteTimelineUtils.zoom = value
	
	time_ruler.queue_redraw()
	
	if scroll_track_group.get_child_count() == 0: return
	var track_group = scroll_track_group.get_child(0)
	
	for track in track_group.get_children():#TODO fazer um UTIL só de zoom static pra todo mundo usar
		for clip:Control in track.get_children():#TODO fazer os spacer uma class name, colocar zoom nele da messma forma que o clip
			clip.queue_redraw()
