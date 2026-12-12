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
		var image: Image = fighter.BlockAnimation.ATLASES[identity].get_image()
		print("ALPHA %d: %f / %f" % [identity,image.get_pixel(4,4).a,image.get_pixel(image.get_width()/3, image.get_height()/4).a])
		check(image.get_pixel(4,4).a < 0.4,"Fundo de bloqueio transparente")
		for frame in range(6):
			var data: Dictionary = fighter.BlockAnimation.frame_data(identity,frame)
			check(data["bounds"].size.y > 100,"Desenho de bloqueio completo")
			check(data["scale"] == fighter.BlockAnimation.frame_data(identity,0)["scale"],"Escala comum em pé e agachado")
		for low in [false,true]:
			fighter.facing = -1.0
			fighter.reset_at(Vector2(640,560))
			fighter.advance(1.0/24.0,0,false,true,low)
			check(fighter.block_frame() == (3 if low else 0),"Entrada na defesa em duplas")
			fighter.advance(1.0/12.0,0,false,true,low)
			check(fighter.block_frame() == (4 if low else 1) and fighter.illustrated_pose() == "block","Mantém proteção enquanto segura botão")
			fighter.receive_hit(8,1,true,1100,-300,true)
			check(is_equal_approx(fighter.health,499.04) and not fighter.falling,"Defesa preserva redução de dano e evita queda")
			check(fighter.block_frame() == (5 if low else 2) and fighter.illustrated_pose() == "block","Impacto usa desenho de absorção")
			check(fighter.block_facing == -1 and not fighter.is_hurt_animating(),"Impacto mantém orientação e não usa dor")
			fighter.advance(0.05,0,false,true,low)
			check(fighter.guard and fighter.crouch == low,"Segurar defesa conserva proteção durante impacto")
			check(fighter.blocks_move(fighter.Moves.get_move("sweep")) == low,"Bloqueio baixo respeita altura durante impacto")
			fighter.receive_hit(8,1,true)
			check(fighter.block_age == 0,"Novo impacto reinicia reação")
			fighter.advance(0.2,0,false,true,low)
			check(fighter.block_frame() == (4 if low else 1),"Fim de impacto retorna à proteção")
			fighter.advance(0.5,0,false,false,false)
			check(fighter.illustrated_pose() == "idle","Soltar defesa retorna à guarda animada")
		fighter.reset_at(Vector2(640,560))
		fighter.advance(0.2,0,false,true,false)
		fighter.receive_hit(8,1,true)
		fighter.receive_hit(8,1,false)
		check(fighter.block_age > 1 and fighter.illustrated_pose() == "hurt","Golpe que atravessa defesa cancela bloqueio")
		fighter.reset_at(Vector2(640,560))
		fighter.health = 0.5
		fighter.receive_hit(8,1,true)
		check(fighter.knocked_out and fighter.illustrated_pose() == "fall","Dano residual letal passa à queda")
		fighter.reset_at(Vector2(640,560))
		check(fighter.block_age > 1 and fighter.guard_age == 0 and not fighter.guard,"Revanche limpa defesa")
	fighter.queue_free()
	await process_frame
	print("BLOQUEIO: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
