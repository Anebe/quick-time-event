extends GutTest

# --- FUNÇÃO AUXILIAR ---
# Cria um evento de input falso para não repetirmos código nos testes
func create_action_event(action_name: StringName, is_pressed: bool = true) -> InputEventAction:
	var event = InputEventAction.new()
	event.action = action_name
	event.pressed = is_pressed
	return event

# --- TESTES UNITÁRIOS ---
func callback(qte):
	print(1)
func test_tap_success_on_correct_action():
	# 1. Preparar (Arrange)
	var mechanic = TapMechanic.new()
	mechanic.action_names.clear()
	mechanic.action_names.append(&"ui_accept")
	
	var runner = mechanic.create_runner(callback,callback,callback)
	watch_signals(runner) # Diz ao GUT para monitorar os sinais
	
	# 2. Agir (Act) - Simulamos o jogador apertando a tecla certa
	runner.check_input(create_action_event(&"ui_accept"))
	
	# 3. Verificar (Assert)
	assert_true(runner.is_stop, "O Runner deveria ter finalizado.")
	assert_signal_emitted(runner, "success", "Deveria ter emitido o sinal de sucesso.")

func test_tap_fail_on_wrong_action():
	# 1. Preparar
	var mechanic = TapMechanic.new()
	mechanic.action_names.clear()
	mechanic.action_names.append(&"ui_accept")
	mechanic.fail_on_wrong_input = true # Configurado para punir erros
	mechanic.stop_on_fail = true
	var runner = mechanic.create_runner(callback,callback,callback)
	watch_signals(runner)
	
	# 2. Agir - Jogador esbarra na tecla errada
	runner.check_input(create_action_event(&"ui_cancel"))
	
	# 3. Verificar
	assert_true(runner.is_stop, "O Runner deveria ter finalizado na falha.")
	assert_signal_emitted(runner, "fail", "Deveria ter emitido o sinal de falha.")

func test_tap_ignores_wrong_action_when_configured():
	# 1. Preparar
	var mechanic = TapMechanic.new()
	mechanic.action_names.clear()
	mechanic.action_names.append(&"ui_accept")
	mechanic.fail_on_wrong_input = false # Configurado para PERDOAR erros
	
	var runner = mechanic.create_runner(callback,callback,callback)
	watch_signals(runner)
	
	# 2. Agir - Jogador esbarra na tecla errada
	runner.check_input(create_action_event(&"ui_cancel"))
	
	# 3. Verificar
	assert_false(runner.is_stop, "O Runner NÃO deveria ter finalizado, pois o erro foi perdoado.")
	assert_signal_not_emitted(runner, "fail", "NÃO deveria emitir falha.")

func test_tap_success_with_multiple_actions():
	# 1. Preparar - QTE exige dois botões ao mesmo tempo
	var mechanic = TapMechanic.new()
	mechanic.action_names.clear()
	mechanic.action_names.append(&"ui_accept")
	mechanic.action_names.append(&"ui_cancel")
	var runner = mechanic.create_runner(callback,callback,callback)
	watch_signals(runner)
	
	# 2. Agir - Jogador aperta só o primeiro botão
	runner.check_input(create_action_event(&"ui_accept"))
	
	# 3. Verificar Parcial
	assert_false(runner.is_stop, "Não deve finalizar só com o primeiro botão.")
	assert_signal_not_emitted(runner, "success", "Não deve dar sucesso ainda.")
	
	# 4. Agir - Jogador aperta o segundo botão
	runner.check_input(create_action_event(&"ui_cancel"))
	
	# 5. Verificar Final
	assert_true(runner.is_stop, "Agora sim o Runner deve finalizar.")
	assert_signal_emitted(runner, "success", "Deveria emitir sucesso após os dois botões.")
