class_name Tap extends Quick_Time_Event

signal when_fail
signal when_success

@export var auto_start = false
@export var time: float = 1.0
@export var actionName: StringName

@export_subgroup("Filter Event")
@export var filterActionName: Array[StringName]
enum filterMode {ONLY_ACCEPT, ONLY_EXCLUDE}
@export var mode: filterMode

var ALL_ACTIONS_NAME = InputMap.get_actions()
var actions_will_be_verify: Array[StringName]
var timer:= Timer.new()
var is_running = false

func _ready() -> void:
	if actionName == null or actionName.is_empty():
		push_warning("none action name specified!")
		
	if not actionName in ALL_ACTIONS_NAME or not filterActionName.all(func(item): return ALL_ACTIONS_NAME.has(item)):
		push_warning("action name not found!")
	
	_config_timer()
	_choose_filter_itens()
	
	if auto_start:
		start()

func _input(event: InputEvent) -> void:
	if not is_running:
		return
	if event.is_action_type():
		if event.is_action(actionName) and event.is_action_pressed(actionName):
			print("acertou")
			when_success.emit()
		else:
			for action in actions_will_be_verify:
				if event.is_action(action) and event.is_action_pressed(action):
					when_fail.emit()
					print("errou")


#TODO melhorar pra pegar sempre a lista com menor itens
func _choose_filter_itens():
	var user_actions_name = filterActionName
	var rest_actions_name = ALL_ACTIONS_NAME.filter(func(item): return not filterActionName.has(item))
	
	match mode:
		filterMode.ONLY_ACCEPT:
			actions_will_be_verify = user_actions_name
		filterMode.ONLY_EXCLUDE:
			actions_will_be_verify = rest_actions_name
	
	#var qtd = (ALL_ACTIONS_NAME.size() - filterActionName.size())
	#if qtd > filterActionName.size():
	#	actions_will_be_verify = filterActionName
	#else:
	#	actions_will_be_verify = ALL_ACTIONS_NAME.filter(func(item): return not filterActionName.has(item))

func stop():
	is_running = false
	timer.stop()
	
func start():
	is_running = true
	timer.start(time)
	
func when_timeout():
	stop()
	print("falha pelo tempo")
	when_fail.emit()
	
func _config_timer():
	timer.timeout.connect(when_timeout)
	timer.one_shot = true
	add_child(timer)
