@tool
class_name QTEManager
extends Node

signal timeline_finished
signal event_success(event_data: QTEComponentRunner)
signal event_fail(event_data: QTEComponentRunner)
@export var timeline_data: TimelineEditorResource
#@export var timeline: QTEComponent
@export var auto_start_animation: String = ""

var _active_runners: Array[QTEComponentRunner] = []
var _is_playing: bool = false
var _active_runners_by_id: Dictionary = {}

func _ready() -> void:
	if auto_start_animation != "":
		play(auto_start_animation)

func play(animation_name: String) -> void:
	if not timeline_data:
		push_warning("QTEManager: Nenhum TimelineEditorResource atribuído!")
		return
		
	var root_qte = timeline_data.get_profile(animation_name)
	if not root_qte:
		push_warning("QTEManager: Animação '" + animation_name + "' não encontrada!")
		return
		
	_active_runners.clear()
	_active_runners_by_id.clear()
	
	# Manda a árvore inteira daquela animação começar!
	_spawn_runner(root_qte)
	_is_playing = true

func _process(delta: float) -> void:
	if not _is_playing: return
	
	for runner in _active_runners:
		runner.update(delta)
			
	_active_runners = _active_runners.filter(func(r): return not r.is_stop)
	
	# 4. Checa se o show acabou
	if _active_runners.is_empty():
		_is_playing = false
		timeline_finished.emit()

func _input(event: InputEvent) -> void:
	if not _is_playing: return
	
	# Repassa o controle do jogador para os QTEs ativos
	for runner in _active_runners:
		runner.check_input(event)

func _spawn_runner(event_data: QTEComponent) -> void:
	# A mágica do Factory Pattern!
	var runner = event_data.create_runner(register_runner, _on_runner_success, _on_runner_fail) as QTEComponentRunner
	
	#runner.success.connect(_on_runner_success)
	#runner.fail.connect(_on_runner_fail)
	_active_runners.append(runner)

func _on_runner_success(event_data: QTEComponentRunner) -> void:
	print("Sucess: ", event_data.get_script().get_global_name())
	event_success.emit(event_data)

func _on_runner_fail(event_data: QTEComponentRunner) -> void:
	print("Fail: ", event_data.get_script().get_global_name())
	event_fail.emit(event_data)

func register_runner(runner: QTEComponentRunner) -> void:
	print("Registrado ", runner.get_script().get_global_name())
	if runner.id != "":
		_active_runners_by_id[runner.id] = runner

func unregister_runner(runner_id: String) -> void:
	_active_runners_by_id.erase(runner_id)
