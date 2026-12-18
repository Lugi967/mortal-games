@tool
extends Node2D

const CAST = preload("res://assets/fighters/agente-101/special.png")
const SLEEP = preload("res://assets/fighters/agente-101/sleep.png")
const COST := {"hook":35.0,"sleep":100.0}
const HOLD := 0.7
const CATCH := 0.57
const PULL_END := 1.19
const IMPACT := 1.44
const RELEASE := 0.4
const FLIGHT := 0.66
const PURPLE := Color("c08aff")
var orbs: Array[Dictionary] = []
var ropes: Array[Dictionary] = []

func reset() -> void:
	orbs.clear()
	ropes.clear()
	queue_redraw()

func update(arena: Node2D,dt: float) -> void:
	ropes.clear()
	for i in range(orbs.size()-1,-1,-1):
		var orb := orbs[i]
		var previous: Vector2 = orb.at
		orb.age += dt
		var t := clampf(orb.age/FLIGHT,0,1)
		orb.at = orb.start.lerp(orb.end,t) - Vector2(0,610*t*(1-t))
		if not orb.burst:
			if arena.special_projectiles.block_walls.blocks_segment(orb.owner,previous,orb.at):
				orbs.remove_at(i)
				continue
			if t >= 1:
				orb.burst = true
				var target: Node2D = orb.target
				if target.position.distance_to(orb.at) < 195 and not target.knocked_out:
					target.fall_asleep()
		if orb.age >= FLIGHT+0.85: orbs.remove_at(i)
	for owner in [arena.p1,arena.p2]:
		var target: Node2D = arena.p2 if owner == arena.p1 else arena.p1
		if owner.special_kind == "sleep" and owner.special_shots == 0 and owner.special_age >= RELEASE:
			owner.special_shots = 1
			var start: Vector2 = owner.position + Vector2(owner.special_facing*106,-300)
			var end := Vector2(target.position.x,owner.FLOOR_Y-40)
			orbs.append({"start":start,"end":end,"at":start,"age":0.0,"owner":owner,"target":target,"burst":false})
		elif owner.special_kind == "hook":
			update_hook(arena,owner,target)
	queue_redraw()

func update_hook(arena: Node2D,owner: Node2D,target: Node2D) -> void:
	var age: float = owner.special_age
	var side: float = owner.special_facing
	var hand := owner.position + Vector2((150 if age < 0.65 else 86)*side,-170)
	var chest := target.position - Vector2(side*target.body_radius()*0.45,165)
	if age >= CATCH and owner.special_shots == 0:
		if not target.grounded() or target.falling or target.knocked_out or (target.position.x-owner.position.x)*side <= 0 or arena.special_projectiles.block_walls.blocks_segment(owner,hand,chest):
			owner.cancel_special()
			return
		owner.special_shots = 1
		owner.pull_start = target.position.x
		target.interrupt_for_agent()
		target.stun = IMPACT-CATCH+0.08
	if owner.special_shots == 1:
		var dest: float = owner.position.x+side*(owner.body_radius()+target.body_radius())
		target.position.x = lerpf(owner.pull_start,dest,smoothstep(CATCH,PULL_END,age))
		target.velocity.x = 0
		chest.x = target.position.x-side*target.body_radius()*0.45
		if age >= IMPACT:
			owner.special_shots = 2
			arena.resolve_hit(owner,target,{"id":"hook_punch","name":"Gancho 101","special":true,"damage":18.0,"push":1050.0,"lift":-300.0,"down":true,"type":"high","direction":side,"impact_at":chest-Vector2(0,48)})
	if age >= 0.24 and age < PULL_END:
		ropes.append({"a":hand,"b":hand.lerp(chest,clampf((age-0.24)/(CATCH-0.24),0,1))})

func _draw() -> void:
	for rope in ropes:
		var a: Vector2 = rope.a
		var b: Vector2 = rope.b
		draw_line(a,b,Color("412216"),10,true)
		draw_line(a,b,Color("ffbf38"),6,true)
		draw_dashed_line(a,b,Color("fff8ce"),3,8)
		var angle := (b-a).angle()
		draw_arc(b,21,angle-2.4,angle+2.9,24,Color("ffce55"),7,true)
	for orb in orbs:
		var at: Vector2 = orb.at
		if not orb.burst:
			draw_circle(at,32,Color(0.7,0.3,1,0.3))
			draw_circle(at,22,PURPLE)
			draw_circle(at,17,Color("7032a8"))
			draw_circle(at-Vector2(5,6),8,Color.WHITE)
		else:
			var t: float = (orb.age-FLIGHT)/0.85
			for k in range(24):
				var offset := Vector2(cos(k*2.4)*180,-160+sin(k*2.4)*154)*sqrt(t)
				draw_circle(at+offset,38+47*t,Color(0.68,0.35,1,0.24*(1-t)))

static func draw_sleep(f: Node2D) -> void:
	var age: float = f.sleep_age
	if f.ATLAS_ART.has(f.identity):
		f.draw_set_transform(Vector2.ZERO,0,Vector2(f.facing,1))
		f.ATLAS_ART[f.identity].draw_frame(f,"queda",6 if age < 0.42 else 7)
		draw_sleep_marks(f,age)
		return
	var row: int = 0 if age < 0.42 else (1 if age < 0.74 else [2,2,1,3,3,1][int((age-0.74)*2.5)%6])
	var edges := [0,280,554,819,1122]
	var floor_px := [272,258,253,285]
	var region := Rect2(roundf(f.identity*280.4),edges[row],280,edges[row+1]-edges[row])
	var scale_factor: float = [1.32,1.35,1.43,1.39,1.38][f.identity]
	f.draw_set_transform(Vector2.ZERO,0,Vector2(f.facing,1))
	f.draw_texture_rect_region(SLEEP,Rect2(Vector2(-140,-floor_px[row])*scale_factor,region.size*scale_factor),region)
	draw_sleep_marks(f,age)

static func draw_sleep_marks(f: Node2D, age: float) -> void:
	f.draw_set_transform(Vector2.ZERO)
	for i in range(3):
		var t := fposmod(age*0.65+i/3.0,1.0)
		var at := Vector2(-f.facing*(65+60*t+sin(t*8)*10),-235-132*t)
		f.draw_string(ThemeDB.fallback_font,at,"Z",HORIZONTAL_ALIGNMENT_LEFT,-1,int(22+20*t),Color(PURPLE,sin(t*PI)))

static func draw_cast(f: Node2D) -> void:
	var age: float = f.special_age
	var index := 0
	if f.special_kind == "sleep":
		index = 8 if age < 0.24 else (9 if age < RELEASE else (10 if age < 0.55 else 11))
	elif age < 0.65:
		index = 0 if age < 0.13 else (1 if age < 0.24 else (2 if age < CATCH else 3))
	elif age < PULL_END:
		index = 4+clampi(int((age-0.65)*7.5),0,3)
	else:
		index = 12 if age < 1.34 else (13 if age < IMPACT else (14 if age < 1.66 else 15))
	var region := Rect2(roundf((index%4)*313.5),roundf(floorf(index/4.0)*313.5),313,313)
	var px: float = [145,132,126,126,149,150,145,145,150,140,132,134,145,140,112,144][index]
	var lunge := 0.0
	if f.special_kind == "hook":
		lunge = 72.0*smoothstep(1.22,IMPACT,age)*(1.0-smoothstep(1.56,1.83,age))
	f.draw_set_transform(Vector2(lunge*f.special_facing,0),0,Vector2(f.special_facing,1))
	f.draw_texture_rect_region(CAST,Rect2(Vector2(-px,-298)*1.2,region.size*1.2),region)
