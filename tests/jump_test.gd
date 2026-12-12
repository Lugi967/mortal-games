extends SceneTree
var checks: int = 0
var failures: int = 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var fighter: ArenaFighter = load("res://scenes/fighter.tscn").instantiate()
	root.add_child(fighter)
	for identity in range(2):
		fighter.identity = identity
		for frame in range(12):
			var data: Dictionary = fighter.JumpAnimation.frame_data(identity,frame)
			check(data["bounds"].size.y > 100 and data["bounds"].size.x > 70,"Desenho de salto completo")
			check(data["scale"] == fighter.JumpAnimation.frame_data(identity,0)["scale"],"Escala constante em todos os quadros")
		for orientation in [-1.0,1.0]:
			fighter.facing = orientation
			for axis in [-1.0,0.0,1.0]:
				fighter.reset_at(Vector2(640,560))
				fighter.advance(1.0/120.0,axis,true,false,false)
				var kind := 0 if axis == 0 else (1 if axis*orientation > 0 else 2)
				check(fighter.jump_kind == kind and fighter.illustrated_pose() == "jump","Direção seleciona sequência correta")
				check(fighter.velocity.y < 0 and signf(fighter.velocity.x) == axis,"Salto sobe e se desloca na direção pedida")
				check(fighter.jump_facing == orientation,"Salto preserva orientação inicial")
				var observed := {}
				for step in range(150):
					observed[fighter.jump_frame()%4] = true
					fighter.advance(1.0/120.0,0,false,false,false)
				for phase in range(4):
					check(observed.has(phase),"Sequência passa por subida, ápice, descida e aterrissagem")
				check(fighter.grounded() and fighter.illustrated_pose() == "idle","Aterrissagem retorna à guarda")
		fighter.reset_at(Vector2(640,560))
		fighter.advance(0.01,0,true,false,false)
		var initial_age: float = fighter.jump_age
		fighter.advance(0.01,0,true,false,false)
		check(fighter.jump_age > initial_age and fighter.velocity.y > -690,"Segundo comando não reinicia salto no ar")
		check(fighter.begin_attack("air_punch_light"),"Golpe aéreo continua disponível")
		fighter.advance(0.15,0,false,false,false)
		check(fighter.illustrated_pose() == "air_punch","Ataque aéreo tem prioridade visual")
		fighter.receive_hit(8,1,false)
		check(not fighter.jumping and fighter.illustrated_pose() == "hurt","Golpe recebido interrompe salto ilustrado")
		fighter.reset_at(Vector2(640,560))
		check(not fighter.jumping and fighter.jump_age == 0 and fighter.landing_time == 0,"Revanche limpa salto")
	for kind in range(3):
		for tick in range(11):
			var first := fighter.JumpAnimation.frame_index(tick/12.0+0.0001,kind,false)
			var second := fighter.JumpAnimation.frame_index(tick/12.0+1.0/24.0,kind,false)
			check(first == second,"Cada par de quadros mantém o mesmo desenho")
	fighter.queue_free()
	await process_frame
	print("SALTOS: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
