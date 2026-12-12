@tool
extends RefCounted
const TEXTURES := {
	"walk": preload("res://assets/fighters/homem-pao/walk-atlas-v2.png"),
	"idle": preload("res://assets/fighters/homem-pao/idle-atlas-v3.png"),
	"core": preload("res://assets/fighters/homem-pao/core-atlas-v1.png"),
	"movement": preload("res://assets/fighters/homem-pao/movement-atlas-v1.png"),
	"advanced": preload("res://assets/fighters/homem-pao/advanced-atlas-v1.png"),
	"reactions": preload("res://assets/fighters/homem-pao/reactions-atlas-v1.png"),
	"special": preload("res://assets/fighters/homem-pao/special-atlas-v2.png"),
}
const POSES := {"punch": ["core",4], "kick": ["core",6], "spin": ["core",7], "uppercut": ["core",8], "low_punch": ["core",9], "sweep": ["core",10], "elbow": ["core",11], "knee": ["advanced",0], "air_punch": ["advanced",1], "air_kick": ["advanced",2], "descend": ["advanced",3], "shoulder": ["advanced",6], "slide": ["advanced",7], "grab": ["advanced",8]}
static var cache: Dictionary = {}

static func frame_data(sheet: String, index: int) -> Dictionary:
	if not cache.has(sheet):
		build_alignment(sheet)
	return cache[sheet][clampi(index,0,cache[sheet].size()-1)]

static func build_alignment(sheet: String) -> void:
	var image: Image = TEXTURES[sheet].get_image()
	var columns := 3 if sheet == "special" else 4
	var rows := 2 if columns == 3 or sheet in ["idle","walk"] else 3
	var frames: Array[Dictionary] = []
	var factor := 1.0
	var heights: Array[float] = []
	for index in range(columns*rows):
		var left := floori(float(index%columns)*image.get_width()/columns)
		var top := floori(float(index/columns)*image.get_height()/rows)
		var right := floori(float(index%columns+1)*image.get_width()/columns)
		var bottom := floori(float(index/columns+1)*image.get_height()/rows)
		var cell := Rect2i(left,top,right-left,bottom-top)
		var minimum := cell.size
		var maximum := Vector2i.ZERO
		for y in range(2,cell.size.y-2,2):
			for x in range(2,cell.size.x-2,2):
				if image.get_pixel(left+x,top+y).a > 0.75:
					minimum = minimum.min(Vector2i(x,y))
					maximum = maximum.max(Vector2i(x,y))
		var bounds := Rect2(Vector2(minimum),Vector2(maximum-minimum+Vector2i.ONE))
		heights.append(bounds.size.y)
		if index == 0:
			factor = 339.0/maxf(1.0,bounds.size.y)
		var foot_left := cell.size.x
		var foot_right := 0
		for y in range(int(bounds.end.y-bounds.size.y*0.08),int(bounds.end.y),2):
			for x in range(2,cell.size.x-2,2):
				if image.get_pixel(left+x,top+y).a > 0.75:
					foot_left = mini(foot_left,x)
					foot_right = maxi(foot_right,x)
		var pivot := Vector2((foot_left+foot_right)*0.5-2,bounds.end.y-2)
		frames.append({"region":Rect2(cell.position+Vector2i(2,2),cell.size-Vector2i(4,4)),"bounds":bounds,"pivot":pivot,"scale":factor})
	if sheet in ["idle","walk"]:
		heights.sort()
		factor = 339.0/maxf(1.0,(heights[3]+heights[4])*0.5)
		for data in frames:
			data["scale"] = factor
			var bounds: Rect2 = data["bounds"]
			data["pivot"].x = bounds.get_center().x-2.0
	cache[sheet] = frames

static func pose_for(fighter: Node2D) -> Array:
	var pose: String = fighter.illustrated_pose()
	if pose == "special":
		return ["special",clampi(floori(fighter.special_age/0.17),0,4)]
	if pose == "dizzy": return ["reactions",7]
	if pose == "hurt": return ["reactions",4+fighter.hurt_kind]
	if pose == "fall":
		var frames := [8,8,9,10,10,11,11,11]
		return ["reactions",frames[fighter.fall_frame()]]
	if pose == "block":
		return ["reactions",(2 if fighter.crouch or fighter.block_low and fighter.block_age < 0.167 else 0)+(1 if fighter.block_age < 0.167 else 0)]
	if pose == "jump":
		return ["movement",10 if fighter.grounded() else (7 if fighter.velocity.y < -160 else (8 if fighter.velocity.y < 140 else 9))]
	if pose == "crouch": return ["movement",11 if fighter.crouch_time > 0.25 else 6]
	if pose == "walk":
		return ["walk",posmod(floori(fighter.walk_phase*8.0),8)]
	if POSES.has(pose):
		if pose == "punch" and fighter.move.get("damage",0) >= 12: return ["core",5]
		if pose == "grab": return ["advanced",9 if fighter.active_hit() else 8]
		return POSES[pose]
	return ["idle",idle_frame(fighter.idle_age)]

static func idle_frame(age: float) -> int:
	return [0,1,2,3,4,5,6,7,6,5,4,3,2,1][posmod(floori(age*12.0),14)]

static func draw_pose(painter: Node2D, sheet: String, frame: int, _age: float) -> void:
	var data := frame_data(sheet,frame)
	var region: Rect2 = data["region"]
	var factor: float = data["scale"]
	var pivot: Vector2 = data["pivot"]
	painter.draw_texture_rect_region(TEXTURES[sheet],Rect2(-pivot*factor,region.size*factor),region)
