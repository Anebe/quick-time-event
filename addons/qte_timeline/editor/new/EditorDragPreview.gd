@tool
class_name EditorDragPreview
extends Panel

static var track: float = -1.0
static var offset: float
var snap: float

func _ready() -> void:
	offset = fmod(offset, snap)
func _process(delta: float) -> void:
	
	#position.y = snapped(position.y, snap)  + offset
	if track != -1.0:
		position.y = track
	else:
		position.y = get_global_mouse_position().y - size.y/2
	
	position.x = get_global_mouse_position().x - size.x/2
	
	pass
