@tool
extends RefCounted
## Impactos desenhados com tinta, recortes claros e partículas curtas, sem texturas.
const MAX_EFFECTS := 24
const INK := Color("202331")
const CREAM := Color("fff7d6")

static func create(at: Vector2, direction: float, blocked: bool, damage: float, style: String, seed_value: int) -> Dictionary:
	var kind := "guard" if blocked else style
	var heavy := damage >= 18.0 and not blocked
	var duration := 0.18 if blocked else (0.30 if kind in ["barrel","bread"] else (0.25 if heavy else 0.19))
	return {"at":at,"direction":direction,"blocked":blocked,"style":kind,"heavy":heavy,"duration":duration,"life":duration,"seed":seed_value}

static func advance(effects: Array[Dictionary], dt: float) -> void:
	for index in range(effects.size()-1,-1,-1):
		effects[index]["life"] = maxf(0.0,float(effects[index]["life"])-dt)
		if effects[index]["life"] <= 0.0: effects.remove_at(index)

static func palette(style: String) -> Color:
	match style:
		"guard": return Color("81c9ef")
		"sword": return Color("62e9ff")
		"bread": return Color("ffce66")
		"barrel": return Color("ffac64")
		"bullet": return Color("ffe0a0")
	return Color("ffba52")

static func burst_points(radius: float, rotation: float, stretch: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(16):
		var length := radius*(1.0 if index%2 == 0 else 0.30)
		if index%4 == 0: length *= 1.23
		var point := Vector2.from_angle(rotation+index*TAU/16.0)*length
		point.x *= stretch
		points.append(point)
	return points

static func outlined_shape(canvas: Node2D, points: PackedVector2Array, color: Color, width: float) -> void:
	canvas.draw_colored_polygon(points,color)
	var edge := points.duplicate()
	var outline := INK
	outline.a = color.a
	edge.append(edge[0])
	canvas.draw_polyline(edge,outline,width,true)

static func draw_one(canvas: Node2D, effect: Dictionary) -> void:
	var age: float = effect["duration"]-effect["life"]
	var progress := clampf(age/float(effect["duration"]),0.0,1.0)
	var opacity := pow(1.0-progress,0.65)
	var style: String = effect["style"]
	var tint := palette(style)
	tint.a = opacity
	var white := CREAM
	white.a = opacity
	var ink := INK
	ink.a = opacity
	var direction: float = effect["direction"]
	var rotation: float = float(effect["seed"]%7)*0.13
	var heavy: bool = effect["heavy"]
	var size := 43.0 if heavy else 29.0
	if style == "barrel": size = 52.0
	if style == "guard": size = 25.0
	var expand := 0.75+minf(age/0.045,1.0)*0.35
	# Miolo curto: a silhueta do lutador reaparece enquanto os fragmentos se abrem.
	if progress < 0.52:
		var shrink := 1.0-progress*1.4
		outlined_shape(canvas,burst_points(size*expand*shrink,rotation,1.22),tint,3.0)
		canvas.draw_colored_polygon(burst_points(size*0.57*shrink,rotation+0.08,1.16),white)
	if style == "guard":
		var radius := 27.0+progress*29.0
		canvas.draw_arc(Vector2(direction*8,0),radius,PI*0.60 if direction > 0 else -PI*0.40,PI*1.40 if direction > 0 else PI*0.40,16,tint,3.0,true)
	elif style == "sword":
		var slash := PackedVector2Array([Vector2(-43,49),Vector2(-8,-7),Vector2(44,-61),Vector2(11,12)])
		for index in range(slash.size()): slash[index].x *= direction
		outlined_shape(canvas,slash,Color(tint,opacity*0.7),2.0)
		canvas.draw_line(Vector2(-29*direction,38),Vector2(31*direction,-45),white,2.0,true)
	var count := 12 if heavy else 8
	if style == "guard": count = 6
	for index in range(count):
		var angle := index*TAU/count+rotation+sin(index*2.7)*0.15
		var ray := Vector2.from_angle(angle)
		var speed := (95.0 if heavy else 60.0)+float(index%3)*23.0
		var offset := ray*(size*0.68+age*speed*2.1)+Vector2(direction*age*42,age*age*160)
		var tail := offset-ray*(8.0+float(index%3)*4.0)*(1.0-progress*0.5)
		if style in ["barrel","bread"] and index%3 == 0:
			var fragment := PackedVector2Array([offset+Vector2(-4,-3),offset+Vector2(4,-2),offset+Vector2(2,4),offset+Vector2(-3,3)])
			outlined_shape(canvas,fragment,Color("b3c7d2",opacity) if style == "barrel" else tint,1.5)
		else:
			canvas.draw_line(tail,offset,ink,5.0,true)
			canvas.draw_line(tail,offset,white if index%3 == 0 else tint,2.2,true)
	# Dois traços acompanham a direção do soco/chute; não ocupam a tela inteira.
	if style != "guard" and progress < 0.6:
		for side in [-1.0,1.0]:
			var begin := Vector2(-direction*(38+progress*26),side*(13+progress*9))
			canvas.draw_line(begin,begin+Vector2(-direction*24,side*5),ink,5.0,true)
			canvas.draw_line(begin,begin+Vector2(-direction*24,side*5),tint,2.0,true)

static func draw(canvas: Node2D, effects: Array[Dictionary], world: Node2D) -> void:
	for effect in effects:
		var at: Vector2 = world.position+Vector2(effect["at"])*world.scale
		canvas.draw_set_transform(at,0.0,world.scale)
		draw_one(canvas,effect)
	canvas.draw_set_transform(Vector2.ZERO)
