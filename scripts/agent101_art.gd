@tool
extends RefCounted
const Data = preload("res://scripts/agent101_frames.gd")
const GUARD := [0,1,2,1,0,3]
const DIZZY := [108,109,110,111,110,109]

static func attack_frame(move: Dictionary, age: float) -> int:
	var frames: Array = Data.ATTACKS[move.id]
	var t: float = age / move.startup
	if t < 1.0:
		return frames[0 if t < 0.21 else (1 if t < 0.63 else 2)]
	t = (age - move.startup) / move.active
	if t < 1.0:
		return frames[3 if t < 0.6 else 4]
	t = (age - move.startup - move.active) / move.recovery
	return frames[5 if t < 0.48 else (6 if t < 0.8 else 7)]

static func pose_for(f: Node2D) -> int:
	if f.victory_pose_age >= 0.0:
		var age: float = f.victory_pose_age
		if age < 0.18: return 0
		if age < 0.4: return 124
		if age < 0.73: return 125
		return 126 if age < 1.22 else 127
	if f.is_hurt_animating():
		return (96 if f.hurt_kind == 0 else 98) + int(f.hurt_age >= f.hurt_duration * 0.35)
	if f.falling or f.knocked_out or f.down_time > 0.0:
		if f.grounded() and not f.knocked_out and f.down_time <= 0.36:
			return 104 + clampi(int((0.36 - f.down_time) / 0.09),0,3)
		return 100 + mini(f.fall_frame(),3)
	if f.dizzy_time > 0.0: return DIZZY[int(f.dizzy_age / 0.19) % 6]
	if f.attack_time > 0.0:
		return attack_frame(f.move, f.attack_duration - f.attack_time)
	if f.guard or f.block_age < 4.0/24.0:
		var hit: bool = f.block_age < 4.0/24.0
		if f.crouch or (hit and f.block_low):
			if hit: return 91
			return 88 if f.guard_age < 0.05 else (89 if f.guard_age < 0.1 else 90)
		if hit: return 86 if f.block_age < 0.12 else 87
		return 84 if f.guard_age < 0.06 else 85
	if not f.grounded():
		if f.jump_kind == 2:
			return 92 + clampi(int(f.jump_age * 5.0),0,3)
		return 10 if absf(f.velocity.y) < 250 else 9
	if f.landing_time > 0.0: return 11
	if f.crouch_time > 0.0: return [1,2,8][clampi(int(f.crouch_time * 12),0,2)]
	if f.walking:
		var step := clampi(int(f.walk_phase * 4),0,3)
		if f.velocity.x * f.facing < 0: step = 3 - step
		return (4 if f.running else 80) + step
	return GUARD[int(f.clock * 6.0) % 6]

static func draw_frame(canvas: Node2D, index: int, tint := Color.WHITE) -> void:
	var frame: Array = Data.FRAMES[index]
	var region: Rect2 = frame[0]
	var size: Vector2 = region.size * float(frame[2]) * (339.0 / 319.0)
	var pivot := Vector2(size.x * float(frame[1]),size.y)
	if index in [9,10] or (index >= 48 and index < 64) or (index >= 112 and index < 124):
		pivot.y = 339.0
	canvas.draw_texture_rect_region(Data.SHEETS[index >> 4],Rect2(-pivot,size),region,tint)

static func draw_fighter(f: Node2D) -> void:
	var direction: float = f.facing
	if f.is_hurt_animating(): direction = f.hurt_facing
	elif f.falling or f.knocked_out: direction = f.fall_facing
	elif f.attack_time > 0.0: direction = f.attack_facing
	elif not f.grounded(): direction = f.jump_facing
	elif f.block_age < 4.0/24.0: direction = f.block_facing
	f.draw_set_transform(Vector2.ZERO,0.0,Vector2(direction,1))
	draw_frame(f,pose_for(f),Color(1,0.78,0.64) if f.flash > 0 else Color.WHITE)
