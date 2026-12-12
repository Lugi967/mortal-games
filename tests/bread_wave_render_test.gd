extends SceneTree
var failures: int = 0
var checks: int = 0

func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(512,512)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var background := ColorRect.new()
	background.color = Color("405b78")
	background.size = Vector2(512,512)
	viewport.add_child(background)
	var wave = load("res://scripts/bread_wave_visual.gd").new()
	wave.position = Vector2(256,460)
	wave.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	wave.waves.append({"origin":Vector2.ZERO,"direction":1.0,"age":0.0})
	viewport.add_child(wave)
	await process_frame
	await RenderingServer.frame_post_draw
	var rendered := viewport.get_texture().get_image()
	var data: Dictionary = wave.BreadArt.frame_data("special",5)
	var source: Image = wave.BreadArt.TEXTURES["special"].get_image()
	var region: Rect2 = data["region"]
	var pivot: Vector2 = data["pivot"]
	var factor: float = data["scale"]
	var residual_checks := 0
	var visible_checks := 0
	for y in range(5,int(region.size.y)-5,13):
		for x in range(5,int(region.size.x)-5,13):
			var pixel := source.get_pixel(int(region.position.x)+x,int(region.position.y)+y)
			var at := Vector2i(wave.position+(Vector2(x,y)-pivot)*factor)
			if not Rect2i(2,2,508,508).has_point(at): continue
			var actual := rendered.get_pixelv(at)
			if pixel.a < 0.10 and pixel.r < 0.1:
				check(actual.is_equal_approx(background.color),"Fundo residual não forma retângulo escuro")
				residual_checks += 1
			if pixel.a > 0.9 and pixel.r > 0.7:
				visible_checks += 1 if actual.r > background.color.r+0.15 else 0
	check(residual_checks > 0,"Teste cobre o fundo transparente ao redor da onda")
	check(visible_checks > 20,"Onda dourada continua visível")
	rendered.save_png("res://drafts/homem-pao-v1/wave-transparency-fixed.png")
	viewport.queue_free()
	await process_frame
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.start_match(2,1,false)
	arena.pad_transition_delay = 0.0
	arena.p1.position.x = 1500
	arena.p2.position.x = 2000
	arena.p1.skill_charge = 100
	arena.p1.begin_special("bread",1)
	for frame in range(9):
		for step in range(10): arena._physics_process(1.0/120.0)
		arena.update_camera(0.0,true)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://drafts/homem-pao-v1/special-fixed-%02d.png" % frame)
	arena.p2.health = 0
	arena.winner = "HOMEM PÃO VENCEU"
	arena.begin_victory()
	arena.victory.advance(2.0)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://drafts/homem-pao-v1/victory-no-pose.png")
	check(arena.p1.visible and arena.victory.phase() == "name","Vitória mantém personagem na guarda, sem pose extra")
	arena.queue_free()
	await process_frame
	print("ONDA E VITÓRIA: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
