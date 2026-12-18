@tool
class_name ArenaFighter
extends Node2D
## Degustador: poses ilustradas geradas a partir do modelo fornecido.
## Doug: guarda, soco, chute e salto seguindo a ficha oficial.
## Coordenadas de desenho locais: origem nos pés; frente em +X.

@export_enum("Degustador", "Doug Xbox", "Homem Pão", "Enzo Games", "Agente 101", "SuperKid", "Hatsune Neves", "Gustavo Tigre") var identity: int = 0:
	set(value):
		identity = value
		if is_node_ready():
			if identity != 3: enzo_form.stop()
			configure_art_material()
			if identity == 3:
				EnzoArt.Reactions.prewarm()
				EnzoPowerArt.prewarm()
			if BarrelAnimation.ATLASES.has(identity):
				BarrelAnimation.frame_data(identity,2)
			if identity < 3:
				RivalMotion.prewarm(identity)
		queue_redraw()
@export var facing: float = 1.0:
	set(value):
		facing = value
		queue_redraw()
@export var speed: float = 260.0
var arena_left: float = 100.0
var arena_right: float = 1180.0
@export var use_illustrated_art: bool = true:
	set(value):
		use_illustrated_art = value
		queue_redraw()
const DEGUSTADOR_ART := {
	"idle": preload("res://assets/fighters/degustador/idle-v1.png"),
	"punch": preload("res://assets/fighters/degustador/punch-v1.png"),
	"kick": preload("res://assets/fighters/degustador/kick-v1.png"),
}
# Origem no pé de apoio e escala constante de altura visual entre as poses.
# Os PNGs originais ficam intactos; o alinhamento acontece só no desenho.
const ART_ALIGNMENT := {
	"idle": Vector3(530.0, 1515.0, 339.0 / 1479.0),
	"punch": Vector3(490.0, 1460.0, 339.0 / 1345.0),
	"kick": Vector3(270.0, 1435.0, 339.0 / 1292.0),
}
const DOUG_ART := {
	"idle": preload("res://assets/fighters/doug-xbox/idle-v1.png"),
	"punch": preload("res://assets/fighters/doug-xbox/punch-v1.png"),
	"kick": preload("res://assets/fighters/doug-xbox/kick-v1.png"),
	"jump": preload("res://assets/fighters/doug-xbox/jump-v1.png"),
}
const DOUG_ALIGNMENT := {
	"idle": Vector3(520.0, 1490.0, 339.0 / 1480.0),
	"punch": Vector3(410.0, 1490.0, 339.0 / 1480.0),
	"kick": Vector3(280.0, 1260.0, 339.0 / 1250.0),
	"jump": Vector3(520.0, 1490.0, 339.0 / 1480.0),
}
const FLOOR_Y: float = 560.0
const GRAVITY: float = 1550.0
const INK: Color = Color("151a22")
const BreadArt = preload("res://scripts/bread_art.gd")
const AtlasMotion = preload("res://scripts/atlas_motion.gd")
const ATLAS_ART := {
	5: preload("res://scripts/superkid_art.gd"),
	6: preload("res://scripts/hatsune_neves_art.gd"),
	7: preload("res://scripts/gustavo_tigre_art.gd"),
}
const AgentArt = preload("res://scripts/agent101_art.gd")
const AgentSkills = preload("res://scripts/agent101_skills.gd")
const SLEEP_DURATION := 5.0
var sleep_age := -1.0
var pull_start := 0.0
var hold_age := 0.0
var held_punch := ""
var victory_pose_age := -1.0
const EnzoArt = preload("res://scripts/enzo_art.gd")
const EnzoPowerArt = preload("res://scripts/enzo_power_art.gd")
var enzo_form = preload("res://scripts/enzo_power.gd").new()
var enzo_visual: Node2D
const BarrelAnimation = preload("res://scripts/barrel_animation.gd")
const DegMotion = preload("res://scripts/degustador_motion.gd")
const DegAirMotion = preload("res://scripts/degustador_air_motion.gd")
const RivalMotion = preload("res://scripts/rival_motion.gd")
const WalkCycle = preload("res://scripts/walk_cycle.gd")
const FallAnimation = preload("res://scripts/fall_animation.gd")
const CrouchAnimation = preload("res://scripts/crouch_animation.gd")
const HurtAnimation = preload("res://scripts/hurt_animation.gd")
const JumpAnimation = preload("res://scripts/jump_animation.gd")
const IdleAnimation = preload("res://scripts/idle_animation.gd")
const BlockAnimation = preload("res://scripts/block_animation.gd")
const DizzyAnimation = preload("res://scripts/dizzy_animation.gd")
const SpecialAnimation = preload("res://scripts/special_animation.gd")
const SwordAnimation = preload("res://scripts/sword_animation.gd")
const Moves = preload("res://scripts/move_database.gd")
const ADVANCED_ART := [
	[preload("res://assets/fighters/degustador/ground-atlas-v1.png"), preload("res://assets/fighters/degustador/mobility-atlas-v1.png")],
	[preload("res://assets/fighters/doug-xbox/ground-atlas-v1.png"), preload("res://assets/fighters/doug-xbox/mobility-atlas-v1.png")],
]
const ATLAS_POSES := ["uppercut", "low_punch", "sweep", "elbow", "knee", "spin", "air_punch", "air_kick", "descend", "shoulder", "slide", "grab"]
const ATLAS_PIVOTS := [Vector2(275,500),Vector2(245,495),Vector2(145,490),Vector2(260,500),Vector2(240,500),Vector2(180,500),Vector2(265,500),Vector2(230,500),Vector2(250,500),Vector2(285,495),Vector2(190,495),Vector2(245,500)]
const MAX_HEALTH: float = 500.0
var health: float = MAX_HEALTH
const MAX_SKILL_CHARGE: float = 100.0
const DAMAGE_FOR_FULL_SKILL: float = 200.0
var skill_charge: float = 0.0
var velocity := Vector2.ZERO
var clock: float = 0.0
var attack: String = ""
var attack_time: float = 0.0
var attack_duration: float = 0.0
const BARREL_PICKUP_DURATION := 0.24
const BARREL_RELEASE_TIME := 0.24
const BARREL_THROW_DURATION := 0.56
var barrel_pose: String = ""
var barrel_pose_age: float = 0.0
var barrel_facing: float = 1.0
var attack_connected: bool = false
var stun: float = 0.0
var flash: float = 0.0
var guard: bool = false
var crouch: bool = false
var knocked_out: bool = false
var walking: bool = false
var cooldown: float = 0.0
const INPUT_BUFFER := 0.12
var pending_attack: String = ""
var pending_attack_time: float = 0.0
var walk_start_age: float = 999.0
var walk_stop_age: float = 999.0
var walk_visual_lean: float = 0.0
var move: Dictionary = {}
var down_time: float = 0.0
var juggle_count: int = 0
var running: bool = false
var attack_facing: float = 1.0
var last_move_name: String = ""
var walk_phase: float = 0.0
var walk_frame: int = 0
var falling: bool = false
var fall_age: float = 0.0
var ground_age: float = 0.0
var fall_facing: float = 1.0
var crouch_time: float = 0.0
var hurt_age: float = 0.0
var hurt_duration: float = 0.0
var hurt_kind: int = 0
var hurt_facing: float = 1.0
var jumping: bool = false
var jump_age: float = 0.0
var jump_kind: int = 0
var jump_facing: float = 1.0
var landing_time: float = 0.0
var idle_age: float = 0.0
var guard_age: float = 0.0
var block_age: float = 10.0
var block_low: bool = false
var block_facing: float = 1.0
const DIZZY_DURATION: float = 2.0
const BLOCKS_TO_DIZZY: int = 4
var consecutive_blocks: int = 0
var block_held: bool = false
var dizzy_time: float = 0.0
var dizzy_age: float = 0.0
var dizzy_facing: float = 1.0
const SPECIAL_COST: float = 25.0
var special_kind: String = ""
var special_age: float = 0.0
var special_facing: float = 1.0
var special_direction: float = 1.0
var special_shots: int = 0
var special_flash: float = 0.0
const SWORD_DRAIN_PER_SECOND: float = 10.0
const SWORD_DAMAGE_MULTIPLIER: float = 1.10
var sword_active: bool = false
var sword_summon_time: float = 0.0
var sword_age: float = 0.0

