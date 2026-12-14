extends SceneTree
const Motion = preload("res://scripts/rival_motion.gd")
const Moves = preload("res://scripts/move_database.gd")
var checks := 0
var failures := 0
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
	for identity in [1,2]:
		fighter.identity = identity
		for kind in Motion.TEXTURES[identity]:
			var image: Image = Motion.TEXTURES[identity][kind].get_image()
			for index in range(20 if kind == "mobility" else 16):
				var data := Motion.frame_data(identity,kind,index)
				var bounds: Rect2 = data["bounds"]
				var region: Rect2 = data["region"]
				check(bounds.size.x > 50 and bounds.size.y > 80,"Figura completa %d/%s/%d" % [identity,kind,index])
				check(bounds.size.y*data["scale"] < 395,"Proporção da arena %d/%s/%d" % [identity,kind,index])
				check(image.get_pixelv(Vector2i(region.position+Vector2(3,3))).a < 0.4,"Transparência %d/%s/%d" % [identity,kind,index])
				if kind == "mobility" and index < 12:
					check(is_equal_approx(data["pivot"].y,bounds.end.y),"Pé no chão ao caminhar")
		for direction in [-1.0,1.0]:
			fighter.facing = direction
			fighter.reset_at(Vector2(640,560))
			fighter.advance(0.02,direction,false,false,false)
			var state := Motion.animation_for(fighter)
			check(state.get("sheet") == "mobility" and state.get("frame") == 8,"Partida ilustrada")
			for i in range(20): fighter.advance(1.0/120.0,direction,false,false,false)
			check(Motion.animation_for(fighter).get("frame",99) < 8,"Ciclo de caminhada")
			fighter.advance(0.01,0,false,false,false)
			check(Motion.animation_for(fighter).get("frame") == 10,"Frenagem ilustrada")
			fighter.advance(0.07,0,false,false,false)
			check(Motion.animation_for(fighter).get("frame") == 11,"Assenta na guarda")
			fighter.advance(0.07,0,false,false,false)
			check(Motion.animation_for(fighter).is_empty() and fighter.illustrated_pose() == "idle","Guarda original preservada")
			fighter.reset_at(Vector2(640,560))
			fighter.advance(0.01,-direction,true,false,false)
			check(Motion.animation_for(fighter).get("direction") == direction,"Recuo mantém orientação")
			var seen := {}
			for i in range(150):
				state = Motion.animation_for(fighter)
				if state.get("sheet") == "mobility": seen[state["frame"]] = true
				fighter.advance(1.0/120.0,0,false,false,false)
			for frame in range(12,20): check(seen.has(frame),"Quadro do recuo %d" % frame)
			check((fighter.position.x-640)*direction < -200 and fighter.grounded(),"Recuo conserva impulso e pousa")
		for id in Moves.FLUID_LIGHT_TIMING.keys()+Moves.FLUID_AIR_TIMING.keys():
			var move := Moves.get_move(id,identity)
			fighter.reset_at(Vector2(640,430 if int(move["group"]) == 1 else 560))
			check(fighter.begin_attack(id),"Golpe inicia: "+id)
			var preparation := Motion.animation_for(fighter)
			check(not preparation.is_empty(),"Preparação ilustrada: "+id)
			fighter.attack_time = fighter.attack_duration-float(move["startup"])-0.001
			var state := Motion.animation_for(fighter)
			check(not state.is_empty() and state["frame"] != preparation["frame"] and fighter.active_hit(),"Extensão sincronizada ao acerto: "+id)
			check(move["damage"] == Moves.get_move(id)["damage"],"Dano preservado: "+id)
		fighter.reset_at(Vector2(640,560))
		fighter.begin_attack("punch_light")
		fighter.advance(0.22,0,false,false,false)
		check(fighter.request_attack("kick_light"),"Tolerância de comando em ambos os personagens")
		for i in range(12): fighter.advance(1.0/120.0,0,false,false,false)
		check(fighter.move["id"] == "kick_light" and fighter.pending_attack.is_empty(),"Comando consumido uma só vez")
		fighter.reset_at(Vector2(640,560))
		fighter.advance(0.01,0,true,false,false)
		fighter.begin_attack("air_punch_light")
		fighter.advance(0.27,0,false,false,false)
		check(fighter.request_attack("air_kick"),"Comando aéreo preparado")
		fighter.receive_hit(8,-1,false)
		check(fighter.pending_attack.is_empty() and Motion.animation_for(fighter).is_empty(),"Dano cancela sequência e usa reação existente")
		fighter.reset_at(Vector2(640,550))
		fighter.velocity.y = 300
		fighter.begin_attack("air_kick")
		fighter.advance(0.06,0,false,false,false)
		check(fighter.grounded() and not fighter.active_hit() and fighter.attack_time == 0,"Pouso encerra golpe aéreo")
		fighter.reset_at(Vector2(640,560))
		fighter.start_barrel_pose("carry")
		check(Motion.animation_for(fighter).is_empty(),"Barris preservam animação própria")
		fighter.stop_barrel_pose()
		if identity == 1:
			fighter.skill_charge = 100
			fighter.toggle_sword()
			check(Motion.animation_for(fighter).is_empty(),"Espada mantém arte armada")
			fighter.stop_sword()
		else:
			fighter.skill_charge = 100
			fighter.begin_special("bread",1)
			check(Motion.animation_for(fighter).is_empty(),"Especial do pão preservado")
	fighter.queue_free()
	await process_frame
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	for identity in [1,2]:
		arena.start_match(identity,0,false)
		for id in Moves.FLUID_LIGHT_TIMING.keys()+Moves.FLUID_AIR_TIMING.keys():
			arena.demo_move(id)
			arena.pad_transition_delay = 0.0
			for frame in range(240): arena._physics_process(1.0/120.0)
			check(is_equal_approx(arena.p2.health,500.0-float(Moves.get_move(id)["damage"])),"Dano único na arena %d/%s" % [identity,id])
		arena.start_match(identity,0,false)
		arena.pad_transition_delay = 0.0
		Input.action_press("p1_left")
		Input.action_press("p1_jump")
		arena.process_player(arena.p1,"p1_",1.0/120.0)
		Input.action_release("p1_jump")
		check(arena.p1.jump_kind == 2 and Motion.animation_for(arena.p1).get("sheet") == "mobility","Comandos reais iniciam recuo")
		await process_frame
		Input.action_press("p1_kick")
		arena.process_player(arena.p1,"p1_",1.0/120.0)
		Input.action_release("p1_kick")
		Input.action_release("p1_left")
		check(arena.p1.move.get("id") == "air_back_kick" and Motion.animation_for(arena.p1).get("sheet") == "air","Comandos reais combinam pulo para trás e chute")
		await process_frame
		var before := Motion.animation_for(arena.p1)
		var before_position: Vector2 = arena.p1.position
		arena.paused = true
		arena._physics_process(0.5)
		check(Motion.animation_for(arena.p1) == before and arena.p1.position == before_position,"Pausa congela quadro e física aérea")
		arena.paused = false
		arena.reset_match()
		check(arena.p1.pending_attack.is_empty() and arena.p1.jump_age == 0,"Revanche limpa sequência")
	arena.queue_free()
	await process_frame
	print("FLUIDEZ DOS DEMAIS: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
