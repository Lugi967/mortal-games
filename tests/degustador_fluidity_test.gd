extends SceneTree
var failures := 0
var checks := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var fighter: ArenaFighter = load("res://scenes/fighter.tscn").instantiate()
	root.add_child(fighter)
	fighter.reset_at(Vector2(500,560))
	check(fighter.begin_attack("punch_light"),"Soco inicia")
	check(is_equal_approx(fighter.attack_duration,0.28),"Soco de 280 ms")
	check(not fighter.request_attack("kick_light"),"Comando cedo demais não fica preso")
	fighter.advance(0.22,0.0,false,false,false)
	check(fighter.request_attack("kick_light"),"Comando nos últimos 120 ms é aceito")
	check(fighter.move["id"] == "punch_light","Não interrompe soco atual")
	for i in range(7): fighter.advance(1.0/60.0,0.0,false,false,false)
	check(fighter.move["id"] == "kick_light" and fighter.attack_time > 0.0,"Chute sai automaticamente após recuperação")
	check(fighter.pending_attack.is_empty(),"Comando consumido uma só vez")
	fighter.reset_at(Vector2(500,560))
	fighter.begin_attack("punch_light")
	fighter.advance(0.22,0.0,false,false,false)
	fighter.request_attack("kick_light")
	fighter.advance(0.01,0.0,false,true,false)
	check(fighter.pending_attack.is_empty(),"Defesa cancela comando pendente")
	fighter.reset_at(Vector2(500,560))
	fighter.begin_attack("punch_light")
	fighter.advance(0.22,0.0,false,false,false)
	fighter.request_attack("kick_light")
	fighter.receive_hit(8,1,false,220,0,false)
	check(fighter.pending_attack.is_empty(),"Acerto recebido cancela comando")
	for kind in ["punch","kick","walk"]:
		var count := 12 if kind == "walk" else 8
		var pivot_x: float = fighter.DegMotion.frame_data(kind,0)["pivot"].x
		for i in range(count):
			var data: Dictionary = fighter.DegMotion.frame_data(kind,i)
			check(data["bounds"].size.y > 200,"Figura completa %s/%d" % [kind,i])
			check(is_equal_approx(data["pivot"].y,data["bounds"].end.y),"Pé no chão %s/%d" % [kind,i])
			check(is_equal_approx(data["pivot"].x,pivot_x),"Pivô horizontal estável %s/%d" % [kind,i])
	var move: Dictionary = fighter.Moves.get_move("punch_light",0)
	check(fighter.DegMotion.frame_index(move,0.0) == 0,"Preparação")
	check(fighter.DegMotion.frame_index(move,0.081) == 3,"Extensão sincronizada ao início da colisão")
	check(fighter.DegMotion.frame_index(move,0.279) == 7,"Retorno à guarda")
	fighter.identity = 1
	fighter.reset_at(Vector2(500,560))
	fighter.begin_attack("punch_light")
	check(is_equal_approx(fighter.attack_duration,0.28),"Cadência fluida também no Doug")
	fighter.advance(0.22,0.0,false,false,false)
	check(fighter.request_attack("kick_light"),"Buffer também disponível no Doug")
	print("FLUIDEZ: %d verificações, %d falhas" % [checks,failures])
	fighter.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
