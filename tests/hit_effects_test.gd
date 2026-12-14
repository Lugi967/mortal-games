extends SceneTree
const FX = preload("res://scripts/hit_effects.gd")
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
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	for identity in range(3):
		for direction in [-1.0,1.0]:
			arena.start_match(identity,0,false)
			arena.p1.facing = direction
			arena.p1.position.x = 1800
			arena.p2.position.x = 1800+direction*100
			arena.p1.begin_attack("punch_light")
			arena.resolve_hit(arena.p1,arena.p2)
			check(arena.effects.size() == 1 and arena.effects[0]["style"] == "hit","Acerto ilustrado nos três lutadores e lados")
			check(arena.p2.health == 492,"Dano do soco preservado")
			check(arena.effects[0]["direction"] == direction,"Impacto acompanha orientação")
			check(arena.p2.hurt_rect().has_point(arena.effects[0]["at"]),"Impacto sobre o corpo do alvo")
			var life: float = arena.effects[0]["life"]
			arena.paused = true
			arena._physics_process(0.1)
			check(arena.effects[0]["life"] == life,"Pausa congela partículas")
			arena.paused = false
			arena.hit_pause = 0.05
			arena._physics_process(0.01)
			check(arena.effects[0]["life"] < life,"Impacto anima durante pausa curta de acerto")
			for i in range(45): arena._physics_process(1.0/120.0)
			check(arena.effects.is_empty(),"Partículas terminam sem acúmulo")
	arena.start_match(0,1,false)
	arena.p2.facing = -1
	arena.p2.advance(0.01,0,false,true,false)
	arena.p1.begin_attack("punch_light")
	arena.resolve_hit(arena.p1,arena.p2)
	check(arena.effects[0]["style"] == "guard" and arena.effects[0]["blocked"],"Defesa usa faíscas azuis")
	check(is_equal_approx(arena.p2.health,499.04),"Dano reduzido da defesa preservado")
	for style in ["barrel","bread","bullet"]:
		arena.reset_match()
		var definition := {"name":"teste","impact_style":style,"impact_at":arena.p2.position+Vector2(-20,-150),"damage":38.0,"push":640.0,"lift":-180.0,"down":true,"type":"mid","special":true,"direction":1.0}
		arena.resolve_hit(arena.p1,arena.p2,definition)
		check(arena.effects[0]["style"] == style,"Variação para "+style)
	arena.start_match(1,0,false)
	arena.p1.skill_charge = 100
	arena.p1.toggle_sword()
	arena.p1.advance(0.6,0,false,false,false)
	arena.p1.begin_attack("punch_light")
	arena.resolve_hit(arena.p1,arena.p2)
	check(arena.effects[0]["style"] == "sword","Espada usa corte ciano")
	for i in range(60):
		arena.p2.reset_at(Vector2(2000,560))
		arena.resolve_hit(arena.p1,arena.p2)
	check(arena.effects.size() == FX.MAX_EFFECTS,"Quantidade máxima de impactos limitada")
	arena.reset_match()
	check(arena.effects.is_empty(),"Revanche limpa partículas")
	arena.p2.health = 1
	arena.p1.begin_attack("punch_light")
	arena.resolve_hit(arena.p1,arena.p2)
	arena.winner = "DOUG XBOX VENCEU"
	arena.begin_victory()
	check(not arena.effects.is_empty(),"Nocaute preserva último impacto")
	for i in range(45): arena._physics_process(1.0/120.0)
	check(arena.effects.is_empty(),"Impacto termina durante vitória")
	arena.queue_free()
	await process_frame
	print("EFEITOS DE ACERTO: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
