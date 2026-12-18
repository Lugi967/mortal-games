extends SceneTree
var checks := 0
var failures := 0
const BarrelFrames = preload("res://scripts/barrel_animation.gd")

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func seed_pair(props: Node) -> void:
	for x in [1590.0,2250.0]:
		props.spawn(Vector2(x,props.FLOOR_Y-props.BARREL_HALF.y))

func step(arena: Node, duration: float) -> void:
	for tick in range(ceili(duration*120.0)):
		arena._physics_process(1.0/120.0)

func capture(path: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	var props = arena.street_props
	for identity in BarrelFrames.ATLASES.keys():
		for frame in range(8):
			var data := BarrelFrames.frame_data(identity,frame)
			check(data.bounds.size.y > 200,"Cada quadro contém desenho visível")
			check(is_equal_approx(data.scale,BarrelFrames.frame_data(identity,2).scale),"Escala permanece constante entre os quadros")
		for direction in [1.0,-1.0]:
			arena.start_match(identity,(identity+1)%3,false)
			seed_pair(props)
			arena.p1.position.x = 1590 if direction > 0 else 2250
			arena.p2.position.x = arena.p1.position.x+direction*410
			arena.p1.facing = direction
			check(props.interact(arena.p1),"Todos os lutadores pegam nos dois lados")
			check(arena.p1.barrel_pose == "pickup","Pegar inicia a animação própria")
			check(not props.interact(arena.p1),"Não lança antes de terminar de levantar")
			step(arena,0.26)
			check(arena.p1.barrel_pose == "carry","Levantamento termina segurando")
			check(not arena.p1.begin_attack("punch_light"),"Não mistura socos com segurar barril")
			check(props.interact(arena.p1),"Comando seguinte prepara lançamento")
			step(arena,0.18)
			check(not props.held(arena.p1).is_empty() and arena.p2.health == 500,"Barril fica nas mãos durante a preparação")
			var pose_age: float = arena.p1.barrel_pose_age
			arena.paused = true
			arena._physics_process(1.0)
			check(arena.p1.barrel_pose_age == pose_age,"Pausa congela os quadros do lançamento")
			arena.paused = false
			step(arena,0.09)
			check(props.held(arena.p1).is_empty(),"Barril físico solta no quadro de mãos vazias")
			check(BarrelFrames.frame_index("throw",arena.p1.barrel_pose_age) == 6,"Quadro de soltura coincide com lançamento real")
			step(arena,0.6)
			check(arena.p2.health == 462,"Arremesso animado mantém dano de 38 em ambos os lados")
			check(arena.p1.barrel_pose.is_empty(),"Recuperação retorna ao combate normal")
		arena.start_match(identity,0,false)
		seed_pair(props)
		arena.p1.position.x = 1590
		props.interact(arena.p1)
		step(arena,0.26)
		props.interact(arena.p1)
		step(arena,0.1)
		arena.p1.receive_hit(8,-1,false)
		props.update(1.0/120.0)
		check(arena.p1.barrel_pose.is_empty() and props.held(arena.p1).is_empty(),"Golpe interrompe animação e derruba o barril")
		check(not props.barrels.any(func(b: Dictionary): return b.state == "thrown"),"Interromper antes da soltura não cria arremesso fantasma")
	# Mesmo após o prazo, um barril nas mãos ou em voo impede a reposição.
	arena.start_match(0,1,false)
	seed_pair(props)
	arena.p1.position.x = 1590
	props.interact(arena.p1)
	step(arena,0.26)
	props.barrels.erase(props.barrels.filter(func(b: Dictionary): return b.state == "ground")[0])
	props.supply_clock = 0
	props.update(0.1)
	check(props.delivery.is_empty(),"Barril segurado bloqueia a nova dupla")
	props.interact(arena.p1)
	step(arena,0.25)
	check(props.delivery.is_empty(),"Barril em voo também bloqueia a nova dupla")
	var render_agent := "--render-101" in OS.get_cmdline_user_args()
	if "--render" in OS.get_cmdline_user_args() or render_agent:
		for identity in ([4] if render_agent else BarrelFrames.ATLASES.keys()):
			arena.start_match(identity,(identity+1)%3,false)
			seed_pair(props)
			arena.p1.position.x = 1590
			props.interact(arena.p1)
			step(arena,0.28)
			if identity == 4:
				arena.p1.gain_skill_from_damage(100)
			arena.update_camera(0,true)
			var folder := "res://.godot/" if render_agent else "res://tools/"
			await capture(folder+"barrel-hold-%d.png" % identity)
			props.interact(arena.p1)
			step(arena,0.16)
			await capture(folder+"barrel-throw-%d.png" % identity)
			step(arena,0.12)
			await capture(folder+"barrel-release-%d.png" % identity)
	arena.queue_free()
	await process_frame
	print("ANIMAÇÕES DOS BARRIS: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
