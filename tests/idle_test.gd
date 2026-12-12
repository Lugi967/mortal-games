extends SceneTree
var checks: int = 0
var failures: int = 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var fighter: ArenaFighter = load("res://scenes/fighter.tscn").instantiate()
	root.add_child(fighter)
	for identity in range(2):
		fighter.identity = identity
		fighter.reset_at(Vector2(640,560))
		var position_before: Vector2 = fighter.position
		var observed := {}
		for tick in range(28):
			fighter.idle_age = tick/12.0+0.00001
			var frame: int = fighter.idle_frame()
			observed[frame] = true
			fighter.advance(1.0/24.0,0,false,false,false)
			check(fighter.idle_frame() == frame,"Cada desenho de guarda dura um par de quadros")
		check(observed.size() == 8,"Guarda passa pelos oito desenhos")
		check(fighter.position == position_before and fighter.health == 500,"Respiração não move personagem nem altera vida")
		for frame in range(8):
			var data: Dictionary = fighter.IdleAnimation.frame_data(identity,frame)
			check(data["bounds"].size.y > 200,"Desenho completo na guarda")
			check(is_equal_approx(data["pivot"].y,data["bounds"].end.y-2),"Pés apoiados na linha do chão")
			check(data["scale"] == fighter.IdleAnimation.frame_data(identity,0)["scale"],"Escala constante durante a respiração")
		fighter.reset_at(Vector2(640,560))
		check(fighter.is_idle_animating() and fighter.idle_frame() == 0,"Revanche reinicia guarda")
		fighter.advance(0.1,1,false,false,false)
		check(not fighter.is_idle_animating() and fighter.idle_age == 0,"Andar interrompe guarda imediatamente")
		fighter.advance(0.1,0,false,false,false)
		check(fighter.is_idle_animating(),"Parar retoma guarda")
		fighter.begin_attack("punch_light")
		check(not fighter.is_idle_animating(),"Preparar golpe suspende respiração")
		fighter.reset_at(Vector2(640,560))
		fighter.advance(0.1,0,false,true,false)
		check(not fighter.is_idle_animating() and fighter.guard,"Defesa mantém prioridade")
		fighter.reset_at(Vector2(640,560))
		fighter.advance(0.1,0,false,false,true)
		check(not fighter.is_idle_animating(),"Agachar interrompe guarda")
		fighter.reset_at(Vector2(640,560))
		fighter.advance(0.1,0,true,false,false)
		check(not fighter.is_idle_animating() and fighter.illustrated_pose() == "jump","Pular interrompe guarda")
		fighter.receive_hit(8,1,false)
		check(not fighter.is_idle_animating() and fighter.illustrated_pose() == "hurt","Dor tem prioridade")
		fighter.reset_at(Vector2(640,560))
		fighter.receive_hit(500,1,false)
		check(not fighter.is_idle_animating(),"Derrotado não respira em pé")
		check(fighter.IdleAnimation.frame_index(0) == fighter.IdleAnimation.frame_index(fighter.IdleAnimation.DURATION),"Ciclo volta ao primeiro desenho")
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.start_match(0,1,false)
	for tick in range(10):
		arena._physics_process(1.0/24.0)
	check(arena.p1.idle_age > 0 and arena.p2.idle_age > 0,"Os dois animam parados na arena")
	var before: float = arena.p1.idle_age
	arena.paused = true
	arena._physics_process(0.5)
	check(arena.p1.idle_age == before,"Pausa congela ciclo de guarda")
	arena.paused = false
	arena._physics_process(0.1)
	check(arena.p1.idle_age > before,"Retomar continua guarda")
	fighter.queue_free()
	arena.queue_free()
	await process_frame
	print("GUARDA: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
