@tool
extends EditorPlugin

var bottom_panel: Control
var bottom_panel_button: Button
var current_resource: TimelineEditorResource

func _enter_tree() -> void:
	bottom_panel = preload("res://addons/qte_timeline/editor/new/main.tscn").instantiate()
	
	bottom_panel_button = add_control_to_bottom_panel(bottom_panel, "QTE Editor")
	
	bottom_panel_button.hide()

func _exit_tree() -> void:
	# Limpeza segura de memória
	if bottom_panel:
		remove_control_from_bottom_panel(bottom_panel)
		bottom_panel.queue_free()


## O Godot pergunta: "Ei, devo acionar este plugin para este objeto clicado?"
func _handles(object: Object) -> bool:
	var obj:String = object.to_string()
	if object.get_script():
		obj =  object.get_script().get_global_name()
	print("aguenta: ",obj)

	return (
		object is TimelineEditorResource 
		or object is QTEManager
		#or object is QTEComponent
		)

func _edit(object: Object) -> void:
	if object is TimelineEditorResource and object != null:
		current_resource = object
		if bottom_panel.has_method("load_resource"):
			bottom_panel.load_resource(object)
	if object is QTEManager:
		var inspected = EditorInterface.get_inspector().get_edited_object()
		if inspected != object:
			EditorInterface.inspect_object(object)
	#elif object is QTEComponent:
		#var inspected = EditorInterface.get_inspector().get_edited_object()
		#if inspected != object and inspected is not TimelineEditorResource:
			#EditorInterface.inspect_object(object)
	if object == null:
		var name = object.to_string()
		if object.get_script():
			name =  object.get_script().get_global_name()
		print("Desselecionou o QTE, ", name)


## O Godot usa isso para abrir/fechar a aba lá de baixo automaticamente!
func _make_visible(visible: bool) -> void:
	print("_make_visible ", visible)
	if bottom_panel:
		bottom_panel.visible = visible
		
		# Força a aba a abrir e pular na tela se for clicado
		if visible:
			make_bottom_panel_item_visible(bottom_panel)
			bottom_panel_button.show()
		#elif not visible :
			#bottom_panel_button.hide()
			
func _apply_changes() -> void:
	if current_resource == null: return
	
	var caminho = current_resource.resource_path
	var is_file_tres = caminho != "" and not caminho.contains("::")
	
	if is_file_tres:
		ResourceSaver.save(current_resource, caminho)
	
	
	if bottom_panel and bottom_panel.has_method("_save_packed_scene"):
		bottom_panel._save_packed_scene()
	if bottom_panel and bottom_panel.has_method("salvar_todas_as_cenas_do_buffer"):
		bottom_panel.salvar_todas_as_cenas_do_buffer()
	pass
#------------------------------------------------------
#@tool
#extends EditorPlugin
#
#
#var principal_dock2
#var btn2: Button
#var time_based_input: TimeBasedInput
#var aaa = QTEManager.new()
#func _enter_tree():
	#var principal = preload("res://addons/qte_timeline/editor/principal_panel.tscn")
	#principal_dock2 = preload("res://addons/qte_timeline/editor/new/main.tscn").instantiate()
	#principal_dock2.custom_change.connect(_on_custom_changed)
	#btn2 = add_control_to_bottom_panel(principal_dock2, "QTE2")
	#
#func _exit_tree():
	#print("_exit_tree")
	#remove_control_from_bottom_panel(principal_dock2)
#
	#principal_dock2.queue_free()
#
#
#func _handles(object):
	#print("aguenta: ", object.get_script().get_global_name())
#
	#return object is TimeBasedInput or object is QTEComponent
#
#func _edit(object: Object) -> void:
	##time_based_input = object
	#pass
		#
#func _build() -> bool:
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
#func _on_custom_changed(values: Dictionary):
	#for i in values:
		#print(1)
		#print(time_based_input.values[i])
		#pass
	#pass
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
