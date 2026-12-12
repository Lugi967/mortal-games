@tool
extends RefCounted
const SUMMON = preload("res://assets/fighters/doug-xbox/sword-summon-atlas-v1.png")
const COMBAT = preload("res://assets/fighters/doug-xbox/sword-combat-atlas-v1.png")
const HOLD_TIME: float = 2.0/24.0
const SUMMON_TIME: float = 6.0*HOLD_TIME
static var cache: Dictionary = {}

static func summon_frame(remaining: float) -> int:
	return clampi(floori((SUMMON_TIME-remaining)/HOLD_TIME+0.00001),0,5)

static func combat_frame(fighter) -> int:
	if fighter.attack_time > 0.0:
		if fighter.crouch or fighter.move.get("pose","") in ["low_punch","sweep","slide"]:
			return 10
		var elapsed := floorf((fighter.attack_duration-fighter.attack_time)*12.0)/12.0
		var startup: float = fighter.move.get("startup",0.1)
		var active: float = fighter.move.get("active",0.1)
		return 4 if elapsed < startup*0.7 else (5 if elapsed < startup+active*0.5 else (6 if elapsed < startup+active else 7))
	if not fighter.grounded():
		return 11
	if fighter.crouch_time > 0.0 or fighter.crouch:
		return 10
	if fighter.is_walk_animating():
		return clampi(floori(fighter.walk_phase*4.0),0,3)
	return 8+posmod(floori(fighter.sword_age*2.0),2)

static func frame_data(kind: String, frame: int) -> Dictionary:
	if not cache.has(kind):
		build(kind)
	return cache[kind][clampi(frame,0,5 if kind == "summon" else 11)]

static func build(kind: String) -> void:
	var texture: Texture2D = SUMMON if kind == "summon" else COMBAT
	var image: Image = texture.get_image()
	var columns := 3 if kind == "summon" else 4
	var rows := 2 if kind == "summon" else 3
	var count := columns*rows
	var frames: Array[Dictionary] = []
	var factor: float = 1.0
	for index in range(count):
		var cell := Rect2i((index%columns)*image.get_width()/columns,(index/columns)*image.get_height()/rows,image.get_width()/columns,image.get_height()/rows)
		var minimum := Vector2i(cell.size.x,cell.size.y)
		var maximum := Vector2i.ZERO
		for y in range(2,cell.size.y-2,2):
			for x in range(2,cell.size.x-2,2):
				if image.get_pixel(cell.position.x+x,cell.position.y+y).a > 0.75:
					minimum.x = mini(minimum.x,x)
					minimum.y = mini(minimum.y,y)
					maximum.x = maxi(maximum.x,x)
					maximum.y = maxi(maximum.y,y)
		var bounds := Rect2(Vector2(minimum),Vector2(maximum-minimum+Vector2i.ONE))
		if index == 0:
			factor = 339.0/bounds.size.y
		var foot_left := cell.size.x
		var foot_right := 0
		for y in range(int(bounds.end.y-bounds.size.y*0.06),int(bounds.end.y),2):
			for x in range(2,cell.size.x-2,2):
				if image.get_pixel(cell.position.x+x,cell.position.y+y).a > 0.75:
					foot_left = mini(foot_left,x)
					foot_right = maxi(foot_right,x)
		frames.append({"region":Rect2(cell.position+Vector2i(2,2),cell.size-Vector2i(4,4)),"bounds":bounds,"pivot":Vector2((foot_left+foot_right)*0.5-2,bounds.end.y-2),"scale":factor})
	cache[kind] = frames

static func draw_reaction_blade(painter: Node2D, pose: String, low: bool) -> void:
	# Mantém a arma visível sem substituir as animações anteriores de dor/defesa.
	var hand := Vector2(38,-165)
	if pose == "block":
		hand = Vector2(48,-165 if low else -225)
	elif pose == "dizzy":
		hand = Vector2(35,-120)
	elif pose == "fall":
		hand = Vector2(52,-28)
	var angle := 0.3 if pose == "fall" else 0.0
	for vertices in [[Vector2(0,-3),Vector2(22,-18),Vector2(145,-63),Vector2(108,-27),Vector2(28,-4)],[Vector2(3,5),Vector2(25,-1),Vector2(130,-22),Vector2(99,3),Vector2(29,14)]]:
		var points := PackedVector2Array()
		for point in vertices:
			points.append(hand+point.rotated(angle))
		points.append(points[0])
		painter.draw_polyline(points,Color(0.1,0.7,1.0,0.55),9.0,true)
		painter.draw_colored_polygon(points,Color("68e9ff"))
		painter.draw_polyline(points,Color("e7ffff"),2.0,true)
	painter.draw_circle(hand,8.0,Color("647389"))
	painter.draw_circle(hand,5.0,Color("192736"))
