extends SceneTree
const Art = preload("res://scripts/enzo_entry_art.gd")
var checks := 0
var failures := 0

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)

func _initialize() -> void:
	call_deferred("run")

func step(arena: Node, seconds: float) -> void:
	for tick in range(ceili(seconds*120.0)):
		arena._physics_process(1.0/120.0)

func capture(path: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func run() -> void:
	check(Art.ATLAS.get_image().get_pixel(0,0).a < 0.05,"Arte com transparência")
	for index in range(8):
		var data := Art.frame_data(index)
		check(data["bounds"].size.x > 150 and data["bounds"].size.y > 100,"Oito desenhos completos")
		check(Rect2(Vector2.ZERO,Art.ATLAS.get_size()).encloses(data["region"]),"Recortes dentro do PNG")
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	var entry = arena.entrance
	arena.start_match_intro(3,2,true)
	check(entry.active and entry.actors.size() == 1 and not arena.p1.visible and arena.p2.visible,"Enzo aguarda dentro do meteoro")
	check(entry.title() == "ENZO GAMES","Título correto")
	var initial: Vector2 = arena.world_to_screen(entry.actor_point(entry.actors[0]))
	check(initial.y < -200,"Almôndega começa totalmente fora do céu")
	var supply: float = arena.street_props.supply_clock
	var position: Vector2 = arena.p1.position
	Input.action_press("p1_right")
	Input.action_press("p1_punch")
	step(arena,0.85)
	Input.action_release("p1_right")
	Input.action_release("p1_punch")
	check(entry.phase() == "meteor_fall","Fase de queda")
	check(entry.actor_point(entry.actors[0]).y > entry.actors[0].meteor_origin.y,"Almôndega desce")
	var early := Art.meteor_point(entry.actors[0],0.65).y-Art.meteor_point(entry.actors[0],0.45).y
	var late := Art.meteor_point(entry.actors[0],1.45).y-Art.meteor_point(entry.actors[0],1.25).y
	check(late > early*2.0,"Velocidade aumenta ao se aproximar do chão")
	check(arena.p1.position == position and arena.p1.attack_time == 0.0,"Comandos bloqueados durante a queda")
	check(arena.p1.health == 500 and arena.p2.health == 500,"Meteoro e CPU não causam dano na entrada")
	var age: float = entry.age
	arena.toggle_pause()
	arena._physics_process(0.5)
	check(entry.age == age,"Pausa congela meteoro e rastro")
	arena.toggle_pause()
	arena.toggle_moves()
	arena._physics_process(0.5)
	check(entry.age == age,"Consulta de golpes congela entrada")
	arena.toggle_moves()
	step(arena,0.82)
	check(entry.phase() == "meatball_crack","Almôndega racha ao atingir o chão")
	check(not is_zero_approx(entry.shake_y()),"Impacto tem tremor")
	check(is_equal_approx(Art.meteor_point(entry.actors[0],Art.IMPACT).y+Art.RADIUS,position.y),"Base da almôndega atinge o piso")
	step(arena,0.31)
	check(entry.phase() == "sauce_explosion" and not arena.p1.visible,"Molho cobre a revelação")
	step(arena,0.30)
	check(entry.phase() == "enzo_reveal" and not arena.p1.visible,"Pose de entrada revela Enzo atrás do molho")
	step(arena,0.90)
	check(arena.p1.visible and entry.actors[0].returned,"Volta ao lutador normal após o molho")
	check(arena.elapsed == 0.0 and arena.street_props.supply_clock == supply,"Relógio e reposição dos barris aguardam a apresentação")
	step(arena,0.85)
	check(not entry.active and arena.p1.visible,"Entrada termina sem lutador oculto")
	arena.start_match_intro(2,3,false)
	check(entry.actors[0].actor == arena.p2 and entry.actors[0].facing == -1.0,"P2 tem meteoro espelhado")
	check(entry.actors[0].meteor_origin.x > arena.p2.position.x,"P2 vem do céu pelo próprio lado")
	arena.start_match_intro(3,3,false)
	check(entry.actors.size() == 2,"Dois Enzos caem do céu simultaneamente")
	check(entry.actors[0].meteor_origin.x < arena.p1.position.x and entry.actors[1].meteor_origin.x > arena.p2.position.x,"Trajetórias vêm dos lados opostos")
	step(arena,0.40)
	var skip := InputEventKey.new()
	skip.physical_keycode = KEY_ENTER
	skip.pressed = true
	arena._input(skip)
	check(not entry.active and arena.p1.visible and arena.p2.visible,"Enter pula e limpa os dois meteoros")
	arena.restart_match()
	check(entry.active and entry.age == 0.0,"Revanche repete a entrada")
	step(arena,2.0)
	arena.open_selection()
	check(not entry.active and entry.actors.is_empty(),"Seleção limpa molho e meteoros")
	for rival in [0,1]:
		arena.start_match_intro(3,rival,false)
		check(entry.actors.size() == 2 and entry.title().contains("ENZO GAMES"),"Entrada conjunta com os outros personagens")
		step(arena,4.0)
		check(not entry.active and arena.p1.visible and arena.p2.visible,"Entradas conjuntas liberam os dois personagens")
	if "--render" in OS.get_cmdline_user_args():
		for shot in [[0.90,"sky"],[1.43,"fall"],[1.73,"crack"],[2.04,"sauce"],[2.27,"reveal"],[3.25,"guard"]]:
			arena.start_match_intro(3,2,false)
			step(arena,shot[0])
			arena.update_camera(0,true)
			await capture("res://tools/enzo-entry-%s.png" % shot[1])
		arena.start_match_intro(3,3,false)
		step(arena,1.43)
		arena.update_camera(0,true)
		await capture("res://tools/enzo-entry-two.png")
	arena.queue_free()
	await process_frame
	print("ENTRADA DO ENZO: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
