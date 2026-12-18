extends RefCounted
const BreadWaveVisual = preload("res://scripts/bread_wave_visual.gd")
var wave_visual: Node2D
var point_bombs = preload("res://scripts/point_bombs.gd").new()
var block_walls = preload("res://scripts/block_wall.gd").new()
var meatballs = preload("res://scripts/enzo_meatballs.gd").new()
var agent_skills = preload("res://scripts/agent101_skills.gd").new()

func setup(world: Node2D) -> void:
	agent_skills.z_index = 2
	world.add_child(agent_skills)
	meatballs.z_index = 2
	world.add_child(meatballs)
	block_walls.z_index = 3
	world.add_child(block_walls)
	point_bombs.z_index = 2
	world.add_child(point_bombs)
	wave_visual = BreadWaveVisual.new()
	wave_visual.waves = waves
	wave_visual.z_index = 1
	world.add_child(wave_visual)

var waves: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var flashes: Array[Dictionary] = []
var casings: Array[Dictionary] = []
const FIRE_TIMES := [0.18,0.43,0.68]

func reset() -> void:
	agent_skills.reset()
	meatballs.reset()
	block_walls.reset()
	point_bombs.reset()
	waves.clear()
	if is_instance_valid(wave_visual): wave_visual.queue_redraw()
	shots.clear()
	flashes.clear()
	casings.clear()

func update(arena: Node2D, dt: float) -> void:
	meatballs.update(arena,dt)
	block_walls.update(arena,dt)
	agent_skills.update(arena,dt)
	point_bombs.update(arena,dt)
	update_bread(arena,dt)
	if is_instance_valid(wave_visual): wave_visual.queue_redraw()
	for index in range(flashes.size()-1,-1,-1):
		flashes[index]["time"] -= dt
		if flashes[index]["time"] <= 0.0:
			flashes.remove_at(index)
	for index in range(casings.size()-1,-1,-1):
		casings[index]["time"] -= dt
		casings[index]["velocity"] += Vector2(0,450)*dt
		casings[index]["at"] += casings[index]["velocity"]*dt
		if casings[index]["time"] <= 0.0:
			casings.remove_at(index)
	for owner in [arena.p1,arena.p2]:
		var target: ArenaFighter = arena.p2 if owner == arena.p1 else arena.p1
		if owner.special_kind == "gun":
			while owner.special_shots < FIRE_TIMES.size() and owner.special_age >= FIRE_TIMES[owner.special_shots]:
				spawn(owner,target)
				owner.special_shots += 1
	for index in range(shots.size()-1,-1,-1):
		var shot: Dictionary = shots[index]
		var owner: ArenaFighter = shot["owner"]
		var target: ArenaFighter = shot["target"]
		shot["age"] += dt
		var previous: Vector2 = shot["previous"]
		shot["at"] += shot["velocity"]*dt
		var at: Vector2 = shot["at"]
		if block_walls.blocks_segment(owner,previous,at):
			shots.remove_at(index)
			continue
		var definition := {"impact_style":"bullet","impact_at":at,"name":"Tiro em movimento","damage":20.0,"push":120.0,"lift":0.0,"down":false,"type":"mid","special":true,"direction":shot["direction"]}
		if target.can_receive_move(definition) and segment_hits_rect(previous,at,target.hurt_rect().grow(4.0)):
			arena.resolve_hit(owner,target,definition)
			shots.remove_at(index)
			continue
		shot["previous"] = at
		if shot["age"] > 0.75 or at.x < arena.MAP_LEFT-150.0 or at.x > arena.MAP_RIGHT+150.0:
			shots.remove_at(index)

func update_bread(arena: Node2D, dt: float) -> void:
	for owner in [arena.p1,arena.p2]:
		if owner.special_kind == "bread" and owner.special_age >= 0.30 and owner.special_shots == 0:
			var target: ArenaFighter = arena.p2 if owner == arena.p1 else arena.p1
			waves.append({"owner":owner,"target":target,"origin":owner.position,"direction":owner.special_facing,"age":0.0,"connected":false})
			owner.special_shots = 1
	for index in range(waves.size()-1,-1,-1):
		var wave: Dictionary = waves[index]
		var old_x: float = wave["origin"].x+wave["direction"]*minf(300.0,wave["age"]*1200.0)
		wave["age"] += dt
		var new_x: float = wave["origin"].x+wave["direction"]*minf(300.0,wave["age"]*1200.0)
		var definition := {"impact_style":"bread","impact_at":Vector2(new_x,wave["origin"].y-65),"name":"Pancada de Forno","damage":45.0,"push":900.0,"lift":-200.0,"down":true,"type":"mid","special":true,"direction":wave["direction"]}
		var target: ArenaFighter = wave["target"]
		if not wave["connected"] and target.can_receive_move(definition) and segment_hits_rect(Vector2(old_x,wave["origin"].y-65),Vector2(new_x,wave["origin"].y-65),target.hurt_rect().grow(8.0)):
			arena.resolve_hit(wave["owner"],target,definition)
			wave["connected"] = true
		if wave["age"] >= 0.25: waves.remove_at(index)

func spawn(owner: ArenaFighter, target: ArenaFighter) -> void:
	var direction := owner.special_facing
	var at := owner.position+Vector2(direction*118.0,-192.0)
	var velocity := Vector2(direction*1400.0,0)
	shots.append({"owner":owner,"target":target,"kind":"bullet","at":at,"previous":owner.position+Vector2(direction*35,at.y-owner.position.y),"velocity":velocity,"direction":direction,"age":0.0})
	owner.special_flash = 0.08
	flashes.append({"at":at,"direction":direction,"time":0.08})
	casings.append({"at":owner.position+Vector2(direction*48,-193),"velocity":Vector2(-direction*95,-130),"time":0.4})

static func segment_hits_rect(a: Vector2, b: Vector2, rect: Rect2) -> bool:
	if rect.has_point(a) or rect.has_point(b):
		return true
	var corners := [rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]
	for index in range(4):
		if Geometry2D.segment_intersects_segment(a,b,corners[index],corners[(index+1)%4]) != null:
			return true
	return false

func draw(painter: Node2D, world: Node2D) -> void:
	painter.draw_set_transform(world.position,0.0,world.scale)
	painter.draw_set_transform(world.position,0.0,world.scale)
	for shot in shots:
		var at: Vector2 = shot["at"]
		var velocity: Vector2 = shot["velocity"]
		painter.draw_line(at-velocity.normalized()*24,at,Color("b76f25"),4.0,true)
		painter.draw_line(at-velocity.normalized()*12,at,Color("fff3af"),3.0,true)
	for flash in flashes:
		var at: Vector2 = flash["at"]
		var direction: float = flash["direction"]
		var points := PackedVector2Array()
		for index in range(10):
			var angle := index*TAU/10.0
			var length := 23.0 if index%2 == 0 else 7.0
			points.append(at+Vector2(cos(angle)*length*direction,sin(angle)*length*0.6))
		painter.draw_colored_polygon(points,Color("ffbd3d"))
		painter.draw_circle(at,5.0,Color("fff5c6"))
	for casing in casings:
		var at: Vector2 = casing["at"]
		var angle: float = casing["time"]*25.0
		painter.draw_line(at,at+Vector2(cos(angle),sin(angle))*6,Color("e1b75f"),3.0,true)
	painter.draw_set_transform(Vector2.ZERO)
