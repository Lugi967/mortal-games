extends SceneTree

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	var a: ArenaFighter = arena.p1
	var b: ArenaFighter = arena.p2
	for first in range(arena.selector.CHARACTER_COUNT):
		for second in range(arena.selector.CHARACTER_COUNT):
			arena.start_match(first,second,false)
			var gap := a.body_radius()+b.body_radius()
			for side in [1.0,-1.0]:
				var fixed := Vector2(1900,560)
				var start := fixed - Vector2(side*gap,0)
				a.reset_at(start)
				b.reset_at(fixed)
				a.facing = side
				a.position.x += side*(gap+20)
				arena.separate_fighters(start,fixed)
				check(a.position == start and b.position == fixed,"Avanço rápido sem troca de lado")
				a.position.y -= 150
				a.position.x += side*30
				arena.separate_fighters(start,fixed)
				check(a.position.x == start.x,"Salto baixo mantém os corpos separados")
				a.position = Vector2(fixed.x,200)
				arena.separate_fighters()
				check(a.position.x == fixed.x,"Passagem livre acima da cabeça")
				for move in ["punch_light","elbow","advance_grab"]:
					a.reset_at(start)
					a.facing = side
					check(a.begin_attack(move) and a.hit_rect().intersects(b.melee_target()),"Contato de "+move)
				a.position.x = arena.MAP_LEFT if side > 0 else arena.MAP_RIGHT
				b.position.x = a.position.x + side
				arena.separate_fighters()
				check((b.position.x-a.position.x)*side == gap,"Separação no canto")
	if "--render-contact" in OS.get_cmdline_user_args():
		for pair in [[4,3],[3,3],[4,4],[0,1],[2,2]]:
			arena.start_match(pair[0],pair[1],false)
			a.position.x = 1900
			b.position.x = 1991
			arena.separate_fighters()
			arena.update_camera(0,true)
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://.godot/contact-%d-%d.png" % pair)
	print("CONTATO: %d combinações, %d falhas" % [arena.selector.CHARACTER_COUNT ** 2, failures])
	arena.queue_free()
	await process_frame
	quit(1 if failures else 0)
