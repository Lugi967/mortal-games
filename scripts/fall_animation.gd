@tool
extends RefCounted
const ATLASES := [preload("res://assets/fighters/degustador/fall-atlas-v2.png"),preload("res://assets/fighters/doug-xbox/fall-atlas-v1.png")]
static var cache: Dictionary = {}

static func frame_data(identity: int, frame: int) -> Dictionary:
	if not cache.has(identity):
		build_alignment(identity)
	return cache[identity][clampi(frame,0,7)]

static func build_alignment(identity: int) -> void:
	var image: Image = ATLASES[identity].get_image()
	var frames: Array[Dictionary] = []
	for index in range(8):
		var left := floori((index%4)*image.get_width()/4.0)
		var top := floori((index/4)*image.get_height()/2.0)
		var right := floori((index%4+1)*image.get_width()/4.0)
		var bottom := floori((index/4+1)*image.get_height()/2.0)
		var cell := Rect2i(left,top,right-left,bottom-top)
		var minimum := Vector2i(cell.size.x,cell.size.y)
		var maximum := Vector2i.ZERO
		for y in range(2,cell.size.y-2,2):
			for x in range(2,cell.size.x-2,2):
				if image.get_pixel(left+x,top+y).a > 0.75:
					minimum.x = mini(minimum.x,x)
					minimum.y = mini(minimum.y,y)
					maximum.x = maxi(maximum.x,x)
					maximum.y = maxi(maximum.y,y)
		var bounds := Rect2(Vector2(minimum),Vector2(maximum-minimum+Vector2i.ONE))
		frames.append({"region":Rect2(cell.position+Vector2i(2,2),cell.size-Vector2i(4,4)),"pivot":Vector2(bounds.get_center().x-2,bounds.end.y-2),"bounds":bounds})
	var factor := 339.0/maxf(frames[0]["bounds"].size.y,frames[4]["bounds"].size.x)
	for frame in frames:
		frame["scale"] = factor
	cache[identity] = frames
