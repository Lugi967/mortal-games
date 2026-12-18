extends Node2D
const Art = preload("res://scripts/enzo_entry_art.gd")
const DAMAGE := 25.0
const SPEED := 850.0
var shots: Array[Dictionary] = []
var splashes: Array[Dictionary] = []
var fire_visual: Node2D

func _ready() -> void:
	fire_visual = preload("res://scripts/enzo_meatball_fire.gd").new()
	fire_visual.shots = shots
	# Cauda atrás dos lutadores; a almôndega continua na camada do projétil.
	fire_visual.z_index = -3
	add_child(fire_visual)

func reset() -> void:
	shots.clear()
	splashes.clear()
	if is_instance_valid(fire_visual): fire_visual.queue_redraw()
	queue_redraw()

func update(arena: Node2D, dt: float) -> void:
	for owner in [arena.p1,arena.p2]:
		if owner.identity == 3 and owner.enzo_form.active and owner.enzo_form.pending_shot:
			owner.enzo_form.pending_shot = false
			var target: ArenaFighter = arena.p2 if owner == arena.p1 else arena.p1
			var direction: float = owner.enzo_form.direction
			shots.append({"owner":owner,"target":target,"direction":direction,"at":owner.position+Vector2(direction*130,-195),"age":0.0})
	for i in range(shots.size()-1,-1,-1):
		var shot := shots[i]
		var previous: Vector2 = shot["at"]
		shot["age"] += dt
		shot["at"] += Vector2(shot["direction"]*SPEED*dt,0)
		var at: Vector2 = shot["at"]
		if arena.special_projectiles.block_walls.blocks_segment(shot["owner"],previous,at):
			splashes.append({"at":at,"age":0.0})
			shots.remove_at(i)
			continue
		var definition := {"name":"Almôndega do Enzo","damage":DAMAGE,"push":450.0,"lift":0.0,"down":false,"type":"mid","special":true,"direction":shot["direction"],"impact_style":"hit","impact_at":at}
		var target: ArenaFighter = shot["target"]
		if target.can_receive_move(definition) and arena.special_projectiles.segment_hits_rect(previous,at,target.hurt_rect().grow(22.0)):
			arena.resolve_hit(shot["owner"],target,definition)
			splashes.append({"at":at,"age":0.0})
			shots.remove_at(i)
			continue
		if shot["age"] >= 1.3 or at.x < arena.MAP_LEFT-100.0 or at.x > arena.MAP_RIGHT+100.0: shots.remove_at(i)
	for i in range(splashes.size()-1,-1,-1):
		splashes[i]["age"] += dt
		if splashes[i]["age"] >= 0.32: splashes.remove_at(i)
	if is_instance_valid(fire_visual): fire_visual.queue_redraw()
	queue_redraw()

func _draw() -> void:
	for shot in shots:
		var at: Vector2 = shot["at"]
		var direction: float = shot["direction"]
		draw_set_transform(at,float(shot["age"])*direction*8.0,Vector2(0.19,0.19))
		Art.sprite(self,0)
		draw_set_transform(Vector2.ZERO)
	for splash in splashes:
		var index := 4+clampi(int(float(splash["age"])*12.5),0,3)
		draw_set_transform(splash["at"]+Vector2(0,45),0,Vector2(0.25,0.25))
		Art.sprite(self,index,1.0-float(splash["age"])/0.32)
		draw_set_transform(Vector2.ZERO)
