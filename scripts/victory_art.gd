extends RefCounted
const CAR = preload("res://assets/victory/onix-atlas-v2.png")
const BOARDING = preload("res://assets/fighters/degustador/boarding-atlas-v1.png")
static var cache: Dictionary = {}

static func frame_data(kind: String, frame: int) -> Dictionary:
	if not cache.has(kind):
		build(kind)
	return cache[kind][clampi(frame,0,3)]

static func build(kind: String) -> void:
	var texture: Texture2D = CAR if kind == "car" else BOARDING
	var image: Image = texture.get_image()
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
			factor = 690.0/bounds.size.x if kind == "car" else 339.0/bounds.size.y
		frames.append({"region":Rect2(cell.position+Vector2i(2,2),cell.size-Vector2i(4,4)),"pivot":Vector2(bounds.get_center().x-2,bounds.end.y-2),"bounds":bounds,"scale":factor})
	if kind == "car":
		# O pé fora da porta não muda a linha das rodas do carro estacionado.
		var baseline: float = frames[0]["pivot"].y
		for frame in frames:
			frame["pivot"].y = baseline
	cache[kind] = frames
