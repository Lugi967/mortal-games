extends Node2D
## Entrada visual: os lutadores reais ficam imóveis, e o combate espera a conclusão.
const Art = preload("res://scripts/grapple_entry_art.gd")
const DougArt = preload("res://scripts/doug_entry_art.gd")
const AgentEntry = preload("res://scripts/agent101_entry.gd")
const EnzoArt = preload("res://scripts/enzo_entry_art.gd")
const LAND_TIME := 2.85
const ACTOR_RETURN := 3.45
const DURATION := 3.9
var active: bool = false
var age: float = 0.0
var actors: Array[Dictionary] = []
var duration: float = DURATION

func _ready() -> void:
	var cutout := ShaderMaterial.new()
	cutout.shader = preload("res://scripts/sprite_cutout.gdshader")
	material = cutout
	Art.frame_data(0)
	DougArt.frame_data(7)
	EnzoArt.frame_data(0)

func begin(fighters: Array) -> void:
	reset()
	var world := get_parent() as Node2D
	var screen_width := get_viewport().get_visible_rect().size.x
	for slot in range(fighters.size()):
		var fighter = fighters[slot]
		if fighter.identity in [0,1,3,4,5,6,7]:
			var entry := {"actor":fighter,"point":fighter.position,"facing":fighter.facing,"visible":fighter.visible,"kind":fighter.identity,"start":0.0,"return_at":3.05 if fighter.identity == 1 else ACTOR_RETURN,"returned":false}
			var side := -1.0 if slot == 0 else 1.0
			var floor_screen: Vector2 = world.to_global(fighter.position)
			entry["wall_origin"] = world.to_local(Vector2(-180.0 if side < 0 else screen_width+180.0,floor_screen.y))
			entry["anchor"] = world.to_local(Vector2(135.0 if side < 0 else screen_width-135.0,140.0))
			var hand: Vector2 = Art.frame_data(3).muzzle
			entry["wall_hang"] = entry.anchor-Vector2(hand.x*fighter.facing,hand.y)
			entry["offscreen_y"] = world.to_local(Vector2(0,-180.0)).y
			if fighter.identity == 4:
				entry["rope_top"] = world.to_local(Vector2(0,-16.0)).y
			if fighter.identity == 3:
				entry["return_at"] = EnzoArt.RETURN
				entry["meteor_origin"] = world.to_local(Vector2(floor_screen.x+side*430.0,-420.0))
			actors.append(entry)
			fighter.hide()
	duration = DURATION if not actors.is_empty() else 0.0
	active = not actors.is_empty()
	queue_redraw()

func reset() -> void:
	for entry in actors:
		if is_instance_valid(entry.actor):
			entry.actor.visible = entry.visible
	actors.clear()
	active = false
	age = 0.0
	duration = DURATION
	queue_redraw()

func finish() -> void:
	for entry in actors:
		if is_instance_valid(entry.actor):
			entry.actor.visible = entry.visible
	active = false
	queue_redraw()

func advance(dt: float) -> void:
	if not active:
		return
	age += dt
	for entry in actors:
		if age-entry.start >= entry.return_at and is_instance_valid(entry.actor):
			entry.actor.visible = entry.visible
			entry.returned = true
	if age >= duration:
		finish()
	queue_redraw()

func phase() -> String:
	if not active: return "none"
	if age >= duration-0.45: return "fight"
	var entry := current_entry()
	if entry.is_empty(): return "next"
	var local_age: float = age-entry.start
	if entry.kind in [5,6,7]:
		if local_age < LAND_TIME: return "fall"
		return "land" if local_age < 3.08 else "recover"
	if entry.kind == 4: return AgentEntry.phase(local_age)
	if entry.kind == 3: return EnzoArt.phase(local_age)
	return DougArt.phase(local_age) if entry.kind == 1 else grapple_phase(local_age)

func current_entry() -> Dictionary:
	for entry in actors:
		if age >= entry.start and age-entry.start < ACTOR_RETURN:
			return entry
	return {}

func title() -> String:
	if actors.size() > 1:
		var names := PackedStringArray()
		for actor_entry in actors:
			names.append(actor_name(actor_entry.kind))
		return " / ".join(names)
	var entry := current_entry()
	return actor_name(entry.kind) if not entry.is_empty() else ""

func actor_name(kind: int) -> String:
	return {0:"DEGUSTADOR DA NOITE",1:"DOUG XBOX",3:"ENZO GAMES",4:"AGENTE 101",5:"SUPERKID",6:"HATSUNE NEVES",7:"GUSTAVO TIGRE"}.get(kind,"")

func grapple_phase(local_age: float) -> String:
	if local_age < 0.3: return "look_up"
	if local_age < 0.55: return "aim"
	if local_age < 0.85: return "fire"
	if local_age < 1.7: return "rise"
	if local_age < 2.15: return "offscreen"
	if local_age < LAND_TIME: return "fall"
	if local_age < 3.08: return "land"
	return "recover"

