extends SceneTree
var checks := 0
var failures := 0
const EntryArt = preload("res://scripts/grapple_entry_art.gd")

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func step(arena: Node, seconds: float) -> void:
	for frame in range(ceili(seconds*120.0)):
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
	var entry = arena.entrance
	check(EntryArt.ATLAS.get_image().get_pixel(0,0).a < 0.05,"Atlas da entrada tem transparência")
	for index in range(8):
		check(EntryArt.frame_data(index).bounds.size.y > 150,"Oito desenhos da entrada têm conteúdo")
	arena.start_match_intro(0,2,true)
	check(entry.active and not arena.p1.visible and arena.p2.visible,"Degustador usa animação própria e adversário aguarda")
	check(arena.world_to_screen(entry.actor_point(entry.actors[0])).x < 0,"P1 começa fora da tela pela parede esquerda")
	var ceiling: Vector2 = arena.world_to_screen(entry.actors[0].anchor)
	check(ceiling.x < 240 and ceiling.y < 180,"Arpão prende no teto próximo da parede do próprio lado")
	var supply: float = arena.street_props.supply_clock
	var position: Vector2 = arena.p1.position
	Input.action_press("p1_right")
	Input.action_press("p1_punch")
	step(arena,0.6)
	Input.action_release("p1_right")
	Input.action_release("p1_punch")
	await process_frame
	check(entry.phase() == "fire","Começa disparando o gancho para cima")
	check(arena.world_to_screen(entry.actor_point(entry.actors[0])).x < 0,"Disparo vem da lateral de entrada, sem aparecer no centro")
	check(arena.p1.position == position and arena.p1.attack_time == 0,"Comandos de movimento e ataque bloqueados na entrada")
	check(arena.p1.health == 500 and arena.p2.health == 500,"CPU não ataca antes de a luta começar")
	check(arena.elapsed == 0 and arena.street_props.supply_clock == supply,"Combate e reposição de barris não contam durante a entrada")
	check(EntryArt.frame_data(2).muzzle.y < -250,"Cabo parte do lançador acima da cabeça")
	step(arena,0.65)
	check(entry.phase() == "rise" and entry.actor_point(entry.actors[0]).y < 560,"Cabo puxa o personagem para cima")
	check(arena.world_to_screen(entry.actor_point(entry.actors[0])).x < 240,"Subida acompanha a parede lateral esquerda")
	var age: float = entry.age
	arena.toggle_pause()
	arena._physics_process(1.0)
	check(entry.age == age,"Pausa congela a entrada")
	arena.toggle_pause()
	arena.toggle_moves()
	arena._physics_process(1.0)
	check(entry.age == age,"Consulta de golpes também congela a entrada")
	arena.toggle_moves()
	step(arena,0.6)
	var offscreen: Vector2 = arena.world_to_screen(entry.actor_point(entry.actors[0]))
	check(entry.phase() == "offscreen" and offscreen.y < 0,"Degustador sai totalmente pelo topo da tela")
	step(arena,0.6)
	check(entry.phase() == "fall" and entry.actor_point(entry.actors[0]).y < 560,"Retorna caindo do céu")
	check(is_equal_approx(entry.actor_point(entry.actors[0]).x,arena.p1.position.x),"Depois da parede, queda vertical chega à posição de luta")
	check(entry.frame_for(entry.actors[0]) == 5,"Reutiliza o desenho de queda já existente")
	step(arena,0.48)
	check(entry.phase() == "land" and entry.actor_point(entry.actors[0]).y == 560,"Aterrissagem chega exatamente ao piso")
	check(entry.frame_for(entry.actors[0]) == 6,"Preserva a animação de aterrissagem já existente")
	check(absf(entry.shake_y()) > 0.0,"Impacto aplica tremor breve na câmera")
	step(arena,0.6)
	check(entry.phase() == "fight" and arena.p1.visible,"Após levantar, o lutador real volta à guarda")
	step(arena,0.5)
	check(not entry.active and arena.p1.visible,"Entrada termina e devolve controle")
	arena.cpu = false
	step(arena,0.2)
	var start_x: float = arena.p1.position.x
	Input.action_press("p1_right")
	step(arena,0.2)
	Input.action_release("p1_right")
	check(arena.p1.position.x > start_x,"Movimento funciona depois da entrada")
	arena.restart_match()
	check(entry.active and arena.elapsed == 0,"Revanche repete a entrada e reinicia o combate")
	step(arena,0.3)
	var enter := InputEventKey.new()
	enter.physical_keycode = KEY_ENTER
	enter.pressed = true
	arena._input(enter)
	check(not entry.active and arena.p1.visible,"Enter pula entrada sem deixar o lutador oculto")
	arena.start_match_intro(2,0,false)
	check(entry.active and entry.actors[0].actor == arena.p2 and entry.actors[0].facing == -1,"Funciona espelhado quando Degustador é P2")
	check(arena.world_to_screen(entry.actor_point(entry.actors[0])).x > 1280,"P2 começa fora da tela pela parede direita")
	step(arena,1.25)
	check(arena.world_to_screen(entry.actor_point(entry.actors[0])).x > 1040,"P2 sobe somente junto à parede direita")
	arena.open_selection()
	check(not entry.active and not arena.p1.visible and not arena.p2.visible,"Voltar à seleção remove toda a entrada")
	arena.start_match_intro(0,0,false)
	check(entry.actors.size() == 2,"Dois Degustadores recebem suas próprias entradas")
	entry.finish()
	check(arena.p1.visible and arena.p2.visible,"Finalizar restaura os dois jogadores")
	arena.start_match_intro(2,2,false)
	check(not entry.active,"Personagens sem essa entrada iniciam normalmente")
	if "--render" in OS.get_cmdline_user_args():
		for shot in [[0.75,"fire"],[1.18,"rise"],[1.5,"wall-top"],[2.73,"fall"],[2.95,"land"]]:
			arena.start_match_intro(0,2,false)
			step(arena,shot[0])
			arena.update_camera(0,true)
			await capture("res://tools/grapple-entry-%s.png" % shot[1])
		arena.start_match_intro(2,0,false)
		step(arena,1.18)
		arena.update_camera(0,true)
		await capture("res://tools/grapple-entry-p2-wall.png")
	arena.queue_free()
	await process_frame
	print("ENTRADA COM GANCHO: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
