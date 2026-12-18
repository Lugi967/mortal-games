extends Node2D
## Barris em coordenadas do mundo. Sem timers independentes: pausa congela tudo.
const FLOOR_Y := 560.0
const MAX_BARRELS := 2
const SUPPLY_INTERVAL := 15.0
const DELIVERY_WINDUP := 1.4
const BARRELS_PER_DELIVERY := 2
const BARREL_HALF := Vector2(52,72)
const CARRY_OFFSET := Vector2(70,-145)
const StreetArt = preload("res://scripts/street_art.gd")
const BarrelAnimation = preload("res://scripts/barrel_animation.gd")
const Helicopter = preload("res://scripts/helicopter_delivery.gd")
var barrels: Array[Dictionary] = []
var debris: Array[Dictionary] = []
var supply_clock: float = SUPPLY_INTERVAL-DELIVERY_WINDUP
var delivery: Dictionary = {}
var age: float = 0.0
var arena: Node2D
var enabled: bool = true
var font: Font = ThemeDB.fallback_font

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	StreetArt.drum_region(0)
	StreetArt.drum_region(2)

func reset() -> void:
	barrels.clear()
	debris.clear()
	delivery.clear()
	age = 0.0
	supply_clock = SUPPLY_INTERVAL-DELIVERY_WINDUP
	if is_instance_valid(arena) and arena.night_map:
		arena.stage.courier_age = -1.0
		arena.stage.courier_drop_xs.clear()
	queue_redraw()

func spawn(at: Vector2, falling: bool = false) -> void:
	barrels.append({"at":at,"velocity":Vector2.ZERO,"state":"falling" if falling else "ground","holder":null,"owner":null,"rotation":0.0,"life":4.0,"dented":false})

func held(fighter: ArenaFighter) -> Dictionary:
	for barrel in barrels:
		if barrel.holder == fighter:
			return barrel
	return {}

func available(fighter: ArenaFighter) -> bool:
	if not enabled:
		return false
	if not held(fighter).is_empty():
		return true
	for barrel in barrels:
		if barrel.state == "ground" and absf(barrel.at.x-fighter.position.x) < 95.0:
			return true
	return false

func free_to_use(fighter: ArenaFighter) -> bool:
	if fighter.enzo_form.busy(): return false
	return fighter.barrel_pose not in ["pickup","throw"] and fighter.grounded() and not fighter.knocked_out and fighter.stun <= 0.0 and fighter.down_time <= 0.0 and fighter.dizzy_time <= 0.0 and fighter.attack_time <= 0.0 and fighter.cooldown <= 0.0 and fighter.special_kind.is_empty() and fighter.sword_summon_time <= 0.0 and not fighter.guard and not fighter.crouch

func interact(fighter: ArenaFighter) -> bool:
	if not enabled or not free_to_use(fighter):
		return false
	var barrel := held(fighter)
	if not barrel.is_empty():
		barrel["throw_pending"] = true
		barrel["throw_age"] = 0.0
		barrel["throw_direction"] = fighter.facing
		fighter.start_barrel_pose("throw")
		fighter.cooldown = ArenaFighter.BARREL_THROW_DURATION
		arena.hit_message = "ARREMESSANDO O BARRIL!"
		arena.message_time = 1.5
		return true
	var nearest: Dictionary = {}
	var distance := 95.0
	for candidate in barrels:
		var dx: float = absf(candidate.at.x-fighter.position.x)
		if candidate.state == "ground" and dx < distance:
			nearest = candidate
			distance = dx
	if nearest.is_empty():
		return false
	fighter.stop_sword()
	nearest.state = "held"
	nearest.holder = fighter
	nearest["pickup_origin"] = nearest.at
	nearest["throw_pending"] = false
	nearest.erase("delivery_start_y")
	fighter.start_barrel_pose("pickup")
	nearest.rotation = 0.0
	fighter.cooldown = ArenaFighter.BARREL_PICKUP_DURATION
	arena.hit_message = "BARRIL NA MÃO · E / N / RS PARA ARREMESSAR"
	arena.message_time = 2.0
	return true

