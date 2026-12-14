extends SceneTree
var checks := 0
var failures := 0
const Air = preload("res://scripts/degustador_air_motion.gd")
const Moves = preload("res://scripts/move_database.gd")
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
	for facing in [-1.0,1.0]:
		fighter.facing = facing
		fighter.reset_at(Vector2(640,560))
		fighter.advance(1.0/120.0,-facing,true,false,false)
		check(fighter.jump_kind == 2 and fighter.jump_facing == facing,"Recuo preserva a orientação nos dois lados")
		check(is_equal_approx(fighter.velocity.x,-facing*320.0),"Impulso do salto para trás")
		var observed := {}
		for i in range(150):
			if fighter.jumping or fighter.landing_time > 0:
				observed[Air.back_jump_frame(fighter.jump_age,fighter.velocity.y,fighter.grounded(),fighter.landing_time)] = true
			fighter.advance(1.0/120.0,0,false,false,false)
		for frame in range(8): check(observed.has(frame),"Recuo mostra quadro %d" % frame)
		check((fighter.position.x-640)*facing < -200,"Recuo continua depois de soltar direção")
		check(fighter.grounded() and fighter.illustrated_pose() == "idle","Aterrissagem retorna à guarda")
		fighter.reset_at(Vector2(640,560))
		fighter.advance(0.01,-facing,true,false,false)
		var initial_velocity := fighter.velocity.x
		check(fighter.begin_attack("air_punch_light"),"Soco no salto para trás inicia")
		fighter.advance(0.01,0,false,false,false)
		check(is_equal_approx(fighter.velocity.x,initial_velocity),"Soco aéreo conserva impulso horizontal")
	for id in Moves.FLUID_AIR_TIMING:
		var move := Moves.get_move(id,0)
		check(Air.supports(id),"Golpe tem sequência própria: "+id)
		var offset: int = int(Air.TECHNIQUE_ROWS[id])*4 if Air.TECHNIQUE_ROWS.has(id) else 0
		check(Air.attack_frame(move,0) == offset,"Preparação antes do acerto: "+id)
		var hit_frame := 1 if Air.TECHNIQUE_ROWS.has(id) else 3
		check(Air.attack_frame(move,float(move["startup"])+0.001) == offset+hit_frame,"Extensão corresponde ao início da colisão: "+id)
		var last_frame := 3 if Air.TECHNIQUE_ROWS.has(id) else 7
		check(Air.attack_frame(move,float(move["startup"])+float(move["active"])+float(move["recovery"])-0.001) == offset+last_frame,"Recuperação final: "+id)
		check(move["damage"] == Moves.get_move(id)["damage"],"Dano preservado: "+id)
		check(Moves.get_move(id,1)["startup"] == move["startup"],"Doug compartilha fluidez aérea: "+id)
	for kind in Air.TEXTURES:
		var count := 16 if kind == "air-techniques" else 8
		var first := Air.frame_data(kind,0)
		var source: Image = Air.TEXTURES[kind].get_image()
		for index in range(count):
			var data := Air.frame_data(kind,index)
			check(data["bounds"].size.y > 100 and data["bounds"].size.x > 70,"Figura completa %s/%d" % [kind,index])
			check(data["pivot"] == first["pivot"] and data["scale"] == first["scale"],"Pivô e escala constantes %s/%d" % [kind,index])
			check(data["bounds"].size.y*data["scale"] <= 390,"Altura proporcional aos lutadores %s/%d" % [kind,index])
			var region: Rect2 = data["region"]
			check(source.get_pixelv(Vector2i(region.position+Vector2(4,4))).a < 0.4,"Fundo transparente %s/%d" % [kind,index])
	fighter.reset_at(Vector2(640,560))
	fighter.advance(0.01,0,true,false,false)
	fighter.begin_attack("air_punch_light")
	fighter.advance(0.27,0,false,false,false)
	check(fighter.request_attack("air_kick"),"Comando aéreo aceito nos últimos 120 ms")
	check(not fighter.request_attack("kick_light"),"Golpe terrestre não fica preparado no ar")
	for i in range(14): fighter.advance(1.0/120.0,0,false,false,false)
	check(fighter.move["id"] == "air_kick" and fighter.attack_time > 0,"Segundo golpe aéreo após a recuperação")
	fighter.reset_at(Vector2(640,550))
	fighter.velocity.y = 300
	fighter.begin_attack("air_down_kick")
	fighter.advance(0.06,0,false,false,false)
	check(fighter.grounded() and fighter.attack_time == 0 and not fighter.active_hit(),"Pousar encerra golpe e colisão aéreos")
	fighter.reset_at(Vector2(640,560))
	fighter.advance(0.01,-fighter.facing,true,false,false)
	fighter.receive_hit(8,1,false)
	check(not fighter.jumping and fighter.illustrated_pose() == "hurt","Dano interrompe o recuo")
	fighter.reset_at(Vector2(640,560))
	check(fighter.jump_age == 0 and fighter.landing_time == 0,"Revanche limpa animação aérea")
	fighter.queue_free()
	await process_frame
	print("DEGUSTADOR NO AR: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
