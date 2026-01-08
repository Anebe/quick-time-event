#@tool
#@icon("res://addons/qte_timeline/manager.svg")
extends Node
class_name EasyQTE

signal one_qte_sucess(qte_resoure: Variant)
signal one_qte_fail(qte_resource: Variant)
signal qte_start(qte_resoure: Variant)
signal qte_end(qte_resoure: Variant)

@export 
var timeline: TimelineEditorResource:
	set(resource):
		timeline = resource

var qte_runtime: Array[QuickTimeEventResource]
var actual_qte : QuickTimeEventResource
var time_that_passed := 0.0
var timer := Timer.new()
var is_in_qte_track = false
var next_iteration_pop_up = false
var is_first_time = true #gambiarra por que o timer não pode ser 0, ai na primeira prepare_next time_that_passed vai somar sendo que não passou tempo

func _ready() -> void:
	timer.one_shot = true
	add_child(timer)
	timer.timeout.connect(on_timeout)
	
	for i in timeline.quick_time_events:
		qte_runtime.append(i.duplicate()) # evita cyclic error
	
	if timeline and timeline.quick_time_events.size() != 0:
		actual_qte = qte_runtime.pop_front()
		actual_qte.success.connect(on_one_qte_success.bind(actual_qte))
		prepare_next()
		pass
		
	#for i in timeline.quick_time_events:
		#i.start()
	pass # Replace with function body.



func _input(event: InputEvent) -> void:
	if actual_qte != null:
		actual_qte.check_input(event)
	pass
	
func on_one_qte_success(qte: QuickTimeEventResource):
	one_qte_sucess.emit(qte)

func on_timeout():
	prepare_next()
	pass
	
func prepare_next():
	time_that_passed += timer.wait_time
	if is_first_time:
		time_that_passed = 0
		is_first_time = false

	if next_iteration_pop_up:
		actual_qte = qte_runtime.pop_front()
		if actual_qte == null: return
		actual_qte.success.connect(on_one_qte_success)
	
	var timer_duration = 0.0
	if time_that_passed == actual_qte.start_at:
		timer_duration = actual_qte.limit_to_finish
		qte_start.emit(actual_qte)
		actual_qte.start()
		next_iteration_pop_up = true
	else:
		timer_duration = actual_qte.start_at - time_that_passed
		next_iteration_pop_up = false
	
	timer.start(timer_duration)
	print(actual_qte,"  ",qte_runtime.size(), "  ", time_that_passed)

	pass
