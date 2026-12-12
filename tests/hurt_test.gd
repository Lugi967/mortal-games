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
		fighter.facing = 1.0
		for frame in range(9):
			var data: Dictionary = fighter.HurtAnimation.frame_data(identity,frame)
			check(data["bounds"].size.y > 100 and data["bounds"].size.x > 80,"Desenho de dor completo %d/%d" % [identity,frame])
		for kind in range(3):
			fighter.reset_at(Vector2(640,560))
			fighter.begin_attack("punch_light")
			fighter.receive_hit(8,1,false,420,0,false,["high","mid","low"][kind])
			check(fighter.health == 492 and fighter.attack_time == 0 and fighter.illustrated_pose() == "hurt","Impacto causa dano e interrompe ataque")
			for frame in range(6):
				fighter.advance(1.0/24.0,1,true,false,false)
				check(fighter.hurt_frame() == kind*3+frame/2,"Desenhos de dor mantidos em duplas")
			fighter.advance(0.10,0,false,false,false)
			check(fighter.illustrated_pose() == "idle","Terminar atordoamento retorna à guarda")
		fighter.reset_at(Vector2(640,560))
		fighter.receive_hit(8,1,true)
		check(not fighter.is_hurt_animating(),"Bloquear golpe não mostra dor")
		fighter.reset_at(Vector2(640,560))
		fighter.advance(0.5,0,false,false,true)
		fighter.receive_hit(8,1,false)
		check(fighter.hurt_kind == 2 and fighter.crouch_time == 0,"Impacto agachado usa reação baixa")
		fighter.advance(0.12,0,false,false,false)
		fighter.facing = -1
		check(fighter.hurt_facing == 1,"Reação preserva orientação do impacto")
		fighter.receive_hit(8,-1,false,420,0,false,"mid")
		check(fighter.hurt_age == 0 and fighter.hurt_frame() == 3 and fighter.hurt_facing == -1,"Segundo impacto reinicia reação na orientação atual")
		fighter.reset_at(Vector2(640,560))
		fighter.receive_hit(20,1,false,900,-360,true)
		check(fighter.falling and fighter.illustrated_pose() == "hurt","Golpe pesado mostra dor inicial")
		fighter.advance(0.18,0,false,false,false)
		check(fighter.illustrated_pose() == "fall","Dor passa para queda sem aguardar fim do stun")
		fighter.reset_at(Vector2(640,560))
		fighter.receive_hit(500,1,false)
		for frame in range(240):
			fighter.advance(1.0/120.0,0,false,false,false)
		check(fighter.illustrated_pose() == "fall" and fighter.fall_frame() == 4,"Nocaute termina deitado")
		fighter.reset_at(Vector2(640,560))
		check(not fighter.is_hurt_animating() and fighter.hurt_age == 0,"Revanche limpa reação")
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.start_match(0,1,false)
	arena.p1.begin_attack("sweep")
	arena.resolve_hit(arena.p1,arena.p2)
	check(arena.p2.hurt_kind == 2 and arena.p2.illustrated_pose() == "hurt","Resolução real transmite tipo baixo do golpe")
	fighter.queue_free()
	arena.queue_free()
	await process_frame
	print("DOR: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
