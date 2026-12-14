extends SceneTree
var arena
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func setup(direction: float = 1) -> void:
	arena.start_match(1,0,false)
	arena.pad_transition_delay = 0
	arena.p1.position.x = 1800
	arena.p2.position.x = 1800+direction*400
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
	var walls = arena.special_projectiles.block_walls
	var buffer = load("res://scripts/special_input.gd").new()
	buffer.update(0.01,true,0)
	check(buffer.update(0.1,true,0,true).is_empty(),"Segurar baixo não equivale a dois toques")
	buffer.reset()
	buffer.update(0.01,true,0)
	buffer.update(0.08,false,0)
	buffer.update(0.08,true,0)
	check(buffer.update(0.08,false,0,true).get("kind") == "wall","Baixo baixo B após soltar baixo")
	check(buffer.update(0.01,false,0,true).is_empty(),"Sequência consumida")
	buffer.reset()
	buffer.update(0.01,true,0)
	buffer.update(0.1,false,0)
	buffer.update(0.5,true,0)
	check(buffer.update(0.01,true,0,true).is_empty(),"Intervalo longo rejeitado")
	for direction in [-1.0,1.0]:
		setup(direction)
		check(arena.p1.begin_special("wall",direction),"Doug cria para ambos os lados")
		check(arena.p1.skill_charge == 75,"Custo de 25%")
		simulate(0.25)
		check(walls.walls.is_empty(),"Preparação antes do primeiro bloco")
		simulate(0.65)
		check(walls.walls.size() == 1 and arena.p1.special_kind.is_empty(),"Um muro e controle liberado")
		var wall: Dictionary = walls.walls[0]
		check(is_equal_approx(wall.at.x,1800+170*direction),"Muro na frente do lançador")
		var health: float = arena.p1.health
		var hit := {"damage":20.0,"push":400.0,"lift":0.0,"down":false,"type":"mid","special":true,"direction":-direction,"name":"Teste"}
		check(arena.resolve_hit(arena.p2,arena.p1,hit) and arena.p1.health == health,"Escudo bloqueia dano integralmente")
		arena.special_projectiles.spawn(arena.p2,arena.p1)
		arena.special_projectiles.shots[0].at = wall.at+Vector2(direction*90,-192)
		arena.special_projectiles.shots[0].previous = arena.special_projectiles.shots[0].at
		arena.special_projectiles.shots[0].velocity = Vector2(-direction*1400,0)
		arena.special_projectiles.update(arena,0.15)
		check(arena.special_projectiles.shots.is_empty() and arena.p1.health == health,"Muro consome bala antes de atingir Doug")
		arena.p2.position.x = wall.at.x
		walls.update(arena,0.001)
		check(not arena.p2.hurt_rect().intersects(walls.wall_rect(wall)),"Adversário não atravessa o muro")
		check(not walls.blocks_segment(arena.p1,wall.at-Vector2(200,200),wall.at+Vector2(200,-200)),"Não bloqueia ataques do próprio dono")
		check(not walls.blocks_segment(arena.p2,wall.at+Vector2(200,-400),wall.at+Vector2(-200,-400)),"Permite passar por cima")
		arena.paused = true
		var age: float = wall.age
		arena._physics_process(1)
		check(wall.age == age,"Pausa congela duração")
		arena.paused = false
		walls.update(arena,3.0-wall.age-0.001)
		check(walls.walls.size() == 1,"Dura três segundos completos")
		walls.update(arena,0.002)
		check(walls.walls.is_empty(),"Expira após três segundos")
		arena.resolve_hit(arena.p2,arena.p1,hit)
		check(arena.p1.health == health-20,"Volta a receber dano depois da expiração")
	setup()
	arena.p1.skill_charge = 24
	check(not arena.p1.begin_special("wall") and arena.p1.skill_charge == 24,"Sem barra não cobra")
	check(not arena.p2.begin_special("wall"),"Exclusivo de Doug")
	setup()
	arena.p1.begin_special("wall")
	arena.p1.receive_hit(8,-1,false)
	simulate(0.5)
	check(walls.walls.is_empty(),"Acerto interrompe antes da criação")
	for slot in [0,1]:
		setup()
		if slot == 1:
			arena.start_match(0,1,false)
			arena.pad_transition_delay = 0
		var fighter = arena.p1 if slot == 0 else arena.p2
		fighter.skill_charge = 100
		var prefix := "p%d_" % (slot+1)
		arena.gamepads.slots[slot] = 6
		arena.gamepads.rebuild_bindings()
		for pressed in [true,false,true]:
			var event := InputEventJoypadButton.new()
			event.device = 6
			event.button_index = JOY_BUTTON_DPAD_DOWN
			event.pressed = pressed
			Input.parse_input_event(event)
			await process_frame
			arena.process_player(fighter,prefix,0.08)
		var button := InputEventJoypadButton.new()
		button.device = 6
		button.button_index = JOY_BUTTON_B
		button.pressed = true
		Input.parse_input_event(button)
		await process_frame
		arena.process_player(fighter,prefix,0.08)
		check(fighter.special_kind == "wall" and fighter.attack_time == 0,"Baixo baixo B real tem prioridade sobre chute em P1 e P2")
		check(fighter.skill_charge == 75,"Controle cobra uma vez")
		for action in ["duck","kick"]: Input.action_release(prefix+action)
		arena.gamepads.slots[slot] = -1
		arena.gamepads.rebuild_bindings()
	arena.demo_move("special_wall")
	check(arena.p1.special_kind == "wall","Manual demonstra muro")
	simulate(0.9)
	arena.reset_match()
	check(walls.walls.is_empty(),"Revanche limpa muro")
	if "--wall-preview" in OS.get_cmdline_user_args():
		arena.demo_move("special_wall")
		simulate(0.45)
		arena.update_camera(0,true)
		arena.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tools/wall-building.png")
		simulate(0.5)
		arena.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tools/wall-complete.png")
	arena.queue_free()
	await process_frame
	print("MURO DE BLOCOS: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
