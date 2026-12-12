extends SceneTree
var checks: int = 0
var failures: int = 0
var arena

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func simulate(seconds: float) -> void:
	for step in range(ceili(seconds*120.0)):
		arena._physics_process(1.0/120.0)

func run() -> void:
	arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	for kind in ["car","boarding"]:
		var texture: Texture2D = arena.victory.Art.CAR if kind == "car" else arena.victory.Art.BOARDING
		check(texture.get_image().get_pixel(4,4).a < 0.4,"Arte de vitória transparente")
		for frame in range(4):
			var data: Dictionary = arena.victory.Art.frame_data(kind,frame)
			check(data["bounds"].size.x > 100 and data["bounds"].size.y > 100,"Desenho completo na sequência")
			check(data["scale"] == arena.victory.Art.frame_data(kind,0)["scale"],"Escala comum entre estados da vitória")
	arena.start_match(0,1,false)
	check(not arena.victory.active,"Vitória não aparece durante luta")
	arena.p1.position.x = 500
	arena.p2.position.x = 630
	arena.p2.health = 1
	arena.p1.begin_attack("punch_light")
	simulate(0.5)
	check(arena.victory.active and arena.victory.car_mode,"Vitória real do Degustador inicia cena com Onix")
	check(arena.victory.title == "DEGUSTADOR DA NOITE","Anúncio usa nome completo do vencedor")
	check(not arena.status_panel.visible,"Painel branco de resultado não aparece")
	check(not arena.p1.visible and arena.p2.visible,"Vencedor passa à animação, derrotado continua visível")
	var health_before: float = arena.p2.health
	for entry in [[0.2,"celebrate"],[0.8,"arrival"],[2.3,"approach"],[3.6,"boarding"],[4.3,"boarding"],[4.8,"door_closed"],[5.6,"departure"],[7.0,"done"]]:
		arena.victory.age = entry[0]
		check(arena.victory.phase() == entry[1],"Sequência passa por "+entry[1])
	arena.victory.age = 0.5
	check(arena.victory.car_position().x < -300,"Onix chega de fora da tela")
	arena.victory.age = 2.5
	check(arena.victory.car_position().x == arena.victory.CAR_PARK and arena.victory.car_frame() == 1,"Carro estaciona e abre porta")
	arena.victory.age = 4.3
	check(arena.victory.car_frame() == 2,"Novo modelo reúne Degustador entrando, porta e carro")
	arena.victory.age = 4.8
	check(arena.victory.car_frame() == 3,"Porta fecha com motorista visível")
	var before: float = arena.victory.age
	arena.toggle_pause()
	simulate(0.5)
	check(arena.victory.age == before,"Pausa congela vitória")
	check(arena.status_panel.visible and arena.status_title.text == "PAUSADO","Pausa mantém painel próprio")
	arena.toggle_pause()
	simulate(0.1)
	check(arena.victory.age > before,"Retomar continua sequência")
	simulate(3.0)
	check(arena.victory.car_position().x > 1600 and arena.victory.title == "DEGUSTADOR DA NOITE","Carro sai e nome dourado permanece")
	check(arena.p2.health == health_before and arena.p2.fall_frame() == 4 and arena.p2.grounded(),"Cena não causa dano e permite completar nocaute")
	arena.reset_match()
	check(not arena.victory.active and arena.p1.visible and arena.p2.visible,"Revanche restaura lutadores e remove cena")
	check(arena.p1.health == 500 and arena.p2.health == 500,"Revanche restaura vida")
	arena.start_match(1,0,false)
	arena.p1.receive_hit(500,-1,false)
	simulate(0.1)
	check(arena.victory.car_mode and arena.victory.actor == arena.p2,"Degustador também celebra quando ganha como P2")
	arena.open_selection()
	check(not arena.victory.active and not arena.p1.visible and not arena.p2.visible,"Voltar à seleção remove vitória e oculta atores")
	arena.start_match(1,0,false)
	arena.p2.receive_hit(500,1,false)
	simulate(0.1)
	check(arena.victory.title == "DOUG XBOX" and not arena.victory.car_mode,"Vitória do Doug mostra o nome dele sem o Onix")
	check(not arena.p1.visible and arena.victory.gaming_mode and not arena.status_panel.visible,"Doug passa à animação com cadeira e TV sem painel de resultado")
	arena.start_match(0,1,false)
	arena.p1.receive_hit(500,-1,false)
	arena.p2.receive_hit(500,1,false)
	simulate(0.1)
	check(arena.victory.title == "EMPATE" and not arena.victory.car_mode,"Empate não seleciona vencedor nem carro")
	arena.demo_move("victory_onix")
	check(arena.victory.active and arena.victory.car_mode,"Demonstração abre sequência completa")
	arena.queue_free()
	await process_frame
	print("VITÓRIA: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
