extends SceneTree
const Moves = preload("res://scripts/move_database.gd")
var checks: int = 0
var failures: int = 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)
	else:
		print("OK: " + label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene: PackedScene = load("res://scenes/arena.tscn")
	var arena = scene.instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	check(Moves.SPECS.size() == 35, "Catálogo contém os 35 movimentos pedidos")
	var reachable := {}
	for button in ["punch_light","punch_medium","punch_heavy","kick_light","kick_medium","kick_heavy","grab"]:
		for direction in [-1.0,0.0,1.0]:
			for duck in [false,true]:
				for running in [false,true]:
					for technique in [false,true]:
						for air in [false,true]:
							reachable[Moves.choose(button,direction,duck,running,technique,air)] = true
	for row in Moves.SPECS:
		check(reachable.has(row[0]), "Comando acessível: " + row[1])
		check(not Moves.command(row[0]).is_empty(), "Comando documentado: " + row[1])
	for identity in range(2):
		arena.start_match(identity,1-identity,false)
		for row in Moves.SPECS:
			arena.demo_move(row[0])
			arena.pad_transition_delay = 0.0
			for frame in range(240):
				arena._physics_process(1.0/120.0)
			check(is_equal_approx(arena.p2.health,500.0-float(row[4])), "%s executa e acerta uma vez: %s" % ["Degustador" if identity == 0 else "Doug",row[1]])
			check(arena.p1.position.x >= arena.MAP_LEFT and arena.p1.position.x <= arena.MAP_RIGHT and arena.p2.position.x >= arena.MAP_LEFT and arena.p2.position.x <= arena.MAP_RIGHT, "Limites após " + row[1])
	var fighter: ArenaFighter = arena.p2
	fighter.reset_at(Vector2(400,560))
	fighter.receive_hit(8,1,false,420,0,false)
	for frame in range(120):
		fighter.advance(1.0/120.0,0,false,false,false)
	var light_distance := fighter.position.x-400.0
	fighter.reset_at(Vector2(400,560))
	fighter.receive_hit(18,1,false,1050,-300,true)
	for frame in range(120):
		fighter.advance(1.0/120.0,0,false,false,false)
	check(fighter.position.x-400.0 > light_distance*3.0, "Soco pesado arremessa mais de três vezes a distância do leve")
	fighter.reset_at(Vector2(700,560))
	fighter.receive_hit(21,1,false,480,-860,true)
	var minimum_y: float = 560.0
	for frame in range(240):
		fighter.advance(1.0/120.0,0,false,false,false)
		minimum_y = minf(minimum_y,fighter.position.y)
	check(minimum_y < 400.0, "Uppercut lança o adversário para cima")
	check(fighter.grounded() and fighter.down_time <= 0.0, "Adversário cai e se recupera do uppercut")
	fighter.reset_at(Vector2(700,560))
	fighter.receive_hit(15,-1,false,740,-120,true)
	check(fighter.down_time > 0.0, "Rasteira derruba o adversário")
	check(not fighter.begin_attack("punch_light"), "Lutador derrubado não ataca")
	fighter.reset_at(Vector2(700,560))
	fighter.guard = true
	check(not fighter.blocks_move(Moves.get_move("advance_grab")), "Agarrão atravessa defesa")
	check(not fighter.blocks_move(Moves.get_move("sweep")), "Defesa em pé perde para rasteira")
	fighter.crouch = true
	check(fighter.blocks_move(Moves.get_move("sweep")), "Defesa agachada bloqueia rasteira")
	check(not fighter.blocks_move(Moves.get_move("air_down_kick")), "Ataque descendente vence defesa agachada")
	check(not fighter.can_receive_move(Moves.get_move("air_grab")), "Agarrão aéreo não captura alvo no chão")
	fighter.position.y = 400.0
	check(fighter.can_receive_move(Moves.get_move("air_grab")), "Agarrão aéreo captura alvo no ar")
	for hit in range(3):
		fighter.receive_hit(5,1,false,300,-400,false)
	check(not fighter.can_receive_move(Moves.get_move("punch_light")), "Limite de três acertos evita combo aéreo infinito")
	arena.start_match(0,1,false)
	arena.toggle_moves()
	check(arena.show_moves and arena.move_list.visible, "Lista de golpes abre dentro do jogo")
	var before: Vector2 = arena.p1.position
	arena._physics_process(0.3)
	check(arena.p1.position == before, "Manual congela o combate")
	arena.move_list.demo_requested.emit("uppercut")
	check(not arena.show_moves and arena.p1.move["id"] == "uppercut" and not arena.cpu, "Botão testar executa demonstração com CPU desligada")
	print("MOVIMENTOS: %d verificações, %d falhas" % [checks, failures])
	arena.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