func frame() -> int:
	var entry := current_entry()
	return frame_for(entry) if not entry.is_empty() else 7

func frame_for(entry: Dictionary) -> int:
	var local_age: float = age-entry.start
	if entry.kind in [5,6,7]:
		if local_age < LAND_TIME: return 4
		if local_age < 3.08: return 5
		return 6 if local_age < 3.27 else 7
	if entry.kind == 4: return AgentEntry.frame(local_age)
	if entry.kind == 3:
		return 0 if local_age < EnzoArt.IMPACT else (1 if local_age < EnzoArt.BURST else 5)
	if entry.kind == 1:
		return DougArt.frame_index(local_age)
	match grapple_phase(local_age):
		"look_up": return 0
		"aim": return 1
		"fire": return 2
		"rise": return 3 if local_age < 1.2 else 4
		"fall": return 5
		"land": return 6
		_: return 7

func actor_point(entry: Dictionary) -> Vector2:
	var origin: Vector2 = entry.point
	var local_age: float = age-entry.start
	if entry.kind == 6:
		var drop := clampf((local_age-1.25)/(LAND_TIME-1.25),0.0,1.0)
		return Vector2(origin.x-entry.facing*180.0*(1.0-drop),lerpf(entry.offscreen_y,origin.y,drop*drop))
	if entry.kind in [5,7]:
		var progress := clampf(local_age/LAND_TIME,0.0,1.0)
		return Vector2(origin.x,lerpf(entry.offscreen_y,origin.y,progress*progress))
	if entry.kind == 4:
		return AgentEntry.position_at(entry,local_age)
	if entry.kind == 3:
		return EnzoArt.meteor_point(entry,local_age) if local_age < EnzoArt.IMPACT else origin
	if entry.kind == 1:
		var progress := clampf(local_age/0.95,0.0,1.0)
		return origin-Vector2(entry.facing*1200.0*pow(1.0-progress,2.0),0)
	# O disparo vem da lateral do jogador, nunca da posição central da luta.
	var wall_origin: Vector2 = entry.wall_origin
	var hang: Vector2 = entry.wall_hang
	var top := Vector2(hang.x+entry.facing*22.0,entry.offscreen_y)
	if local_age < 0.85: return wall_origin
	if local_age < 1.3:
		var t := clampf((local_age-0.85)/0.45,0.0,1.0)
		return wall_origin.lerp(hang,1.0-pow(1.0-t,2.0))
	if local_age < 1.7:
		var t := clampf((local_age-1.3)/0.4,0.0,1.0)
		return Vector2(lerpf(hang.x,top.x,t),lerpf(hang.y,top.y,t*t))
	if local_age < 2.15:
		var t := clampf((local_age-1.7)/0.45,0.0,1.0)
		return Vector2(lerpf(top.x,origin.x,t),top.y)
	if local_age < LAND_TIME:
		var t := clampf((local_age-2.15)/(LAND_TIME-2.15),0.0,1.0)
		return Vector2(origin.x,lerpf(top.y,origin.y,t*t))
	return origin

func shake_y() -> float:
	if active:
		for entry in actors:
			if entry.kind == 3:
				var impact_age: float = age-entry.start-EnzoArt.IMPACT
				if impact_age >= 0.0 and impact_age < 0.30:
					return sin(impact_age*85.0)*11.0*(1.0-impact_age/0.30)
			var t: float = age-entry.start-LAND_TIME
			if entry.kind in [0,5,6,7] and t >= 0.0 and t < 0.23:
				return sin(t*80.0)*5.0*(1.0-t/0.23)
	return 0.0

