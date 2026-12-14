extends Node2D
## Escudo fixo de Doug: três segundos desde o primeiro bloco, sem causar dano.
const LIFETIME := 3.0
const BUILD_TIME := 0.40
const SIZE := Vector2(96,336)
var walls: Array[Dictionary] = []

func reset() -> void:
	walls.clear()
	queue_redraw()

func wall_rect(wall: Dictionary) -> Rect2:
	return Rect2(wall.at-Vector2(SIZE.x/2,SIZE.y),SIZE)

func update(arena: Node2D, dt: float) -> void:
	for index in range(walls.size()-1,-1,-1):
		var wall: Dictionary = walls[index]
		wall.age += dt
		wall.flash = maxf(0.0,wall.flash-dt)
		if wall.age >= LIFETIME:
			walls.remove_at(index)
			continue
		var target: Node2D = wall.target
		var rect := wall_rect(wall)
		# Permite saltar por cima; cruzar pelo chão é barrado nos dois lados.
		if target.hurt_rect().intersects(rect):
			target.position.x = wall.at.x+wall.side*(SIZE.x/2+target.hurt_rect().size.x/2+1)
			if target.velocity.x*wall.side < 0: target.velocity.x = 0
		else:
			wall.side = signf(target.position.x-wall.at.x)
	for owner in [arena.p1,arena.p2]:
		if owner.special_kind == "wall" and owner.special_age >= 0.30 and owner.special_shots == 0:
			var target: Node2D = arena.p2 if owner == arena.p1 else arena.p1
			# Renovar substitui o muro anterior do mesmo jogador.
			for index in range(walls.size()-1,-1,-1):
				if walls[index].owner == owner: walls.remove_at(index)
			var at := Vector2(clampf(owner.position.x+owner.special_facing*170,arena.MAP_LEFT+50,arena.MAP_RIGHT-50),owner.position.y)
			walls.append({"owner":owner,"target":target,"at":at,"age":0.0,"flash":0.0,"side":1.0 if target.position.x >= at.x else -1.0})
			owner.special_shots = 1
	queue_redraw()

func blocks_segment(attacker: Node2D, from: Vector2, to: Vector2) -> bool:
	for wall in walls:
		if wall.owner != attacker and segment_hits_rect(from,to,wall_rect(wall)):
			wall.flash = 0.13
			return true
	return false

func blocks_hit(attacker: Node2D, defender: Node2D, definition: Dictionary) -> bool:
	var destination: Vector2 = defender.hurt_rect().get_center()
	var origin := Vector2(attacker.position.x,destination.y)
	if definition.has("impact_at"): origin = definition.impact_at
	for wall in walls:
		if wall.owner == defender and wall.owner != attacker and segment_hits_rect(origin,destination,wall_rect(wall)):
			wall.flash = 0.13
			return true
	return false

static func segment_hits_rect(a: Vector2, b: Vector2, rect: Rect2) -> bool:
	if rect.has_point(a) or rect.has_point(b): return true
	var corners := [rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]
	for i in range(4):
		if Geometry2D.segment_intersects_segment(a,b,corners[i],corners[(i+1)%4]) != null: return true
	return false

static func draw_block(canvas: Node2D, at: Vector2, size: float, seed_index: int, alpha: float) -> void:
	var rect := Rect2(at,Vector2.ONE*size)
	var base := Color("795337")
	base.a = alpha
	canvas.draw_rect(rect,base)
	for y in range(4):
		for x in range(4):
			var value := posmod(x*13+y*7+seed_index*11,5)
			var color := Color("976b46") if value < 2 else Color("5c412d")
			if value == 4: color = Color("808078")
			color.a = alpha
			canvas.draw_rect(Rect2(at+Vector2(x,y)*size/4,Vector2.ONE*size/4),color)
	var grass := Color("589b35",alpha)
	canvas.draw_rect(Rect2(at,Vector2(size,size*0.20)),grass)
	canvas.draw_rect(Rect2(at+Vector2(size*0.18,0),Vector2(size*0.20,size*0.32)),grass)
	canvas.draw_rect(rect,Color(0.12,0.18,0.08,alpha),false,2.0)
	canvas.draw_line(at+Vector2(2,2),at+Vector2(size-2,2),Color(0.65,0.86,0.35,alpha),2)

func _draw() -> void:
	for wall in walls:
		var alpha := clampf((LIFETIME-wall.age)/0.25,0.0,1.0)
		var rect := wall_rect(wall)
		for row in range(7):
			for col in range(2):
				var delay := float((6-row)*2+col)*BUILD_TIME/14
				var progress := clampf((wall.age-delay)/0.10,0.0,1.0)
				if progress <= 0: continue
				var at := rect.position+Vector2(col*48,row*48)+Vector2(0,(1-progress)*28)
				draw_block(self,at,48,row*2+col,alpha*progress)
		if wall.flash > 0:
			draw_rect(rect,Color(0.8,1.0,0.55,wall.flash*3.0),false,5)
