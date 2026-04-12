@tool
class_name EditorSpacing
extends Control

@export var base_width: float:
	set(value):
		base_width = value
		custom_minimum_size.x = base_width * QteTimelineUtils.zoom
		queue_redraw()
	
func _enter_tree() -> void:
	if base_width == null:
		base_width = 50.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _grow(amount: float, affect_by_zoom = true):
	if affect_by_zoom:
		base_width += amount/QteTimelineUtils.zoom
	else:
		base_width += amount
	#property_list_changed.emit()
	pass

func _resize(new_size: float, affect_by_zoom = true):
	if affect_by_zoom:
		base_width = max(0, new_size/QteTimelineUtils.zoom)
	else:
		base_width = max(0, new_size)
	#property_list_changed.emit()

func _can_shrink(amount: float, affect_by_zoom = true) -> bool:
	if affect_by_zoom:
		return size.x - amount >= 0.0
	else:
		return base_width - amount >= 0.0

func _shrink(amount: float):
	base_width -= amount
	base_width = max(0, base_width)
	#property_list_changed.emit()
	#queue_redraw()

func _draw() -> void:
	
	notify_property_list_changed()