func configure_art_material() -> void:
	var cutout := ShaderMaterial.new()
	cutout.shader = preload("res://scripts/bread_motion.gdshader") if identity == 2 else preload("res://scripts/sprite_cutout.gdshader")
	material = cutout

func _ready() -> void:
	configure_art_material()
	enzo_visual = preload("res://scripts/enzo_power_visual.gd").new()
	enzo_visual.fighter = self
	enzo_visual.z_index = -1
	add_child(enzo_visual)
	if identity == 4 or ATLAS_ART.has(identity):
		BarrelAnimation.frame_data(identity,2)
		return
	if identity == 3:
		EnzoArt.Reactions.prewarm()
		EnzoPowerArt.prewarm()
		return
	BarrelAnimation.frame_data(identity,2)
	RivalMotion.prewarm(identity)
	if identity == 2:
		for sheet in BreadArt.TEXTURES: BreadArt.frame_data(sheet,0)
		return
	# Preparar antes da partida evita uma pausa no primeiro impacto.
	FallAnimation.frame_data(identity,0)
	CrouchAnimation.frame_data(identity,0)
	HurtAnimation.frame_data(identity,0)
	JumpAnimation.frame_data(identity,0)
	IdleAnimation.frame_data(identity,0)
	BlockAnimation.frame_data(identity,0)
	DizzyAnimation.frame_data(identity,0)
	if identity == 0:
		SpecialAnimation.frame_data("gun",0)
		for kind in ["punch","kick","walk"]: DegMotion.frame_data(kind,0)
		DegAirMotion.prewarm()
	else:
		SwordAnimation.frame_data("summon",0)
		SwordAnimation.frame_data("combat",0)

func reset_at(at: Vector2) -> void:
	sleep_age = -1.0
	clear_hold()
	victory_pose_age = -1.0
	clear_attack_buffer()
	walk_start_age = 999.0
	walk_stop_age = 999.0
	walk_visual_lean = 0.0
	stop_barrel_pose()
	position = at
	velocity = Vector2.ZERO
	health = MAX_HEALTH
	skill_charge = 0.0
	attack = ""
	attack_time = 0.0
	cooldown = 0.0
	stun = 0.0
	guard = false
	crouch = false
	knocked_out = false
	flash = 0.0
	move = {}
	down_time = 0.0
	juggle_count = 0
	running = false
	last_move_name = ""
	walk_phase = 0.0
	walk_frame = 0
	falling = false
	fall_age = 0.0
	ground_age = 0.0
	fall_facing = facing
	crouch_time = 0.0
	hurt_age = 0.0
	hurt_duration = 0.0
	hurt_kind = 0
	hurt_facing = facing
	jumping = false
	jump_age = 0.0
	jump_kind = 0
	jump_facing = facing
	landing_time = 0.0
	idle_age = 0.0
	guard_age = 0.0
	block_age = 10.0
	block_low = false
	block_facing = facing
	consecutive_blocks = 0
	block_held = false
	dizzy_time = 0.0
	dizzy_age = 0.0
	dizzy_facing = facing
	cancel_special()
	stop_sword()
	enzo_form.stop()
	if is_instance_valid(enzo_visual): enzo_visual.queue_redraw()
	queue_redraw()

func grounded() -> bool:
	return position.y >= FLOOR_Y - 0.5

func start_barrel_pose(kind: String) -> void:
	clear_attack_buffer()
	barrel_pose = kind
	barrel_pose_age = 0.0
	barrel_facing = facing
	guard = false
	crouch = false
	crouch_time = 0.0
	queue_redraw()

func stop_barrel_pose() -> void:
	barrel_pose = ""
	barrel_pose_age = 0.0
	queue_redraw()

func gain_skill_from_damage(damage: float) -> void:
	if identity in [5,6,7] or (identity == 3 and enzo_form.active):
		return
	skill_charge = clampf(skill_charge+maxf(0.0,damage)*MAX_SKILL_CHARGE/DAMAGE_FOR_FULL_SKILL,0.0,MAX_SKILL_CHARGE)

func skill_ready() -> bool:
	return skill_charge >= MAX_SKILL_CHARGE

func toggle_sword() -> bool:
	if not barrel_pose.is_empty():
		return false
	if identity != 1:
		return false
	if sword_active:
		stop_sword()
		return true
	if skill_charge <= 0.0 or not grounded() or knocked_out or dizzy_time > 0.0 or down_time > 0.0 or stun > 0.0 or attack_time > 0.0 or cooldown > 0.0 or guard:
		return false
	sword_active = true
	sword_summon_time = SwordAnimation.SUMMON_TIME
	sword_age = 0.0
	velocity.x = 0.0
	crouch = false
	crouch_time = 0.0
	guard = false
	walking = false
	landing_time = 0.0
	last_move_name = "Espada de energia"
	queue_redraw()
	return true

func stop_sword() -> void:
	sword_active = false
	sword_summon_time = 0.0
	sword_age = 0.0
	queue_redraw()

func begin_attack(kind: String) -> bool:
	if sleep_age >= 0: return false
	if enzo_form.busy(): return false
	if not barrel_pose.is_empty():
		return false
	if sword_summon_time > 0.0 or not special_kind.is_empty() or knocked_out or dizzy_time > 0.0 or down_time > 0.0 or stun > 0.0 or attack_time > 0.0 or cooldown > 0.0 or guard:
		return false
	var definition: Dictionary = Moves.get_move(kind,identity)
	if definition.is_empty():
		return false
	if int(definition["group"]) == 1 and grounded():
		return false
	if int(definition["group"]) != 1 and not grounded():
		return false
	move = definition
	clear_attack_buffer()
	attack = kind
	attack_facing = facing
	last_move_name = move["name"]
	attack_duration = move["startup"] + move["active"] + move["recovery"]
	attack_time = attack_duration
	attack_connected = false
	cooldown = attack_duration + float(move.get("cooldown_extra",0.06))
	guard = false
	crouch = move["pose"] in ["low_punch", "sweep", "slide"]
	crouch_time = CrouchAnimation.DURATION if crouch else 0.0
	return true

func clear_attack_buffer() -> void:
	pending_attack = ""
	pending_attack_time = 0.0

