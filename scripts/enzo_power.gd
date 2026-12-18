extends RefCounted
const DRAIN := 2.0
const TRANSFORM_DURATION := 0.8
const RELEASE_TIME := 0.18
const THROW_DURATION := 0.48
const SHOT_INTERVAL := 0.55
var active := false
var transform_left := 0.0
var age := 0.0
var throw_age := -1.0
var shot_cooldown := 0.0
var pending_shot := false
var released := false
var direction := 1.0

func busy() -> bool:
	return active and (transform_left > 0.0 or throw_age >= 0.0)

func stop() -> void:
	active = false
	transform_left = 0.0
	age = 0.0
	throw_age = -1.0
	shot_cooldown = 0.0
	pending_shot = false
	released = false

func interrupt() -> void:
	throw_age = -1.0
	pending_shot = false

func toggle(f: Node2D) -> bool:
	if f.identity != 3: return false
	if active:
		stop()
		f.queue_redraw()
		return true
	if f.skill_charge <= 0.0 or not f.grounded() or f.knocked_out or f.falling or f.dizzy_time > 0.0 or f.stun > 0.0 or f.down_time > 0.0 or f.attack_time > 0.0 or f.cooldown > 0.0 or f.guard or not f.barrel_pose.is_empty(): return false
	active = true
	transform_left = TRANSFORM_DURATION
	age = 0.0
	f.clear_attack_buffer()
	f.crouch = false
	f.crouch_time = 0.0
	f.walking = false
	f.last_move_name = "Transformação do Enzo"
	f.queue_redraw()
	return true

func begin_throw(f: Node2D) -> bool:
	if not active or transform_left > 0.0 or shot_cooldown > 0.000001 or throw_age >= 0.0 or f.knocked_out or f.falling or f.dizzy_time > 0.0 or f.stun > 0.0 or f.down_time > 0.0 or f.attack_time > 0.0 or f.cooldown > 0.0 or f.guard or not f.barrel_pose.is_empty(): return false
	throw_age = 0.0
	shot_cooldown = SHOT_INTERVAL
	direction = f.facing
	released = false
	pending_shot = false
	f.clear_attack_buffer()
	f.crouch = false
	f.crouch_time = 0.0
	f.last_move_name = "Almôndega do Enzo"
	f.queue_redraw()
	return true

func advance(f: Node2D, dt: float) -> void:
	if f.identity != 3 or f.knocked_out:
		stop()
		return
	if not active: return
	age += dt
	f.skill_charge = maxf(0.0,f.skill_charge-DRAIN*dt)
	if f.skill_charge < 0.000001:
		f.skill_charge = 0.0
		stop()
		return
	transform_left = maxf(0.0,transform_left-dt)
	shot_cooldown = maxf(0.0,shot_cooldown-dt)
	if throw_age >= 0.0:
		if f.is_hurt_animating() or f.falling or f.stun > 0.0 or f.dizzy_time > 0.0:
			interrupt()
			return
		throw_age += dt
		if not released and throw_age >= RELEASE_TIME:
			pending_shot = true
			released = true
		if throw_age >= THROW_DURATION: throw_age = -1.0
