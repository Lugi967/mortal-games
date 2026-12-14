@tool
extends RefCounted
## Desenhos aéreos com pivô comum: recolher as pernas não muda a altura da cabeça.
const TEXTURES := {
	"air-punch":preload("res://assets/fighters/degustador/air-punch-atlas-v1.png"),
	"air-kick":preload("res://assets/fighters/degustador/air-kick-atlas-v1.png"),
	"back-jump":preload("res://assets/fighters/degustador/back-jump-atlas-v1.png"),
	"air-techniques":preload("res://assets/fighters/degustador/air-techniques-atlas-v1.png")
}
const TECHNIQUE_ROWS := {"air_down_punch":0,"air_down_kick":1,"air_knee":2,"air_spin_kick":3}
static var cache: Dictionary = {}

static func supports(id: String) -> bool:
	return id in ["air_punch_light","air_punch_heavy","air_kick","air_forward_kick","air_back_kick"] or TECHNIQUE_ROWS.has(id)

static func prewarm() -> void:
	for kind in TEXTURES: frame_data(kind,0)

static func attack_sheet(id: String) -> String:
	if TECHNIQUE_ROWS.has(id): return "air-techniques"
	return "air-punch" if "punch" in id else "air-kick"

static func attack_frame(move: Dictionary, elapsed: float) -> int:
	var startup: float = move["startup"]
	var active: float = move["active"]
	if TECHNIQUE_ROWS.has(move["id"]):
		var phase := 0
		if elapsed >= startup+active: phase = 3
		elif elapsed >= startup: phase = 1 if elapsed < startup+active*0.5 else 2
		return int(TECHNIQUE_ROWS[move["id"]])*4+phase
	if elapsed < startup: return clampi(int(elapsed/startup*3.0),0,2)
	if elapsed < startup+active: return 3+clampi(int((elapsed-startup)/active*2.0),0,1)
	return 5+clampi(int((elapsed-startup-active)/float(move["recovery"])*3.0),0,2)

static func back_jump_frame(age: float, vertical_speed: float, landed: bool, landing_left: float) -> int:
	if landed:
		var elapsed := 2.0/12.0-landing_left
		return 5+clampi(int(elapsed/(2.0/12.0)*3.0),0,2)
	if age < 0.05: return 0
	if age < 0.12: return 1
	if vertical_speed < -140.0: return 2
	if vertical_speed <= 140.0: return 3
	return 4

static func frame_data(kind: String, frame: int) -> Dictionary:
	if not cache.has(kind): build_alignment(kind)
	return cache[kind][frame]

static func build_alignment(kind: String) -> void:
	var image: Image = TEXTURES[kind].get_image()
	var rows := 4 if kind == "air-techniques" else 2
	var cell := Vector2i(image.get_width()/4,image.get_height()/rows)
	var frames: Array[Dictionary] = []
	for index in range(rows*4):
		var origin := Vector2i(index%4,index/4)*cell
		var minimum := cell
		var maximum := Vector2i.ZERO
		var helmet_left := cell.x
		var helmet_right := 0
		for y in range(cell.y):
			for x in range(cell.x):
				var pixel := image.get_pixel(origin.x+x,origin.y+y)
				if pixel.a <= 0.6: continue
				minimum = Vector2i(mini(minimum.x,x),mini(minimum.y,y))
				maximum = Vector2i(maxi(maximum.x,x),maxi(maximum.y,y))
				if y < cell.y*0.48 and pixel.g > pixel.r*1.05 and pixel.g > pixel.b*1.35 and pixel.g > 0.15:
					helmet_left = mini(helmet_left,x)
					helmet_right = maxi(helmet_right,x)
		frames.append({"region":Rect2(Vector2(origin),Vector2(cell)),"bounds":Rect2(Vector2(minimum),Vector2(maximum-minimum+Vector2i.ONE)),"helmet_x":(helmet_left+helmet_right)*0.5})
	var reference_index := 3 if rows == 4 else 7
	var reference: Dictionary = frames[reference_index]
	# Guarda final em tamanho normal; poses técnicas usam a mesma ocupação da célula.
	var factor: float = 339.0/(cell.y*0.93 if rows == 4 else reference["bounds"].size.y)
	var pivot := Vector2(reference["helmet_x"],cell.y*0.95 if rows == 4 else reference["bounds"].end.y)
	for data in frames:
		data["scale"] = factor
		data["pivot"] = pivot
	cache[kind] = frames

static func draw_frame(canvas: Node2D, kind: String, frame: int) -> void:
	var data := frame_data(kind,frame)
	var region: Rect2 = data["region"]
	var factor: float = data["scale"]
	var pivot: Vector2 = data["pivot"]
	canvas.draw_texture_rect_region(TEXTURES[kind],Rect2(-pivot*factor,region.size*factor),region)

static func draw_attack(canvas: Node2D, move: Dictionary, elapsed: float) -> void:
	draw_frame(canvas,attack_sheet(move["id"]),attack_frame(move,elapsed))

static func draw_back_jump(canvas: Node2D, age: float, vertical_speed: float, landed: bool, landing_left: float) -> void:
	draw_frame(canvas,"back-jump",back_jump_frame(age,vertical_speed,landed,landing_left))
