extends Control
signal selected(mode: int)
const LOGO = preload("res://assets/menus/mortal-games-logo-v1.png")
const PERSONAGENS = preload("res://assets/menus/personagens-button-v1.png")
const MULTIPLAYER = preload("res://assets/menus/multiplayer-button-v1.png")
const HISTORIA = preload("res://assets/menus/historia-locked-button-v1.png")
var personagens_region: Rect2
var multiplayer_region: Rect2
var historia_region: Rect2
var row: int = 1
var axis_next_ms: int = 0
var buttons: Array[Button] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	personagens_region = visible_region(PERSONAGENS)
	multiplayer_region = visible_region(MULTIPLAYER)
	historia_region = visible_region(HISTORIA)
	for index in range(3):
		var button := Button.new()
		button.position = Vector2(82,290+index*102)
		button.size = Vector2(515,82)
		button.text = ["HISTÓRIA","MULTIPLAYER","PERSONAGENS"][index]
		button.add_theme_font_size_override("font_size",27)
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.025,0.045,0.1,0.9)
		style.border_color = Color("7294b2")
		style.set_border_width_all(2)
		style.corner_radius_top_left = 13
		style.corner_radius_bottom_right = 13
		button.add_theme_stylebox_override("normal",style)
		var focus: StyleBoxFlat = style.duplicate()
		focus.bg_color = Color("8b1427")
		focus.border_color = Color("ff4254")
		focus.set_border_width_all(3)
		for state in ["hover","pressed","focus"]:
			button.add_theme_stylebox_override(state,focus)
		if index in [0,1,2]:
			button.text = ""
			button.tooltip_text = ["HISTÓRIA — BLOQUEADA","MULTIPLAYER","PERSONAGENS"][index]
			for state in ["normal","hover","pressed","focus","disabled"]:
				button.add_theme_stylebox_override(state,StyleBoxEmpty.new())
			var texture: Texture2D = [HISTORIA,MULTIPLAYER,PERSONAGENS][index]
			var region: Rect2 = [historia_region,multiplayer_region,personagens_region][index]
			button.draw.connect(func(): draw_art_button(button,texture,region))
		button.disabled = index == 0
		button.pressed.connect(func(): activate(index))
		button.mouse_entered.connect(func():
			if not button.disabled:
				row = index
			queue_redraw())
		add_child(button)
		buttons.append(button)

func visible_region(texture: Texture2D) -> Rect2:
	var image := texture.get_image()
	var minimum := image.get_size()
	var maximum := Vector2i.ZERO
	for y in range(0,image.get_height(),2):
		for x in range(0,image.get_width(),2):
			if image.get_pixel(x,y).a > 0.4:
				minimum.x = mini(minimum.x,x)
				minimum.y = mini(minimum.y,y)
				maximum.x = maxi(maximum.x,x)
				maximum.y = maxi(maximum.y,y)
	return Rect2(Vector2(minimum),Vector2(maximum-minimum+Vector2i(2,2)))

func draw_art_button(button: Button, texture: Texture2D, region: Rect2) -> void:
	var factor := minf(button.size.x/region.size.x,button.size.y/region.size.y)
	var dimensions := region.size*factor
	var destination := Rect2((button.size-dimensions)*0.5,dimensions)
	button.draw_texture_rect_region(texture,destination,region,Color(0.75,0.75,0.8) if button.disabled else Color.WHITE)
	if not button.disabled and (button.is_hovered() or button.has_focus()):
		var points := PackedVector2Array([Vector2(0.105,0),Vector2(1,0),Vector2(0.895,1),Vector2(0,1),Vector2(0.105,0)])
		for index in range(points.size()):
			points[index] = destination.position+points[index]*destination.size
		button.draw_polyline(points,Color("ff4055"),2.0,true)

func navigate(direction: int) -> void:
	row = posmod(row+direction,3)
	while buttons[row].disabled:
		row = posmod(row+direction,3)
	buttons[row].grab_focus()
	queue_redraw()

func activate(index: int) -> void:
	if index == 0:
		return
	selected.emit(index)

func gamepad_button(button: JoyButton) -> void:
	match button:
		JOY_BUTTON_DPAD_UP: navigate(-1)
		JOY_BUTTON_DPAD_DOWN: navigate(1)
		JOY_BUTTON_A, JOY_BUTTON_START: activate(row)

func gamepad_axis(axis: JoyAxis, value: float) -> void:
	if axis == JOY_AXIS_LEFT_Y and absf(value) >= 0.6 and Time.get_ticks_msec() >= axis_next_ms:
		navigate(1 if value > 0 else -1)
		axis_next_ms = Time.get_ticks_msec()+180

func key(event: InputEventKey) -> void:
	match event.physical_keycode:
		KEY_UP, KEY_W: navigate(-1)
		KEY_DOWN, KEY_S: navigate(1)
		KEY_ENTER, KEY_SPACE: activate(row)

func _draw() -> void:
	var logo_size := LOGO.get_size()*(400.0/LOGO.get_width())
	draw_texture_rect(LOGO,Rect2(Vector2(640.0-logo_size.x*0.5,30.0),logo_size),false)
	var font := ThemeDB.fallback_font
	draw_string_outline(font,Vector2(80,704),"↑↓ / ANALÓGICO · NAVEGAR     ENTER / A · CONFIRMAR",HORIZONTAL_ALIGNMENT_LEFT,-1,14,4,Color("080d19"))
	draw_string(font,Vector2(80,704),"↑↓ / ANALÓGICO · NAVEGAR     ENTER / A · CONFIRMAR",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("e3edff"))
