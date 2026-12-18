extends SceneTree
const Art = preload("res://scripts/enzo_art.gd")
const Moves = preload("res://scripts/move_database.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for sheet in range(3):
		for index in range(16):
			var data := Art.frame_data(sheet,index)
			var region: Rect2 = data["region"]
			check(Rect2(Vector2.ZERO,Art.TEXTURES[sheet].get_size()).encloses(region),"Recorte dentro do PNG")
			check(data["bounds"].size.x > 0 and data["bounds"].size.y > 0,"Quadro com figura")
	for row in range(4):
		var data := Art.frame_data(1,row*4+3)
		check(is_equal_approx(data["bounds"].size.y*data["scale"],339.0),"Guarda igual ao Degustador")
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.open_selection()
	check(arena.selector.p1_choice.item_count == 8 and arena.selector.p2_choice.item_count == 8,"Oito personagens para P1 e P2")
	arena.selector.set_choices(2,0,false)
	arena.selector.change_gamepad_choice(1)
	check(arena.selector.p1_choice.selected == 3,"Controle alcança Enzo")
	arena.selector.change_gamepad_choice(1)
	check(arena.selector.p1_choice.selected == 4,"Controle alcança Agente 101")
	arena.selector.change_gamepad_choice(1)
	check(arena.selector.p1_choice.selected == 5,"Controle alcança SuperKid")
	arena.selector.change_gamepad_choice(1)
	check(arena.selector.p1_choice.selected == 6,"Controle alcança Hatsune Neves")
	arena.selector.change_gamepad_choice(1)
	check(arena.selector.p1_choice.selected == 7,"Controle alcança Gustavo Tigre")
	arena.selector.change_gamepad_choice(1)
	check(arena.selector.p1_choice.selected == 0,"Navegação dá a volta após Gustavo Tigre")
	arena.selector.set_choices(3,3,false)
	arena.selector.start_button.pressed.emit()
	check(arena.p1.identity == 3 and arena.p2.identity == 3,"Duelo Enzo contra Enzo pela seleção")
	for first in range(arena.selector.CHARACTER_COUNT):
		for second in range(arena.selector.CHARACTER_COUNT):
			arena.start_match(first,second,false)
			check(arena.p1.identity == first and arena.p2.identity == second,"Todas as combinações conservam identidades")
	var fighter: ArenaFighter = arena.p1
	arena.start_match(3,0,false)
	for row in Moves.SPECS:
		fighter.reset_at(Vector2(500,560))
		var definition := Moves.get_move(row[0],3)
		if definition["group"] == 1: fighter.position.y = 450.0
		check(fighter.begin_attack(row[0]),"Enzo executa "+row[0])
		var startup: float = fighter.move["startup"]
		var active: float = fighter.move["active"]
		check(Art.attack_frame(fighter.move,0.0) == 0,"Preparação antes do contato")
		check(Art.attack_frame(fighter.move,startup+0.001) == 1,"Extensão coincide com hitbox ativa")
		check(Art.attack_frame(fighter.move,startup+active+0.001) == 2,"Retração após contato")
		fighter.attack_time = fighter.attack_duration-startup-0.001
		var pose := Art.pose_for(fighter)
		check(pose.x in [1,2] and pose.y%4 == 1,"Ataque usa atlas próprio do Enzo")
		fighter.queue_redraw()
		await process_frame
	arena.start_match(3,0,false)
	arena.p1.position.x = 500.0
	arena.p2.position.x = 630.0
	check(arena.p1.begin_attack("punch_light"),"Soco inicia em partida")
	for tick in range(18): arena._physics_process(1.0/60.0)
	check(arena.p2.health < ArenaFighter.MAX_HEALTH,"Soco do Enzo causa dano real")
	check(arena.p1.skill_charge > 0.0,"Golpe normal carrega energia para a transformação")
	fighter.reset_at(Vector2(500,560))
	fighter.advance(0.01,0.0,false,true,false)
	check(Art.pose_for(fighter) == Vector2i(0,14),"Defesa alta própria")
	fighter.reset_at(Vector2(500,560))
	fighter.advance(0.5,0.0,false,true,true)
	check(Art.pose_for(fighter) == Vector2i(0,15),"Defesa baixa própria")
	fighter.reset_at(Vector2(500,560))
	fighter.advance(0.1,1.0,false,false,false)
	check(Art.pose_for(fighter).y in [4,5,6,7],"Caminhada própria")
	fighter.advance(0.01,0.0,true,false,false)
	check(not fighter.grounded() and Art.pose_for(fighter).y in [8,9,10,11],"Salto próprio")
	fighter.reset_at(Vector2(500,560))
	fighter.skill_charge = 100.0
	for kind in ["gun","bomb","wall","bread"]:
		check(not fighter.begin_special(kind),"Enzo recusa especial "+kind)
	check(not fighter.toggle_sword(),"Enzo recusa espada")
	fighter.reset_at(Vector2(500,560))
	arena.street_props.spawn(Vector2(500,488))
	check(arena.street_props.interact(fighter),"Enzo pega barril")
	for tick in range(40): arena._physics_process(1.0/60.0)
	check(not arena.street_props.held(fighter).is_empty(),"Barril permanece nas mãos")
	check(arena.street_props.interact(fighter),"Enzo arremessa barril")
	for tick in range(40): arena._physics_process(1.0/60.0)
	check(arena.street_props.held(fighter).is_empty(),"Barril sai das mãos ao arremessar")
	arena.start_match(0,3,true)
	for tick in range(120): arena._physics_process(1.0/60.0)
	check(arena.p2.identity == 3 and arena.p2.special_kind.is_empty(),"CPU joga como Enzo sem especiais")
	arena.start_match(3,0,false)
	arena.p2.receive_hit(500,1,false,200,-220,true)
	arena.winner = "ENZO GAMES VENCEU"
	arena.begin_victory()
	check(arena.victory.title == "ENZO GAMES" and not arena.victory.car_mode and not arena.victory.gaming_mode,"Vitória do Enzo usa nome e não toma animações alheias")
	arena.restart_match()
	arena.entrance.finish()
	check(arena.p1.identity == 3 and arena.p1.health == 500,"Revanche conserva Enzo")
	arena.open_selection()
	check(arena.selector.p1_choice.selected == 3,"Voltar conserva Enzo na seleção")
	if "--render-enzo" in OS.get_cmdline_user_args():
		arena.selector.set_choices(3,0,false)
		arena.selector.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tools/enzo-selection.png")
		arena.start_match(3,0,false)
		arena.update_camera(0.0,true)
		arena.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tools/enzo-match.png")
	print("ENZO: %d verificações, %d falhas" % [checks,failures])
	arena.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