func _draw() -> void:
	if not active:
		return
	for entry in actors:
		var local_age: float = age-entry.start
		if local_age < 0.0 or entry.returned:
			continue
		var point := actor_point(entry)
		var direction: float = entry.facing
		var index := frame_for(entry)
		if entry.kind in [5,6,7]:
			draw_set_transform(point,0,Vector2(direction,1))
			ArenaFighter.ATLAS_ART[entry.kind].draw_frame(self,"evento",index)
			draw_set_transform(Vector2.ZERO)
			continue
		if entry.kind == 4:
			AgentEntry.draw(self,entry,local_age,point,index)
			continue
		if entry.kind == 3:
			EnzoArt.draw_entry(self,entry,local_age)
			continue
		if entry.kind == 1:
			draw_set_transform(point,0,Vector2(direction,1))
			DougArt.draw_entry(self,local_age)
			draw_set_transform(Vector2.ZERO)
			continue
		if local_age >= 0.55 and local_age < 1.3:
			var offset: Vector2 = Art.frame_data(index).muzzle
			var muzzle := point+Vector2(offset.x*direction,offset.y)
			var anchor: Vector2 = entry.anchor
			var extension := clampf((local_age-0.55)/0.25,0.0,1.0)
			var tip := muzzle.lerp(anchor,extension)
			draw_line(muzzle,tip,Color("101a28"),4.0,true)
			draw_line(muzzle,tip,Color("a6b6bd"),1.8,true)
			var travel := (anchor-muzzle).normalized()
			var wing := travel.orthogonal()
			draw_line(tip-travel*15,tip,Color("d5dce0"),3,true)
			for side in [-1,1]:
				draw_line(tip,tip-travel*7+wing*side*8,Color("d5dce0"),3,true)
			if local_age < 0.64:
				for ray in range(7):
					var spark := Vector2.from_angle(ray*TAU/7.0)
					draw_line(muzzle+spark*5,muzzle+spark*15,Color("ffd57e"),2,true)
		# Fixação no beiral: o arpão se prende no teto antes de puxar o herói.
		if local_age >= 0.8 and local_age < 1.7:
			var anchor: Vector2 = entry.anchor
			draw_rect(Rect2(anchor-Vector2(15,7),Vector2(30,6)),Color("53616d"))
			draw_line(anchor-Vector2(17,8),anchor+Vector2(17,-8),Color("b2bdc5"),2,true)
			draw_circle(anchor,4,Color("d9e1e6"))
			if local_age < 1.0:
				for ray in range(7):
					var spark := Vector2.from_angle(ray*TAU/7.0)
					draw_line(anchor+spark*7,anchor+spark*(13+(1.0-local_age)*45),Color("ffce75"),2,true)
		if local_age < ACTOR_RETURN and grapple_phase(local_age) != "offscreen":
			draw_set_transform(point,0,Vector2(direction,1))
			Art.draw(self,index)
			draw_set_transform(Vector2.ZERO)

func draw_stage_lights(c: Node2D, entry: Dictionary, t: float) -> void:
	var center: Vector2 = entry.point
	var fade := smoothstep(0.0,0.42,t)*(1.0-smoothstep(LAND_TIME,ACTOR_RETURN,t))
	var pulse := 0.5+0.5*cos((t-LAND_TIME)*TAU*2.0)
	for side in [-1.0,1.0]:
		var color := Color("26f4ef") if side < 0 else Color("ff48c7")
		var top := Vector2(center.x+side*420.0,entry.offscreen_y)
		var foot := center+Vector2(side*(90.0+75.0*sin(t*3.0)),0.0)
		var beam := PackedVector2Array([top,foot+Vector2(115,0),foot-Vector2(115,0)])
		c.draw_colored_polygon(beam,Color(color,fade*(0.08+0.06*pulse)))
		for bar in range(8):
			var x: float = center.x+side*(105+bar*14)
			var height := 12.0+absf(sin(7.0*t+bar*0.65))*(28.0+40.0*pulse)
			c.draw_rect(Rect2(x-4,center.y-height,8,height),Color(color,fade*0.8))
		for ring in range(2):
			var radius := 130.0+ring*44.0+20.0*pulse
			var points := PackedVector2Array()
			for i in range(33):
				var angle := PI*i/32.0
				points.append(center+Vector2(side*sin(angle)*radius,cos(angle)*radius*0.14))
			c.draw_polyline(points,Color(color,fade*0.9),3.0,true)

func draw_dust(c: Node2D, world: Node2D) -> void:
	# Desenhada na arena sem o recorte de alpha dos sprites, para dissipar suavemente.
	if not active:
		return
	c.draw_set_transform(world.position,0,world.scale)
	for entry in actors:
		var local_age: float = age-entry.start
		if entry.kind == 3:
			EnzoArt.draw_effects(c,entry,local_age)
			continue
		if entry.kind == 1:
			DougArt.draw_energy(c,actor_point(entry),entry.facing,local_age)
			continue
		if entry.kind == 6:
			draw_stage_lights(c,entry,local_age)
		var dust_age := local_age-(AgentEntry.LAND if entry.kind == 4 else LAND_TIME)
		if dust_age < 0.0 or dust_age >= 0.65:
			continue
		var origin: Vector2 = entry.point
		var fade := 1.0-dust_age/0.65
		for puff in range(12):
			var side := -1.0 if puff%2 == 0 else 1.0
			var at := origin+Vector2(side*(25+puff*4+dust_age*130),-6.0-sin(puff*1.8)*8-dust_age*20)
			c.draw_circle(at,8.0+puff%4*3+dust_age*12,Color(0.55,0.58,0.64,fade*0.38))
		c.draw_arc(origin+Vector2(0,-3),25+dust_age*240,PI,TAU,32,Color(0.83,0.85,0.89,fade*0.5),2,true)
	c.draw_set_transform(Vector2.ZERO)
