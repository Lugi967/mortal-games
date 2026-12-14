@tool
extends RefCounted
## Atlas originais preservados; recorte e alinhamento feitos ao desenhar.
const TEXTURES := {
	"punch":preload("res://assets/fighters/degustador/punch-light-atlas-v2.png"),
	"kick":preload("res://assets/fighters/degustador/kick-light-atlas-v2.png"),
	"walk":preload("res://assets/fighters/degustador/walk-fluid-atlas-v2.png")
}
static var cache: Dictionary = {}

static func supports(id: String) -> bool:
	return id in ["punch_light","kick_light","forward_punch","forward_kick"]

static func frame_index(move: Dictionary, elapsed: float) -> int:
	var startup: float = move["startup"]
	var active: float = move["active"]
	if elapsed < startup:
		return clampi(int(elapsed/startup*3.0),0,2)
	if elapsed < startup+active:
		return 3+clampi(int((elapsed-startup)/active*2.0),0,1)
	return 5+clampi(int((elapsed-startup-active)/float(move["recovery"])*3.0),0,2)

static func walk_index(start_age: float, stop_age: float, phase: float, stopping: bool) -> int:
	if stopping: return 10 if stop_age < 0.06 else 11
	if start_age < 0.08: return 8 if start_age < 0.04 else 9
	return clampi(int(phase*8.0),0,7)

static func frame_data(kind: String, frame: int) -> Dictionary:
	if not cache.has(kind): build_alignment(kind)
	return cache[kind][frame]

static func build_alignment(kind: String) -> void:
	var image: Image = TEXTURES[kind].get_image()
	var rows := 3 if kind == "walk" else 2
	var cell := Vector2i(image.get_width()/4,image.get_height()/rows)
	var frames: Array[Dictionary] = []
	for index in range(rows*4):
		var origin := Vector2i(index%4,index/4)*cell
		var minimum := cell
		var maximum := Vector2i.ZERO
		for y in range(cell.y):
			for x in range(cell.x):
				var pixel := image.get_pixel(origin.x+x,origin.y+y)
				if pixel.a > 0.6:
					minimum = Vector2i(mini(minimum.x,x),mini(minimum.y,y))
					maximum = Vector2i(maxi(maximum.x,x),maxi(maximum.y,y))
		frames.append({"region":Rect2(Vector2(origin),Vector2(cell)),"bounds":Rect2(Vector2(minimum),Vector2(maximum-minimum+Vector2i.ONE))})
	var base: Rect2 = frames[rows*4-1]["bounds"]
	var factor := 339.0/base.size.y
	# Um pivô horizontal comum preserva a transferência de peso entre quadros.
	var pivot_x := base.get_center().x+15.0/factor
	for data in frames:
		data["scale"] = factor
		data["pivot"] = Vector2(pivot_x,data["bounds"].end.y)
	cache[kind] = frames

static func draw_frame(canvas: Node2D, kind: String, frame: int) -> void:
	var data := frame_data(kind,frame)
	var region: Rect2 = data["region"]
	var pivot: Vector2 = data["pivot"]
	var factor: float = data["scale"]
	canvas.draw_texture_rect_region(TEXTURES[kind],Rect2(-pivot*factor,region.size*factor),region)
