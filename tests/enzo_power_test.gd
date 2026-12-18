extends SceneTree
const Art = preload("res://scripts/enzo_power_art.gd")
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
	for tick in range(ceili(seconds*120.0)): arena._physics_process(1.0/120.0)

func capture(path: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func run() -> void:
	for sheet in range(3):
		for index in range(8 if sheet == 2 else 16):
			var data := Art.frame_data(sheet,index)
			check(Rect2(Vector2.ZERO,Art.TEXTURES[sheet].get_size()).encloses(data["region"]),"Pose dentro da prancha")
			check(data["bounds"].size.y > 70.0 and data["bounds"].size.x > 70.0,"Figura completa da forma especial")
	var base := Art.frame_data(0,0)
	check(is_equal_approx(base["bounds"].size.y*base["scale"],339.0),"Altura canônica da transformação")
	check(Art.throw_frame(0.179) < 4,"Mão conserva a almôndega antes da soltura")
	check(Art.throw_frame(0.18) == 4,"Mão abre no mesmo instante em que o projétil nasce")
	check(Art.throw_frame(0.479) == 7,"Arremesso termina na guarda")
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.start_match(3,0,false)
	var f: ArenaFighter = arena.p1
	var form = f.enzo_form
	check(not form.toggle(f),"Sem energia não transforma")
	f.gain_skill_from_damage(40.0)
	check(is_equal_approx(f.skill_charge,20.0),"Golpes normais carregam a barra")
	check(form.toggle(f),"Transformação inicia com energia disponível")
	check(not form.begin_throw(f) and not f.begin_attack("punch_light"),"Transição bloqueia arremesso e soco")
	step(arena,1.0)
	check(form.active and is_equal_approx(f.skill_charge,18.0),"Consumo exato de 2 pontos percentuais em um segundo")
	check(form.transform_left == 0.0,"Transição termina")
	var energy: float = f.skill_charge
	f.gain_skill_from_damage(50.0)
	check(f.skill_charge == energy,"Forma ativa não recarrega a própria energia")
	arena.toggle_pause()
	var age: float = form.age
	arena._physics_process(2.0)
	check(form.age == age and f.skill_charge == energy,"Pausa congela raios, aura e consumo")
	arena.toggle_pause()
	f.skill_charge = 0.01
	step(arena,0.02)
	check(not form.active and f.skill_charge == 0.0,"Energia acaba e restaura a forma base")
	f.skill_charge = 100.0
	check(form.toggle(f),"Pode transformar novamente")
	step(arena,0.85)
	check(form.toggle(f) and not form.active,"RS alterna de volta para a forma base")
	for side in [0,1]:
		arena.start_match(3,0,false) if side == 0 else arena.start_match(0,3,false)
		f = arena.p1 if side == 0 else arena.p2
		var target: ArenaFighter = arena.p2 if side == 0 else arena.p1
		form = f.enzo_form
		var prefix := "p1_" if side == 0 else "p2_"
		f.skill_charge = 100.0
		Input.action_press(prefix+"sword")
		arena.process_player(f,prefix,1.0/120.0)
		Input.action_release(prefix+"sword")
		await process_frame
		check(form.active,"Comando de RS/teclado ativa nos dois jogadores")
		step(arena,0.85)
		f.position.x = 1500.0 if side == 0 else 1900.0
		target.position.x = 1900.0 if side == 0 else 1500.0
		f.facing = 1.0 if side == 0 else -1.0
		target.facing = -f.facing
		Input.action_press(prefix+"punch")
		arena.process_player(f,prefix,1.0/120.0)
		Input.action_release(prefix+"punch")
		await process_frame
		check(form.throw_age >= 0.0 and f.attack_time == 0.0,"X vira arremesso e não dispara soco junto")
		check(not form.begin_throw(f),"Intervalo evita repetição instantânea")
		step(arena,0.19)
		check(arena.special_projectiles.meatballs.shots.size() == 1,"Uma almôndega sai no quadro da soltura")
		var projectile: Dictionary = arena.special_projectiles.meatballs.shots[0]
		check(projectile["direction"] == f.facing,"Projétil segue orientação de P1/P2")
		step(arena,0.5)
		check(is_equal_approx(target.health,475.0),"Almôndega acerta uma vez e causa 25 dano")
		check(arena.special_projectiles.meatballs.shots.is_empty(),"Projétil desaparece após acertar")
		check(is_equal_approx(f.skill_charge,100.0-2.0*form.age),"Lançar não cobra taxa extra nem recarrega")
		f.receive_hit(8,-f.facing,false)
		check(form.active and Art.pose_for(f).x == 1,"Dor mantém aparência transformada")
		f.receive_hit(500,-f.facing,false)
		check(not form.active,"Nocaute encerra forma e aura")
	arena.start_match(3,0,false)
	f = arena.p1
	f.skill_charge = 100.0
	f.enzo_form.toggle(f)
	step(arena,0.85)
	f.position.x = 1500
	arena.p2.position.x = 1900
	arena.p2.guard = true
	Input.action_press("p2_guard")
	f.enzo_form.begin_throw(f)
	step(arena,0.8)
	Input.action_release("p2_guard")
	check(is_equal_approx(arena.p2.health,497.0),"Defesa reduz dano para três")
	f.enzo_form.begin_throw(f)
	f.receive_hit(8,-1,false)
	step(arena,0.25)
	check(arena.special_projectiles.meatballs.shots.is_empty(),"Golpe antes da soltura cancela arremesso")
	arena.restart_match()
	arena.entrance.finish()
	check(not f.enzo_form.active and f.skill_charge == 0.0 and arena.special_projectiles.meatballs.shots.is_empty(),"Revanche limpa forma, aura, energia e projéteis")
	# RS tem prioridade sobre pegar barril; o comando E de barril continua válido.
	arena.start_match(3,0,false)
	f.skill_charge = 100.0
	arena.street_props.spawn(f.position+Vector2(0,-72))
	Input.action_press("p1_grab")
	Input.action_press("p1_sword")
	arena.process_player(f,"p1_",1.0/120.0)
	Input.action_release("p1_grab")
	Input.action_release("p1_sword")
	await process_frame
	check(f.enzo_form.active and arena.street_props.held(f).is_empty(),"RS transforma mesmo perto de barril")
	f.enzo_form.stop()
	Input.action_press("p1_grab")
	arena.process_player(f,"p1_",1.0/120.0)
	Input.action_release("p1_grab")
	await process_frame
	check(not arena.street_props.held(f).is_empty(),"E ainda permite pegar barril")
	arena.start_match(3,1,false)
	f.position.x = 1500
	arena.p2.position.x = 2000
	arena.p2.skill_charge = 100.0
	arena.p2.begin_special("wall",-1)
	step(arena,0.9)
	f.skill_charge = 100.0
	f.enzo_form.toggle(f)
	step(arena,0.85)
	f.enzo_form.begin_throw(f)
	step(arena,0.19)
	var ball: Dictionary = arena.special_projectiles.meatballs.shots[0]
	var paused_at: Vector2 = ball["at"]
	arena.toggle_pause()
	arena._physics_process(1.0)
	check(ball["at"] == paused_at,"Pausa congela almôndega em voo")
	arena.toggle_pause()
	step(arena,0.7)
	check(arena.p2.health == 500.0 and arena.special_projectiles.meatballs.shots.is_empty(),"Muro do Doug bloqueia e consome almôndega")
	arena.open_selection()
	check(not f.enzo_form.active and arena.special_projectiles.meatballs.shots.is_empty(),"Seleção limpa forma e projéteis")
	arena.demo_move("special_enzo")
	check(f.identity == 3 and f.enzo_form.active,"Lista F2 permite testar a habilidade")
	if "--render" in OS.get_cmdline_user_args():
		for shot in [[0.35,"lightning"],[1.1,"aura"]]:
			arena.demo_move("special_enzo")
			step(arena,shot[0])
			arena.update_camera(0,true)
			await capture("res://tools/enzo-power-%s.png" % shot[1])
		f.position.x = 1500
		arena.p2.position.x = 2100
		f.enzo_form.begin_throw(f)
		step(arena,0.25)
		arena.update_camera(0,true)
		await capture("res://tools/enzo-power-throw.png")
	arena.queue_free()
	await process_frame
	print("PODER DO ENZO: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