func request_attack(kind: String) -> bool:
	if begin_attack(kind):
		return true
	if not attack_matches_surface(kind) or not barrel_pose.is_empty() or not special_kind.is_empty() or guard or crouch or stun > 0 or down_time > 0 or dizzy_time > 0 or knocked_out:
		return false
	var remaining := maxf(attack_time,cooldown)
	if remaining <= 0 or remaining > INPUT_BUFFER or Moves.get_move(kind,identity).is_empty():
		return false
	pending_attack = kind
	pending_attack_time = INPUT_BUFFER+1.0/60.0
	return true

func attack_matches_surface(kind: String) -> bool:
	var definition: Dictionary = Moves.get_move(kind,identity)
	return not definition.is_empty() and (int(definition["group"]) == 1) == (not grounded())

func advance_attack_buffer(dt: float) -> void:
	if pending_attack.is_empty():
		return
	pending_attack_time = maxf(0,pending_attack_time-dt)
	if pending_attack_time <= 0 or not attack_matches_surface(pending_attack) or guard or crouch or stun > 0 or down_time > 0 or dizzy_time > 0 or knocked_out or not barrel_pose.is_empty() or not special_kind.is_empty():
		clear_attack_buffer()
		return
	if attack_time <= 0 and cooldown <= 0:
		var requested := pending_attack
		clear_attack_buffer()
		begin_attack(requested)

func clear_hold() -> void:
	hold_age = 0
	held_punch = ""

func interrupt_for_agent() -> void:
	cancel_special()
	clear_hold()
	clear_attack_buffer()
	stop_barrel_pose()
	enzo_form.interrupt()
	guard = false
	crouch = false
	crouch_time = 0
	walking = false
	dizzy_time = 0
	attack_time = 0
	block_age = 10
	velocity.x = 0

func fall_asleep() -> void:
	interrupt_for_agent()
	sleep_age = 0
	stun = 0
	hurt_duration = 0
	queue_redraw()

func begin_special(kind: String, direction: float = 0.0) -> bool:
	if sleep_age >= 0: return false
	if not barrel_pose.is_empty():
		return false
	var cost: float = AgentSkills.COST.get(kind,SPECIAL_COST)
	if not ((identity == 0 and kind in ["gun","bomb"]) or (identity == 1 and kind == "wall") or (identity == 2 and kind == "bread") or (identity == 4 and AgentSkills.COST.has(kind))) or skill_charge < cost:
		return false
	if not special_kind.is_empty() or knocked_out or dizzy_time > 0.0 or down_time > 0.0 or stun > 0.0 or attack_time > 0.0 or cooldown > 0.0 or guard:
		return false
	if not grounded():
		return false
	skill_charge -= cost
	clear_hold()
	clear_attack_buffer()
	special_kind = kind
	special_age = 0.0
	special_direction = signf(direction) if absf(direction) > 0.1 else facing
	special_facing = special_direction
	special_shots = 0
	special_flash = 0.0
	attack_time = 0.0
	guard = false
	guard_age = 0.0
	block_age = 10.0
	consecutive_blocks = 0
	crouch = false
	crouch_time = 0.0
	landing_time = 0.0
	jumping = false
	last_move_name = "Bomba de ponto" if kind == "bomb" else ("Pancada de Forno" if kind == "bread" else "Andar atirando")
	if kind == "wall": last_move_name = "Muro de blocos"
	if kind == "hook": last_move_name = "Gancho 101"
	if kind == "sleep": last_move_name = "Granada de sono"
	queue_redraw()
	return true

func cancel_special() -> void:
	special_kind = ""
	special_age = 0.0
	special_shots = 0
	special_flash = 0.0

