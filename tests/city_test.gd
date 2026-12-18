extends SceneTree
var checks: int = 0
var failures: int = 0

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.start_match(0,1,false)
	if arena.night_map:
		arena.toggle_map()
	check(arena.MAP_WIDTH == 3840.0,"Mapa tem três larguras de tela")
	check(arena.p1.get_parent() == arena.world and arena.p2.get_parent() == arena.world,"Lutadores compartilham o mundo móvel")
	check(arena.stage.z_index < arena.world.z_index and arena.world.z_index < 0,"Cenário atrás dos lutadores, HUD à frente")
	check(arena.p1.arena_right == arena.MAP_RIGHT and arena.p2.arena_right == arena.MAP_RIGHT,"Limites físicos ampliados para os dois")
	check(is_equal_approx(arena.camera_zoom,1.0),"Começa próximo dos personagens")
	var texture: Texture2D = arena.stage.ART
	check(texture.get_width() > texture.get_height()*2.5,"Cenário urbano panorâmico")
	for positions in [Vector2(100,400),Vector2(1700,2100),Vector2(3400,3740),Vector2(100,3740)]:
		arena.p1.reset_at(Vector2(positions.x,560))
		arena.p2.reset_at(Vector2(positions.y,560))
		arena.limit_fighter_distance()
		arena.update_camera(0.0,true)
		for fighter in [arena.p1,arena.p2]:
			var screen: Vector2 = arena.world_to_screen(fighter.position)
			check(screen.x >= 70 and screen.x <= 1210,"Os dois permanecem visíveis em qualquer ponto do mapa")
			check(is_equal_approx(screen.y,560.0),"Zoom mantém pés na linha do cimento")
	check(arena.camera_zoom == 1.0,"Zoom permanece fixo ao afastar personagens")
	check(absf(arena.p1.position.x-arena.p2.position.x) <= arena.MAX_FIGHTER_DISTANCE,"Limite mantém ambos na tela")
	arena.p1.reset_at(Vector2(1500,560))
	arena.p2.reset_at(Vector2(2400,560))
	var fixed_opponent: Vector2 = arena.p2.position
	arena.p1.advance(0.2,-1,false,false,false)
	arena.limit_fighter_distance(Vector2(1500,560),fixed_opponent)
	check(arena.p1.position.x == 1500 and arena.p2.position == fixed_opponent,"Limite não arrasta adversário parado")
	check(arena.p1.velocity.x == 0,"Limite interrompe velocidade para fora")
	arena.p1.position.y = 350
	arena.p1.position.x = 1400
	arena.limit_fighter_distance(Vector2(1500,350),fixed_opponent)
	check(arena.p1.position.x == 1500 and arena.p1.position.y == 350,"Limite também funciona no ar sem alterar altura")
	arena.p1.position = Vector2(2500,560)
	arena.p2.position = Vector2(1400,560)
	arena.limit_fighter_distance(Vector2(2400,560),Vector2(1500,560))
	check(arena.p1.position.x == 2400 and arena.p2.position.x == 1500,"Ambos os lados respeitam limite ao trocar posições")
	arena.p1.reset_at(Vector2(3738,560))
	arena.p2.reset_at(Vector2(3740,560))
	arena.separate_fighters()
	check(arena.p1.position.x <= arena.MAP_RIGHT and arena.p2.position.x <= arena.MAP_RIGHT and absf(arena.p1.position.x-arena.p2.position.x) >= arena.p1.body_radius()+arena.p2.body_radius(),"Separação respeita parede direita ampliada")
	arena.p1.advance(20.0,1,false,false,false)
	check(arena.p1.position.x == arena.MAP_RIGHT,"Percorrer arena alcança limite real direito")
	arena.p1.advance(20.0,-1,false,false,false)
	check(arena.p1.position.x == arena.MAP_LEFT,"Percorrer arena alcança limite real esquerdo")
	arena.p1.reset_at(Vector2(3000,560))
	arena.p1.receive_hit(500,1,false)
	for frame in range(180):
		arena.p1.advance(1.0/60.0,0,false,false,false)
	check(arena.p1.illustrated_pose() == "fall" and arena.p1.fall_frame() == 4,"Queda funciona além dos antigos limites")
	arena.reset_match()
	check(arena.p1.position.x == 1670 and arena.p2.position.x == 2170 and arena.camera_zoom == 1.0,"Revanche volta ao centro do mapa e restaura câmera")
	arena.queue_free()
	await process_frame
	print("CIDADE: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
