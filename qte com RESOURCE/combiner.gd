#class_name Combiner extends QuickTimeEventResource
#
#@export var qte_resource : Array[StringName]
#var success_qtd = 0
#var active: bool = false
#
#func start():
	#active = true
#
#func update(_delta: float): pass
	#
#func check_input(event: InputEvent):
	#if not active:
		#return
	#
	#var previous_success = success_qtd
	#for i in qte_resource:
		#if event.is_action_pressed(i):
			#one_qte_success()
	#
	#if event.is_pressed() and previous_success == success_qtd:
		#if not (filter != null and not filter.filterActionName.has(event.action)):
			#fail.emit()
			#active = false
#
#func one_qte_success():
	#success_qtd += 1
	#
	#if success_qtd == qte_resource.size():
		#active = false
		#success.emit()