func advance(dt: float, axis: float, jump: bool, blocking: bool, ducking: bool) -> void:
	if sleep_age >= 0:
		sleep_age += dt
		if sleep_age >= SLEEP_DURATION - 0.000001:
			sleep_age = -1.0
		axis = 0
		jump = false
		blocking = false
		ducking = false
	enzo_form.advance(self,dt)
	if is_instance_valid(enzo_visual): enzo_visual.queue_redraw()
	var had_walk_pose := is_walk_animating()
	if jump or blocking or ducking:
		clear_attack_buffer()
	if not barrel_pose.is_empty():
		barrel_pose_age += dt
		if stun > 0.0 or down_time > 0.0 or knocked_out or dizzy_time > 0.0:
			stop_barrel_pose()
		elif barrel_pose == "pickup" and barrel_pose_age >= BARREL_PICKUP_DURATION:
			start_barrel_pose("carry")
		elif barrel_pose == "throw" and barrel_pose_age >= BARREL_THROW_DURATION:
			stop_barrel_pose()
		if not barrel_pose.is_empty():
			jump = false
			blocking = false
			ducking = false
			running = false
			if barrel_pose != "carry":
				axis = 0.0
	var previous_x := position.x
	block_held = blocking
	if not blocking:
		consecutive_blocks = 0
	if dizzy_time > 0.0:
		dizzy_age += dt
		dizzy_time = maxf(0.0,dizzy_time-dt)
		if dizzy_time < 0.000001:
			dizzy_time = 0.0
	clock += dt
	if identity == 2 and material is ShaderMaterial:
		material.set_shader_parameter("motion_clock",clock)
	if sword_active:
		sword_age += dt
		sword_summon_time = maxf(0.0,sword_summon_time-dt)
		if sword_summon_time < 0.000001:
			sword_summon_time = 0.0
		skill_charge = maxf(0.0,skill_charge-SWORD_DRAIN_PER_SECOND*dt)
		if skill_charge < 0.000001:
			skill_charge = 0.0
			stop_sword()
	special_flash = maxf(0.0,special_flash-dt)
	if not special_kind.is_empty():
		special_age += dt
		if (special_kind == "hook" and special_age >= 1.85 and special_shots == 2) or (special_kind == "sleep" and special_age >= 0.8 and special_shots == 1):
			cancel_special()
		if special_kind == "wall" and special_age >= 0.85 and special_shots >= 1:
			cancel_special()
		if (special_kind == "bomb" and special_age >= 0.80 and special_shots >= 1) or (special_kind == "bread" and special_age >= 0.85) or (special_kind == "gun" and special_age >= 1.05 and special_shots >= 3):
			cancel_special()
	hurt_age += dt
	block_age += dt
	landing_time = maxf(0.0,landing_time-dt)
	if jumping:
		jump_age += dt
	stun = maxf(0.0, stun - dt)
	flash = maxf(0.0, flash - dt)
	cooldown = maxf(0.0, cooldown - dt)
	attack_time = maxf(0.0, attack_time - dt)
	if grounded():
		down_time = maxf(0.0, down_time - dt)
	var free := sword_summon_time <= 0.0 and not enzo_form.busy() and stun <= 0.0 and down_time <= 0.0 and dizzy_time <= 0.0 and not knocked_out
	var block_stun := block_age < 4.0/24.0 and dizzy_time <= 0.0 and not knocked_out and not falling and down_time <= 0.0
	guard = blocking and grounded() and special_kind.is_empty() and attack_time <= 0.0 and (free or block_stun)
	guard_age = guard_age+dt if guard else 0.0
	if attack_time <= 0.0 and special_kind.is_empty():
		crouch = (ducking and grounded() and free) or (guard and block_stun and block_low)
		if not grounded() or falling or knocked_out or dizzy_time > 0.0 or sword_summon_time > 0.0:
			crouch_time = 0.0
		elif absf(axis) > 0.1 and not ducking and free:
			# Movimento cancela a subida para manter o controle responsivo.
			crouch_time = 0.0
		else:
			crouch_time = move_toward(crouch_time,CrouchAnimation.DURATION if ducking else 0.0,dt)
	walking = absf(axis) > 0.1 and not guard and not crouch and free and attack_time <= 0.0 and special_kind.is_empty()
	if not free:
		# Conservar o impulso é essencial: o antigo movimento zerava o arremesso.
		velocity.x = move_toward(velocity.x, 0.0, dt * (410.0 if grounded() else 120.0))
	elif special_kind == "gun":
		velocity.x = 175.0*(axis if absf(axis) > 0.1 else special_direction)
	elif attack_time > 0.0 and not move.is_empty():
		var elapsed := attack_duration - attack_time
		if int(move["group"]) == 1 and not grounded():
			# Golpes no ar conservam o impulso do salto em vez de frear instantaneamente.
			var air_target := axis*speed if absf(axis) > 0.1 else velocity.x
			if float(move["dash"]) != 0.0 and elapsed < float(move["startup"])+float(move["active"]):
				air_target = attack_facing*float(move["dash"])
			velocity.x = move_toward(velocity.x,air_target,dt*900.0)
		else:
			velocity.x = attack_facing * float(move["dash"]) if elapsed < float(move["startup"]) + float(move["active"]) else move_toward(velocity.x,0.0,dt*1200.0)
	elif jumping and not grounded():
		velocity.x = move_toward(velocity.x,axis*speed,dt*900.0) if absf(axis) > 0.1 else move_toward(velocity.x,0.0,dt*80.0)
	else:
		velocity.x = axis * speed * (1.8 if running else 1.0) if walking else 0.0
	if jump and grounded() and free and special_kind.is_empty() and attack_time <= 0.0 and not guard and not crouch:
		velocity.y = -690.0
		jumping = true
		jump_age = 0.0
		jump_kind = 0 if absf(axis) <= 0.1 else (1 if axis*facing > 0.0 else 2)
		jump_facing = facing
		landing_time = 0.0
		if jump_kind == 2:
			velocity.x = -jump_facing*320.0
	velocity.y += GRAVITY * dt
	position += velocity * dt
	if position.x < arena_left or position.x > arena_right:
		position.x = clampf(position.x, arena_left, arena_right)
		velocity.x = 0.0
	if position.y >= FLOOR_Y:
		position.y = FLOOR_Y
		velocity.y = 0.0
		juggle_count = 0
		if jumping:
			jumping = false
			landing_time = JumpAnimation.LANDING_TIME if free and not falling else 0.0
		if attack_time > 0.0 and int(move.get("group",-1)) == 1:
			# Ao tocar o chão, o golpe aéreo termina sem deixar colisão invisível.
			attack_time = 0.0
			cooldown = minf(cooldown,0.08)
			clear_attack_buffer()
	else:
		crouch_time = 0.0
	if falling:
		fall_age += dt
		if grounded():
			ground_age += dt
		else:
			ground_age = 0.0
		if down_time <= 0.0 and grounded() and not knocked_out:
			falling = false
			ground_age = 0.0
	if is_walk_animating():
		var direction := 1.0 if velocity.x*facing >= 0.0 else -1.0
		var stride_length := 240.0 if running else 180.0
		walk_phase = fposmod(walk_phase + absf(position.x-previous_x)/stride_length*direction,1.0)
		walk_frame = mini(7,floori(walk_phase*8.0))
	else:
		walk_phase = 0.0
		walk_frame = 0
	if is_idle_animating():
		idle_age += dt
	else:
		idle_age = 0.0
	walk_start_age += dt
	walk_stop_age += dt
	var has_walk_pose := is_walk_animating()
	if has_walk_pose and not had_walk_pose:
		walk_start_age = 0.0
		walk_stop_age = 999.0
	elif had_walk_pose and not has_walk_pose and free and grounded() and attack_time <= 0 and special_kind.is_empty() and barrel_pose.is_empty() and not guard and not crouch:
		walk_stop_age = 0.0
	if not free or attack_time > 0 or not barrel_pose.is_empty():
		walk_stop_age = 999.0
	var target_lean := clampf(velocity.x/speed,-1,1)*0.028 if has_walk_pose else 0.0
	walk_visual_lean = move_toward(walk_visual_lean,target_lean,dt*0.35)
	advance_attack_buffer(dt)
	queue_redraw()

func is_idle_animating() -> bool:
	return illustrated_pose() == "idle" and grounded() and attack_time <= 0.0 and stun <= 0.0 and down_time <= 0.0 and not guard and not knocked_out

func idle_frame() -> int:
	return IdleAnimation.frame_index(idle_age)

func block_frame() -> int:
	return BlockAnimation.frame_index(guard_age,block_low if block_age < 4.0/24.0 else crouch,block_age)

func is_walk_animating() -> bool:
	return walking and grounded() and absf(velocity.x) > 0.01 and attack_time <= 0.0 and stun <= 0.0 and down_time <= 0.0 and crouch_time <= 0.0 and not guard and not crouch and not knocked_out

func crouch_frame() -> int:
	return CrouchAnimation.frame_index(crouch_time)

func jump_frame() -> int:
	return JumpAnimation.frame_index(jump_age,jump_kind,grounded() and landing_time > 0.0)

func active_hit() -> bool:
	var elapsed := attack_duration - attack_time
	return not move.is_empty() and attack_time > 0.0 and elapsed >= float(move["startup"]) and elapsed < float(move["startup"]) + float(move["active"]) and not attack_connected

# Meia largura da guarda em coordenadas da arena, sem capa e cauda.
const BODY_RADII := [105.0,94.0,134.0,190.0,101.0,92.0,95.0,113.0]

func body_radius() -> float:
	return BODY_RADII[identity]

func melee_target() -> Rect2:
	# Contato corpo a corpo usa o volume da guarda sem ampliar o alvo de projéteis.
	var target := hurt_rect()
	target.position.x = position.x - body_radius()
	target.size.x = body_radius() * 2.0
	return target

func hit_rect() -> Rect2:
	if move.is_empty():
		return Rect2()
	# O alcance do catálogo foi desenhado para uma guarda de cerca de 95 px.
	var reach: float = move["reach"] + body_radius() - 95.0
	var left: float = position.x + 20.0 if attack_facing > 0.0 else position.x - reach
	return Rect2(Vector2(left, position.y + float(move["height"])), Vector2(reach - 20.0, 145.0 if move["pose"] == "uppercut" else 80.0))

func hurt_rect() -> Rect2:
	var height := lerpf(265.0,190.0,clampf(crouch_time/CrouchAnimation.DURATION,0.0,1.0))
	return Rect2(position+Vector2(-40.0,-height),Vector2(80.0,height))

