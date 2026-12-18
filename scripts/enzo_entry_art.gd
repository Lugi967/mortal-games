@tool
extends RefCounted
## Apresentação visual: nenhum projétil, dano ou molho físico entra no combate.
const ATLAS = preload("res://assets/fighters/enzo-games/meatball-entry-atlas-v1.png")
const Enzo = preload("res://scripts/enzo_art.gd")
const DROP_START := 0.15
const IMPACT := 1.65
const BURST := 1.90
const REVEAL := 2.12
const RETURN := 3.10
const RADIUS := 140.0
static var frames: Array[Dictionary] = []

static func frame_data(index: int) -> Dictionary:
	if frames.is_empty():
		var image := ATLAS.get_image()
		for i in range(8):
			var left := floori(float(i%4)*image.get_width()/4.0)
			var top := floori(floorf(i/4.0)*image.get_height()/2.0)
			var right := floori(float(i%4+1)*image.get_width()/4.0)
			var bottom := floori((floorf(i/4.0)+1.0)*image.get_height()/2.0)
			var region := Rect2i(left,top,right-left,bottom-top)
			var low := region.size
			var high := Vector2i.ZERO
			for y in range(region.size.y):
				for x in range(region.size.x):
					if image.get_pixel(left+x,top+y).a > 0.6:
						low = low.min(Vector2i(x,y))
						high = high.max(Vector2i(x,y))
			frames.append({"region":Rect2(region),"bounds":Rect2(Vector2(low),Vector2(high-low+Vector2i.ONE))})
		var meteor_scale := RADIUS*2.0/float(frames[0]["bounds"].size.y)
		var splash_scale := 520.0/float(frames[5]["bounds"].size.x)
		for i in range(8):
			var bounds: Rect2 = frames[i]["bounds"]
			frames[i]["scale"] = meteor_scale if i < 4 else splash_scale
			frames[i]["pivot"] = bounds.get_center() if i < 4 else Vector2(bounds.get_center().x,bounds.end.y)
	return frames[clampi(index,0,7)]

static func phase(age: float) -> String:
	if age < DROP_START: return "sky"
	if age < IMPACT: return "meteor_fall"
	if age < BURST: return "meatball_crack"
	if age < REVEAL: return "sauce_explosion"
	if age < 2.65: return "enzo_reveal"
	return "guard"

static func drop_progress(age: float) -> float:
	return clampf((age-DROP_START)/(IMPACT-DROP_START),0.0,1.0)

static func meteor_point(entry: Dictionary, age: float) -> Vector2:
	var progress := drop_progress(age)
	var target: Vector2 = entry.point-Vector2(0,RADIUS)
	# A distância por quadro aumenta: a queda chega com velocidade, sem frear.
	return Vector2(entry.meteor_origin).lerp(target,progress*progress)

static func sprite(c: Node2D, index: int, alpha: float = 1.0) -> void:
	var data := frame_data(index)
	var region: Rect2 = data["region"]
	var scale_factor: float = data["scale"]
	var pivot: Vector2 = data["pivot"]
	c.draw_texture_rect_region(ATLAS,Rect2(-pivot*scale_factor,region.size*scale_factor),region,Color(1,1,1,alpha))

static func draw_entry(c: Node2D, entry: Dictionary, age: float) -> void:
	var origin: Vector2 = entry.point
	var facing: float = entry.facing
	if age < DROP_START: return
	if age < IMPACT:
		var progress := drop_progress(age)
		var point := meteor_point(entry,age)
		var direction := (origin-Vector2(0,RADIUS)-Vector2(entry.meteor_origin)).normalized()
		var cross := direction.orthogonal()
		# Rastro afilado, luz quente e riscos alongados reforçam a velocidade.
		var length := lerpf(180.0,470.0,progress)
		for layer in range(3):
			var width := 95.0-layer*25.0
			var tail := point-direction*length*(1.0-layer*0.15)
			var color: Color = [Color("ad321c"),Color("ed6928"),Color("ffbe58")][layer]
			c.draw_set_transform(Vector2.ZERO)
			c.draw_colored_polygon(PackedVector2Array([point+cross*width,tail+cross*8.0,tail-direction*70.0,point-cross*width]),color)
		for i in range(11):
			var offset := fposmod(age*620.0+i*47.0,430.0)+140.0
			var side := -1.0 if i%2 == 0 else 1.0
			var at := point-direction*offset+cross*side*(45.0+i*8.0)
			c.draw_line(at-direction*(45.0+progress*65.0),at,Color("ffc174"),2.0+i%3,true)
			if i%3 == 0:
				c.draw_circle(at,5.0+i%4,Color("77351e"))
				c.draw_circle(at+Vector2(-1,-2),2.0,Color("e37d32"))
		c.draw_set_transform(point,facing*(age-DROP_START)*2.4)
		sprite(c,0)
	elif age < BURST:
		var index := 1+clampi(int((age-IMPACT)/(BURST-IMPACT)*3.0),0,2)
		c.draw_set_transform(origin-Vector2(0,RADIUS))
		sprite(c,index)
	# O personagem surge atrás da cortina de molho, do agachamento à guarda.
	if age >= REVEAL:
		c.draw_set_transform(origin,0,Vector2(facing,1.0))
		Enzo.draw_frame(c,0,11 if age < 2.30 else posmod(int((age-2.30)*6.0),4))
	if age >= BURST and age < RETURN:
		var elapsed := age-BURST
		var index := 4 if elapsed < 0.08 else (5 if elapsed < 0.28 else (6 if elapsed < 0.58 else 7))
		var alpha := 1.0-clampf((age-2.65)/(RETURN-2.65),0.0,1.0)
		c.draw_set_transform(origin)
		sprite(c,index,alpha)
	c.draw_set_transform(Vector2.ZERO)

static func draw_effects(c: Node2D, entry: Dictionary, age: float) -> void:
	var origin: Vector2 = entry.point
	if age < IMPACT:
		var progress := drop_progress(age)
		# Sombra cresce no ponto onde a almôndega vai atingir a arena.
		var shadow := PackedVector2Array()
		var radius := lerpf(12.0,125.0,progress*progress)
		for i in range(33):
			var angle := float(i)*TAU/32.0
			shadow.append(origin+Vector2(cos(angle)*radius,5.0+sin(angle)*radius*0.18))
		c.draw_colored_polygon(shadow,Color(0.16,0.06,0.02,0.10+progress*0.25))
		return
	var t := age-IMPACT
	if t > 1.45: return
	var fade := 1.0-clampf((t-0.60)/0.85,0.0,1.0)
	# Gotas balísticas saem para cima e depois caem, em vez de flutuar.
	for i in range(20):
		var velocity := Vector2((-1.0 if i%2 == 0 else 1.0)*(95.0+i*12.0),-250.0-fposmod(i*67.0,390.0))
		var at := origin+Vector2(0,-40)+velocity*t+Vector2(0,550.0*t*t)
		if at.y > origin.y+5: continue
		var radius := 4.0+float(i%4)*2.0
		c.draw_circle(at,radius,Color(0.76,0.12,0.025,fade))
		c.draw_circle(at+Vector2(-1.5,-2),radius*0.4,Color(1.0,0.45,0.10,fade))
	if t < 0.30:
		var ring := PackedVector2Array()
		for i in range(49):
			var angle := float(i)*TAU/48.0
			var radius := 80.0+t*550.0
			ring.append(origin+Vector2(cos(angle)*radius,sin(angle)*radius*0.24))
		c.draw_polyline(ring,Color(0.98,0.50,0.17,(1.0-t/0.30)*0.8),5,true)
