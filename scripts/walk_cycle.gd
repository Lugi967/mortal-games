@tool
extends RefCounted
## Quadros alinhados em tempo de execução; os atlas originais não são modificados.
const ATLASES := [preload("res://assets/fighters/degustador/walk-atlas-v1.png"),preload("res://assets/fighters/doug-xbox/walk-atlas-v2.png")]
const FRAME_COUNT: int = 8
static var cache: Dictionary = {}

static func frame_data(identity: int, frame: int) -> Dictionary:
	if not cache.has(identity):
		if not read_alignment(identity):
			build_alignment(identity)
	return cache[identity][posmod(frame,FRAME_COUNT)]

static func read_alignment(identity: int) -> bool:
	var path := "res://assets/fighters/%s/walk-alignment.json" % ("degustador" if identity == 0 else "doug-xbox")
	if not FileAccess.file_exists(path):
		return false
	var values = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not values is Array or values.size() != FRAME_COUNT:
		return false
	var frames: Array[Dictionary] = []
	for row in values:
		frames.append({"region":Rect2(row[0],row[1],row[2],row[3]),"pivot":Vector2(row[4],row[5]),"scale":row[6],"bounds":Rect2(row[7],row[8],row[9],row[10])})
	cache[identity] = frames
	return true

static func build_alignment(identity: int) -> void:
	var texture: Texture2D = ATLASES[identity]
	var image := texture.get_image()
	var frames: Array[Dictionary] = []
	var heights: Array[float] = []
	for index in range(FRAME_COUNT):
		var left := floori((index%4)*image.get_width()/4.0)
		var top := floori((index/4)*image.get_height()/2.0)
		var right := floori((index%4+1)*image.get_width()/4.0)
		var bottom := floori((index/4+1)*image.get_height()/2.0)
		var cell := Rect2i(left,top,right-left,bottom-top)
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
		var head_x: float = 0.0
		var head_pixels: int = 0
		for y in range(int(bounds.position.y+bounds.size.y*0.08),int(bounds.position.y+bounds.size.y*0.25),2):
			for x in range(int(bounds.position.x),int(bounds.end.x),2):
				if image.get_pixel(cell.position.x+x,cell.position.y+y).a > 0.75:
					head_x += x
					head_pixels += 1
		head_x = head_x/maxi(1,head_pixels)
		frames.append({"region":Rect2(cell.position+Vector2i(2,2),cell.size-Vector2i(4,4)),"pivot":Vector2(head_x-2.0,bounds.end.y-2.0),"bounds":bounds})
		heights.append(bounds.size.y)
	heights.sort()
	var factor := 339.0 / ((heights[3]+heights[4])*0.5)
	for data in frames:
		data["scale"] = factor
		if identity == 0:
			data["pivot"].x -= 15.0/factor
	cache[identity] = frames
