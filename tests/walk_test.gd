extends SceneTree
var checks: int = 0
var failures: int = 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if condition:
		print("OK: " + label)
	else:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var packed: PackedScene = load("res://scenes/fighter.tscn")
	var fighter: ArenaFighter = packed.instantiate()
	root.add_child(fighter)
	for identity in range(2):
		fighter.identity = identity
		fighter.facing = 1.0
		fighter.reset_at(Vector2(400,560))
		var frames := {}
		for step in range(60):
			fighter.advance(1.0/60.0,1.0,false,false,false)
			frames[fighter.walk_frame] = true
		check(frames.size() == 8, "Ciclo percorre os oito quadros: %d" % identity)
		check(fighter.illustrated_pose() == "walk", "Deslocamento usa arte de caminhada: %d" % identity)
		for frame in range(8):
			var data: Dictionary = fighter.WalkCycle.frame_data(identity,frame)
			check(data["bounds"].size.y > 300 and data["scale"] > 0.0, "Quadro contém figura completa: %d/%d" % [identity,frame])
			check(absf((data["pivot"].y-(data["bounds"].end.y-2))*data["scale"]) < 0.1, "Pé alinhado ao chão: %d/%d" % [identity,frame])
		var previous: float = fighter.walk_phase
		fighter.advance(1.0/60.0,-1.0,false,false,false)
		check(is_equal_approx(fighter.walk_phase,fposmod(previous-260.0/60.0/180.0,1.0)), "Recuo inverte a reprodução: %d" % identity)
		fighter.advance(0.01,0.0,false,false,false)
		check(fighter.illustrated_pose() == "walk_stop", "Lutador freia antes da guarda: %d" % identity)
		fighter.advance(0.13,0.0,false,false,false)
		check(fighter.illustrated_pose() == "idle" and fighter.walk_frame == 0, "Parar volta à guarda: %d" % identity)
		fighter.advance(0.05,1.0,false,true,false)
		check(not fighter.is_walk_animating(), "Defesa interrompe caminhada: %d" % identity)
		fighter.advance(0.05,1.0,false,false,true)
		check(not fighter.is_walk_animating(), "Agachamento interrompe caminhada: %d" % identity)
		fighter.advance(0.05,1.0,true,false,false)
		check(not fighter.is_walk_animating(), "Pulo interrompe caminhada: %d" % identity)
		fighter.reset_at(Vector2(400,560))
		fighter.advance(0.05,1.0,false,false,false)
		fighter.begin_attack("punch_light")
		check(not fighter.is_walk_animating(), "Golpe tem prioridade sobre caminhada: %d" % identity)
		fighter.reset_at(Vector2(400,560))
		fighter.advance(0.1,1.0,false,false,false)
		var slow_phase: float = fighter.walk_phase
		fighter.reset_at(Vector2(400,560))
		fighter.running = true
		fighter.advance(0.1,1.0,false,false,false)
		check(fighter.walk_phase > slow_phase, "Corrida acelera a cadência: %d" % identity)
		fighter.reset_at(Vector2(1180,560))
		fighter.advance(0.1,1.0,false,false,false)
		check(not fighter.is_walk_animating(), "Parede interrompe passos sem deslocamento: %d" % identity)
		fighter.reset_at(Vector2(400,560))
		fighter.receive_hit(18,1,false,1050,-300,true)
		fighter.advance(0.02,1.0,false,false,false)
		check(not fighter.is_walk_animating(), "Arremesso não reproduz passos: %d" % identity)
		fighter.reset_at(Vector2(400,560))
		check(fighter.walk_phase == 0.0 and fighter.walk_frame == 0, "Reinício limpa a animação: %d" % identity)
	print("CAMINHADA: %d verificações, %d falhas" % [checks,failures])
	fighter.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
