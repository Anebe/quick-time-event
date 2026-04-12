@tool
class_name EditorClip
extends Button

#@export var qte: QuickTimeEventResource:
	#set(resource):
		#qte = resource
		#qte.changed.connect(queue_redraw)
signal change(clip:EditorClip)

@export var left: EditorMove
@export var right: EditorMove

@export var base_width: float = 60.0
@export var qte_data: QTEComponent
var track_index = -1

const MIN_SIZE_BUTTOM = 8 # regra do Godot #TODO seria bom ter um MIN_SIZE, mas um escolhido por mim
#TODO outra estrategia seria limitar o zoom+-

func _ready() -> void:
	_init_resisze()
	custom_minimum_size.y = 25
	button_down.connect(_on_buttom_down)
	if Engine.is_editor_hint():
		var color = get_theme_color("dark_color_2", "Editor")
		var new_stylebox_normal := get_theme_stylebox("normal").duplicate()
		new_stylebox_normal.bg_color = color
		add_theme_stylebox_override("normal", new_stylebox_normal)
	
func _get_drag_data(at_position: Vector2) -> Variant:
	var preview = EditorDragPreview.new()
	preview.custom_minimum_size = custom_minimum_size
	preview.snap = size.y + 4 + 4 + 4 #Two Separation of VBox and HSep
	
	set_drag_preview(preview)
	var left_sibling = get_parent().get_child(get_index() - 1)

	return [left_sibling, self]

func _on_buttom_down():
	if button_pressed:
		return
	var inspected = EditorInterface.get_inspector().get_edited_object()
	if inspected != qte_data:
		EditorInterface.inspect_object(qte_data)
	pass

func _draw() -> void:
	_update_size()
#func _draw() -> void:
	#if qte != null and get_parent() is EditorTrack:
		#var new_size = QteTimelineUtils.converter_to_pixel(qte.limit_to_finish)
		#custom_minimum_size.x = new_size
		#var left = _get_left_sibling()
		#left.custom_minimum_size.x = QteTimelineUtils.converter_to_pixel(qte.start_at) - left.position.x
func _gui_input(event: InputEvent) -> void:
	if event is InputEventKey and event.physical_keycode == KEY_DELETE:
		_get_left_sibling().queue_free()
		queue_free()
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and event.double_click:
			if qte_data:
				EditorInterface.inspect_object(qte_data)
			accept_event()
#--------------------------------------

	
func _init_resisze():
	var size = 4
	#var already_has_editor_move = (left != null and right != null)
	var already_has_editor_move = get_child_count() == 2
	if not already_has_editor_move:
		left = EditorMove.new()
		left.name = "left"
		left.custom_minimum_size.x = size
		#left.position.x -= size/2
		left.mouse_default_cursor_shape = Control.CURSOR_HSIZE
		left.set_anchors_preset(PRESET_LEFT_WIDE)
		left.grow_horizontal = Control.GROW_DIRECTION_END
		add_child(left)
		
		right = EditorMove.new()
		right.name = "right"
		right.set_anchors_preset(PRESET_RIGHT_WIDE)
		right.custom_minimum_size.x = size
		#right.position.x += size/2
		right.mouse_default_cursor_shape = Control.CURSOR_HSIZE
		right.grow_horizontal = Control.GROW_DIRECTION_BEGIN

		add_child(right)
	left.move.connect(_resize_left)
	right.move.connect(_resize_right)
	pass

func _resize_right(event: InputEventMouseMotion):
	var right_sibling = _get_right_sibling()
	var can_resize = true	
	
	var size_right = null
	if right_sibling != null:
		size_right = right_sibling.size.x - event.relative.x
	var size_mine = size.x + event.relative.x
	
	var want_increase_hasnt_neighbor = size_right == null
	var want_increase_has_neighbor = size_mine > 0 and size_right != null and size_right <= 0
	var want_decrease_has_neighbor = size_mine <= MIN_SIZE_BUTTOM and size_right != null and size_right > 0
	
	if want_increase_hasnt_neighbor:
		size_mine = size_mine
	elif want_increase_has_neighbor:
		if size_mine > size.x and right_sibling.size.x != 0:
			size_mine += size_right
		else:
			size_mine = custom_minimum_size.x 
		size_right = 0
	elif want_decrease_has_neighbor:
		if custom_minimum_size.x != MIN_SIZE_BUTTOM and size_right > right_sibling.size.x:
			size_right -= MIN_SIZE_BUTTOM - size_mine
		else:
			size_right = right_sibling.custom_minimum_size.x
		size_mine = MIN_SIZE_BUTTOM
		
	if right_sibling != null:
		right_sibling.custom_minimum_size.x = size_right
	
	#qte.limit_to_finish = QteTimelineUtils.converter_to_time(size_mine)
	custom_minimum_size.x = size_mine
	base_width = custom_minimum_size.x / QteTimelineUtils.zoom

	_update_size()
	
func _resize_left(event: InputEventMouseMotion): 
	var left_sibling = _get_left_sibling()
	
	var size_left = left_sibling.size.x + event.relative.x
	var size_mine = size.x - event.relative.x
	
	var want_increase_with_neighbor_zero = size_mine > size.x and size_left <= 0
	var want_decrease_with_self_zero = size_mine <= MIN_SIZE_BUTTOM and size_left > 0
	
	if want_decrease_with_self_zero:
		size_left -= MIN_SIZE_BUTTOM - size_mine
		size_mine = MIN_SIZE_BUTTOM
	elif want_increase_with_neighbor_zero:
		if left_sibling.size.x != 0:
			size_mine += size_left
		else:
			size_mine = custom_minimum_size.x
		size_left = 0
	
	#left_sibling.custom_minimum_size.x = size_left
	left_sibling._resize(size_left)
	custom_minimum_size.x = size_mine
	base_width = custom_minimum_size.x / QteTimelineUtils.zoom

	_update_size()
	
func _get_left_sibling() -> Control:
	var left_sibling : Control = null
	var parent = get_parent()
	if get_index() >= 1:
		left_sibling = parent.get_child(get_index() - 1)
	return left_sibling

func _get_right_sibling() -> Control:
	var right_sibling : Control = null
	var parent = get_parent()
	if parent.get_child_count() > get_index() + 1:
		right_sibling = parent.get_child(get_index() + 1)
	return right_sibling
	pass

func _update_size():
	var last_size = custom_minimum_size.x
	custom_minimum_size.x = base_width * QteTimelineUtils.zoom
	
	if last_size != custom_minimum_size.x :
		change.emit(self)
	
	pass
