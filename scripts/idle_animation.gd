@tool
extends RefCounted
## Guarda viva: desenhos em duplas a 24 fps, ida e volta para um ciclo suave.
const ATLASES := [preload("res://assets/fighters/degustador/idle-atlas-v1.png"),preload("res://assets/fighters/doug-xbox/idle-atlas-v1.png")]
const SEQUENCE := [0,1,2,3,4,5,6,7,6,5,4,3,2,1]
const HOLD_TIME: float = 2.0/24.0
const DURATION: float = 14.0*HOLD_TIME
static var cache: Dictionary = {}

static func frame_index(age: float) -> int:
	return SEQUENCE[posmod(floori(maxf(0.0,age)/HOLD_TIME+0.00001),SEQUENCE.size())]

static func frame_data(identity: int, frame: int) -> Dictionary:
	if not cache.has(identity):
		build_alignment(identity)
	return cache[identity][posmod(frame,8)]

static func build_alignment(identity: int) -> void:
	var image: Image = ATLASES[identity].get_image()
	var frames: Array[Dictionary] = []
	var factor: float = 1.0
	for index in range(8):
		var cell := Rect2i((index%4)*image.get_width()/4,(index/4)*image.get_height()/2,image.get_width()/4,image.get_height()/2)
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
		for y in range(int(bounds.end.y-bounds.size.y*0.07),int(bounds.end.y),2):
			for x in range(2,cell.size.x-2,2):
				if image.get_pixel(cell.position.x+x,cell.position.y+y).a > 0.75:
					left_foot = mini(left_foot,x)
					right_foot = maxi(right_foot,x)
		# O pivô segue as botas: a capa e os braços não fazem o corpo deslizar.
		frames.append({"region":Rect2(cell.position+Vector2i(2,2),cell.size-Vector2i(4,4)),"bounds":bounds,"pivot":Vector2((left_foot+right_foot)*0.5-2,bounds.end.y-2),"scale":factor})
	cache[identity] = frames
