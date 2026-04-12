@tool
class_name EditorTrack
extends HBoxContainer

signal empty

static var track_to_add_clip = null

func _init() -> void:
	custom_minimum_size.y = 25
	add_theme_constant_override("separation", 0)
	child_entered_tree.connect(_on_child_entered)
	child_exiting_tree.connect(_on_child_exiting)
	
func _ready() -> void:
	pass

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	EditorDragPreview.track = global_position.y
	
	var is_type_ok = (
		data is Array and data.size() == 2 and 
		data[1] is EditorClip
	)
	var clip := data[1] as EditorClip
	var min_pos = at_position.x
	var max_pos = at_position.x + clip.size.x
	
	track_to_add_clip = _find_track_free_space_or_control(self, min_pos, max_pos, clip)
	
	var result = is_type_ok
	
	return result
	
func _drop_data(at_position: Vector2, data: Variant) -> void:
	if track_to_add_clip != self:
		track_to_add_clip._drop_data(at_position, data)
		return 
		
	var spacer = (data[0] as Control)
	var clip = (data[1] as EditorClip)
	
	if not spacer.get_parent() is EditorTrack:
		var dados_salvos = clip.qte_data.duplicate()
		spacer = spacer.duplicate()
		clip = clip.duplicate()
		
		# Injeta o Resource de volta no clone
		clip.qte_data = dados_salvos
	
	if clip.get_parent() != self:
		_move_to_other_track(spacer, clip, at_position)
	else:
		_move_in_same_track(spacer, clip, at_position)
	
	clip.change.emit(clip)
	pass
	
func _on_child_entered(node: Node):
	pass

func _on_child_exiting(node: Node):
	var right = _get_right_sibling(node)
	if node is EditorClip:
		if right != null:
			right._grow(node.size.x)

	elif node is EditorSpacing:
		right = _get_right_sibling(right)
		if right != null:
			right._grow(node.size.x)
	
	if get_child_count() == 1:
		empty.emit()
	pass

func _on_child_order_changed():
	
	pass
#------------------------------------
func _move_in_same_track(spacer: EditorSpacing, clip: EditorClip, at_position):
	var previous = _find_previous_control(at_position.x) as EditorSpacing
	var space_amount = _calculate_space_amount()
	#TODO remover right_sibling, ele é da track original, escutar child_exit e na track original ajustar o espaço
	var right_sibling = _get_right_sibling(clip) as EditorSpacing
	
	if previous == null:
		if right_sibling != null:
			
			right_sibling._grow(spacer.size.x + clip.size.x)
			
			move_child(spacer, -1)
			move_child(clip, -1)
			spacer._resize(at_position.x - space_amount)
		else:
			print("aaumento")
			spacer._resize(at_position.x - spacer.position.x)
	else:
		if previous == spacer:
			if right_sibling != null:
				right_sibling._grow(spacer.position.x + spacer.size.x - at_position.x)
			spacer._resize(at_position.x - spacer.position.x)
			pass
		elif previous == right_sibling:
			previous._shrink(at_position.x - previous.position.x  + clip.size.x)
			spacer._resize(at_position.x - spacer.position.x)
		else:
			if right_sibling != null:
				right_sibling._grow(spacer.size.x + clip.size.x)
			var left_size = at_position.x - previous.position.x
			var right_size = previous.size.x - left_size - clip.size.x
			previous._resize(right_size)
			spacer._resize(left_size)
			
			move_child(spacer, previous.get_index())
			move_child(clip, previous.get_index())
			pass
		pass
	pass

func _move_to_other_track(spacer: EditorSpacing, clip: EditorClip, at_position):
	var space_amount =  _calculate_space_amount()
	
	#if clip.get_parent() is EditorTrack:
		#_resize_origin_track(spacer, clip)
	
	var want_put_free_space = at_position.x > space_amount
	var want_put_before_clip = at_position.x < space_amount
	
	if want_put_free_space:
		if clip.get_parent() != null:
			spacer.reparent(self)
			clip.reparent(self)
		else:
			add_child(spacer)
			spacer.owner = self
			add_child(clip)
			clip.owner = self
		
		var new_size = at_position.x - space_amount
		spacer._resize(new_size)

	elif want_put_before_clip:
		var control = _find_previous_control(at_position.x)
		var new_size = at_position.x - control.position.x
		
		
		if clip.get_parent() != null:
			spacer.reparent(self)
			clip.reparent(self)
		else:
			add_child(spacer)
			spacer.owner = self
			add_child(clip)
			clip.owner = self
		
		spacer._resize(new_size)
		var index = control.get_index()
		move_child(spacer, index)
		move_child(clip, index+1)
		
		control._resize(control.size.x + control.position.x - at_position.x - clip.size.x)
	pass

func _calculate_space_amount() -> float:
	var sum = 0
	for i in get_children():
		sum += i.size.x
	return sum

func _resize_origin_track(spacer: Control, clip: EditorClip):
	var right_sibling : Control = _get_right_sibling(clip)
	
	if right_sibling != null:
		right_sibling.custom_minimum_size.x += spacer.size.x + clip.size.x
	pass

#it will not return a EditorClip since mouse_filter != MOUSE_FILTER_IGNORE
func _find_previous_control(x_pos: float) -> Control:
	var amount = 0
	var last_control = get_child(0)
	for i in get_children():
		if amount > x_pos:
			return last_control
		last_control = i
		amount += i.size.x
	return null
	pass

func _get_right_sibling(of: Control) -> Control:
	var right_sibling : Control = null
	var parent = of.get_parent()
	if parent.get_child_count() > of.get_index() + 1:
		right_sibling = parent.get_child(of.get_index() + 1)
	return right_sibling
	pass

	
func _find_track_free_space_or_control(track: EditorTrack, min_pos: float, max_pos: float, clip: EditorClip) -> Control:
	for i:Control in track.get_children():
		var no_space = _intervals_intersect(Vector2(min_pos, max_pos), Vector2(i.position.x, i.position.x + i.size.x))
		if no_space and i is EditorClip and i != clip:
			var next_try = _get_right_track_of(track)
			if next_try is EditorTrack:
				return _find_track_free_space_or_control(next_try, min_pos, max_pos, clip)
			else:
				return next_try
	return track
	pass

func _intervals_intersect(a: Vector2, b: Vector2) -> bool:
	return max(a.x, b.x) <= min(a.y, b.y)

func _get_right_track_of(of: Control):
	const JUMP_HSEPARATOR = 2
	var right_sibling : Control = null
	var parent = of.get_parent()
	if parent.get_child_count() > of.get_index() + JUMP_HSEPARATOR:
		right_sibling = parent.get_child(of.get_index() + JUMP_HSEPARATOR)
	return right_sibling
