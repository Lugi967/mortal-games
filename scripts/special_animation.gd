@tool
extends RefCounted
const GUN = preload("res://assets/fighters/degustador/walk-shoot-atlas-v2.png")
const BOMB = preload("res://assets/fighters/degustador/point-bomb-atlas-v1.png")
static var cache: Dictionary = {}

static func frame_index(_kind: String, age: float) -> int:
	if _kind == "bomb": return clampi(floori(age*10.0+0.00001),0,7)
	var tick := floori(age*12.0+0.00001)
	return posmod(tick,8)

static func frame_data(kind: String, frame: int) -> Dictionary:
	if not cache.has(kind):
		build_alignment(kind)
	return cache[kind][clampi(frame,0,7)]

static func build_alignment(kind: String) -> void:
	var texture: Texture2D = BOMB if kind == "bomb" else GUN
	var image: Image = texture.get_image()
	var columns := 4
	var count := 8
	var frames: Array[Dictionary] = []
	var factor: float = 1.0
	for index in range(count):
		var cell := Rect2i((index%columns)*image.get_width()/columns,(index/columns)*image.get_height()/2,image.get_width()/columns,image.get_height()/2)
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
		var foot_x := bounds.get_center().x
		var foot_left := cell.size.x
		var foot_right := 0
		for y in range(int(bounds.end.y-bounds.size.y*0.10),int(bounds.end.y),2):
			for x in range(2,cell.size.x-2,2):
				if image.get_pixel(cell.position.x+x,cell.position.y+y).a > 0.75:
					foot_left = mini(foot_left,x)
					foot_right = maxi(foot_right,x)
		if foot_right > foot_left:
			foot_x = (foot_left+foot_right)*0.5
		frames.append({"region":Rect2(cell.position+Vector2i(2,2),cell.size-Vector2i(4,4)),"bounds":bounds,"pivot":Vector2(foot_x-2,bounds.end.y-2),"scale":factor})
	cache[kind] = frames
