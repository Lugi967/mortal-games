extends SceneTree
const Reactions = preload("res://scripts/enzo_reactions.gd")
var checks := 0
var failures := 0

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)

func _initialize() -> void:
	call_deferred("run")

func capture(path: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func run() -> void:
	for kind in ["hurt","fall"]:
		for index in range(12):
			var data := Reactions.frame_data(kind,index)
			var bounds: Rect2 = data["bounds"]
			check(Rect2(Vector2.ZERO,Reactions.TEXTURES[kind].get_size()).encloses(data["region"]),"Recorte completo")
			check(bounds.size.x > 100.0 and bounds.size.y > 100.0,"Pose visível completa")
			check(is_equal_approx(data["pivot"].y,bounds.end.y),"Ponto mais baixo da pose apoiado no piso")
	for index in [3,7,11]:
		var data := Reactions.frame_data("hurt",index)
		check(is_equal_approx(data["bounds"].size.y*data["scale"],339.0),"Guarda da reação tem altura canônica")
	var lying := Reactions.frame_data("fall",7)
	check(lying["bounds"].size.x > lying["bounds"].size.y*1.8,"Nocaute desenhado horizontalmente")
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.start_match(3,2,false)
	var fighter: ArenaFighter = arena.p1
	for hit in [["high",0],["mid",1],["low",2]]:
		fighter.reset_at(Vector2(1500,560))
		fighter.receive_hit(8,-1,false,420,0,false,hit[0])
		check(not fighter.falling,"Golpe normal não derruba")
		for phase in range(4):
			fighter.hurt_age = fighter.hurt_duration*(float(phase)+0.1)/4.0
			var state := Reactions.state_for(fighter)
			check(state["sheet"] == "hurt" and state["frame"] == hit[1]*4+phase,"Região atingida seleciona sua sequência de dor")
		fighter.advance(1.0,0,false,false,false)
		check(Reactions.state_for(fighter).is_empty(),"Reação termina e libera a guarda")
	fighter.reset_at(Vector2(1500,560))
	fighter.receive_hit(20,-1,true,1100,-300,true)
	check(not fighter.falling and Reactions.state_for(fighter).is_empty(),"Bloqueio não usa reação de ferimento ou queda")
	for direction in [1.0,-1.0]:
		fighter.reset_at(Vector2(1500,560))
		fighter.facing = direction
		fighter.receive_hit(20,-direction,false,400,-360,true)
		var observed := {}
		for tick in range(240):
			var state := Reactions.state_for(fighter)
			if not state.is_empty():
				check(state["direction"] == direction,"Reação conserva orientação do golpe")
				if state["sheet"] == "fall": observed[state["frame"]] = true
			fighter.advance(1.0/120.0,0,false,false,false)
		for required in [0,1,2,3,4,5,6,8,9,10,11]:
			check(observed.has(required),"Queda e recuperação exibem etapa %d" % required)
		check(not fighter.falling and fighter.grounded() and fighter.health == 480.0,"Vivo termina recuperação sem mudar dano")
		fighter.reset_at(Vector2(1500,560))
		fighter.facing = direction
		fighter.receive_hit(500,-direction,false,400,-360,true)
		for tick in range(240): fighter.advance(1.0/120.0,1,true,true,true)
		check(fighter.grounded() and fighter.knocked_out and Reactions.state_for(fighter)["frame"] == 7,"Nocaute permanece realmente deitado")
		check(not fighter.begin_attack("punch_light") and not fighter.walking,"Derrotado não levanta por comandos")
	arena.restart_match()
	arena.entrance.finish()
	check(not fighter.falling and Reactions.state_for(fighter).is_empty(),"Revanche limpa reações")
	if "--render" in OS.get_cmdline_user_args():
		for hit in [["high",0],["mid",1],["low",2]]:
			arena.start_match(3,2,false)
			fighter.receive_hit(8,-1,false,420,0,false,hit[0])
			fighter.hurt_age = fighter.hurt_duration*0.30
			fighter.flash = 0.0
			fighter.queue_redraw()
			await capture("res://tools/enzo-hurt-%s.png" % hit[0])
		for shot in [[0.26,"air"],[0.51,"impact"],[0.71,"lying"],[0.90,"getup"]]:
			arena.start_match(3,2,false)
			fighter.receive_hit(20,-1,false,400,-360,true)
			for tick in range(ceili(shot[0]*120.0)): fighter.advance(1.0/120.0,0,false,false,false)
			arena.update_camera(0,true)
			await capture("res://tools/enzo-fall-%s.png" % shot[1])
		arena.start_match(3,2,false)
		fighter.receive_hit(500,-1,false,400,-360,true)
		for tick in range(240): fighter.advance(1.0/120.0,0,false,false,false)
		await capture("res://tools/enzo-fall-ko.png")
	arena.queue_free()
	await process_frame
	print("REAÇÕES DO ENZO: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
