extends SceneTree
var failures: int = 0
var checks: int = 0
var arena

func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func setup(direction: float = 1.0, distance: float = 220.0) -> void:
	for prefix in ["p1_","p2_"]:
		for action in ["left","right","duck","guard"]: Input.action_release(prefix+action)
	arena.start_match(2,1,false)
	arena.p1.position.x = 1800
	arena.p2.position.x = 1800+direction*distance
	arena.p1.facing = direction
	arena.p2.facing = -direction
	arena.p1.skill_charge = 100
	arena.pad_transition_delay = 0.0
	arena.paused = false
	arena.update_camera(0.0,true)

func step(seconds: float) -> void:
	for index in range(ceili(seconds*120.0)):
		arena._physics_process(1.0/120.0)

func run() -> void:
	arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.selector.set_choices(2,2,false)
	check(arena.selector.p1_choice.item_count == arena.selector.CHARACTER_COUNT,"Elenco completo na seleção")
	arena.selector.change_gamepad_choice(1)
	check(arena.selector.p1_choice.selected == 3,"Navegação passa do Homem Pão ao Enzo")
	arena.selector.change_gamepad_choice(-1)
	check(arena.selector.p1_choice.selected == 2,"Navegação chega ao Homem Pão")
	arena.start_match(2,2,false)
	check(arena.p1.identity == 2 and arena.p2.identity == 2,"Pão nos dois lados")
	check(arena.fighter_name(arena.p1) == "HOMEM PÃO","Nome correto")
	for sheet in arena.p1.BreadArt.TEXTURES:
		var count := 6 if sheet in ["special","victory"] else (8 if sheet in ["idle","walk"] else 12)
		for frame in range(count):
			var data: Dictionary = arena.p1.BreadArt.frame_data(sheet,frame)
			check(data["bounds"].size.x > 30 and data["bounds"].size.y > 30,"Recorte válido %s %d" % [sheet,frame])
	setup()
	for row in arena.Moves.SPECS:
		arena.p1.reset_at(Vector2(1800,560 if row[2] != 1 else 430))
		check(arena.p1.begin_attack(row[0]),"Golpe disponível: "+row[0])
		arena.p1.attack_time = arena.p1.attack_duration-float(arena.p1.move["startup"])
		var pose: Array = arena.p1.BreadArt.pose_for(arena.p1)
		check(arena.p1.BreadArt.TEXTURES.has(pose[0]),"Arte do golpe: "+row[0])
	for direction in [-1.0,1.0]:
		setup(direction)
		check(arena.p1.begin_special("bread",direction),"Especial nos dois lados")
		check(arena.p1.skill_charge == 75,"Especial custa 25%")
		step(1.0)
		check(arena.p2.health == 455,"Especial acerta uma vez por 45")
		check(arena.p1.skill_charge == 75,"Especial não recarrega barra")
		check(arena.p1.special_kind.is_empty(),"Especial termina")
	setup()
	Input.action_press("p2_guard")
	step(0.05)
	arena.p1.begin_special("bread",1)
	step(1.0)
	check(is_equal_approx(arena.p2.health,494.6),"Defesa reduz dano do especial uma vez")
	check(not arena.p2.falling,"Especial bloqueado não derruba")
	setup()
	Input.action_press("p1_duck")
	step(0.06)
	Input.action_release("p1_duck")
	Input.action_press("p1_right")
	step(0.02)
	check(arena.p1.special_kind == "bread","Comando baixo-direção ativa especial do pão")
	setup()
	arena.p1.begin_special("bread",1)
	arena.p1.receive_hit(8,-1,false)
	step(1.0)
	check(arena.p2.health == 500,"Golpe interrompe preparação antes da onda")
	setup(1,500)
	arena.p1.begin_special("bread",1)
	step(1.0)
	check(arena.p2.health == 500,"Especial respeita alcance")
	setup()
	arena.p1.skill_charge = 24.9
	check(not arena.p1.begin_special("bread",1),"Sem barra não ativa")
	arena.p1.skill_charge = 100
	check(not arena.p1.begin_special("gun",1),"Pão não recebe tiro do Degustador")
	check(not arena.p1.toggle_sword(),"Pão não recebe espada do Doug")
	arena.p1.position.y = 400
	check(not arena.p1.begin_special("bread",1),"Especial exige chão")
	setup()
	var old_clock: float = arena.p1.clock
	step(0.2)
	check(arena.p1.clock > old_clock,"Relógio da animação avança")
	arena.paused = true
	old_clock = arena.p1.clock
	step(0.2)
	check(arena.p1.clock == old_clock,"Pausa congela a animação")
	arena.paused = false
	arena.p2.health = 0
	arena.winner = "HOMEM PÃO VENCEU"
	arena.begin_victory()
	check(arena.p1.visible and arena.victory.phase() == "name","Vitória do pão mantém lutador na arena, sem pose")
	arena.victory.advance(0.5)
	check(arena.victory.get_child_count() == 0 and arena.p1.visible,"Vitória não cria animação extra")
	arena.reset_match()
	check(arena.p1.visible and not arena.victory.active,"Revanche conserva lutador visível")
	if "--capture-bread-smooth" in OS.get_cmdline_user_args():
		setup(1,500)
		for index in range(24):
			if index == 12: Input.action_press("p1_right")
			step(1.0/12.0)
			await process_frame
			await RenderingServer.frame_post_draw
			get_root().get_texture().get_image().save_png("res://drafts/homem-pao-v1/game-smooth-%02d.png" % index)
		Input.action_release("p1_right")
		arena.open_selection()
		arena.selector.set_choices(2,1,false)
		await process_frame
		await RenderingServer.frame_post_draw
		get_root().get_texture().get_image().save_png("res://preview-homem-pao-selection.png")
	print("HOMEM PÃO: %d verificações, %d falhas" % [checks,failures])
	arena.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