func receive_hit(damage: float, direction: float, blocked: bool, force: float = 420.0, lift: float = 0.0, knockdown: bool = false, hit_kind: String = "high") -> void:
	clear_hold()
	clear_attack_buffer()
	stop_barrel_pose()
	if dizzy_time > 0.0:
		# O golpe encerra a tontura e recebe a reação normal, com dano completo.
		blocked = false
		dizzy_time = 0.0
		dizzy_age = 0.0
	var previous_health := health
	health = maxf(0.0, health - (damage * 0.12 if blocked else damage))
	if health < previous_health:
		sleep_age = -1.0
	stun = 0.16 if blocked else clampf(force / 1800.0, 0.28, 0.80)
	flash = 0.12
	velocity.x = direction * (140.0 if blocked else force)
	if blocked:
		consecutive_blocks = consecutive_blocks+1 if block_held else 0
		block_age = 0.0
		block_low = crouch or crouch_time > 0.25
		block_facing = facing
		guard_age = maxf(guard_age,2.0/24.0)
	if not blocked:
		enzo_form.interrupt()
		if sword_summon_time > 0.0:
			stop_sword()
		cancel_special()
		consecutive_blocks = 0
		block_age = 10.0
		guard_age = 0.0
		jumping = false
		landing_time = 0.0
		hurt_age = 0.0
		hurt_duration = stun
		hurt_kind = 2 if hit_kind == "low" or crouch_time > 0.25 else (0 if hit_kind in ["high","overhead"] else 1)
		hurt_facing = facing
		guard = false
		walking = false
		attack_time = 0.0
		cooldown = 0.0
		if not grounded():
			juggle_count += 1
		if lift != 0.0:
			velocity.y = lift if juggle_count < 3 else maxf(lift, 250.0)
			if lift < 0.0:
				position.y = minf(position.y, FLOOR_Y - 1.0)
		if knockdown:
			down_time = 0.65
		crouch = false
		crouch_time = 0.0
	knocked_out = health <= 0.0
	if knocked_out:
		enzo_form.stop()
		if is_instance_valid(enzo_visual): enzo_visual.queue_redraw()
	if (knockdown and not blocked) or knocked_out:
		if knocked_out:
			stop_sword()
		falling = true
		fall_age = 0.0
		ground_age = 0.0
		fall_facing = facing
		guard = false
		walking = false
		attack_time = 0.0
		if knocked_out:
			down_time = maxf(down_time,0.65)
			if grounded() and velocity.y >= 0.0:
				velocity.y = -220.0
				position.y = FLOOR_Y-1.0
	if blocked and consecutive_blocks >= BLOCKS_TO_DIZZY and not knocked_out:
		start_dizzy()
	queue_redraw()

func start_dizzy() -> void:
	cancel_special()
	dizzy_time = DIZZY_DURATION
	dizzy_age = 0.0
	dizzy_facing = facing
	consecutive_blocks = 0
	guard = false
	guard_age = 0.0
	block_age = 10.0
	stun = 0.0
	hurt_duration = 0.0
	attack_time = 0.0
	cooldown = 0.0
	crouch = false
	crouch_time = 0.0
	walking = false
	jumping = false
	landing_time = 0.0
	velocity.x = 0.0

func is_hurt_animating() -> bool:
	return hurt_age < hurt_duration and (not falling or hurt_age < 4.0/24.0)

func hurt_frame() -> int:
	return HurtAnimation.frame_index(hurt_age,hurt_kind)

func fall_frame() -> int:
	if not grounded():
		return 0 if fall_age < 0.10 else 1
	if fall_age < 0.08:
		return 0
	if ground_age < 0.12:
		return 2
	if knocked_out:
		return 3 if ground_age < 0.28 else 4
	if down_time > 0.36:
		return 3
	if down_time > 0.24:
		return 5
	if down_time > 0.12:
		return 6
	return 7

func can_receive_move(definition: Dictionary) -> bool:
	if knocked_out or (down_time > 0.0 and grounded()) or juggle_count >= 3:
		return false
	if definition.get("type") == "air_grab":
		return not grounded()
	if definition.get("type") == "grab":
		return grounded()
	return true

func blocks_move(definition: Dictionary) -> bool:
	if dizzy_time > 0.0 or not guard or definition.get("type") in ["grab", "air_grab"]:
		return false
	return crouch if definition.get("type") == "low" else (not crouch if definition.get("type") == "overhead" else true)

func poly(points: Array, color: Color, outline: bool = true) -> void:
	var vertices := PackedVector2Array()
	for point in points:
		vertices.append(Vector2(point[0], point[1]))
	draw_colored_polygon(vertices, color)
	if outline:
		vertices.append(vertices[0])
		draw_polyline(vertices, INK, 3.5, true)

func limb(a: Vector2, b: Vector2, width: float, color: Color) -> void:
	draw_line(a, b, INK, width + 6.0, true)
	draw_circle(a, width / 2.0 + 3.0, INK)
	draw_circle(b, width / 2.0 + 3.0, INK)
	draw_line(a, b, color, width, true)
	draw_circle(a, width / 2.0, color)
	draw_circle(b, width / 2.0, color)

func oval(center: Vector2, radius: Vector2, color: Color, outline: bool = true) -> void:
	var points := PackedVector2Array()
	for i in range(33):
		var angle := TAU * i / 32.0
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	draw_colored_polygon(points, color)
	if outline:
		draw_polyline(points, INK, 3.0, true)

func xbox(at: Vector2, radius: float) -> void:
	draw_circle(at, radius, Color("f3f4e8"))
	draw_line(at + Vector2(-radius * 0.65, -radius * 0.70), at + Vector2(radius * 0.65, radius * 0.70), Color("4c9f29"), radius * 0.30, true)
	draw_line(at + Vector2(radius * 0.65, -radius * 0.70), at + Vector2(-radius * 0.65, radius * 0.70), Color("4c9f29"), radius * 0.30, true)

func illustrated_pose() -> String:
	if dizzy_time > 0.0 and not knocked_out:
		return "dizzy"
	if is_hurt_animating():
		return "hurt"
	if falling:
		return "fall"
	if not special_kind.is_empty():
		return "special"
	if sword_summon_time > 0.0:
		return "sword_summon"
	if sword_active and not guard and block_age >= 4.0/24.0:
		return "sword"
	if attack_time > 0.0:
		var passed := attack_duration - attack_time
		if not move.is_empty() and passed >= float(move["startup"]) * 0.65 and passed <= float(move["startup"]) + float(move["active"]) + 0.05:
			return move["pose"]
	if not grounded() and not knocked_out:
		return "jump"
	if guard or (block_age < 4.0/24.0 and not knocked_out):
		return "block"
	if jump_kind == 2 and landing_time > 0.0 and attack_time <= 0.0 and not crouch:
		return "jump"
	if landing_time > 0.0 and attack_time <= 0.0 and not walking and not guard and not crouch:
		return "jump"
	if crouch_time > 0.0 and grounded() and attack_time <= 0.0:
		return "crouch"
	if is_walk_animating():
		return "walk"
	if walk_stop_age < 0.12 and attack_time <= 0.0 and grounded():
		return "walk_stop"
	return "idle"

