extends SceneTree
var arena
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func setup(direction: float = 1.0) -> void:
	for prefix in ["p1_","p2_"]:
		for action in ["jump","punch_medium","left","right","guard"]:
			Input.action_release(prefix+action)
	arena.start_match(0,1,false)
	arena.pad_transition_delay = 0
	arena.p1.position.x = 1800
	arena.p2.position.x = 1800+direction*340
	arena.p1.facing = direction
	arena.p1.skill_charge = 100

func simulate(seconds: float) -> void:
	for i in range(roundi(seconds*120)):
		arena._physics_process(1.0/120)

func run() -> void:
	arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	var bombs = arena.special_projectiles.point_bombs
	if "--bomb-preview" in OS.get_cmdline_user_args():
		setup()
		arena.p1.begin_special("bomb",1)
		simulate(0.25)
		arena.update_camera(0.0,true)
		arena.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/bomb-throw.png")
		simulate(0.7)
		arena.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/bomb-ground.png")
		bombs.update(arena,2.0)
		arena.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/bomb-explosion.png")
		quit()
		return
	for direction in [-1.0,1.0]:
		setup(direction)
		check(arena.p1.begin_special("bomb",direction),"Lança nos dois lados")
		check(arena.p1.skill_charge == 75,"Custa 25%")
		simulate(0.9)
		check(arena.p1.special_kind.is_empty() and bombs.bombs.size() == 1,"Libera controle e mantém bomba")
		check(arena.p2.health == 500,"Não acerta durante voo ou aterrissagem")
		var remaining: float = 2.0-bombs.bombs[0].fuse
		bombs.update(arena,remaining-0.001)
		check(bombs.bombs.size() == 1 and arena.p2.health == 500,"Espera dois segundos completos no chão")
		bombs.update(arena,0.002)
		check(bombs.bombs.is_empty() and arena.p2.health == 460,"Explode uma vez e causa 40 de dano")
		check(arena.p1.health == 500 and arena.p1.skill_charge == 75,"Sem autoacerto nem recarga de especial")
	setup()
	arena.p1.begin_special("bomb",1)
	simulate(0.9)
	var fuse: float = bombs.bombs[0].fuse
	arena.paused = true
	arena._physics_process(3)
	check(bombs.bombs[0].fuse == fuse,"Pausa congela pavio")
	arena.paused = false
	arena.reset_match()
	check(bombs.bombs.is_empty() and bombs.bursts.is_empty(),"Revanche limpa bombas e explosões")
	setup()
	arena.p1.skill_charge = 24
	check(not arena.p1.begin_special("bomb") and arena.p1.skill_charge == 24,"Sem energia não cobra")
	arena.p2.skill_charge = 100
	check(not arena.p2.begin_special("bomb"),"Exclusivo do Degustador")
	setup()
	arena.p1.begin_special("bomb",1)
	arena.p1.receive_hit(8,-1,false)
	simulate(0.5)
	check(bombs.bombs.is_empty(),"Interrompe antes da soltura")
	setup()
	Input.action_press("p1_jump")
	Input.action_press("p1_punch_medium")
	arena.process_player(arena.p1,"p1_",0.02)
	check(arena.p1.special_kind == "bomb" and arena.p1.grounded() and arena.p1.attack_time == 0,"A+Y tem prioridade sobre salto e soco")
	Input.action_release("p1_jump")
	Input.action_release("p1_punch_medium")
	simulate(0.9)
	arena.p2.position.x = 2800
	bombs.update(arena,2.1)
	check(arena.p2.health == 500,"Fora do raio não recebe dano")
	setup()
	arena.p1.begin_special("bomb",1)
	simulate(0.9)
	Input.action_press("p2_guard")
	arena.p2.advance(0.01,0,false,true,false)
	bombs.update(arena,2.1)
	check(is_equal_approx(arena.p2.health,495.2),"Defesa reduz dano da explosão")
	Input.action_release("p2_guard")
	arena.demo_move("special_bomb")
	check(arena.p1.special_kind == "bomb","Manual demonstra a habilidade")
	for slot in [0,1]:
		setup()
		if slot == 1:
			arena.start_match(1,0,false)
			arena.pad_transition_delay = 0
		var fighter = arena.p1 if slot == 0 else arena.p2
		var prefix := "p%d_" % (slot+1)
		fighter.skill_charge = 100
		arena.gamepads.slots[slot] = 6
		arena.gamepads.rebuild_bindings()
		for button in [JOY_BUTTON_A,JOY_BUTTON_Y]:
			var event := InputEventJoypadButton.new()
			event.device = 6
			event.button_index = button
			event.pressed = true
			Input.parse_input_event(event)
		await process_frame
		arena.process_player(fighter,prefix,0.02)
		check(fighter.special_kind == "bomb" and fighter.grounded(),"Eventos A+Y do controle ativam em P1 e P2")
		for i in range(120): arena.process_player(fighter,prefix,1.0/120)
		check(fighter.skill_charge == 75,"Segurar combinação não cobra de novo")
		for button in [JOY_BUTTON_A,JOY_BUTTON_Y]:
			var event := InputEventJoypadButton.new()
			event.device = 6
			event.button_index = button
			Input.parse_input_event(event)
		await process_frame
		arena.gamepads.slots[slot] = -1
		arena.gamepads.rebuild_bindings()
	for i in range(8):
		var data: Dictionary = arena.p1.SpecialAnimation.frame_data("bomb",i)
		check(data.bounds.size.y > 100,"Arte completa em cada quadro")
	arena.queue_free()
	await process_frame
	print("BOMBA DE PONTO: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
