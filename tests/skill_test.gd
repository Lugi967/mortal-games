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
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	for identity in [0,1,4]:
		arena.start_match(identity,1 if identity == 0 else 0,false)
		check(arena.p1.skill_charge == 0 and arena.p2.skill_charge == 0,"Ambos começam com barra vazia")
		check(not arena.p1.skill_ready(),"Barra vazia não indica pronta")
		arena.p1.begin_attack("punch_light")
		arena.resolve_hit(arena.p1,arena.p2)
		check(arena.p1.skill_charge == 4 and arena.p2.health == 492,"Soco de oito carrega quatro por cento")
		check(arena.p2.skill_charge == 0,"Receber dano não carrega habilidade")
		arena.reset_match()
		arena.p2.advance(0.2,0,false,true,false)
		arena.p1.begin_attack("punch_light")
		arena.resolve_hit(arena.p1,arena.p2)
		check(is_equal_approx(arena.p1.skill_charge,0.48),"Defesa carrega só pelo dano reduzido")
		arena.reset_match()
		arena.p2.health = 1
		arena.p1.begin_attack("punch_heavy")
		arena.resolve_hit(arena.p1,arena.p2)
		check(arena.p1.skill_charge == 0.5,"Nocaute conta apenas a vida restante")
		arena.p1.gain_skill_from_damage(200)
		check(arena.p1.skill_charge == 100 and arena.p1.skill_ready(),"Barra completa limita em cem e fica pronta")
		arena.p1.gain_skill_from_damage(999)
		check(arena.p1.skill_charge == 100,"Dano extra não transborda barra")
		arena.p1.gain_skill_from_damage(-500)
		check(arena.p1.skill_charge == 100,"Dano negativo não esvazia barra")
		arena.reset_match()
		check(arena.p1.skill_charge == 0 and arena.p2.skill_charge == 0,"Revanche limpa as duas barras")
		arena.p2.begin_attack("kick_light")
		arena.resolve_hit(arena.p2,arena.p1)
		check(arena.p2.skill_charge == 6.5 and arena.p1.skill_charge == 0,"P2 também carrega ao causar dano")
		arena.p2.gain_skill_from_damage(187)
		check(arena.p2.skill_ready(),"Duzentos de dano acumulados completam barra")
	arena.reset_match()
	arena.p1.position.x = 1500
	arena.p2.position.x = 2000
	arena.p1.begin_attack("punch_light")
	for step in range(50):
		arena._physics_process(1.0/120.0)
	check(arena.p1.skill_charge == 0,"Golpe errado não carrega")
	arena.reset_match()
	arena.p1.position.x = 1700
	arena.p2.position.x = 1830
	arena.p1.begin_attack("punch_light")
	for step in range(50):
		arena._physics_process(1.0/120.0)
	check(arena.p1.skill_charge == 4,"Mesmo golpe carrega uma única vez na simulação")
	var before: float = arena.p1.skill_charge
	arena.paused = true
	arena._physics_process(1.0)
	check(arena.p1.skill_charge == before,"Pausa não gera carga")
	arena.queue_free()
	await process_frame
	print("HABILIDADE: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