func draw_illustrated() -> void:
	var pose := illustrated_pose()
	if identity == 0 and attack_time > 0.0 and DegAirMotion.supports(move.get("id","")) and not is_hurt_animating() and not falling and dizzy_time <= 0.0:
		DegAirMotion.draw_attack(self,move,attack_duration-attack_time)
		return
	if identity == 0 and pose == "jump" and jump_kind == 2:
		DegAirMotion.draw_back_jump(self,jump_age,velocity.y,grounded(),landing_time)
		return
	if identity == 0 and attack_time > 0.0 and DegMotion.supports(move.get("id","")) and not is_hurt_animating() and not falling and dizzy_time <= 0.0:
		DegMotion.draw_frame(self,"punch" if "punch" in move["id"] else "kick",DegMotion.frame_index(move,attack_duration-attack_time))
		return
	if identity == 0 and pose in ["walk","walk_stop"]:
		DegMotion.draw_frame(self,"walk",DegMotion.walk_index(walk_start_age,walk_stop_age,walk_phase,pose == "walk_stop"))
		return
	if pose in ["sword_summon","sword"]:
		var summoning := pose == "sword_summon"
		var frame := SwordAnimation.summon_frame(sword_summon_time) if summoning else SwordAnimation.combat_frame(self)
		var data: Dictionary = SwordAnimation.frame_data("summon" if summoning else "combat",frame)
		var region: Rect2 = data["region"]
		var factor: float = data["scale"]
		var pivot: Vector2 = data["pivot"]
		draw_texture_rect_region(SwordAnimation.SUMMON if summoning else SwordAnimation.COMBAT,Rect2(-pivot*factor,region.size*factor),region)
		if not summoning and attack_time > 0.0 and active_hit():
			draw_arc(Vector2(70,-210),84.0,-PI*0.65,PI*0.18,22,Color(0.3,0.85,1.0,0.8),3.0,true)
		return
	if pose == "special":
		if special_kind == "wall":
			# Doug recolhe o braço, coloca o bloco e volta à postura de luta.
			var frame := clampi(floori(special_age*10.0),0,7)
			RivalMotion.draw(self,1,{"sheet":"ground","frame":frame})
			if special_age < 0.50:
				var reach := clampf(special_age/0.40,0.0,1.0)
				preload("res://scripts/block_wall.gd").draw_block(self,Vector2(55+reach*135,-250),32,0,1.0)
			return
		var data: Dictionary = SpecialAnimation.frame_data(special_kind,SpecialAnimation.frame_index(special_kind,special_age))
		var region: Rect2 = data["region"]
		var factor: float = data["scale"]
		var pivot: Vector2 = data["pivot"]
		var texture: Texture2D = SpecialAnimation.BOMB if special_kind == "bomb" else SpecialAnimation.GUN
		draw_texture_rect_region(texture,Rect2(-pivot*factor,region.size*factor),region)
		return
	if pose == "dizzy":
		DizzyAnimation.draw_birds(self,dizzy_age,false)
		var data: Dictionary = DizzyAnimation.frame_data(identity,DizzyAnimation.frame_index(dizzy_age))
		var region: Rect2 = data["region"]
		var factor: float = data["scale"]
		var pivot: Vector2 = data["pivot"]
		draw_texture_rect_region(DizzyAnimation.ATLASES[identity],Rect2(-pivot*factor,region.size*factor),region)
		DizzyAnimation.draw_birds(self,dizzy_age,true)
		return
	if pose == "block":
		var data: Dictionary = BlockAnimation.frame_data(identity,block_frame())
		var region: Rect2 = data["region"]
		var factor: float = data["scale"]
		var pivot: Vector2 = data["pivot"]
		draw_texture_rect_region(BlockAnimation.ATLASES[identity],Rect2(-pivot*factor,region.size*factor),region)
		return
	if pose == "idle" and is_idle_animating():
		var data: Dictionary = IdleAnimation.frame_data(identity,idle_frame())
		var region: Rect2 = data["region"]
		var factor: float = data["scale"]
		var pivot: Vector2 = data["pivot"]
		draw_texture_rect_region(IdleAnimation.ATLASES[identity],Rect2(-pivot*factor,region.size*factor),region)
		return
	if pose == "jump":
		var data: Dictionary = JumpAnimation.frame_data(identity,jump_frame())
		var region: Rect2 = data["region"]
		var factor: float = data["scale"]
		var pivot: Vector2 = data["pivot"]
		draw_texture_rect_region(JumpAnimation.ATLASES[identity],Rect2(-pivot*factor,region.size*factor),region)
		return
	if pose == "hurt":
		var data: Dictionary = HurtAnimation.frame_data(identity,hurt_frame())
		var region: Rect2 = data["region"]
		var factor: float = data["scale"]
		var pivot: Vector2 = data["pivot"]
		draw_texture_rect_region(HurtAnimation.ATLASES[identity],Rect2(-pivot*factor,region.size*factor),region)
		return
	if pose == "crouch":
		var data: Dictionary = CrouchAnimation.frame_data(identity,crouch_frame())
		var region: Rect2 = data["region"]
		var pivot: Vector2 = data["pivot"]
		var factor: float = data["scale"]
		draw_texture_rect_region(CrouchAnimation.ATLASES[identity],Rect2(-pivot*factor,region.size*factor),region,Color(1.0,0.78,0.64) if flash > 0.0 else Color.WHITE)
		if guard:
			draw_arc(Vector2(48,-165),60.0,-PI*0.42,PI*0.42,24,Color(0.35,0.65,0.75,0.55),3.0,true)
		return
	if pose == "fall":
		var frame: Dictionary = FallAnimation.frame_data(identity,fall_frame())
		var region: Rect2 = frame["region"]
		var pivot: Vector2 = frame["pivot"]
		var factor: float = frame["scale"]
		var half_width: float = frame["bounds"].size.x*factor*0.5
		var horizontal_offset := (clampf(position.x,arena_left-72.0+half_width,arena_right+72.0-half_width)-position.x)/fall_facing
		draw_texture_rect_region(FallAnimation.ATLASES[identity],Rect2(-pivot*factor+Vector2(horizontal_offset,0.0),region.size*factor),region)
		return
	if pose == "walk":
		var frame: Dictionary = WalkCycle.frame_data(identity,walk_frame)
		var factor: float = frame["scale"]
		var region: Rect2 = frame["region"]
		var pivot: Vector2 = frame["pivot"]
		draw_texture_rect_region(WalkCycle.ATLASES[identity],Rect2(-pivot*factor,region.size*factor),region)
		return
	if ATLAS_POSES.has(pose):
		var index := ATLAS_POSES.find(pose)
		var sheet: Texture2D = ADVANCED_ART[identity][index / 6]
		var cell := sheet.get_size() / Vector2(3,2)
		var pivot: Vector2 = ATLAS_PIVOTS[index] * cell / Vector2(512,512)
		var factor := 0.67 * 512.0 / cell.y
		var region := Rect2(Vector2(index % 3, (index % 6) / 3) * cell, cell)
		var padding := Vector2(24,8)*cell/Vector2(512,512)
		region.position += padding
		region.size -= padding*2.0
		draw_texture_rect_region(sheet, Rect2((padding-pivot) * factor, region.size * factor), region, Color(1.0,0.78,0.64) if flash > 0.0 else Color.WHITE)
		return
	var texture: Texture2D = DOUG_ART[pose] if identity == 1 else DEGUSTADOR_ART[pose]
	var alignment: Vector3 = DOUG_ALIGNMENT[pose] if identity == 1 else ART_ALIGNMENT[pose]
	var origin := Vector2(alignment.x, alignment.y) * alignment.z
	var dimensions := texture.get_size() * alignment.z
	var tint := Color(1.0, 0.78, 0.64, 1.0) if flash > 0.0 and not guard else Color.WHITE
	draw_texture_rect(texture, Rect2(-origin, dimensions), false, tint)
	if guard:
		draw_arc(Vector2(48, -212), 65.0, -PI * 0.42, PI * 0.42, 24, Color(0.35, 0.65, 0.75, 0.55), 3.0, true)

