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

func trigger(fighter: ArenaFighter, low: bool = false) -> void:
	for hit in range(4):
		fighter.advance(0.2,0,false,true,low)
		fighter.receive_hit(8,1,true)

func run() -> void:
	var fighter: ArenaFighter = load("res://scenes/fighter.tscn").instantiate()
	root.add_child(fighter)
	for identity in range(2):
		fighter.identity = identity
		var image: Image = fighter.DizzyAnimation.ATLASES[identity].get_image()
		check(image.get_pixel(4,4).a < 0.4,"Atlas de tontura transparente")
		for frame in range(4):
			var data: Dictionary = fighter.DizzyAnimation.frame_data(identity,frame)
			check(data["bounds"].size.y > 100,"Desenho de tontura completo")
			check(data["scale"] == fighter.DizzyAnimation.frame_data(identity,0)["scale"],"Escala constante durante cabeça girando")
		fighter.reset_at(Vector2(640,560))
		for hit in range(3):
			fighter.advance(0.2,0,false,true,false)
			fighter.receive_hit(8,1,true)
			check(fighter.dizzy_time == 0 and fighter.consecutive_blocks == hit+1,"Três primeiros bloqueios só contam")
		fighter.advance(0.2,0,false,true,false)
		fighter.receive_hit(8,1,true)
		check(fighter.dizzy_time == 2.0 and fighter.illustrated_pose() == "dizzy","Quarto bloqueio ativa dois segundos de tontura")
		check(not fighter.guard and not fighter.blocks_move(fighter.Moves.get_move("punch_light")),"Tontura quebra a defesa")
		check(not fighter.begin_attack("punch_light"),"Tonto não ataca")
		var position_before := fighter.position
		fighter.advance(1.0,1,true,true,true)
		check(fighter.dizzy_time == 1.0 and fighter.position == position_before,"Tonto não anda nem pula durante primeiro segundo")
		check(not fighter.guard and not fighter.crouch,"Segurar botões não cancela tontura")
		fighter.advance(0.99,0,false,false,false)
		check(fighter.dizzy_time > 0,"Tontura não termina antes de dois segundos")
		fighter.advance(0.01,0,false,false,false)
		check(fighter.dizzy_time == 0 and fighter.illustrated_pose() == "idle","Tontura termina ao completar dois segundos")
		fighter.advance(0.2,0,false,true,false)
		check(fighter.guard and fighter.dizzy_time == 0 and fighter.consecutive_blocks == 0,"Após expirar, defesa recomeça sem nova tontura automática")
		fighter.receive_hit(8,1,true)
		check(fighter.consecutive_blocks == 1 and fighter.dizzy_time == 0,"Novo ciclo começa novamente pelo primeiro bloqueio")
		fighter.reset_at(Vector2(640,560))
		trigger(fighter)
		var before: float = fighter.health
		fighter.receive_hit(8,-1,false)
		check(fighter.dizzy_time == 0 and fighter.health == before-8,"Um golpe encerra tontura com dano completo")
		check(fighter.illustrated_pose() == "hurt" and fighter.consecutive_blocks == 0,"Golpe substitui pássaros por reação de dor")
		fighter.reset_at(Vector2(640,560))
		for hit in range(3):
			fighter.advance(0.2,0,false,true,false)
			fighter.receive_hit(8,1,true)
		fighter.advance(0.01,0,false,false,false)
		check(fighter.consecutive_blocks == 0,"Soltar botão zera a sequência")
		fighter.advance(0.2,0,false,true,false)
		fighter.receive_hit(8,1,true)
		check(fighter.dizzy_time == 0 and fighter.consecutive_blocks == 1,"Nova pressão começa pelo primeiro bloqueio")
		fighter.receive_hit(8,1,false)
		check(fighter.consecutive_blocks == 0,"Golpe não bloqueado também zera sequência")
		fighter.reset_at(Vector2(640,560))
		trigger(fighter,true)
		check(fighter.dizzy_time == 2.0 and fighter.crouch_time == 0,"Quatro bloqueios baixos também causam tontura")
		fighter.health = 1
		fighter.receive_hit(8,1,false)
		check(fighter.knocked_out and fighter.dizzy_time == 0 and fighter.falling,"Nocaute durante tontura segue para queda")
		fighter.reset_at(Vector2(640,560))
		check(fighter.dizzy_time == 0 and fighter.dizzy_age == 0 and fighter.consecutive_blocks == 0,"Revanche limpa tontura e contagem")
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.start_match(0,1,false)
	arena.p1.begin_attack("punch_light")
	for hit in range(4):
		arena.p2.advance(0.2,0,false,true,false)
		arena.resolve_hit(arena.p1,arena.p2)
	check(arena.p2.dizzy_time == 2.0,"Resolução de impactos reais ativa no quarto bloqueio")
	arena.paused = true
	arena._physics_process(0.5)
	check(arena.p2.dizzy_time == 2.0,"Pausa congela duração da tontura")
	arena.paused = false
	arena.resolve_hit(arena.p1,arena.p2)
	check(arena.p2.dizzy_time == 0 and arena.p2.illustrated_pose() == "hurt","Próximo golpe real encerra tontura")
	fighter.queue_free()
	arena.queue_free()
	await process_frame
	print("TONTURA: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
