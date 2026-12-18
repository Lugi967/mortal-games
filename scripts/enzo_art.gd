@tool
extends RefCounted
## Forma base, sem especiais. Variações dos controles usam os oito ataques desenhados.
const Frames = preload("res://scripts/enzo_frames.gd")
const Reactions = preload("res://scripts/enzo_reactions.gd")
const TEXTURES := [
	preload("res://assets/fighters/enzo-games/mobility-atlas-v1.png"),
	preload("res://assets/fighters/enzo-games/ground-attacks-atlas-v1.png"),
	preload("res://assets/fighters/enzo-games/low-air-attacks-atlas-v1.png")
]

static func frame_data(sheet: int, index: int) -> Dictionary:
	return Frames.FRAMES[sheet][clampi(index,0,15)]

static func attack_row(move: Dictionary) -> Vector2i:
	var id: String = move.get("id","")
	var pose: String = move.get("pose","")
	if int(move.get("group",0)) == 1:
		return Vector2i(2,2 if "punch" in id or id == "air_grab" else 3)
	if pose == "low_punch": return Vector2i(2,0)
	if pose in ["sweep","slide"]: return Vector2i(2,1)
	if pose in ["kick","spin","air_kick","knee","descend"]:
		return Vector2i(1,3 if pose == "spin" or "heavy" in id else 2)
	return Vector2i(1,0 if id in ["punch_light","forward_punch"] else 1)

static func attack_frame(move: Dictionary, elapsed: float) -> int:
	var startup: float = move["startup"]
	var active: float = move["active"]
	if elapsed < startup: return 0
	if elapsed < startup+active: return 1
	return 2 if elapsed < startup+active+float(move["recovery"])*0.5 else 3

static func pose_for(f: Node2D) -> Vector2i:
	if f.is_hurt_animating() or f.falling or f.knocked_out or f.down_time > 0.0:
		return Vector2i(0,13)
	if f.dizzy_time > 0.0: return Vector2i(0,12)
	if not f.barrel_pose.is_empty(): return Vector2i(0,14)
	if f.attack_time > 0.0 and not f.move.is_empty():
		var row := attack_row(f.move)
		return Vector2i(row.x,row.y*4+attack_frame(f.move,f.attack_duration-f.attack_time))
	if f.guard or f.block_age < 4.0/24.0:
		return Vector2i(0,15 if f.crouch or (f.block_age < 4.0/24.0 and f.block_low) else 14)
	if not f.grounded():
		if f.jump_age < 0.04: return Vector2i(0,8)
		return Vector2i(0,9 if f.velocity.y < -100.0 else (10 if f.velocity.y < 140.0 else 11))
	if f.landing_time > 0.0: return Vector2i(0,11)
	if f.crouch_time > 0.0: return Vector2i(0,13)
	if f.walking: return Vector2i(0,4+clampi(int(f.walk_phase*4.0),0,3))
	return Vector2i(0,posmod(int(f.clock*6.0),4))

static func draw_frame(canvas: Node2D, sheet: int, index: int, tint: Color = Color.WHITE) -> void:
	var data := frame_data(sheet,index)
	var pivot: Vector2 = data["pivot"]
	# Pivô aéreo comum: recolher as pernas não desloca a cabeça no salto.
	if (sheet == 0 and index in [9,10]) or (sheet == 2 and index >= 8):
		pivot.y = frame_data(0,0)["pivot"].y
	var region: Rect2 = data["region"]
	var factor: float = data["scale"]
	canvas.draw_texture_rect_region(TEXTURES[sheet],Rect2(-pivot*factor,region.size*factor),region,tint)

static func draw_fighter(f: Node2D) -> void:
	var reaction := Reactions.state_for(f)
	if not reaction.is_empty():
		Reactions.draw(f,reaction)
		return
	var direction: float = f.facing
	if f.is_hurt_animating(): direction = f.hurt_facing
	elif f.falling or f.knocked_out: direction = f.fall_facing
	elif f.attack_time > 0.0: direction = f.attack_facing
	elif not f.grounded(): direction = f.jump_facing
	elif f.block_age < 4.0/24.0: direction = f.block_facing
	var angle := 0.0
	if f.dizzy_time > 0.0: angle = sin(f.dizzy_age*7.0)*0.04
	f.draw_set_transform(Vector2.ZERO,angle,Vector2(direction,1.0))
	var pose := pose_for(f)
	draw_frame(f,pose.x,pose.y,Color(1.0,0.78,0.64) if f.flash > 0.0 else Color.WHITE)
