extends Control
## Composição da referência em 1280 × 720, com seleção real sobre a arte.
signal fight_requested(first: int, second: int, against_cpu: bool)
signal menu_requested
const LAYOUT = preload("res://assets/menus/character-select-layout.png")
const DEGUSTADOR_ICON = preload("res://assets/menus/degustador-selection-icon-v2.png")
const DOUG_ICON = preload("res://assets/menus/doug-selection-icon-v1.png")
const BREAD_ICON = preload("res://assets/menus/homem-pao-selection-icon-v1.png")
const GUSTAVO_ICON = preload("res://assets/menus/gustavo-tigre.png")
const NEVES_ICON = preload("res://assets/menus/hatsune-neves.png")
const SUPERKID_ICON = preload("res://assets/menus/superkid.png")
const AgentData = preload("res://scripts/agent101_frames.gd")
const AGENT_ICON = preload("res://assets/menus/agente-101.png")
const ENZO_ICON = preload("res://assets/menus/enzo-selection-icon-v3.png")
const EnzoSelection = preload("res://scripts/enzo_selection.gd")
const CHARACTER_NAMES := ["DEGUSTADOR DA NOITE","DOUG XBOX","HOMEM PÃO","ENZO GAMES","AGENTE 101","SUPERKID","HATSUNE NEVES","GUSTAVO TIGRE"]
const ICONS := [DEGUSTADOR_ICON,DOUG_ICON,BREAD_ICON,ENZO_ICON,AGENT_ICON,SUPERKID_ICON,NEVES_ICON,GUSTAVO_ICON]
const CHARACTER_COUNT := 8
const BreadArt = preload("res://scripts/bread_art.gd")
const IdlePreview = preload("res://scripts/idle_animation.gd")
const BLUE = Color("39b7ff")
const RED = Color("ff4055")
var p1_choice: OptionButton
var p2_choice: OptionButton
var cpu_mode: bool = true
var cpu_button: Button
var local_button: Button
var start_button: Button
var font: Font = ThemeDB.fallback_font
var connected_pads: int = 0
var gamepad_row: int = 0
var navigation_active: bool = false
var axis_next_ms: int = 0
var options_open: bool = false
var preview_age: float = 0.0
var roster: Array[PackedVector2Array] = []
var hover_slot: int = -1

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter = Control.MOUSE_FILTER_STOP
	for identity in range(2):
		IdlePreview.frame_data(identity,0)
	for side in range(2):
		var choice := OptionButton.new()
		choice.add_item("Degustador da Noite", 0)
		choice.add_item("Doug Xbox", 1)
		choice.add_item("Homem Pão", 2)
		choice.add_item("Enzo Games", 3)
		choice.add_item("Agente 101", 4)
		choice.add_item("SuperKid", 5)
		choice.add_item("Hatsune Neves", 6)
		choice.add_item("Gustavo Tigre", 7)
		choice.select(side)
		choice.hide()
		add_child(choice)
		if side == 0:
			p1_choice = choice
		else:
			p2_choice = choice
	for row in range(2):
		for column in range(10):
			var x := 134.0 + column * 89.0 + (134.0 if column >= 5 else 0.0) - row * 5.0
			var y := 427.0 + row * 101.0
			# O último espaço antes do botão aleatório é mais largo na arte de fundo.
			var width := 87.0 if row == 0 and column == 4 else 76.0
			roster.append(PackedVector2Array([Vector2(x,y),Vector2(x+width,y),Vector2(x+width-21,y+85),Vector2(x-21,y+85)]))
	cpu_button = make_button("CONTRA A MÁQUINA", Vector2(427,628), Vector2(215,32), func(): set_cpu_mode(true))
	local_button = make_button("2 JOGADORES", Vector2(650,628), Vector2(200,32), func(): set_cpu_mode(false))
	start_button = make_button("COMEÇAR A LUTA  →", Vector2(1000,648), Vector2(220,34), request_fight)
	make_button("", Vector2(540,662), Vector2(132,38), confirm_selection).tooltip_text = "Confirmar jogador / começar a luta"
	make_button("", Vector2(683,662), Vector2(103,38), go_back).tooltip_text = "Voltar"
	make_button("", Vector2(807,662), Vector2(119,38), toggle_options).tooltip_text = "Opções de partida (Y / O)"
	make_button("← MENU", Vector2(1135,20), Vector2(115,30), func(): menu_requested.emit())
	set_cpu_mode(true)

