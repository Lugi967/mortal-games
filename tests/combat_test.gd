extends SceneTree
## Executar: Godot_console.exe --headless --path . --script res://tests/combat_test.gd

var failures: int = 0
var checks: int = 0

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FALHOU: " + description)
	else:
		print("OK: " + description)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene: PackedScene = load("res://scenes/arena.tscn")
	var arena = scene.instantiate()
	root.add_child(arena)
	await process_frame
	arena.start_match(0, 1, false)
	arena.set_physics_process(false)
	var a: ArenaFighter = arena.p1
	var b: ArenaFighter = arena.p2
	check(a.identity == 0 and b.identity == 1, "Dois modelos e identidades corretos")
	check(a.health == 500.0 and b.health == 500.0, "Vida inicial")
	check(InputMap.has_action("p1_punch") and InputMap.has_action("p2_guard"), "Controles registrados")
	var start_x: float = a.position.x
	a.advance(0.1, 1.0, false, false, false)
	check(is_equal_approx(a.position.x, start_x+26.0), "Movimento acompanha tempo decorrido")
	a.advance(0.1, 0.0, true, false, false)
	check(a.position.y < 560.0 and a.velocity.y < 0.0, "Pulo sai do chão")
	var air_velocity := a.velocity.y
	a.advance(0.01, 0.0, true, false, false)
	check(a.velocity.y > air_velocity, "Não permite pulo duplo")
	for i in range(120):
		a.advance(1.0 / 60.0, 0.0, false, false, false)
	check(a.grounded() and a.position.y == 560.0, "Gravidade e pouso no piso")
	a.advance(10.0, -1.0, false, false, false)
	check(a.position.x == 100.0, "Limite esquerdo")
	a.advance(20.0, 1.0, false, false, false)
	check(a.position.x == arena.MAP_RIGHT, "Limite direito do mapa grande")
	arena.reset_match()
	a.position.x = 500.0
	b.position.x = 520.0
	arena.separate_fighters()
	var minimum := a.body_radius()+b.body_radius()
	check(is_equal_approx(absf(a.position.x - b.position.x), minimum), "Corpos não se atravessam no chão")
	a.position = Vector2(100, 560)
	b.position = Vector2(102, 560)
	arena.separate_fighters()
	check(a.position.x >= 100.0 and b.position.x >= 100.0 and absf(a.position.x - b.position.x) >= minimum, "Separação respeita a parede")
	arena.reset_match()
	a.position.x = 500.0
	b.position.x = 630.0
	check(a.begin_attack("punch"), "Inicia soco")
	check(not a.begin_attack("kick"), "Não interrompe golpe com outro golpe")
	for i in range(18):
		arena._physics_process(1.0 / 60.0)
	check(is_equal_approx(b.health, 492.0), "Soco tira 8 e acerta só uma vez")
	arena.reset_match()
	a.position.x = 500.0
	b.position.x = 665.0
	a.begin_attack("kick")
	for i in range(27):
		arena._physics_process(1.0 / 60.0)
	check(is_equal_approx(b.health, 487.0), "Chute tem alcance maior e causa 13 de dano")
	arena.reset_match()
	a.begin_attack("punch")
	for i in range(30):
		arena._physics_process(1.0 / 60.0)
	check(b.health == 500.0, "Golpe fora de alcance não acerta")
	arena.reset_match()
	a.position.x = 500.0
	b.position.x = 630.0
	Input.action_press("p2_guard")
	arena._physics_process(1.0 / 60.0)
	a.begin_attack("punch")
	for i in range(18):
		arena._physics_process(1.0 / 60.0)
	Input.action_release("p2_guard")
	check(is_equal_approx(b.health, 499.04), "Defesa reduz dano para 12 por cento")
	arena.reset_match()
	a.position.x = 500.0
	b.position.x = 630.0
	arena.paused = true
	var before := a.position
	Input.action_press("p1_right")
	arena._physics_process(0.5)
	Input.action_release("p1_right")
	check(a.position == before, "Pausa congela a simulação")
	arena.paused = false
	arena.toggle_references()
	check(arena.ref_layer.visible, "Fichas oficiais carregadas e visíveis")
	before = a.position
	arena._physics_process(0.5)
	check(a.position == before, "Consultar fichas congela o combate")
	arena.toggle_references()
	b.health = 1.0
	a.begin_attack("punch")
	for i in range(18):
		arena._physics_process(1.0 / 60.0)
	check(b.knocked_out and arena.winner == "DEGUSTADOR VENCEU", "Nocaute encerra o combate")
	arena.reset_match()
	check(a.health == 500.0 and b.health == 500.0 and not b.knocked_out and arena.winner.is_empty(), "Reinício restaura a partida")
	arena.toggle_cpu()
	seed(42)
	for i in range(600):
		arena._physics_process(1.0 / 60.0)
	check(a.health < 500.0, "CPU se aproxima e acerta o adversário")
	check(a.position.x >= arena.MAP_LEFT and a.position.x <= arena.MAP_RIGHT and b.position.x >= arena.MAP_LEFT and b.position.x <= arena.MAP_RIGHT, "Simulação prolongada mantém limites")
	print("RESULTADO: %d verificações, %d falhas" % [checks, failures])
	arena.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
