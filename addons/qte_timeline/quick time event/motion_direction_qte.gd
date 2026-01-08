class_name MotionQTE extends QuickTimeEventResource


#@export_enum("NONE","LEFT", "RIGHT") var directionX: String = "NONE"
#@export_enum("NONE", "UP", "DOWN") var directionY: String = "NONE"
@export var objective : float = 1000.0
@export var decrease := 0.1
@export var gap := 15
@export_range(-180,180, 45) var desireDirection
var progress = 0
#var dir_vector = Vector2.ZERO
var active = false
var is_first_input = true

func start() -> void:
	active = true
	
func check_input(event: InputEvent):
	if event is InputEventMouseMotion:
		is_first_input = false
		var mouse_move = rad_to_deg(event.relative.angle()) as int
		var dir_move = clamp(mouse_move, desireDirection - gap, desireDirection + gap)

		if mouse_move == dir_move:
			var amount = event.relative.length()
			progress = min(objective, progress + amount)
			
		if progress >= objective:
			success.emit()


func update(delta: float):
	if not is_first_input:
		progress = max(0, progress - decrease)
	pass
