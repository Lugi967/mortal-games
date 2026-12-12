@tool
extends RefCounted
## Cabeça cambaleando em duplas; três pássaros orbitam em planos diferentes.
const ATLASES := [preload("res://assets/fighters/degustador/dizzy-atlas-v1.png"),preload("res://assets/fighters/doug-xbox/dizzy-atlas-v1.png")]
const HOLD_TIME: float = 2.0/24.0
static var cache: Dictionary = {}

static func frame_index(age: float) -> int:
	return posmod(floori(maxf(0.0,age)/HOLD_TIME+0.00001),4)

static func frame_data(identity: int, frame: int) -> Dictionary:
	if not cache.has(identity):
		build_alignment(identity)
	return cache[identity][posmod(frame,4)]

static func build_alignment(identity: int) -> void:
	var image: Image = ATLASES[identity].get_image()
	var frames: Array[Dictionary] = []
	var factor: float = 1.0
	for index in range(4):
		var cell := Rect2i((index%2)*image.get_width()/2,(index/2)*image.get_height()/2,image.get_width()/2,image.get_height()/2)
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
		var left_foot := cell.size.x
		var right_foot := 0
		for y in range(int(bounds.end.y-bounds.size.y*0.06),int(bounds.end.y),2):
			for x in range(2,cell.size.x-2,2):
				if image.get_pixel(cell.position.x+x,cell.position.y+y).a > 0.75:
					left_foot = mini(left_foot,x)
					right_foot = maxi(right_foot,x)
		frames.append({"region":Rect2(cell.position+Vector2i(2,2),cell.size-Vector2i(4,4)),"bounds":bounds,"pivot":Vector2((left_foot+right_foot)*0.5-2,bounds.end.y-2),"scale":factor})
	cache[identity] = frames

static func draw_birds(painter: Node2D, age: float, foreground: bool) -> void:
	var tick := floori(age/HOLD_TIME)
	var time := tick*HOLD_TIME
	var colors := [Color("ffdf55"),Color("73dcff"),Color("ff9fba")]
	var ink := Color("27304b")
	for index in range(3):
		var angle := time*TAU*1.5+index*TAU/3.0
		if (sin(angle) >= 0.0) != foreground:
			continue
		var at := Vector2(cos(angle)*64.0,-350.0+sin(angle)*17.0)
		var direction := -1.0 if sin(angle) > 0.0 else 1.0
		var flap := -10.0 if (tick+index)%2 == 0 else 3.0
		painter.draw_circle(at,7.0,ink)
		painter.draw_circle(at,5.3,colors[index])
		var head := at+Vector2(direction*6.0,-3.0)
		painter.draw_circle(head,4.5,ink)
		painter.draw_circle(head,3.3,colors[index])
		painter.draw_circle(head+Vector2(direction, -1),1.0,ink)
		painter.draw_colored_polygon(PackedVector2Array([head+Vector2(direction*3,-1),head+Vector2(direction*8,1),head+Vector2(direction*3,2)]),Color("ff9c38"))
		var wing := PackedVector2Array([at+Vector2(-4,-1),at+Vector2(-direction*8,flap),at+Vector2(3,-2)])
		painter.draw_colored_polygon(wing,colors[index].darkened(0.2))
		painter.draw_polyline(wing,ink,1.4,true)
