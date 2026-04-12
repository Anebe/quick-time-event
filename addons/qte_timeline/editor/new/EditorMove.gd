@tool
class_name EditorMove
extends Control

signal move(InputEventMouseMotion)

var drag = false
var is_over = false

func _init() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		drag = true
	elif event is InputEventMouseButton and event.is_released():
		drag = false
	
	if drag and event is InputEventMouseMotion:
		move.emit(event)
	pass

func _on_mouse_entered():
	is_over = true
	pass
func _on_mouse_exited():
	is_over = false
	pass
	

#func _init() -> void:
	#custom_minimum_size = Vector2(2,10)
	#button_down.connect(_on_button_down)
	#button_up.connect(_on_button_up)
	#pass
#
#func _gui_input(event: InputEvent) -> void:
	#if drag and event is InputEventMouseMotion:
		#move.emit(event)
	#
#func _on_button_down() -> void:
	#drag = true
	#pass # Replace with function body.
#
#
#func _on_button_up() -> void:
	#drag = false
	#pass # Replace with function body.
