extends SceneTree
var checks := 0
var failures := 0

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

func run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.start_match_intro(0,1,false)
	var props = arena.street_props
	check(props.barrels.is_empty(),"Não existem barris ao iniciar a partida")
	step(arena,3.8)
	check(arena.entrance.active and props.barrels.is_empty() and arena.elapsed == 0,"Entrada dos personagens não antecipa a entrega")
	step(arena,0.5)
	for tick in range(1900):
		if arena.elapsed >= 14.9: break
		arena._physics_process(1.0/120.0)
	check(props.barrels.is_empty(),"Aos 14,9 segundos de luta ainda não caiu nenhum barril")
	check(not props.delivery.is_empty() and props.delivery.released == 0,"Helicóptero se aproxima antes de soltar a carga")
	var first_x: float = props.delivery.xs[0]
	step(arena,0.12)
	check(props.barrels.size() == 1 and props.barrels[0].state == "falling","Primeiro barril cai aos 15 segundos de combate")
	check(is_equal_approx(props.barrels[0].at.x,first_x),"Barril sai da posição de carga marcada para a passagem")
	var clock: float = arena.stage.courier_age
	var at: Vector2 = props.barrels[0].at
	arena.toggle_pause()
	arena._physics_process(2.0)
	check(arena.stage.courier_age == clock and props.barrels[0].at == at,"Pausa congela voo, operador, hélices e barris")
	arena.toggle_pause()
	step(arena,0.6)
	check(props.barrels.size() == 2 and props.delivery.released == 2,"Mesma passagem lança somente dois barris")
	step(arena,4.0)
	check(props.delivery.is_empty() and arena.stage.courier_age < 0,"Helicóptero vai embora após a dupla")
	check(props.barrels.size() == 2 and props.barrels.all(func(b: Dictionary): return b.state == "ground"),"Os dois barris pousam e ficam disponíveis")
	step(arena,20.0)
	check(props.barrels.size() == 2 and props.delivery.is_empty(),"Não há terceira entrega enquanto os dois barris existem")
	props.shatter(props.barrels[0])
	step(arena,2.0)
	check(props.barrels.size() == 1 and props.delivery.is_empty(),"Um barril restante ainda impede nova passagem")
	props.shatter(props.barrels[0])
	step(arena,0.1)
	check(not props.delivery.is_empty() and props.barrels.is_empty(),"Só chama outra passagem depois que ambos somem")
	step(arena,2.1)
	check(props.barrels.size() == 2,"Reposição também é limitada a dois barris")
	arena.restart_match()
	check(props.barrels.is_empty() and props.delivery.is_empty() and arena.stage.courier_age < 0,"Revanche limpa barris e helicóptero e recomeça vazia")
	arena.queue_free()
	await process_frame
	print("ENTREGA POR HELICÓPTERO: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
