extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var selector = load("res://scripts/character_select.gd").new()
	root.add_child(selector)
	await process_frame
	selector.set_process(false)
	selector.preview_age = 0.0
	selector._process(0.25)
	assert(is_equal_approx(selector.preview_age,0.25),"O relógio avança na seleção")
	assert(selector.IdlePreview.frame_index(selector.preview_age) != 0,"A prévia muda o desenho da guarda")
	selector.hide()
	selector._process(1.0)
	assert(is_equal_approx(selector.preview_age,0.25),"A prévia suspende quando a seleção está oculta")
	selector.show()
	selector.set_choices(1,0,false)
	selector._process(0.25)
	assert(selector.p1_choice.selected == 1 and selector.p2_choice.selected == 0,"A animação acompanha a troca de personagens")
	assert(is_equal_approx(selector.preview_age,0.5),"O relógio retoma na seleção")
	selector.queue_free()
	await process_frame
	print("PRÉVIAS: 5 verificações, 0 falhas")
	quit()