func shatter(barrel: Dictionary) -> void:
	for i in range(12):
		debris.append({"at":barrel.at,"velocity":Vector2(cos(i*2.4)*180,-90.0-i*24),"life":0.8,"angle":i*0.7})
	barrels.erase(barrel)

func swept_hit(previous: Vector2, current: Vector2, rect: Rect2) -> bool:
	if rect.has_point(previous) or rect.has_point(current):
		return true
	var corners := [rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]
	for i in range(4):
		if Geometry2D.segment_intersects_segment(previous,current,corners[i],corners[(i+1)%4]) != null:
			return true
	return false

func update(dt: float) -> void:
	if not enabled:
		return
	age += dt
	arena.stage.age = age
	supply_clock -= dt
	# Só anunciar a próxima dupla depois que não restar objeto algum,
	# incluindo os barris carregados e os que ainda estão voando.
	if supply_clock <= 0.000001 and delivery.is_empty() and barrels.is_empty():
		var midpoint: float = (arena.p1.position.x+arena.p2.position.x)*0.5
		var x := clampf(midpoint,360.0,3480.0)
		delivery = {"x":x,"xs":[Helicopter.flight_x(x,Helicopter.drop_time(0)),Helicopter.flight_x(x,Helicopter.drop_time(1))],"clock":0.0,"released":0,"started_at":age}
		arena.hit_message = "HELICÓPTERO DE ENTREGA · SOMENTE 2 BARRIS · ATENÇÃO AO CHÃO"
		arena.message_time = 2.0
	if not delivery.is_empty():
		delivery.clock = age-delivery.started_at
		arena.stage.courier_x = delivery.x
		arena.stage.courier_drop_xs = delivery.xs
		arena.stage.courier_age = delivery.clock
		while delivery.released < BARRELS_PER_DELIVERY and delivery.clock+0.000001 >= Helicopter.drop_time(delivery.released):
			var release_time := Helicopter.drop_time(delivery.released)
			var drop_x := Helicopter.flight_x(delivery.x,release_time)
			var drop_y: float = FLOOR_Y+(Helicopter.flight_y(release_time)-FLOOR_Y)/arena.camera_zoom
			spawn(Vector2(drop_x,drop_y),true)
			barrels.back()["delivery_start_y"] = drop_y
			if delivery.released == 0:
				supply_clock = SUPPLY_INTERVAL-DELIVERY_WINDUP
			delivery.released += 1
		if delivery.clock >= Helicopter.DURATION:
			delivery.clear()
			arena.stage.courier_age = -1.0
	for barrel in barrels.duplicate():
		if barrel.state == "held":
			var fighter: ArenaFighter = barrel.holder
			if fighter.stun > 0.0 or fighter.down_time > 0.0 or fighter.knocked_out or fighter.dizzy_time > 0.0 or fighter.barrel_pose.is_empty():
				fighter.stop_barrel_pose()
				barrel.holder = null
				barrel.state = "falling"
				barrel.velocity = Vector2(-fighter.facing*100,-100)
			elif barrel.get("throw_pending",false):
				barrel.throw_age += dt
				if barrel.throw_age >= ArenaFighter.BARREL_RELEASE_TIME:
					var direction: float = barrel.throw_direction
					barrel.at = fighter.position+Vector2(direction*120,-175)
					barrel.holder = null
					barrel.owner = fighter
					barrel.state = "thrown"
					barrel.velocity = Vector2(direction*900,-190)
					barrel.life = 3.0
			elif fighter.barrel_pose == "pickup" and fighter.barrel_pose_age < 0.12:
				barrel.at = barrel.pickup_origin
			else:
				barrel.at = fighter.position+Vector2(fighter.facing*CARRY_OFFSET.x,CARRY_OFFSET.y)
		elif barrel.state in ["thrown","falling"]:
			var previous: Vector2 = barrel.at
			barrel.velocity.y += 700.0*dt
			barrel.at += barrel.velocity*dt
			barrel.rotation += barrel.velocity.x*dt/75.0
			if barrel.state == "thrown":
				barrel.life -= dt
				for target in [arena.p1,arena.p2]:
					if target == barrel.owner or target.knocked_out or target.down_time > 0.0:
						continue
					# Segmento varrido evita atravessar alvos em quadros longos.
					var rect: Rect2 = target.hurt_rect().grow_individual(BARREL_HALF.x,BARREL_HALF.y,BARREL_HALF.x,BARREL_HALF.y)
					if swept_hit(previous,barrel.at,rect):
						var owner: ArenaFighter = barrel.owner
						arena.resolve_hit(owner,target,{"impact_style":"barrel","impact_at":barrel.at,"name":"Barril de rua","damage":38.0,"push":640.0,"lift":-180.0,"down":true,"type":"mid","special":true,"direction":signf(barrel.velocity.x)})
						shatter(barrel)
						break
				if not barrels.has(barrel):
					continue
				if barrel.life <= 0.0 or barrel.at.x < 50.0 or barrel.at.x > 3790.0:
					shatter(barrel)
					continue
			if barrel.at.y >= FLOOR_Y-BARREL_HALF.y:
				if barrel.state == "thrown":
					shatter(barrel)
				else:
					barrel.at.y = FLOOR_Y-BARREL_HALF.y
					barrel.at.x = clampf(barrel.at.x,100.0,3740.0)
					barrel.velocity = Vector2.ZERO
					barrel.state = "ground"
					barrel.dented = true
					barrel.rotation = 0.0
	for shard in debris.duplicate():
		shard.life -= dt
		shard.velocity.y += 800*dt
		shard.at += shard.velocity*dt
		if shard.life <= 0:
			debris.erase(shard)
	arena.stage.queue_redraw()
	queue_redraw()

