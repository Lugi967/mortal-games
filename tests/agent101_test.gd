extends SceneTree
const Art = preload("res://scripts/agent101_art.gd")
const Moves = preload("res://scripts/move_database.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func capture(label: String) -> void:
	if "--render-101" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/101-" + label + ".png")

func run() -> void:
	var actor = load("res://scenes/agente_101.tscn").instantiate()
	root.add_child(actor)
	check(actor.identity == 4,"Cena própria")
	actor.queue_free()
	for i in range(128):
		var bounds := Rect2(Vector2.ZERO,Art.Data.SHEETS[i >> 4].get_size())
		check(bounds.encloses(Art.Data.FRAMES[i][0]),"Recorte %d" % i)
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.open_selection()
	if "--render-101" in OS.get_cmdline_user_args():
		arena.selector.set_choices(0,1,true)
		await capture("grade")
		arena.selector.set_choices(0,4,true)
		await capture("p2")
	arena.selector.set_choices(4,0,true)
	await capture("selecao")
	arena.selector.start_button.pressed.emit()
	check(arena.p1.identity == 4 and arena.cpu,"Seleção P1 contra CPU")
	var intro = arena.entrance
	var entry: Dictionary = intro.actors[0]
	intro.advance(0.8)
	check(intro.phase() == "rope" and not arena.p1.visible,"Corda antes do agente")
	check(intro.AgentEntry.length_ratio(intro.age) == 1.0,"Corda até o chão")
	await capture("corda")
	intro.advance(1.0)
	check(intro.phase() == "descend" and intro.actor_point(entry).y < entry.point.y,"Descida")
	await capture("entrada")
	intro.advance(0.6)
	check(intro.phase() == "land" and intro.actor_point(entry) == entry.point,"Pouso no ponto inicial")
	await capture("pouso")
	intro.advance(0.95)
	check(intro.AgentEntry.length_ratio(intro.age) == 0.0,"Corda recolhida")
	arena.entrance.finish()
	check(arena.p1.visible,"Agente disponível após a entrada")
	arena.update_camera(0.0,true)
	await capture("arena")
	var f: ArenaFighter = arena.p1
	var origin := f.position
	for row in Moves.SPECS:
		f.reset_at(origin)
		if row[2] == 1: f.position.y -= 120
		check(f.begin_attack(row[0]),row[0])
		f.attack_time = f.attack_duration - f.move.startup - 0.001
		check(f.active_hit() and Art.pose_for(f) == Art.Data.ATTACKS[row[0]][3],"Contato " + row[0])
		f.attack_time = f.move.recovery * 0.1
		check(Art.pose_for(f) == Art.Data.ATTACKS[row[0]][7],"Retorno " + row[0])
	arena.start_match(4,4,true)
	arena.advance_cpu(0.016)
	check(arena.p2.identity == 4,"CPU 101")
	f.advance(0.15,0,false,true,true)
	check(Art.pose_for(f) == 90,"Defesa baixa")
	f.reset_at(origin)
	f.receive_hit(999,1,false,420,0,true)
	for i in range(90): f.advance(1.0/60,0,false,false,false)
	check(Art.pose_for(f) == 103,"Nocaute")
	arena.winner = "P2"
	arena.begin_victory()
	arena.victory.advance(1.5)
	check(Art.pose_for(arena.p2) == 127,"Vitória")
	await capture("vitoria")
	arena.restart_match()
	check(arena.p2.victory_pose_age < 0,"Revanche")
	arena.queue_free()
	await process_frame
	print("AGENTE 101: 128 recortes, 35 golpes, %d falhas" % failures)
	quit(1 if failures else 0)
