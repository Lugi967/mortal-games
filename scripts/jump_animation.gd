@tool
extends RefCounted
## Três saltos, quatro desenhos cada. Mudanças em duplas a 24 fps.
const ATLASES := [preload("res://assets/fighters/degustador/jump-atlas-v1.png"),preload("res://assets/fighters/doug-xbox/jump-atlas-v1.png")]
const HOLD_TIME: float = 2.0/24.0
const LANDING_TIME: float = HOLD_TIME*2.0
static var cache: Dictionary = {}

static func frame_index(age: float, kind: int, landing: bool) -> int:
	var tick := floori(maxf(0.0,age)/HOLD_TIME+0.00001)
	var phase := 3 if landing else (0 if tick < 4 else (1 if tick < 7 else 2))
	return clampi(kind,0,2)*4+phase

static func frame_data(identity: int, frame: int) -> Dictionary:
	if not cache.has(identity):
		build_alignment(identity)
	return cache[identity][clampi(frame,0,11)]

static func build_alignment(identity: int) -> void:
	var image: Image = ATLASES[identity].get_image()
	var frames: Array[Dictionary] = []
	var factor: float = 1.0
	for index in range(12):
		var cell := Rect2i((index%4)*image.get_width()/4,(index/4)*image.get_height()/3,image.get_width()/4,image.get_height()/3)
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
		frames.append({"region":Rect2(cell.position+Vector2i(2,2),cell.size-Vector2i(4,4)),"bounds":bounds,"pivot":Vector2(bounds.get_center().x-2,0.0),"scale":factor})
	for index in range(12):
		# Pivô vertical comum: recolher os joelhos não empurra a cabeça para baixo.
		var landing: Dictionary = frames[(index/4)*4+3]
		frames[index]["pivot"].y = landing["bounds"].end.y-2.0
	cache[identity] = frames
