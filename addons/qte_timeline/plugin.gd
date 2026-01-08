@tool
extends EditorPlugin


var principal_dock2
var btn2: Button
var time_based_input: TimeBasedInput

func _enter_tree():
	var principal = preload("res://addons/qte_timeline/editor/principal_panel.tscn")
	principal_dock2 = preload("res://addons/qte_timeline/editor/new/main.tscn").instantiate()
	principal_dock2.custom_change.connect(_on_custom_changed)
	btn2 = add_control_to_bottom_panel(principal_dock2, "QTE2")

func _exit_tree():
	print("_exit_tree")
	remove_control_from_bottom_panel(principal_dock2)

	principal_dock2.queue_free()

func _handles(object):
	print("aguenta: ", object)
	return object is TimeBasedInput

func _edit(object: Object) -> void:
	time_based_input = object
	
func _build() -> bool:
	print("_build")
	return true
func _clear() -> void:
	print("_clear")
func _apply_changes() -> void:
	print("_apply_changes")
	
func _make_visible(visible):
	print("Visivel: ", visible)

func _on_custom_changed(values: Dictionary):
	for i in values:
		print(1)
		print(time_based_input.values[i])
		pass
	pass
#-----------------------------------------------------------------
#var principal_dock
#var btn: Button
#
#func _ready() -> void:
	#principal_dock.item_select_of_timeline.connect(Callable(self, "_on_item_select_of_timeline"))
#
#func _enter_tree():
	#var principal = preload("res://addons/qte_timeline/editor/principal_panel.tscn")
	#principal_dock = principal.instantiate()
	#principal_dock2 = preload("res://addons/qte_timeline/editor/new/main.tscn").instantiate()
	#
	#btn = add_control_to_bottom_panel(principal_dock, "QTE")
	#btn2 = add_control_to_bottom_panel(principal_dock2, "QTE2")
	#btn.hide()
#
#func _on_item_select_of_timeline(item: Button):
	#print("aaaaaaaaaaaaaaaaa")
	#get_editor_interface().inspect_object(item.qte)
	#
#func _exit_tree():
	#print("_exit_tree")
	#remove_control_from_bottom_panel(principal_dock)
	#remove_control_from_bottom_panel(principal_dock2)
#
	#btn = null
	#principal_dock = null
	#_make_visible(false)
#
#func _handles(object):
	#print("aguenta: ", object)
	##if object == null:
		##_make_visible(false)
	#return (object is EasyQTE or object is TimelineEditorResource) and object != null
#
#func _edit(object):
	#
	#if object == null: return
	#var resource
	#if object is EasyQTE:
		#if object != null:
			#resource = object.timeline
	#elif object is TimelineEditorResource:
			#resource = object
	#
		#
	#
	#print("edita: ", object)
	#await principal_dock.clear()
	#principal_dock.set_resource(resource)
	#principal_dock.update()
	#btn.show()
#
#func _build() -> bool:
	#
	#print("_build")
	#return true
#func _clear() -> void:
	#print("_clear")
#func _apply_changes() -> void:
	#print("_apply_changes")
	#
#func _make_visible(visible):
	#print("Visivel: ", visible)
#
	#if visible:
		#make_bottom_panel_item_visible(principal_dock)
		#btn.show()
	#else:
		#btn.hide()
