extends Control
signal demo_requested(id: String)
signal close_requested
const Moves = preload("res://scripts/move_database.gd")
var first_button: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var backdrop := ColorRect.new()
	backdrop.color = Color("eef2e9")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var title := Label.new()
	title.text = "35 GOLPES + HABILIDADES  /  MANUAL DE COMBATE"
	title.position = Vector2(40, 20)
	title.add_theme_font_size_override("font_size",26)
	title.add_theme_color_override("font_color",Color("243128"))
	add_child(title)
	var close_button := Button.new()
	close_button.text = "VOLTAR · F2 / ESC / B"
	close_button.position = Vector2(1010, 20)
	close_button.size = Vector2(230, 38)
	close_button.pressed.connect(func(): close_requested.emit())
	add_child(close_button)
	var legend := Label.new()
	legend.text = "SL / SM / SP = socos leve / médio / pesado  ·  CL / CM / CP = chutes leve / médio / pesado\nXbox: X / Y / RB = socos · B / LB / RT = chutes · A pula · LT defende · ↑ técnica · LS corre · RS: Doug espada / Deg agarrão\nP1: F / T / Y = socos · G / V / B = chutes · W pula · H defende · Q técnica · Shift corre · E agarra · Z espada\nP2: J / U / I = socos · K / O / ; = chutes · ↑ pula · L defende · M técnica · . corre · N agarra · vírgula espada"
	legend.position = Vector2(40, 67)
	legend.add_theme_font_size_override("font_size",14)
	legend.add_theme_color_override("font_color",Color("41533c"))
	add_child(legend)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(40,174)
	scroll.size = Vector2(1200,490)
	add_child(scroll)
	var rows := VBoxContainer.new()
	rows.custom_minimum_size.x = 1175
	rows.add_theme_constant_override("separation",6)
	scroll.add_child(rows)
	var current_group := -1
	for row in Moves.SPECS:
		if row[2] != current_group:
			current_group = row[2]
			var heading := Label.new()
			heading.text = ["01 · GOLPES BÁSICOS", "02 · GOLPES AÉREOS", "03 · GOLPES DIRECIONAIS"][current_group]
			heading.add_theme_font_size_override("font_size",20)
			heading.add_theme_color_override("font_color",Color("487b36"))
			rows.add_child(heading)
		var button := Button.new()
		button.text = "%s     |     %s     |     %d dano     |     TESTAR →" % [row[1], Moves.command(row[0]), row[4]]
		button.custom_minimum_size = Vector2(1175,40)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size",16)
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color("ffffff")
		normal.border_color = Color("ccd8c5")
		normal.set_border_width_all(1)
		normal.set_corner_radius_all(4)
		normal.set_content_margin_all(10)
		var hover: StyleBoxFlat = normal.duplicate()
		hover.bg_color = Color("deecd5")
		button.add_theme_stylebox_override("normal",normal)
		button.add_theme_stylebox_override("hover",hover)
		button.add_theme_stylebox_override("pressed",hover)
		button.add_theme_color_override("font_color",Color("30482d"))
		button.add_theme_color_override("font_hover_color",Color("20381d"))
		button.add_theme_color_override("font_focus_color",Color("20381d"))
		button.add_theme_color_override("font_pressed_color",Color("20381d"))
		var id: String = row[0]
		button.pressed.connect(func(): demo_requested.emit(id))
		rows.add_child(button)
		if first_button == null:
			first_button = button
	var special_heading := Label.new()
	special_heading.text = "04 · ESPECIAIS DO DEGUSTADOR · CUSTO 25%"
	special_heading.add_theme_font_size_override("font_size",20)
	special_heading.add_theme_color_override("font_color",Color("674798"))
	rows.add_child(special_heading)
	for entry in [["special_gun","Andar atirando  |  ↓ depois → ou ←  |  3 balas de 20 dano"], ["special_bomb","Bomba de ponto  |  A + Y  |  P1: W + T / P2: ↑ + U  |  2s no chão · 40 dano"]]:
		var button := Button.new()
		button.text = entry[1]+"  |  TESTAR →"
		button.custom_minimum_size = Vector2(1175,46)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size",16)
		button.add_theme_color_override("font_color",Color.WHITE)
		button.add_theme_color_override("font_hover_color",Color.WHITE)
		var style := StyleBoxFlat.new()
		style.bg_color = Color("554173")
		style.set_content_margin_all(10)
		style.set_corner_radius_all(4)
		button.add_theme_stylebox_override("normal",style)
		var hover: StyleBoxFlat = style.duplicate()
		hover.bg_color = Color("76579e")
		button.add_theme_stylebox_override("hover",hover)
		button.add_theme_stylebox_override("pressed",hover)
		var id: String = entry[0]
		button.pressed.connect(func(): demo_requested.emit(id))
		rows.add_child(button)
	var bread_heading := Label.new()
	bread_heading.text = "04C · HOMEM PÃO · PANCADA DE FORNO"
	bread_heading.add_theme_font_size_override("font_size",20)
	rows.add_child(bread_heading)
	var bread_button := Button.new()
	bread_button.text = "↓ depois →/← · 25% de barra · 45 dano · onda curta de impacto | TESTAR →"
	bread_button.custom_minimum_size = Vector2(1175,46)
	bread_button.pressed.connect(func(): demo_requested.emit("special_bread"))
	rows.add_child(bread_button)
	var special_note := Label.new()
	special_note.text = "Somente golpes normais carregam a barra. Tiros e bombas NÃO recuperam habilidade. Sequência: intervalo máximo de 0,45 s."
	special_note.add_theme_color_override("font_color",Color("554173"))
	rows.add_child(special_note)
	var sword_heading := Label.new()
	sword_heading.text = "04B · ESPADA DE ENERGIA DO DOUG"
	sword_heading.add_theme_font_size_override("font_size",20)
	sword_heading.add_theme_color_override("font_color",Color("167b99"))
	rows.add_child(sword_heading)
	var sword_button := Button.new()
	sword_button.text = "RS liga/desliga · 10% de barra por segundo · +10% dano · sem recarga pelos golpes armados  |  TESTAR →"
	sword_button.custom_minimum_size = Vector2(1175,46)
	sword_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	sword_button.add_theme_font_size_override("font_size",16)
	sword_button.pressed.connect(func(): demo_requested.emit("special_sword"))
	rows.add_child(sword_button)
	var wall_button := Button.new()
	wall_button.text = "Muro de blocos · ↓ ↓ B (chute leve) · custa 25% · escudo por 3 segundos  |  TESTAR →"
	wall_button.custom_minimum_size = Vector2(1175,46)
	wall_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	wall_button.add_theme_font_size_override("font_size",16)
	wall_button.pressed.connect(func(): demo_requested.emit("special_wall"))
	rows.add_child(wall_button)
	var enzo_heading := Label.new()
	enzo_heading.text = "04D · ENZO GAMES · TRANSFORMAÇÃO"
	enzo_heading.add_theme_font_size_override("font_size",20)
	enzo_heading.add_theme_color_override("font_color",Color("d87817"))
	rows.add_child(enzo_heading)
	var enzo_button := Button.new()
	enzo_button.text = "RS / Z (P1) / vírgula (P2) liga/desliga · 2%/s · transformado: X / F / J lança almôndega de 25 dano  |  TESTAR →"
	enzo_button.custom_minimum_size = Vector2(1175,46)
	enzo_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	enzo_button.add_theme_font_size_override("font_size",15)
	enzo_button.pressed.connect(func(): demo_requested.emit("special_enzo"))
	rows.add_child(enzo_button)
	for skill in ["hook","sleep"]:
		var agent_button := Button.new()
		var description := "↓ ↓  ·  Gancho e soco pesado  ·  35%" if skill == "hook" else "Segure Y por 0,7 s (P2 I)  ·  Granada de sono  ·  100%  ·  Até receber dano ou 5 s"
		agent_button.text = "04E · AGENTE 101   |   " + description + "   |   TESTAR →"
		agent_button.custom_minimum_size = Vector2(1175,46)
		agent_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		agent_button.pressed.connect(demo_requested.emit.bind(skill))
		rows.add_child(agent_button)
	var victory_heading := Label.new()
	victory_heading.text = "05 · VITÓRIA DO DEGUSTADOR"
	victory_heading.add_theme_font_size_override("font_size",20)
	victory_heading.add_theme_color_override("font_color",Color("916b1c"))
	rows.add_child(victory_heading)
	var victory_button := Button.new()
	victory_button.text = "Onix preto chega · Degustador entra e vai embora dirigindo  |  TESTAR VITÓRIA →"
	victory_button.custom_minimum_size = Vector2(1175,46)
	victory_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	victory_button.add_theme_font_size_override("font_size",16)
	victory_button.add_theme_color_override("font_color",Color("fff0b4"))
	victory_button.add_theme_color_override("font_hover_color",Color.WHITE)
	var victory_style := StyleBoxFlat.new()
	victory_style.bg_color = Color("6b501e")
	victory_style.set_content_margin_all(10)
	victory_style.set_corner_radius_all(4)
	victory_button.add_theme_stylebox_override("normal",victory_style)
	var victory_hover: StyleBoxFlat = victory_style.duplicate()
	victory_hover.bg_color = Color("98752d")
	victory_button.add_theme_stylebox_override("hover",victory_hover)
	victory_button.add_theme_stylebox_override("pressed",victory_hover)
	victory_button.pressed.connect(func(): demo_requested.emit("victory_onix"))
	rows.add_child(victory_button)
	var doug_heading := Label.new()
	doug_heading.text = "06 · VITÓRIA DO DOUG XBOX"
	doug_heading.add_theme_font_size_override("font_size",20)
	doug_heading.add_theme_color_override("font_color",Color("487b36"))
	rows.add_child(doug_heading)
	var doug_button := Button.new()
	doug_button.text = "Afasta-se · gera cadeira e TV · senta · pega o controle e joga  |  TESTAR VITÓRIA →"
	doug_button.custom_minimum_size = Vector2(1175,46)
	doug_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	doug_button.add_theme_font_size_override("font_size",16)
	doug_button.pressed.connect(func(): demo_requested.emit("victory_doug"))
	rows.add_child(doug_button)
	var note := Label.new()
	note.text = "Frente e trás são relativos ao oponente. TESTAR reinicia a arena sem CPU e executa o golpe escolhido."
	note.position = Vector2(40,682)
	note.add_theme_color_override("font_color",Color("64735c"))
	add_child(note)
