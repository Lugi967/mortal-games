extends RefCounted
const ATLAS = preload("res://assets/victory/doug-gaming-atlas-v1.png")
const HOLD_TIME: float = 2.0/24.0
static var cache: Array[Dictionary] = []

static func frame_data(frame: int) -> Dictionary:
	if cache.is_empty():
		build()
	return cache[clampi(frame,0,5)]

static func build() -> void:
	var image := ATLAS.get_image()
	var factor := 1.0
	for index in range(6):
		var left := (index%2)*image.get_width()/2
		var top := (index/2)*image.get_height()/3
		var bottom := ((index/2)+1)*image.get_height()/3
		var cell := Rect2i(left,top,image.get_width()/2,bottom-top)
		var minimum := cell.size
		var maximum := Vector2i.ZERO
		for y in range(2,cell.size.y-2,2):
			for x in range(2,cell.size.x-2,2):
				if image.get_pixel(cell.position.x+x,cell.position.y+y).a > 0.75:
					minimum.x = mini(minimum.x,x)
					minimum.y = mini(minimum.y,y)
					maximum.x = maxi(maximum.x,x)
					maximum.y = maxi(maximum.y,y)
		var bounds := Rect2(Vector2(minimum),Vector2(maximum-minimum+Vector2i.ONE))
		if index == 1:
			factor = 339.0/bounds.size.y
		cache.append({"region":Rect2(cell.position+Vector2i(2,2),cell.size-Vector2i(4,4)),"bounds":bounds,"pivot":Vector2(cell.size.x*0.36-2,bounds.end.y-2),"scale":1.0})
	for frame in cache:
		frame["scale"] = factor
