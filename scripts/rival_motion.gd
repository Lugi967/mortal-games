@tool
extends RefCounted
## Doug e Homem Pão: sequências completas com alinhamento em tempo de execução.
const Ground = preload("res://scripts/degustador_motion.gd")
const Air = preload("res://scripts/degustador_air_motion.gd")
const TEXTURES := {
	1:{
		"ground":preload("res://assets/fighters/doug-xbox/fluid-ground-atlas-v1.png"),
		"air":preload("res://assets/fighters/doug-xbox/fluid-air-atlas-v1.png"),
		"mobility":preload("res://assets/fighters/doug-xbox/fluid-mobility-atlas-v1.png"),
		"techniques":preload("res://assets/fighters/doug-xbox/fluid-techniques-atlas-v1.png")
	},
	2:{
		"ground":preload("res://assets/fighters/homem-pao/fluid-ground-atlas-v1.png"),
		"air":preload("res://assets/fighters/homem-pao/fluid-air-atlas-v1.png"),
		"mobility":preload("res://assets/fighters/homem-pao/fluid-mobility-atlas-v1.png"),
		"techniques":preload("res://assets/fighters/homem-pao/fluid-techniques-atlas-v1.png")
	}
}
static var cache: Dictionary = {}

static func prewarm(identity: int) -> void:
	if TEXTURES.has(identity):
		for kind in TEXTURES[identity]: frame_data(identity,kind,0)

static func animation_for(fighter: Node2D) -> Dictionary:
	if not TEXTURES.has(fighter.identity) or not fighter.use_illustrated_art or fighter.sword_active or fighter.sword_summon_time > 0.0:
		return {}
	if fighter.is_hurt_animating() or fighter.falling or fighter.knocked_out or fighter.dizzy_time > 0 or not fighter.special_kind.is_empty() or not fighter.barrel_pose.is_empty():
		return {}
	var id: String = fighter.move.get("id","")
	var elapsed: float = fighter.attack_duration-fighter.attack_time
	if fighter.attack_time > 0:
		if Ground.supports(id):
			return {"sheet":"ground","frame":Ground.frame_index(fighter.move,elapsed)+(0 if "punch" in id else 8),"direction":fighter.attack_facing,"lean":0.0}
		if Air.supports(id):
			var sheet := "techniques" if Air.TECHNIQUE_ROWS.has(id) else "air"
			var frame: int = Air.attack_frame(fighter.move,elapsed)
			if sheet == "air" and "kick" in id: frame += 8
			return {"sheet":sheet,"frame":frame,"direction":fighter.attack_facing,"lean":0.0}
	var pose: String = fighter.illustrated_pose()
	if pose in ["walk","walk_stop"]:
		return {"sheet":"mobility","frame":Ground.walk_index(fighter.walk_start_age,fighter.walk_stop_age,fighter.walk_phase,pose == "walk_stop"),"direction":fighter.facing,"lean":fighter.walk_visual_lean}
	if pose == "jump" and fighter.jump_kind == 2:
		return {"sheet":"mobility","frame":12+Air.back_jump_frame(fighter.jump_age,fighter.velocity.y,fighter.grounded(),fighter.landing_time),"direction":fighter.jump_facing,"lean":0.0}
	return {}

static func frame_data(identity: int, kind: String, frame: int) -> Dictionary:
	var key := "%d/%s" % [identity,kind]
	if not cache.has(key): build_alignment(identity,kind,key)
	return cache[key][frame]

static func build_alignment(identity: int, kind: String, key: String) -> void:
	var image: Image = TEXTURES[identity][kind].get_image()
	var rows := 5 if kind == "mobility" else 4
	var frames: Array[Dictionary] = []
	for index in range(rows*4):
		var left := floori(float(index%4)*image.get_width()/4.0)
		var top := floori(float(index/4)*image.get_height()/rows)
		var right := floori(float(index%4+1)*image.get_width()/4.0)
		var bottom := floori(float(index/4+1)*image.get_height()/rows)
		var cell := Rect2i(left,top,right-left,bottom-top)
		var minimum := cell.size
		var maximum := Vector2i.ZERO
		for y in range(1,cell.size.y-1,2):
			for x in range(1,cell.size.x-1,2):
				if image.get_pixel(left+x,top+y).a > 0.6:
					minimum = minimum.min(Vector2i(x,y))
					maximum = maximum.max(Vector2i(x,y))
		var bounds := Rect2(Vector2(minimum),Vector2(maximum-minimum+Vector2i.ONE))
		var foot_left := cell.size.x
		var foot_right := 0
		for y in range(int(bounds.end.y-bounds.size.y*0.08),int(bounds.end.y),2):
			for x in range(1,cell.size.x-1,2):
				if image.get_pixel(left+x,top+y).a > 0.6:
					foot_left = mini(foot_left,x)
					foot_right = maxi(foot_right,x)
		frames.append({"region":Rect2(cell),"bounds":bounds,"foot_x":(foot_left+foot_right)*0.5})
	for index in range(frames.size()):
		var reference_index := 7 if index < 8 else 15
		if kind == "mobility": reference_index = 11 if index < 12 else 19
		if kind == "techniques": reference_index = 3
		var reference: Dictionary = frames[reference_index]
		var region: Rect2 = frames[index]["region"]
		var factor: float = 339.0/maxf(1.0,region.size.y*0.93 if kind == "techniques" else reference["bounds"].size.y)
		var pivot := Vector2(reference["foot_x"],reference["bounds"].end.y)
		if kind == "mobility" and index < 12: pivot.y = frames[index]["bounds"].end.y
		if kind == "techniques":
			pivot = Vector2(region.size.x*0.45,region.size.y*0.95)
		frames[index]["pivot"] = pivot
		frames[index]["scale"] = factor
	cache[key] = frames

static func draw(canvas: Node2D, identity: int, state: Dictionary) -> void:
	var data := frame_data(identity,state["sheet"],state["frame"])
	var region: Rect2 = data["region"]
	var pivot: Vector2 = data["pivot"]
	var factor: float = data["scale"]
	canvas.draw_texture_rect_region(TEXTURES[identity][state["sheet"]],Rect2(-pivot*factor,region.size*factor),region)
