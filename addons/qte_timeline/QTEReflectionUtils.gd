@tool
class_name QTEReflectionUtils
extends RefCounted

static func get_all_qte_instances() -> Array[QTEComponent]:
	var instances: Array[QTEComponent] = []
	
	# Pega o registro global do Godot (onde ficam todos os class_name)
	var all_classes = ProjectSettings.get_global_class_list()
	for class_info in all_classes:
		var name_of_class = class_info["class"]
		
		# Checa se é filho (ou neto) de QTEComponent
		if _is_inheriting_from(name_of_class, "QTEComponent", all_classes):
			# Carrega o arquivo físico (.gd)
			var script = load(class_info["path"]) as GDScript
			
			if script and script.can_instantiate() and not script.is_abstract():
				var obj = script.new()
				if obj is QTEComponent:
					instances.append(obj)
					
	return instances

static func _is_inheriting_from(check_class: String, target_base: String, all_classes: Array) -> bool:
	var current_base = ""
	
	# Procura quem é a classe pai do 'check_class'
	for c in all_classes:
		if c["class"] == check_class:
			current_base = c["base"]
			break
			
	# Encontrou o pai direto!
	if current_base == target_base:
		return true
		
	# Bateu no teto da engine (classes nativas não entram na nossa busca customizada)
	elif current_base == "" or current_base == "Resource" or current_base == "Node" or current_base == "RefCounted":
		return false
		
	# Não é o pai direto, mas tem um pai. Vamos olhar o avô! (Recursão)
	else:
		return _is_inheriting_from(current_base, target_base, all_classes)
