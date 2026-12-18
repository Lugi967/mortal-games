extends SceneTree
var failures := 0
var arena: Node
const DT := 1.0/120.0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func step(ticks: int) -> void:
	for i in range(ticks): arena._physics_process(DT)

func capture(label: String) -> void:
	if "--render-skills" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/skill-"+label+".png")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.start_match(4,3,false)
	var a: ArenaFighter = arena.p1
	var b: ArenaFighter = arena.p2
	a.skill_charge = 34.99
	check(not a.begin_special("hook"),"Bloqueia gancho sem carga")
	a.skill_charge = 99.99
	check(not a.begin_special("sleep"),"Bloqueia sono sem carga")
	a.skill_charge = 35
	check(a.begin_special("hook") and a.skill_charge == 0,"Gancho com exatamente 35%")
	for side in [1,2]:
		arena.start_match(4,4,false)
		var owner := a if side == 1 else b
		var target := b if side == 1 else a
		owner.skill_charge = 100
		var action := "p%d_duck" % side
		Input.action_press(action)
		step(6)
		Input.action_release(action)
		step(8)
		Input.action_press(action)
		step(3)
		Input.action_release(action)
		check(owner.special_kind == "hook" and owner.skill_charge == 65,"Duplo baixo e custo")
		step(90)
		if side == 1: await capture("gancho")
		step(62)
		check(absf(owner.position.x-target.position.x) <= owner.body_radius()+target.body_radius()+1,"Puxão")
		step(95)
		check(target.health == 482 and owner.skill_charge == 65,"Um golpe pesado sem recarga")
	for i in range(arena.selector.CHARACTER_COUNT):
		arena.start_match(4,i,false)
		a.skill_charge = 100
		var key := "p1_agent_key" if i%2 == 0 else "p1_agent_pad"
		Input.action_press(key)
		step(75)
		check(a.skill_charge == 100 and a.attack_time == 0,"Aguarda 0,7s")
		step(12)
		Input.action_release(key)
		# Encerrar o quadro do botão antes de simular os próximos ticks.
		await process_frame
		check(a.special_kind == "sleep" and a.skill_charge == 0,"Sono gasta 100")
		step(85)
		if i == 0: await capture("voo")
		step(180)
		check(b.sleep_age > 0 and b.health == 500,"Sono sem dano")
		await capture("sono%d" % i)
		var initial := b.position
		b.advance(DT,1,true,true,true)
		check(b.position == initial and b.sleep_age >= 0 and not b.begin_attack("punch"),"Sono impede ações")
		a.position.x = b.position.x-a.body_radius()-b.body_radius()
		check(a.begin_attack("kick_light"),"Início do chute %d" % i)
		step(95)
		check(b.sleep_age < 0 and b.health == 487,"Chute acorda")
		b.fall_asleep()
		a.position.x = b.position.x-a.body_radius()-b.body_radius()
		check(a.begin_attack("punch_light"),"Início do soco %d" % i)
		step(30)
		check(b.sleep_age < 0 and b.health == 479,"Soco acorda")
	arena.start_match(4,0,false)
	a.skill_charge = 100
	Input.action_press("p1_agent_pad")
	step(9)
	await process_frame
	Input.action_release("p1_agent_pad")
	step(1)
	check(a.attack == "punch_medium" and a.skill_charge == 100,"Toque curto preservado")
	arena.start_match(4,4,false)
	a.skill_charge = 100
	b.skill_charge = 100
	a.begin_special("sleep")
	b.begin_special("sleep")
	step(160)
	check(a.sleep_age >= 0 and b.sleep_age >= 0,"Granadas cruzadas adormecem ambos")
	step(600)
	check(a.sleep_age < 0 and b.sleep_age < 0,"Granadas cruzadas não travam o duelo")
	b.fall_asleep()
	b.receive_hit(0,1,false,0)
	check(b.sleep_age == 0,"Sem perda de vida não acorda")
	arena.paused = true
	step(120)
	check(b.sleep_age == 0,"Pausa congela o sono")
	arena.paused = false
	step(599)
	check(b.sleep_age >= 0,"Ainda dorme antes dos 5 s")
	step(1)
	check(b.sleep_age < 0 and b.begin_attack("punch_light"),"Acorda aos 5 s e pode agir")
	arena.demo_move("sleep")
	step(165)
	check(b.sleep_age >= 0,"Teste pela lista")
	arena.reset_match()
	check(b.sleep_age < 0 and arena.special_projectiles.agent_skills.orbs.is_empty(),"Reinício limpa efeitos")
	print("HABILIDADES 101: %d falhas" % failures)
	arena.queue_free()
	await process_frame
	quit(1 if failures else 0)