func make_button(caption: String, at: Vector2, dimensions: Vector2, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.size = dimensions
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 13)
	for state in ["normal","hover","pressed","focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.02,0.04,0.08,0.88 if not caption.is_empty() else 0.0)
		style.border_color = Color("98bed5") if state == "hover" else Color("33465e")
		style.set_border_width_all(1 if not caption.is_empty() else 0)
		button.add_theme_stylebox_override(state,style)
	add_child(button)
	button.pressed.connect(callback)
	return button

func set_cpu_mode(value: bool) -> void:
	cpu_mode = value
	cpu_button.text = ("●  " if value else "○  ") + "CONTRA A MÁQUINA"
	local_button.text = ("○  " if value else "●  ") + "2 JOGADORES"
	queue_redraw()

func toggle_options() -> void:
	options_open = not options_open
	queue_redraw()

func confirm_selection() -> void:
	if gamepad_row >= 3:
		request_fight()
	else:
		gamepad_row += 1
	queue_redraw()

func go_back() -> void:
	if options_open:
		options_open = false
	elif gamepad_row == 0:
		menu_requested.emit()
	else:
		gamepad_row -= 1
	queue_redraw()

func gamepad_button(button: JoyButton) -> void:
	navigation_active = true
	match button:
		JOY_BUTTON_DPAD_UP: gamepad_row = posmod(gamepad_row - 1, 4)
		JOY_BUTTON_DPAD_DOWN: gamepad_row = posmod(gamepad_row + 1, 4)
		JOY_BUTTON_DPAD_LEFT: change_gamepad_choice(-1)
		JOY_BUTTON_DPAD_RIGHT: change_gamepad_choice(1)
		JOY_BUTTON_A: confirm_selection()
		JOY_BUTTON_B: go_back()
		JOY_BUTTON_Y: toggle_options()
		JOY_BUTTON_X: select_character(randi_range(0,CHARACTER_COUNT-1))
		JOY_BUTTON_START: request_fight()
	queue_redraw()

func change_gamepad_choice(direction: int) -> void:
	if gamepad_row < 2:
		var choice: OptionButton = p1_choice if gamepad_row == 0 else p2_choice
		choice.select(posmod(choice.selected + direction, CHARACTER_COUNT))
	elif gamepad_row == 2:
		set_cpu_mode(not cpu_mode)
	queue_redraw()

func gamepad_axis(axis: JoyAxis, value: float) -> void:
	if absf(value) < 0.60 or Time.get_ticks_msec() < axis_next_ms:
		return
	if axis == JOY_AXIS_LEFT_X:
		gamepad_button(JOY_BUTTON_DPAD_RIGHT if value > 0.0 else JOY_BUTTON_DPAD_LEFT)
	elif axis == JOY_AXIS_LEFT_Y:
		gamepad_button(JOY_BUTTON_DPAD_DOWN if value > 0.0 else JOY_BUTTON_DPAD_UP)
	else:
		return
	axis_next_ms = Time.get_ticks_msec() + 180

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		hover_slot = -1
		for index in range(roster.size()):
			if Geometry2D.is_point_in_polygon(event.position,roster[index]):
				hover_slot = index
		queue_redraw()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if event.position.y < 400:
			if event.position.x < 500:
				gamepad_row = 0
			elif event.position.x > 800:
				gamepad_row = 1
		elif Rect2(565,424,142,181).has_point(event.position) and not Geometry2D.is_point_in_polygon(event.position,roster[4]) and not Geometry2D.is_point_in_polygon(event.position,roster[5]):
			select_character(randi_range(0,CHARACTER_COUNT-1))
		elif event.position.x < 110 or event.position.x > 1165:
			change_gamepad_choice(1)
		else:
			for index in range(CHARACTER_COUNT):
				if Geometry2D.is_point_in_polygon(event.position,roster[index]):
					select_character(index)
		queue_redraw()

func select_character(identity: int) -> void:
	var choice: OptionButton = p1_choice if gamepad_row != 1 else p2_choice
	choice.select(identity)
	queue_redraw()

func request_fight() -> void:
	fight_requested.emit(p1_choice.get_selected_id(), p2_choice.get_selected_id(), cpu_mode)

func set_choices(first: int, second: int, against_cpu: bool) -> void:
	p1_choice.select(first)
	p2_choice.select(second)
	gamepad_row = 0
	options_open = false
	set_cpu_mode(against_cpu)
	queue_redraw()

func label(value: String, at: Vector2, size: int, color: Color = Color.WHITE) -> void:
	draw_string_outline(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,5,Color("07101d"))
	draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func outline(points: PackedVector2Array, color: Color, width: float) -> void:
	var closed := points.duplicate()
	closed.append(points[0])
	draw_polyline(closed,color,width,true)

func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	preview_age += dt
	queue_redraw()

func draw_fighter_preview(identity: int, side: int, panel: PackedVector2Array) -> void:
	var frame: int = IdlePreview.frame_index(preview_age + side * 0.25)
	var data: Dictionary
	var base: Dictionary
	var texture: Texture2D
	var alignment := Vector2.ZERO
	if ArenaFighter.ATLAS_ART.has(identity):
		var art: Script = ArenaFighter.ATLAS_ART[identity]
		var index: int = [0,0,1,2,3,3,3,2,1][int(preview_age*4.0)%9]
		var rect: Rect2 = art.REGIONS["evento"][index]
		data = {"region":rect}
		base = {"bounds":Rect2(Vector2(2,2),rect.size)}
		texture = art.SHEETS["evento"]
	elif identity == 4:
		var index: int = [124,125,126,126,127,127,126,125][int(preview_age * 3.0) % 8]
		var rect: Rect2 = AgentData.FRAMES[index][0]
		data = {"region":rect}
		base = {"bounds":Rect2(Vector2(2,2),Vector2(rect.size.x,rect.size.y))}
		texture = AgentData.SHEETS[7]
	elif identity == 3:
		data = EnzoSelection.frame_data(EnzoSelection.frame_index(preview_age))
		var cell: Rect2 = data["region"]
		base = {"bounds":Rect2(Vector2(2,2),cell.size-Vector2(2,2))}
		texture = EnzoSelection.ATLAS
		alignment = data["offset"]
	elif identity == 2:
		data = BreadArt.frame_data("idle",BreadArt.idle_frame(preview_age))
		base = BreadArt.frame_data("idle",0)
		texture = BreadArt.TEXTURES["idle"]
	else:
		data = IdlePreview.frame_data(identity,frame)
		base = IdlePreview.frame_data(identity,0)
		texture = IdlePreview.ATLASES[identity]
	var bounds: Rect2 = base["bounds"]
	var region: Rect2 = data["region"]
	# Janela fixa da cabeça à barriga: escala estável ao respirar e trocar de quadro.
	var torso_fraction := 0.60 if identity == 0 else 0.52
	if identity in [4,5,6,7]: torso_fraction = 0.68
	if identity == 3: torso_fraction = 1.0
	var source := Rect2(region.position + bounds.position - Vector2(2,2),Vector2(bounds.size.x,bounds.size.y * torso_fraction))
	var dimensions := source.size * (231.0/source.size.y)
	var center_x := 303.0 if side == 0 else 970.0
	var target := Rect2(Vector2(center_x-dimensions.x*0.5,103),dimensions)
	if identity == 3:
		alignment *= 231.0/source.size.y
		if side == 1: alignment.x = -alignment.x
		# Respiração subpixel contínua; movimento dos braços vem dos desenhos.
		target.position += alignment+Vector2(0,sin(preview_age*TAU/2.5)*0.65)
	var crop := PackedVector2Array([target.position,Vector2(target.end.x,target.position.y),target.end,Vector2(target.position.x,target.end.y)])
	for polygon in Geometry2D.intersect_polygons(panel,crop):
		var uv := PackedVector2Array()
		for point in polygon:
			var relative: Vector2 = (point-target.position)/target.size
			if side == 1:
				relative.x = 1.0-relative.x
			uv.append((source.position+relative*source.size)/texture.get_size())
		draw_polygon(polygon,PackedColorArray([Color.WHITE]),uv,texture)

func draw_roster_icon(points: PackedVector2Array, texture: Texture2D) -> void:
	# Recorta a moldura da arte e cobre o slot sem inclinar ou esticar o rosto.
	# O PNG original continua intacto e em resolução integral.
	var bounds := Rect2(points[0],Vector2.ZERO)
	for point in points:
		bounds = bounds.expand(point)
	if texture == SUPERKID_ICON:
		# A moldura inclinada já faz parte do PNG transparente.
		draw_texture_rect(texture,bounds,false)
		return
	var source := Rect2(Vector2(0.14,0.14),Vector2(0.72,0.72))
	if texture == GUSTAVO_ICON:
		source = Rect2(0,0,1,1)
	elif texture == NEVES_ICON:
		source = Rect2(0.185,0.075,0.72,0.72)
	elif texture == AGENT_ICON:
		# O rosto fica à esquerda na arte completa. Alinhar os olhos com os demais.
		source = Rect2(0.19, 0.18, 0.55, 0.55)
	var source_pixels := source.size * texture.get_size()
	var scale_factor := maxf(bounds.size.x/source_pixels.x,bounds.size.y/source_pixels.y)
	var visible_uv := bounds.size / scale_factor / texture.get_size()
	var origin_uv := source.get_center() - visible_uv * 0.5
	var uv := PackedVector2Array()
	for point in points:
		uv.append(origin_uv + (point-bounds.position)/bounds.size * visible_uv)
	draw_polygon(points,PackedColorArray([Color.WHITE]),uv,texture)

func _draw() -> void:
	draw_texture_rect(LAYOUT,Rect2(0,0,1280,720),false)
	if not is_instance_valid(p1_choice):
		return
	var panels := [PackedVector2Array([Vector2(175,95),Vector2(375,95),Vector2(402,132),Vector2(459,379),Vector2(447,379),Vector2(421,352),Vector2(235,352)]), PackedVector2Array([Vector2(876,133),Vector2(916,95),Vector2(1112,95),Vector2(1053,352),Vector2(873,352),Vector2(847,379),Vector2(824,379)])]
	for side in range(2):
		var accent := BLUE if side == 0 else RED
		draw_colored_polygon(panels[side],Color("102238"))
		var identity: int = p1_choice.selected if side == 0 else p2_choice.selected
		draw_fighter_preview(identity,side,panels[side])
		label(CHARACTER_NAMES[identity],Vector2(237 if side == 0 else 875,348),13,accent)
		if gamepad_row == side:
			outline(panels[side],accent,3)
		label("ESCOLHENDO" if gamepad_row == side else "JOGADOR %d" % (side+1),Vector2(260 if side == 0 else 922,412),11,accent)
	for index in range(roster.size()):
		var points := roster[index]
		draw_colored_polygon(points,Color("152538") if index < CHARACTER_COUNT else Color("111b29"))
		if index < CHARACTER_COUNT:
			draw_roster_icon(points,ICONS[index])
			if index == 3:
				outline(points,Color("ff951b"),2)
			if p1_choice.selected == index:
				outline(points,BLUE,3)
				label("P1",points[0]+Vector2(2,17),12,BLUE)
			if p2_choice.selected == index:
				label("P2",points[0]+Vector2(36,77),12,RED)
		else:
			var center := points[0]+Vector2(24,37)
			draw_arc(center,7,PI,TAU,12,Color("536176"),2,true)
			draw_rect(Rect2(center+Vector2(-10,0),Vector2(20,16)),Color("536176"))
			label("EM BREVE",points[0]+Vector2(-1,72),8,Color("78899e"))
		if index == hover_slot and index < CHARACTER_COUNT:
			outline(points,Color("ffd256"),3)
	label(["P1 · ESCOLHA SEU PERSONAGEM","P2 · ESCOLHA SEU PERSONAGEM","ESCOLHA O MODO DE PARTIDA","TUDO PRONTO · ENTER PARA LUTAR"][gamepad_row],Vector2(470,325),13)
	label("CPU" if cpu_mode else "2 JOGADORES",Vector2(605,350),12,Color("ffd256"))
	cpu_button.visible = options_open or gamepad_row == 2
	local_button.visible = cpu_button.visible
	if gamepad_row == 3:
		draw_rect(Rect2(998,646,224,38),Color("ffd256"),false,2)
	label("← → TROCAR   ·   ↑ ↓ JOGADOR / MODO   ·   ENTER LUTAR   ·   O OPÇÕES",Vector2(287,645),11,Color("d8e6f7"))
