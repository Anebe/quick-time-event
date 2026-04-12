class_name Util
extends RefCounted


func _should_ignore_input(event: InputEvent, filter: Filter) -> bool:
	# Se não tem filtro configurado no Resource, a regra padrão é: errou o botão, falhou.
	if filter == null: 
		return false
		
	var action_match = false
	for action in filter.filterActionName:
		if event.is_action(action):
			action_match = true
			break
			
	if filter.mode == Filter.filterMode.ONLY_ACCEPT:
		# Se é ONLY_ACCEPT (WASD) e apertou F (action_match = false), ele IGNORA o F (retorna true)
		return not action_match 
		
	elif filter.mode == Filter.filterMode.ONLY_EXCLUDE:
		# Se é ONLY_EXCLUDE (WASD) e apertou W (action_match = true), ele IGNORA o W (retorna true)
		return action_match
		
	return false