func _draw() -> void:
	var shadow_scale := clampf(1.0 - (FLOOR_Y - position.y) / 650.0, 0.35, 1.0)
	draw_set_transform(Vector2(0, FLOOR_Y - position.y))
	oval(Vector2(0, 6), Vector2(75, 10) * shadow_scale, Color(0.1, 0.15, 0.17, 0.10), false)
	if sleep_age >= 0 and not falling and not is_hurt_animating():
		AgentSkills.draw_sleep(self)
		return
	if identity == 4 and special_kind in ["hook","sleep"]:
		AgentSkills.draw_cast(self)
		return
	if identity == 3:
		if enzo_form.active: EnzoPowerArt.draw(self)
		else: EnzoArt.draw_fighter(self)
		return
	if not barrel_pose.is_empty() and stun <= 0.0 and down_time <= 0.0 and not knocked_out:
		if identity == 2 and material is ShaderMaterial:
			material.set_shader_parameter("motion_amount",0.0)
		var direction := barrel_facing if barrel_pose == "throw" else facing
		draw_set_transform(Vector2.ZERO,0.0,Vector2(direction,1.0))
		BarrelAnimation.draw(self,identity,barrel_pose,barrel_pose_age,walking)
		return
	if ATLAS_ART.has(identity):
		AtlasMotion.draw_fighter(self,ATLAS_ART[identity])
		return
	if identity == 4:
		AgentArt.draw_fighter(self)
		return
	var fluid_state := RivalMotion.animation_for(self)
	if not fluid_state.is_empty():
		if identity == 2 and material is ShaderMaterial:
			material.set_shader_parameter("motion_amount",0.0)
		draw_set_transform(Vector2.ZERO,fluid_state["lean"],Vector2(fluid_state["direction"],1.0))
		RivalMotion.draw(self,identity,fluid_state)
		return
	if identity == 2:
		var direction := facing
		if not special_kind.is_empty(): direction = special_facing
		elif is_hurt_animating(): direction = hurt_facing
		elif falling: direction = fall_facing
		elif dizzy_time > 0.0: direction = dizzy_facing
		draw_set_transform(Vector2.ZERO,0.0,Vector2(direction,1.0))
		var pose_data: Array = BreadArt.pose_for(self)
		if material is ShaderMaterial:
			material.set_shader_parameter("motion_amount",1.0 if pose_data[0] == "idle" else 0.0)
		BreadArt.draw_pose(self,pose_data[0],pose_data[1],clock)
		return
	var bob := 0.0 if is_walk_animating() else sin(clock * 3.5) * 2.0
	var lean := -0.09 if stun > 0.0 else 0.0
	if use_illustrated_art and not special_kind.is_empty() and not is_hurt_animating():
		draw_set_transform(Vector2(-special_facing*2.0 if special_flash > 0.0 else 0.0,0.0),0.0,Vector2(special_facing,1.0))
	elif use_illustrated_art and dizzy_time > 0.0:
		draw_set_transform(Vector2.ZERO,0.0,Vector2(dizzy_facing,1.0))
	elif use_illustrated_art and is_idle_animating():
		draw_set_transform(Vector2.ZERO,0.0,Vector2(facing,1.0))
	elif use_illustrated_art and is_hurt_animating():
		draw_set_transform(Vector2.ZERO,0.0,Vector2(hurt_facing,1.0))
	elif falling and use_illustrated_art:
		draw_set_transform(Vector2.ZERO,0.0,Vector2(fall_facing,1.0))
	elif use_illustrated_art and identity == 0 and attack_time > 0.0 and (DegMotion.supports(move.get("id","")) or DegAirMotion.supports(move.get("id",""))):
		draw_set_transform(Vector2.ZERO,0.0,Vector2(attack_facing,1.0))
	elif use_illustrated_art and identity == 0 and illustrated_pose() in ["walk","walk_stop"]:
		draw_set_transform(Vector2.ZERO,walk_visual_lean,Vector2(facing,1.0))
	elif use_illustrated_art and illustrated_pose() == "block":
		draw_set_transform(Vector2.ZERO,0.0,Vector2(block_facing if block_age < 4.0/24.0 else facing,1.0))
	elif use_illustrated_art and illustrated_pose() in ["sword_summon","sword"]:
		draw_set_transform(Vector2.ZERO,0.0,Vector2(facing,1.0))
	elif use_illustrated_art and illustrated_pose() == "jump":
		# O novo recuo olha para o adversário; não precisa inverter a arte.
		draw_set_transform(Vector2.ZERO,0.0,Vector2(jump_facing,1.0))
	elif use_illustrated_art and illustrated_pose() == "crouch":
		draw_set_transform(Vector2.ZERO,0.0,Vector2(facing,1.0))
	elif knocked_out or down_time > 0.0:
		draw_set_transform(Vector2(0, -30), -facing * (1.35 if grounded() else 0.45), Vector2(facing, 0.86))
	else:
		var atlas_low: bool = attack_time > 0.0 and move.get("pose", "") in ["low_punch", "sweep", "slide"]
		var turn_scale := 1.0
		if attack_time > 0.0 and move.get("id", "") == "spin_punch":
			turn_scale = 0.55 + 0.45 * absf(cos((attack_duration-attack_time)/attack_duration*TAU))
		draw_set_transform(Vector2(0, bob), lean, Vector2(facing*turn_scale, 0.72 if crouch and not atlas_low else 1.0))
	if attack_time > 0.0 and move.get("id", "") in ["spin_punch","spin_kick","air_spin_kick","kick_heavy"]:
		draw_arc(Vector2(20,-190),115,-PI*0.8,PI*0.45,32,Color(0.65,0.74,0.52,0.55),3.0,true)
	if use_illustrated_art:
		draw_illustrated()
		if sword_active and illustrated_pose() not in ["sword_summon","sword"]:
			SwordAnimation.draw_reaction_blade(self,illustrated_pose(),crouch)
		return
	var is_doug := identity == 1
	var cloth := Color("282d32") if is_doug else Color("85817f")
	var light := Color("e0e3df") if is_doug else Color("30384c")
	var accent := Color("58a52d") if is_doug else Color("b48233")
	var skin := Color("d89a61") if is_doug else Color("e8ad70")
	var stride := sin(clock * 12.0) * 20.0 if walking else 0.0
	var extension := 0.0
	if attack_time > 0.0:
		extension = sin(clampf((attack_duration - attack_time) / attack_duration, 0.0, 1.0) * PI)
	var kick := extension if attack == "kick" and attack_time > 0.0 else 0.0
	var punch := extension if attack == "punch" and attack_time > 0.0 else 0.0
	if not is_doug:
		poly([[-34,-216],[-70,-170],[-100 + sin(clock * 4.0) * 6.0,-20],[-68,-40],[-58,-13],[-35,-37],[-8,-21],[19,-43],[47,-24],[26,-209]], Color("293149"))
		poly([[-40,-198],[-71,-47],[-51,-65],[-32,-46],[-13,-189]], Color("3b4562"), false)
	# Perna traseira e dianteira, com joelhos articulados.
	limb(Vector2(-19,-104), Vector2(-27-stride,-57), 29, cloth.darkened(0.18))
	limb(Vector2(-27-stride,-57), Vector2(-33-stride,-15), 25, cloth.darkened(0.18))
	oval(Vector2(-23-stride,-12), Vector2(30,14), light.darkened(0.15))
	var knee := Vector2(25 + stride + kick * 66,-59 - kick * 62)
	var foot := Vector2(38 + stride + kick * 132,-15 - kick * 113)
	limb(Vector2(19,-104), knee, 32, cloth)
	limb(knee, foot, 27, light if is_doug else cloth)
	if is_doug:
		oval(knee, Vector2(18,18), light)
		xbox(knee, 11)
	else:
		poly([[13+stride,-82],[29+stride,-80],[27+stride,-59],[11+stride,-62]], Color("bea783"))
	oval(foot + Vector2(9,0), Vector2(32,14), light)
	draw_line(foot + Vector2(-19,7), foot + Vector2(37,7), INK, 3, true)
	# Braço distante.
	limb(Vector2(-33,-192), Vector2(-55,-151), 26, cloth.darkened(0.12))
	limb(Vector2(-55,-151), Vector2(-18,-169), 24, light)
	oval(Vector2(-16,-173), Vector2(18,19), Color("252c3a"))
	# Tronco e construção do traje.
	poly([[-34,-211],[19,-216],[43,-185],[35,-118],[24,-103],[-33,-104],[-47,-156]], cloth)
	if is_doug:
		poly([[-35,-212],[-17,-211],[-24,-142],[-34,-103],[-52,-95],[-40,-166]], accent)
		poly([[13,-216],[33,-206],[44,-175],[35,-112],[45,-96],[24,-103],[10,-150]], accent)
		poly([[-31,-224],[-14,-218],[-12,-198],[-30,-203]], accent)
		poly([[10,-224],[28,-219],[27,-198],[11,-198]], accent)
		xbox(Vector2(1,-178), 19)
		draw_line(Vector2(-29,-204),Vector2(-27,-142),Color("7d8588"),7,true)
		draw_line(Vector2(27,-205),Vector2(26,-145),Color("7d8588"),7,true)
	else:
		poly([[-29,-185],[-20,-181],[-11,-183],[-7,-195],[-2,-189],[3,-195],[7,-183],[19,-182],[29,-190],[27,-171],[15,-164],[4,-168],[-4,-157],[-14,-167],[-30,-164],[-37,-169]], Color("171b24"), false)
		poly([[-33,-144],[-12,-141],[-16,-122],[-38,-126]], Color("baa17d"))
		for i in range(4):
			draw_line(Vector2(-37+i*7,-144),Vector2(-35+i*7,-137),INK,1.8,true)
	poly([[-39,-119],[35,-122],[35,-103],[-37,-102]], Color("262933") if is_doug else accent)
	for x in [-28, 23]:
		poly([[x-8,-121],[x+8,-121],[x+8,-101],[x-8,-101]], Color("a9b0ae") if is_doug else Color("d6a64d"))
	poly([[-10,-121],[12,-121],[12,-101],[-10,-101]], accent)
	if is_doug:
		xbox(Vector2(1,-111), 8)
	# Cou, tête et accessoires caractéristiques.
	limb(Vector2(-3,-214), Vector2(-3,-233), 28, skin)
	if not is_doug:
		oval(Vector2(-3,-219),Vector2(42,14),Color("303a54"))
	oval(Vector2(-2,-253),Vector2(35,43),skin)
	oval(Vector2(-32,-254),Vector2(9,13),skin)
	poly([[19,-254],[40,-245],[35,-237],[18,-239]],skin)
	if is_doug:
		poly([[-34,-243],[-43,-269],[-37,-286],[-25,-294],[-10,-291],[4,-302],[17,-292],[33,-287],[38,-272],[31,-261],[12,-276],[4,-271],[-10,-284],[-15,-266],[-28,-260]], Color("262727"))
		draw_polyline(PackedVector2Array([Vector2(-34,-276),Vector2(-21,-287),Vector2(-4,-284),Vector2(10,-291),Vector2(27,-277)]),Color("4c4840"),3,true)
		for i in range(8):
			draw_line(Vector2(-15+i*5,-225+absf(i-4)*0.7),Vector2(-14+i*5,-223+absf(i-4)*0.7),Color("65503a"),1.3,true)
	else:
		poly([[-34,-250],[-21,-237],[-8,-240],[2,-232],[16,-238],[30,-235],[28,-215],[15,-206],[-6,-210],[-26,-221]],Color("4c2d19"))
		poly([[-38,-274],[-39,-309],[-24,-323],[-10,-298],[16,-308],[26,-324],[37,-309],[39,-281]],Color("6a782d"))
		poly([[-37,-303],[-29,-316],[-17,-300]],Color("c88e5d"))
		poly([[19,-302],[26,-316],[33,-305]],Color("c88e5d"))
		poly([[-38,-283],[-35,-303],[-18,-311],[11,-310],[30,-300],[39,-281],[47,-272],[-44,-270]],Color("71833a"))
		poly([[-35,-296],[31,-299],[35,-284],[-36,-281]],Color("8e3028"))
		oval(Vector2(-15,-292),Vector2(15,11),Color("9d3528"))
		oval(Vector2(17,-293),Vector2(14,11),Color("9d3528"))
		oval(Vector2(-15,-292),Vector2(10,7),Color("77828d"))
		oval(Vector2(17,-293),Vector2(9,7),Color("77828d"))
		poly([[-15,-309],[-20,-327],[-8,-322],[-11,-339],[7,-332],[18,-320],[14,-310]],Color("8ba63a"))
	# Yeux naturels, sourcils, lunettes du Degustador.
	for x in [-9, 16]:
		oval(Vector2(x,-254),Vector2(9,7),Color("fff5df"))
		draw_circle(Vector2(x+3,-254),3.4,Color("332a22"))
		draw_line(Vector2(x-9,-264),Vector2(x+8,-260),INK,4,true)
		if not is_doug:
			draw_rect(Rect2(x-12,-264,25,21),INK,false,3.0)
	if not is_doug:
		draw_line(Vector2(3,-255),Vector2(5,-255),INK,3,true)
	draw_line(Vector2(5,-230),Vector2(23,-231),INK,2.5,true)
	# Braço dianteiro: guarda, soco e recuperação animados.
	var elbow := Vector2(57 + punch * 28,-169 - punch * 6)
	var hand := Vector2(49 + punch * 110,-210 + punch * 24)
	if guard:
		elbow = Vector2(51,-193)
		hand = Vector2(38,-247)
	limb(Vector2(31,-198),elbow,28,cloth)
	if is_doug:
		oval(Vector2(33,-200),Vector2(22,22),accent)
		xbox(Vector2(34,-202),13)
	limb(elbow,hand,25,light)
	oval(hand,Vector2(18,21),Color("252d3b"))
	draw_line(hand+Vector2(4,-10),hand+Vector2(5,8),Color("505869"),2,true)
	if flash > 0.0:
		draw_arc(Vector2(0,-158),90,-PI*0.75,PI*0.6,24,Color("b9d8c1") if guard else Color("e2a459"),5,true)
