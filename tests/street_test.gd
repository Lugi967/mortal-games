extends SceneTree
var checks := 0
var failures := 0

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)

func _initialize() -> void:
	call_deferred("run")

func seed_pair(props: Node) -> void:
	# Preparação isolada para testes de combate; a partida real começa vazia.
	for x in [1590.0,2250.0]:
		props.spawn(Vector2(x,props.FLOOR_Y-props.BARREL_HALF.y))

func simulate(arena: Node, duration: float, guard1: bool = false, guard2: bool = false) -> void:
	for step in range(ceili(duration*120.0)):
		arena.p1.advance(1.0/120.0,0,false,guard1,false)
		arena.p2.advance(1.0/120.0,0,false,guard2,false)
		arena.street_props.update(1.0/120.0)

func run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.start_match(0,1,false)
	arena.set_physics_process(false)
	var props = arena.street_props
	var art = load("res://scripts/street_art.gd")
	var helicopter = load("res://scripts/helicopter_delivery.gd")
	check(helicopter.ATLAS.get_image().get_pixel(0,0).a < 0.05,"Helicóptero usa fundo transparente")
	check(art.DRUM.get_image().get_pixel(0,0).a == 0,"Novo tambor usa fundo transparente")
	check(art.drum_region(0).size.x > 400 and art.drum_region(2).size.y > 600,"Vistas frontal e amassada têm recortes completos")
	check(helicopter.frame_index(1.39) == 1 and helicopter.frame_index(1.4) == 2 and helicopter.frame_index(2.0) == 3,"Único operador solta um barril e depois o segundo")
	check(arena.night_map and props.barrels.is_empty(),"Rua inicia sem barris")
	var crowd = load("res://scripts/punk_crowd.gd")
	var crowd_image: Image = crowd.ATLAS.get_image()
	var cell := Vector2i(crowd_image.get_width()/6,crowd_image.get_height()/4)
	for row in range(4):
		for column in range(6):
			var origin := Vector2i(column,row)*cell
			check(crowd_image.get_pixelv(origin+Vector2i(2,2)).a < 0.05,"Público usa transparência, sem retângulo de fundo")
			var visible := 0
			for y in range(4,cell.y-4,8):
				for x in range(4,cell.x-4,8):
					if crowd_image.get_pixelv(origin+Vector2i(x,y)).a > 0.7:
						visible += 1
			check(visible > 100,"Cada um dos 24 quadros contém um personagem visível")
	check(crowd.frame_for(0.0,0,0) != crowd.frame_for(0.3,0,0),"Torcida avança sua comemoração com o relógio da luta")
	check(arena.camera_zoom < 0.8 and is_equal_approx(arena.stage.view_zoom,arena.camera_zoom),"Rua tem enquadramento amplo e torcida alinhada à câmera")
	seed_pair(props)
	for barrel in props.barrels:
		var base: Vector2 = arena.world_to_screen(barrel.at+Vector2(0,props.BARREL_HALF.y))
		check(is_equal_approx(base.y,560.0),"Tambor grande apoia no piso mesmo com câmera afastada")
	arena.p1.position.x = 1570
	arena.p2.position.x = 1940
	check(props.interact(arena.p1),"P1 pega barril próximo")
	check(not props.interact(arena.p2),"P2 não rouba o barril carregado nem pega à distância")
	check(not props.held(arena.p1).is_empty(),"Barril pertence ao portador")
	simulate(arena,0.26)
	check(props.interact(arena.p1),"Segundo comando lança")
	var health: float = arena.p2.health
	simulate(arena,0.65)
	check(arena.p2.health == health-38,"Arremesso causa 38 de dano")
	check(props.barrels.size() == 1,"Barril quebra no primeiro impacto")
	check(arena.p1.skill_charge == 0,"Objeto não recarrega habilidade")
	simulate(arena,0.5)
	check(arena.p2.health == health-38,"Um único dano por barril")
	arena.reset_match()
	seed_pair(props)
	arena.p2.position.x = 2270
	arena.p1.position.x = 1960
	check(props.interact(arena.p2),"P2 também pega")
	simulate(arena,0.26)
	arena.p1.advance(0.1,0,false,true,false)
	props.interact(arena.p2)
	simulate(arena,0.65,true)
	check(is_equal_approx(arena.p1.health,500-38*0.12),"Defesa reduz dano do barril")
	arena.reset_match()
	seed_pair(props)
	arena.p1.position.x = 1570
	props.interact(arena.p1)
	arena.p1.receive_hit(8,-1,false)
	props.update(0.01)
	check(props.held(arena.p1).is_empty(),"Sofrer golpe solta barril")
	arena.reset_match()
	seed_pair(props)
	props.supply_clock = 0
	props.update(0.1)
	check(props.delivery.is_empty() and props.barrels.size() == 2,"Nenhuma reposição enquanto os dois barris anteriores existem")
	props.shatter(props.barrels[0])
	props.update(0.1)
	check(props.delivery.is_empty() and props.barrels.size() == 1,"Um único barril restante ainda bloqueia reposição")
	props.shatter(props.barrels[0])
	props.update(0.01)
	check(not props.delivery.is_empty() and props.barrels.is_empty(),"Só anuncia nova dupla depois que ambos sumirem")
	for i in range(180):
		props.update(1.0/60.0)
	check(props.barrels.size() == 2,"Entregador lança exatamente dois barris por entrega")
	check(props.barrels[0].state == "ground","Barril chega ao chão e pode ser pego")
	check(is_equal_approx(props.barrels[0].at.y+props.BARREL_HALF.y,props.FLOOR_Y),"Reposição respeita altura física do tambor ampliado")
	check(arena.p1.health == 500 and arena.p2.health == 500,"Entrega não causa dano inevitável")
	var clock: float = props.age
	arena.paused = true
	arena._physics_process(2.0)
	check(props.age == clock,"Pausa congela torcida, entregas e objetos")
	arena.reset_match()
	check(props.delivery.is_empty() and props.barrels.is_empty() and props.age == 0,"Revanche limpa eventos e começa sem barris")
	arena.toggle_map()
	check(not props.enabled and props.barrels.is_empty(),"Mapa original continua sem objetos novos")
	arena.toggle_map()
	check(props.enabled and props.barrels.is_empty(),"Voltar à rua começa sem barris")
	arena.p1.position.x = 110
	arena.p2.position.x = 500
	arena.update_camera(0,true)
	check(arena.stage.view_center == arena.camera_center,"Torcida e entregador acompanham câmera junto às bordas")
	arena.reset_match()
	seed_pair(props)
	arena.cpu = true
	for i in range(100):
		arena._physics_process(1.0/60.0)
	check(arena.p1.health < 500,"CPU procura, pega e arremessa barris")
	arena.reset_match()
	seed_pair(props)
	arena.cpu = false
	arena.p1.position.x = 1570
	props.interact(arena.p1)
	Input.action_press("p1_punch")
	Input.action_press("p1_jump")
	arena.process_player(arena.p1,"p1_",0.1)
	check(arena.p1.attack_time == 0 and arena.p1.grounded(),"Carregar impede golpe normal e salto")
	Input.action_release("p1_punch")
	Input.action_release("p1_jump")
	check(props.swept_hit(Vector2(0,0),Vector2(1000,0),Rect2(400,-50,100,100)),"Colisão varrida detecta arremesso veloz")
	check(not props.swept_hit(Vector2(0,0),Vector2(1000,0),Rect2(400,80,100,100)),"Arremesso não acerta alvo fora da trajetória")
	arena.reset_match()
	# Conferir o primeiro lançamento em 15s e o seguinte em 30s, sem antecipação.
	props.barrels.clear()
	for i in range(149):
		props.update(0.1)
	check(props.barrels.is_empty(),"Nenhum barril é lançado antes de 15 segundos")
	props.update(0.11)
	check(props.barrels.size() == 1,"Primeiro barril sai aos 15 segundos")
	props.update(0.6)
	check(props.barrels.size() == 2,"Segundo barril sai na mesma passagem do helicóptero")
	props.barrels.clear()
	for i in range(143):
		props.update(0.1)
	check(props.barrels.is_empty(),"Segunda entrega aguarda novo intervalo completo")
	props.update(0.1)
	check(props.barrels.size() == 1,"Nova passagem só começa a lançar depois do intervalo completo")
	props.update(0.6)
	check(props.barrels.size() == 2,"Cada nova passagem também lança somente dois")
	arena.reset_match()
	# Limite permanece mesmo sem ninguém consumir os barris.
	for i in range(4000):
		props.update(1.0/60.0)
	check(props.barrels.size() <= props.MAX_BARRELS,"Reposição nunca acumula barris sem limite")
	arena.reset_match()
	arena.update_camera(0,true)
	if "--render" in OS.get_cmdline_user_args():
		if "--delivery" in OS.get_cmdline_user_args():
			props.barrels.clear()
			for step in range(876):
				props.update(1.0/60.0)
		else:
			props.update(0.6)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tools/night-delivery-preview.png" if "--delivery" in OS.get_cmdline_user_args() else "res://tools/night-street-preview.png")
		if "--delivery" in OS.get_cmdline_user_args():
			for step in range(36):
				props.update(1.0/60.0)
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://tools/night-delivery-release.png")
			for step in range(36):
				props.update(1.0/60.0)
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://tools/helicopter-pair.png")
	arena.queue_free()
	await process_frame
	print("RUA DA TORCIDA: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
