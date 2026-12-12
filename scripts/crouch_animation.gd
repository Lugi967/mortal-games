@tool
extends RefCounted
## Seis desenhos em duplas: 2 quadros a 24 fps por desenho, 0,5 s por transição.
const FRAME_COUNT: int = 6
const FPS: float = 24.0
const HOLD_FRAMES: float = 2.0
const DURATION: float = FRAME_COUNT*HOLD_FRAMES/FPS
const ATLASES := [preload("res://assets/fighters/degustador/crouch-atlas-v1.png"),preload("res://assets/fighters/doug-xbox/crouch-atlas-v1.png")]
static var cache: Dictionary = {}

static func frame_index(time: float) -> int:
	return clampi(floori(maxf(0.0,time*FPS-0.0001)/HOLD_FRAMES),0,FRAME_COUNT-1)

static func frame_data(identity: int, frame: int) -> Dictionary:
	if not cache.has(identity):
		build_alignment(identity)
	return cache[identity][clampi(frame,0,FRAME_COUNT-1)]

static func build_alignment(identity: int) -> void:
	var image: Image = ATLASES[identity].get_image()
	var frames: Array[Dictionary] = []
	var common_scale: float = 1.0
	for index in range(FRAME_COUNT):
		var cell := Rect2i((index%3)*image.get_width()/3,(index/3)*image.get_height()/2,image.get_width()/3,image.get_height()/2)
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
			common_scale = 339.0/bounds.size.y
		frames.append({"region":Rect2(cell.position+Vector2i(2,2),cell.size-Vector2i(4,4)),"bounds":bounds,"pivot":Vector2(bounds.get_center().x-2,bounds.end.y-2),"scale":common_scale})
	cache[identity] = frames
