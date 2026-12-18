@tool
extends RefCounted
## Animações com quatro poses por sequência. Cada lutador fornece os próprios recortes.
# Folha e índice do primeiro desenho de cada sequência de quatro quadros.
const ATTACKS := {
	"punch_light": ["golpes",0],
	"punch_medium": ["medios",0],
	"punch_heavy": ["golpes",4],
	"kick_light": ["golpes",8],
	"kick_medium": ["medios",4],
	"kick_heavy": ["golpes",12],
	"crouch_punch": ["baixos",0],
	"crouch_kick": ["baixos",4],
	"uppercut": ["baixos",8],
	"sweep": ["baixos",4],
	"elbow": ["baixos",12],
	"knee": ["salto",12],
	"spin_punch": ["avanco",0],
	"spin_kick": ["golpes",12],
	"air_punch_light": ["aereo",0],
	"air_punch_heavy": ["aereo",0],
	"air_kick": ["aereo",8],
	"air_spin_kick": ["salto",0],
	"air_down_kick": ["aereo",12],
	"air_down_punch": ["aereo",4],
	"air_knee": ["salto",4],
	"air_forward_kick": ["aereo",8],
	"air_back_kick": ["aereo",8],
	"air_grab": ["salto",8],
	"forward_punch": ["golpes",0],
	"forward_kick": ["medios",4],
	"back_punch": ["baixos",12],
	"back_kick": ["golpes",12],
	"down_punch": ["baixos",0],
	"down_kick": ["baixos",4],
	"run_punch": ["medios",8],
	"run_kick": ["medios",12],
	"run_shoulder": ["avanco",4],
	"advance_grab": ["avanco",8],
	"slide_kick": ["avanco",12],
}

static func fall_index(f: Node2D) -> int:
	if not f.grounded():
		if f.fall_age < 0.2: return 0
		if f.velocity.y < -60.0: return 1
		return 2 if f.velocity.y < 140.0 else 3
	if f.ground_age < 0.09: return 4
	if f.ground_age < 0.17: return 5
	if f.knocked_out: return 7 if f.ground_age >= 0.3 else 6
	if f.down_time > 0.36: return 6
	return 8+clampi(int((0.36-f.down_time)/0.09),0,3)

static func pose_for(f: Node2D) -> Array:
	if f.victory_pose_age >= 0.0:
		return ["evento",12+mini(3,int(f.victory_pose_age*4.0))]
	if f.is_hurt_animating():
		return ["dano",4*f.hurt_kind+clampi(int(4.0*f.hurt_age/f.hurt_duration),0,3)]
	if f.falling or f.knocked_out or f.down_time > 0.0:
		return ["queda",fall_index(f)]
	if f.dizzy_time > 0.0:
		return ["defesa",[12,13,14,15,14,13][int(f.dizzy_age*5.0)%6]]
	if f.attack_time > 0.0 and not f.move.is_empty():
		var attack: Array = ATTACKS[f.move.id]
		var age: float = f.attack_duration-f.attack_time
		var frame := 0 if age < f.move.startup*0.48 else 1
		if age >= f.move.startup:
			frame = 2 if age < f.move.startup+f.move.active else 3
		if f.identity == 7 and f.move.id == "forward_punch":
			return ["katana",4+frame]
		return [attack[0],attack[1]+frame]
	var impact: bool = f.block_age < 4.0/24.0
	if f.guard or impact:
		var low: bool = f.crouch or (impact and f.block_low)
		var step := 1 if f.guard_age > 0.08 else 0
		if impact: step = 2 if f.block_age < 0.1 else 3
		return ["defesa",(8 if low else 4)+step]
	if not f.grounded() or f.landing_time > 0.0:
		var back: bool = f.jump_kind == 2
		var phase := 1 if f.velocity.y < -100.0 else 2
		if f.jump_age < 0.045: phase = 0
		if f.grounded(): phase = 3
		return ["evento" if back else "base",(8 if back else 12)+phase]
	if f.crouch_time > 0.0:
		return ["defesa",mini(3,int(f.crouch_time*14.0))]
	if f.walking:
		return ["base",(8 if f.running else 4)+clampi(int(f.walk_phase*4.0),0,3)]
	if f.identity == 7 and int(f.clock/3.0)%2 == 1:
		return ["katana",int(f.clock*4.0)%4]
	return ["base",int(f.clock*6.0)%4]

static func draw_fighter(f: Node2D, art: Script) -> void:
	var direction: float = f.facing
	if f.is_hurt_animating(): direction = f.hurt_facing
	elif f.falling or f.knocked_out: direction = f.fall_facing
	elif f.attack_time > 0.0: direction = f.attack_facing
	elif not f.grounded(): direction = f.jump_facing
	elif f.block_age < 4.0/24.0: direction = f.block_facing
	f.draw_set_transform(Vector2.ZERO,0,Vector2(direction,1))
	var pose := pose_for(f)
	art.draw_frame(f,pose[0],pose[1],Color(1,0.78,0.64) if f.flash > 0.0 else Color.WHITE,not f.grounded())