func _draw() -> void:
	if not enabled:
		return
	if not delivery.is_empty() and delivery.clock < 3.1:
		for drop_x in delivery.xs:
			draw_arc(Vector2(drop_x,556),70+sin(age*12)*5,0,TAU,40,Color("ffd27e"),3,true)
			draw_string(font,Vector2(drop_x-51,595),"↓ ENTREGA",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("ffd27e"))
	for barrel in barrels:
		var at: Vector2 = barrel.at
		if barrel.state == "held":
			var holder: ArenaFighter = barrel.holder
			if BarrelAnimation.ATLASES.has(holder.identity) and BarrelAnimation.embeds_drum(holder.barrel_pose,holder.barrel_pose_age,holder.walking):
				continue
		draw_set_transform(Vector2(at.x,558),0,Vector2(1,0.22))
		draw_circle(Vector2.ZERO,55,Color(0,0,0,0.3))
		draw_set_transform(Vector2.ZERO)
		var half_size := BARREL_HALF
		if barrel.state == "falling" and barrel.has("delivery_start_y"):
			# O tambor vem do helicóptero ao plano da luta, ganhando escala com a queda.
			var approach := clampf(inverse_lerp(barrel.delivery_start_y,FLOOR_Y-BARREL_HALF.y,at.y),0.0,1.0)
			half_size *= lerpf(0.8,1.0,approach)
		StreetArt.draw_drum(self,at,barrel.rotation,half_size,barrel.dented)
		if barrel.state == "ground":
			for fighter in [arena.p1,arena.p2]:
				if absf(fighter.position.x-at.x) < 95 and fighter.grounded():
					var key := "E" if fighter == arena.p1 else "N"
					draw_string_outline(font,at+Vector2(-35,-90),key+" / RS",HORIZONTAL_ALIGNMENT_LEFT,-1,15,4,Color("111727"))
					draw_string(font,at+Vector2(-35,-90),key+" / RS",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ffdc91"))
					break
	for shard in debris:
		draw_set_transform(shard.at,shard.angle+age*4)
		draw_rect(Rect2(-4,-10,8,20),Color(0.45,0.58,0.64,shard.life/0.8))
		draw_rect(Rect2(-4,-10,3,16),Color(0.75,0.81,0.82,shard.life/0.8))
	draw_set_transform(Vector2.ZERO)
