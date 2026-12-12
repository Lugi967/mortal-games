extends SceneTree
## Verifica recursos, transparência e seleção de poses do Degustador.
var failures: int = 0
var checks: int = 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if condition:
		print("OK: " + label)
	else:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene: PackedScene = load("res://scenes/degustador.tscn")
	var fighter: ArenaFighter = scene.instantiate()
	root.add_child(fighter)
	fighter.reset_at(Vector2(390,560))
	check(fighter.identity == 0 and fighter.use_illustrated_art, "Cena do Degustador usa a arte ilustrada")
	for pose in ["idle", "punch", "kick"]:
		var texture: Texture2D = fighter.DEGUSTADOR_ART[pose]
		var image := texture.get_image()
		check(image.get_width() == 1024 and image.get_height() == 1536, "Dimensões do PNG: " + pose)
		check(image.get_pixel(0, 0).a == 0.0 and image.get_pixel(1023, 1535).a == 0.0, "Fundo transparente: " + pose)
		check(image.get_pixel(512, 800).a > 0.9, "Personagem visível: " + pose)
	check(fighter.illustrated_pose() == "idle", "Guarda na ausência de golpe")
	fighter.begin_attack("punch")
	check(fighter.illustrated_pose() == "idle", "Preparação do soco")
	fighter.advance(0.15, 0.0, false, false, false)
	check(fighter.illustrated_pose() == "punch", "Pose de soco durante o impacto")
	fighter.advance(0.18, 0.0, false, false, false)
	check(fighter.illustrated_pose() == "idle", "Retorno à guarda na recuperação")
	fighter.reset_at(Vector2(390, 560))
	fighter.begin_attack("kick")
	fighter.advance(0.20, 0.0, false, false, false)
	check(fighter.illustrated_pose() == "kick", "Pose de chute durante o impacto")
	fighter.reset_at(Vector2(390, 560))
	check(fighter.illustrated_pose() == "idle", "Reinício restaura a guarda")
	var doug_scene: PackedScene = load("res://scenes/doug_xbox.tscn")
	var doug: ArenaFighter = doug_scene.instantiate()
	root.add_child(doug)
	doug.reset_at(Vector2(890, 560))
	check(doug.identity == 1 and doug.use_illustrated_art, "Cena do Doug usa sua arte ilustrada")
	for pose in ["idle", "punch", "kick", "jump"]:
		var texture: Texture2D = doug.DOUG_ART[pose]
		var image := texture.get_image()
		check(image.get_width() >= 1000 and image.get_height() >= 1200, "PNG do Doug em alta resolução: " + pose)
		check(image.get_pixel(0, 0).a == 0.0 and image.get_pixel(image.get_width()-1, image.get_height()-1).a == 0.0, "Transparência do Doug: " + pose)
	check(doug.illustrated_pose() == "idle", "Doug em guarda no chão")
	doug.advance(0.1, 0.0, true, false, false)
	check(doug.illustrated_pose() == "jump", "Doug troca para pose de salto ao subir")
	doug.velocity.y = 100.0
	check(doug.illustrated_pose() == "jump", "Doug mantém pose de salto ao descer")
	doug.begin_attack("air_punch_light")
	doug.advance(0.15, 0.0, false, false, false)
	check(doug.illustrated_pose() == "air_punch", "Nova arte de soco aéreo tem prioridade sobre pose de salto")
	doug.reset_at(Vector2(890, 560))
	doug.begin_attack("kick")
	doug.advance(0.2, 0.0, false, false, false)
	check(doug.illustrated_pose() == "kick", "Doug usa arte de chute no ataque")
	doug.reset_at(Vector2(890, 560))
	check(doug.illustrated_pose() == "idle", "Doug retorna à guarda após reiniciar")
	print("ARTE: %d verificações, %d falhas" % [checks, failures])
	fighter.queue_free()
	doug.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
