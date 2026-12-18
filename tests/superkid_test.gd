extends SceneTree
var fighter_id := 5
var scene_path := "res://scenes/superkid.tscn"
var title := "SUPERKID"
var prefix := "sk"
const Moves = preload("res://scripts/move_database.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func capture(label: String) -> void:
	if "--render" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tools/"+prefix+"-"+label+".png")

func run() -> void:
	var art: Script = ArenaFighter.ATLAS_ART[fighter_id]
	var actor = load(scene_path).instantiate()
	root.add_child(actor)
	check(actor.identity == fighter_id,"Cena "+title)
	actor.queue_free()
	var total := 0
	for sheet in art.SHEETS:
		var bounds := Rect2(Vector2.ZERO,art.SHEETS[sheet].get_size())
		for region in art.REGIONS[sheet]:
			check(bounds.encloses(region),sheet)
			total += 1
	check(total == (176 if fighter_id == 7 else 168),"Recortes sem o barril")
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.open_selection()
	arena.selector.set_choices(fighter_id,fighter_id,true)
	await capture("selecao")
	arena.selector.start_button.pressed.emit()
	check(arena.p1.identity == fighter_id and arena.p2.identity == fighter_id and arena.cpu,"Seleção nos dois lados")
	var intro = arena.entrance
	check(intro.title() == title+" / "+title,"Título da entrada")
	intro.advance(2.5)
	check(intro.frame() == 4 and intro.actor_point(intro.actors[0]).y < arena.p1.position.y,"Descida")
	intro.advance(0.4)
	check(intro.frame() == 5 and intro.actor_point(intro.actors[0]) == arena.p1.position,"Pouso")
	await capture("pouso")
	intro.advance(1.1)
	check(not intro.active and arena.p1.visible and arena.p2.visible,"Fim da entrada")
	arena.advance_cpu(0.016)
	arena.update_camera(0,true)
	await capture("luta")
	var f: ArenaFighter = arena.p1
	var origin := f.position
	for row in Moves.SPECS:
		f.reset_at(origin)
		if row[2] == 1: f.position.y -= 120
		check(f.begin_attack(row[0]),row[0])
		f.attack_time = f.attack_duration-f.move.startup-0.001
		var pose: Array = art.pose_for(f)
		check(f.active_hit() and pose[1]%4 == 2 and pose[1] < art.REGIONS[pose[0]].size(),"Contato "+row[0])
		if fighter_id == 7 and row[0] == "forward_punch":
			check(pose == ["katana",6],"Corte com katana")
			f.queue_redraw()
			await capture("katana")
		if row[0] == "punch_light":
			f.queue_redraw()
			await capture("soco")
		f.attack_time = f.move.recovery*0.5
		check(art.pose_for(f)[1]%4 == 3,"Retorno "+row[0])
	for i in range(3):
		f.reset_at(origin)
		f.receive_hit(15,-1,false,420,0,false,["high","mid","low"][i])
		check(art.pose_for(f) == ["dano",4*i],"Reação de dano")
	f.reset_at(origin)
	f.advance(0.15,0,false,true,true)
	check(art.pose_for(f) == ["defesa",9],"Defesa baixa")
	await capture("defesa")
	if "--render" in OS.get_cmdline_user_args():
		f.reset_at(origin)
		f.barrel_pose = "carry"
		f.queue_redraw()
		await capture("barril")
	f.reset_at(origin)
	f.gain_skill_from_damage(500)
	check(f.skill_charge == 0 and not f.begin_special("hook"),"Sem especiais")
	f.fall_asleep()
	await capture("sono")
	f.reset_at(origin)
	f.receive_hit(999,1,false,420,0,true)
	for i in range(90): f.advance(1.0/60,0,false,false,false)
	check(art.pose_for(f) == ["queda",7],"Nocaute")
	arena.winner = "P2"
	arena.begin_victory()
	arena.victory.advance(1.5)
	check(art.pose_for(arena.p2) == ["evento",15],"Vitória")
	await capture("vitoria")
	arena.restart_match()
	check(arena.p2.victory_pose_age < 0,"Revanche")
	arena.queue_free()
	await process_frame
	print(title+": %d golpes, %d falhas" % [Moves.SPECS.size(),failures])
	quit(1 if failures else 0)
