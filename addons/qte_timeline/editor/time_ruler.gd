@tool
extends Control

@export var font_size := 10
var base_frequence_tick: float = 1.0
@export var frequence_tick: float = 1.0
	#set(value):
		#frequence_tick = value
		#queue_redraw()
@export var scroll_offset: float = 0.0    # deslocamento (scroll horizontal)

var is_decimal = false



#func _process(_delta: float) -> void:
	#var new_frequence_tick = 100 / QteTimelineUtils.pixels_per_second
	#frequence_tick = new_frequence_tick if new_frequence_tick != frequence_tick else frequence_tick
	#if frequence_tick < 1:
		#frequence_tick = 0.5
		#is_decimal = true
	#else:
		#is_decimal = false
		#frequence_tick = int(frequence_tick)
	
func _draw():
	frequence_tick = base_frequence_tick / QteTimelineUtils.zoom
	if frequence_tick < 1:
		frequence_tick = 0.5
		is_decimal = true
	else:
		is_decimal = false
		frequence_tick = int(frequence_tick)
		
	var font
	var color
	var bg_color
	if Engine.is_editor_hint():
		font = get_theme_font("doc", "EditorFonts")  
		color = get_theme_color("font_readonly_color", "Editor")
		bg_color = get_theme_color("dark_color_2", "Editor")
	else:
		font = get_theme_font("default_font", "Label")
		color = get_theme_color("font_color", "Label")
		bg_color = Color.TRANSPARENT
	
	var width = size.x
	var height = size.y

	# Fundo opcional
	draw_rect(Rect2(Vector2.ZERO, size), bg_color)

	# Linha base
	#draw_line(Vector2(0, height - 1), Vector2(width, height - 1), Color.AQUA)

	# Determinar o range visível de tempo
	var start_time = scroll_offset / QteTimelineUtils.converter_to_pixel(1)
	var end_time = (scroll_offset + width) / QteTimelineUtils.converter_to_pixel(1)
	#var start_time = scroll_offset / EditorZoom.zoom_percentage()
	#var end_time = (scroll_offset + width) / EditorZoom.zoom_percentage()

	# Desenhar ticks
	var t = floor(start_time / frequence_tick) * frequence_tick
	while t <= end_time:
		var x = (t * QteTimelineUtils.converter_to_pixel(1)) - scroll_offset
		#var x = (t * EditorZoom.zoom_percentage()) - scroll_offset
		var tick_height = height# * 0.5 
		if t != 0:
			draw_line(Vector2(x, 0), Vector2(x, tick_height), color)

		var label = "%.1f" % t if is_decimal else str(int(t))
		draw_string(font,
			Vector2(x + 2, height * .75),
			label,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			font_size,
			color)
		
		t += frequence_tick
