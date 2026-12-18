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
	var eating = selector.EnzoSelection
	var image_rect := Rect2(Vector2.ZERO,eating.ATLAS.get_size())
	for index in range(16):
		var data: Dictionary = eating.frame_data(index)
		assert(image_rect.encloses(data["region"]),"Quadro completo dentro da prancha")
		assert(data["anchor_pixels"] > 0,"Nariz detectado para estabilizar o rosto")
		assert(Vector2(data["offset"]).length() < 25.0,"Ajuste pequeno conserva o enquadramento")
	assert(eating.frame_index(0.0) == eating.frame_index(2.5),"Ciclo fecha sem salto de pose")
	selector.set_choices(3,3,false)
	selector.hide()
	var eating_age: float = selector.preview_age
	selector._process(1.0)
	assert(selector.preview_age == eating_age,"Comer também congela fora da seleção")
	selector.queue_free()
	await process_frame
	print("PRÉVIAS: 55 verificações, 0 falhas")
	quit()
