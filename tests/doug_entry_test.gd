extends SceneTree
var checks := 0
var failures := 0
const DougArt = preload("res://scripts/doug_entry_art.gd")

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)

func _initialize() -> void:
	call_deferred("run")

func step(arena: Node, seconds: float) -> void:
	for tick in range(ceili(seconds*120.0)):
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
	check(DougArt.ATLAS.get_image().get_pixel(0,0).a < 0.05,"Prancha do Doug usa transparência")
	for frame in range(8):
		var data := DougArt.frame_data(frame)
		check(data.bounds.size.y > 250,"Oito quadros do Doug contêm o personagem completo")
	check(DougArt.frame_index(0.05) != DougArt.frame_index(0.15),"Chegada alterna desenhos da caminhada")
	arena.start_match_intro(1,2,true)
	check(entry.active and entry.actors.size() == 1 and not arena.p1.visible,"Entrada substitui o Doug real pela versão de terno")
	check(arena.world_to_screen(entry.actor_point(entry.actors[0])).x < 0,"Doug chega pela lateral fora da tela")
	var supply: float = arena.street_props.supply_clock
	Input.action_press("p1_punch")
	step(arena,0.5)
	Input.action_release("p1_punch")
	await process_frame
	check(entry.phase() == "work_arrival" and entry.actor_point(entry.actors[0]).x < arena.p1.position.x,"Caminha até a posição inicial")
	check(arena.p1.attack_time == 0 and arena.p2.health == 500,"Não ataca durante a chegada")
	step(arena,0.5)
	check(entry.phase() == "take_controller" and entry.frame() == 2,"Retira o controle do terno")
	step(arena,0.4)
	check(entry.phase() == "hold_controller" and entry.frame() == 3,"Segura o controle no peito")
	step(arena,0.4)
	check(entry.phase() == "raise_controller" and entry.frame() == 4,"Ergue o controle ainda com o terno marrom")
	step(arena,0.4)
	check(entry.phase() == "transform","Aro inicia a transformação de cima para baixo")
	var upper_y := DougArt.transform_y(2.15)
	var middle_y := DougArt.transform_y(2.45)
	var lower_y := DougArt.transform_y(2.75)
	check(upper_y < middle_y and middle_y < lower_y,"Aro desce continuamente da cabeça até os pés")
	var armour := DougArt.slice_data(6,middle_y,true)
	var suit := DougArt.slice_data(4,middle_y,false)
	check(is_equal_approx(armour.destination.end.y,middle_y) and is_equal_approx(suit.destination.position.y,middle_y),"Armadura aparece acima do aro e terno permanece abaixo")
	var before: float = entry.age
	arena.toggle_pause()
	arena._physics_process(2.0)
	check(entry.age == before,"Pausa congela transformação e efeitos")
	arena.toggle_pause()
	step(arena,0.7)
	check(entry.phase() == "transformed" and entry.frame() == 6,"Completa a armadura verde com o controle erguido")
	step(arena,0.2)
	check(entry.phase() == "guard" and entry.frame() == 7,"Guarda o controle e assume postura de luta")
	check(arena.p1.visible and entry.actors[0].returned,"Depois que o aro termina, usa a pose normal do lutador real")
	check(arena.elapsed == 0 and arena.street_props.supply_clock == supply,"Combate e entregas de barris aguardam a transformação")
	step(arena,0.4)
	check(entry.phase() == "fight" and arena.p1.visible,"Volta ao lutador real após vestir a armadura")
	step(arena,0.5)
	check(not entry.active,"Transformação libera o combate")
	arena.start_match_intro(2,1,false)
	check(entry.actors[0].actor == arena.p2 and entry.actors[0].facing == -1,"Doug também entra pelo lado de P2")
	check(arena.world_to_screen(entry.actor_point(entry.actors[0])).x > 1280,"P2 chega da lateral direita")
	arena.start_match_intro(0,1,false)
	check(entry.actors.size() == 2 and entry.actors[0].start == 0 and entry.actors[1].start == 0,"Entradas dos dois personagens começam juntas")
	step(arena,0.6)
	check(entry.frame_for(entry.actors[0]) == 2 and entry.frame_for(entry.actors[1]) in [0,1],"Gancho e chegada de terno acontecem ao mesmo tempo")
	step(arena,1.75)
	check(entry.grapple_phase(entry.age) == "fall" and DougArt.phase(entry.age) == "transform","Queda do Degustador e aro do Doug são simultâneos")
	step(arena,1.65)
	check(not entry.active and arena.p1.visible and arena.p2.visible,"Espera as duas entradas antes de iniciar a luta")
	arena.start_match_intro(1,1,false)
	check(entry.actors.size() == 2,"Permite duas cópias do Doug com suas entradas")
	step(arena,0.3)
	var skip := InputEventJoypadButton.new()
	skip.button_index = JOY_BUTTON_A
	skip.pressed = true
	arena._input(skip)
	check(not entry.active and arena.p1.visible and arena.p2.visible,"A pula toda a apresentação e restaura os dois personagens")
	arena.restart_match()
	check(entry.active and entry.age == 0,"Revanche repete a transformação do início")
	arena.open_selection()
	check(not entry.active and not arena.p1.visible and not arena.p2.visible,"Seleção cancela entrada e efeitos sem imagens residuais")
	if "--render" in OS.get_cmdline_user_args():
		for shot in [[0.65,"suit"],[1.45,"controller"],[1.9,"raise"],[2.15,"ring-top"],[2.45,"transform"],[2.75,"ring-bottom"],[2.95,"armour"],[3.2,"guard"]]:
			arena.start_match_intro(1,2,false)
			step(arena,shot[0])
			arena.update_camera(0,true)
			await capture("res://tools/doug-entry-%s.png" % shot[1])
		arena.start_match_intro(0,1,false)
		step(arena,2.7)
		arena.update_camera(0,true)
		await capture("res://tools/entries-simultaneous.png")
	arena.queue_free()
	await process_frame
	print("ENTRADA DO DOUG: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
