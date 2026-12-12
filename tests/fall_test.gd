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
		for frame in range(8):
			var data: Dictionary = fighter.FallAnimation.frame_data(identity,frame)
			check(data["bounds"].size.x > 80 and data["bounds"].size.y > 50, "Pose completa: %d/%d" % [identity,frame])
		var lying: Dictionary = fighter.FallAnimation.frame_data(identity,4)
		check(lying["bounds"].size.x > lying["bounds"].size.y*2.0, "Nocaute usa desenho horizontal deitado: %d" % identity)
		fighter.reset_at(Vector2(640,560))
		fighter.receive_hit(8,1,false)
		check(not fighter.falling, "Soco leve sem derrubada mantém reação em pé: %d" % identity)
		fighter.reset_at(Vector2(640,560))
		fighter.receive_hit(20,1,true,1100,-300,true)
		check(not fighter.falling, "Defesa evita queda de golpe pesado: %d" % identity)
		fighter.reset_at(Vector2(640,560))
		fighter.receive_hit(20,1,false,400,-360,true)
		check(fighter.falling and fighter.illustrated_pose() == "hurt", "Arremesso começa com dor antes da queda: %d" % identity)
		var observed := {}
		for frame in range(240):
			if fighter.falling:
				observed[fighter.fall_frame()] = true
			fighter.advance(1.0/120.0,0,false,false,false)
		for required in [0,1,2,3,5,6,7]:
			check(observed.has(required), "Queda e recuperação passam pela etapa %d: %d" % [required,identity])
		check(not fighter.falling and fighter.grounded(), "Lutador vivo volta à guarda após levantar: %d" % identity)
		check(fighter.health == 480.0, "Animação não altera o dano: %d" % identity)
		fighter.reset_at(Vector2(640,560))
		fighter.health = 1.0
		fighter.receive_hit(8,1,false)
		check(fighter.knocked_out and fighter.falling and fighter.velocity.y < 0.0, "Até golpe leve letal inicia queda: %d" % identity)
		for frame in range(360):
			fighter.advance(1.0/120.0,1,true,true,true)
		check(fighter.grounded() and fighter.fall_frame() == 4, "Derrotado permanece deitado: %d" % identity)
		check(not fighter.begin_attack("punch_light") and not fighter.walking and not fighter.guard, "Derrotado não levanta por comandos: %d" % identity)
		check(fighter.health == 0.0, "Nocaute mantém vida zero: %d" % identity)
		fighter.reset_at(Vector2(640,560))
		fighter.health = 0.5
		fighter.receive_hit(8,1,true)
		check(fighter.knocked_out and fighter.falling, "Dano residual letal também causa queda: %d" % identity)
		fighter.reset_at(Vector2(640,560))
		check(not fighter.falling and fighter.ground_age == 0.0 and fighter.fall_age == 0.0, "Revanche limpa estado de queda: %d" % identity)
	var scene: PackedScene = load("res://scenes/arena.tscn")
	var arena = scene.instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.demo_move("punch_heavy")
	arena.pad_transition_delay = 0.0
	arena.p2.health = 1.0
	for frame in range(360):
		arena._physics_process(1.0/120.0)
	check(not arena.winner.is_empty() and arena.p2.fall_frame() == 4 and arena.p2.grounded(), "Vitória permite concluir queda e pose de nocaute")
	print("QUEDA: %d verificações, %d falhas" % [checks,failures])
	fighter.queue_free()
	arena.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
