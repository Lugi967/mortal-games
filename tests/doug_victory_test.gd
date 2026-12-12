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

func win(p1_wins: bool, from_right: bool = false) -> void:
	arena.start_match(1,1,false)
	var winner = arena.p1 if p1_wins else arena.p2
	var loser = arena.p2 if p1_wins else arena.p1
	winner.position.x = 1900 if from_right else 1690
	loser.position.x = 1690 if from_right else 1900
	arena.update_camera(0.0,true)
	winner.skill_charge = 100
	winner.toggle_sword()
	loser.receive_hit(500,1,false,200,-220,true)
	simulate(0.02)

func run() -> void:
	arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	var art = arena.victory.DougArt
	var image: Image = art.ATLAS.get_image()
	for frame in range(6):
		var data: Dictionary = art.frame_data(frame)
		check(data["bounds"].size.x > 500 and data["bounds"].size.y > 200,"Cena tem personagem e equipamentos completos")
		check(data["scale"] == art.frame_data(1)["scale"],"Sentar mantém escala do personagem e da TV")
		var corner: Vector2i = Vector2i(data["region"].position)+Vector2i(2,2)
		check(image.get_pixelv(corner).a < 0.4,"Fundo de cada quadro realmente transparente")
	win(true)
	check(arena.victory.gaming_mode and not arena.victory.car_mode,"Doug inicia vitória de videogame sem Onix")
	check(arena.victory.actor == arena.p1 and not arena.p1.visible,"Vencedor real é substituído pelo ator da cena")
	check(arena.p2.visible and arena.p2.health == 0,"Derrotado continua visível")
	check(not arena.p1.sword_active and arena.p1.skill_charge > 99.8,"Fim da luta desliga espada imediatamente")
	var final_charge: float = arena.p1.skill_charge
	simulate(0.5)
	check(arena.p1.skill_charge == final_charge,"Cena de vitória não consome energia")
	check(arena.victory.title == "DOUG XBOX" and not arena.status_panel.visible,"Nome dourado substitui painel central")
	check(arena.victory.retreat_direction == -1 and arena.victory.gaming_point.x < arena.victory.start_point.x,"Doug à esquerda se afasta para esquerda")
	for entry in [[0.2,"celebrate"],[1.0,"retreat"],[2.1,"summon_setup"],[3.1,"sit"],[4.1,"controller"],[5.0,"gaming"],[20.0,"gaming"]]:
		arena.victory.age = entry[0]
		check(arena.victory.phase() == entry[1],"Vitória passa por "+entry[1])
	for entry in [[2.0,0],[2.6,1],[3.1,2],[3.5,3],[4.1,4],[4.8,5]]:
		arena.victory.age = entry[0]
		check(arena.victory.doug_frame() == entry[1],"Pose correta da invocação até controle")
	for tick in range(24,65):
		arena.victory.age = tick/12.0
		var first: int = arena.victory.doug_frame()
		arena.victory.age += 1.0/24.0
		check(arena.victory.doug_frame() == first,"Desenho da vitória permanece por dois quadros")
	arena.victory.age = 0.4
	check(arena.victory.doug_position().is_equal_approx(arena.victory.start_point),"Caminhada parte da posição real")
	arena.victory.age = 1.9
	check(arena.victory.doug_position().is_equal_approx(arena.victory.gaming_point),"Caminhada termina junto da cadeira")
	arena.victory.age = 2.2
	var before: float = arena.victory.age
	arena.toggle_pause()
	simulate(0.5)
	check(arena.victory.age == before,"Pausa congela a vitória do Doug")
	arena.toggle_pause()
	simulate(4.0)
	check(arena.victory.phase() == "gaming" and arena.p2.fall_frame() == 4,"Doug joga enquanto derrotado termina de cair")
	check(arena.p1.health == 500 and arena.p2.health == 0,"Cena não altera a vida")
	arena.reset_match()
	check(not arena.victory.active and not arena.victory.gaming_mode and arena.p1.visible and arena.p2.visible,"Revanche remove equipamentos e restaura os dois atores")
	win(false,true)
	check(arena.victory.actor == arena.p2 and not arena.p2.visible and arena.p1.visible,"Doug celebra como P2, inclusive em espelho")
	check(arena.victory.retreat_direction == 1 and arena.victory.gaming_point.x > arena.victory.start_point.x,"Doug à direita se afasta para direita e espelha TV")
	arena.open_selection()
	check(not arena.victory.active and not arena.p1.visible and not arena.p2.visible,"Seleção cancela cena e oculta atores")
	arena.demo_move("victory_doug")
	check(arena.victory.gaming_mode and arena.victory.actor == arena.p1 and not arena.cpu,"F2 inicia demonstração correta sem CPU")
	arena.start_match(0,1,false)
	arena.p2.receive_hit(500,1,false)
	simulate(0.02)
	check(arena.victory.car_mode and not arena.victory.gaming_mode,"Vitória do Degustador continua usando Onix")
	arena.start_match(1,0,false)
	arena.p1.receive_hit(500,-1,false)
	arena.p2.receive_hit(500,1,false)
	simulate(0.02)
	check(not arena.victory.gaming_mode and arena.victory.actor == null,"Empate não invoca equipamentos do Doug")
	arena.queue_free()
	await process_frame
	print("VITÓRIA DO DOUG: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
