extends Node2D
## Bombas persistem após o lançamento; o pavio de 2 s começa ao tocar o chão.
const FUSE := 2.0
const FLIGHT := 0.48
const RADIUS := 145.0
var bombs: Array[Dictionary] = []
var bursts: Array[Dictionary] = []

func reset() -> void:
	bombs.clear()
	bursts.clear()
	queue_redraw()

func update(arena: Node2D, dt: float) -> void:
	for index in range(bursts.size()-1,-1,-1):
		bursts[index].age += dt
		if bursts[index].age >= 0.42: bursts.remove_at(index)
	for owner in [arena.p1,arena.p2]:
		if owner.special_kind == "bomb" and owner.special_age >= 0.32 and owner.special_shots == 0:
			var direction: float = owner.special_facing
			var start: Vector2 = owner.position+Vector2(direction*82.0,-225.0)
			var landing := Vector2(clampf(owner.position.x+direction*340.0,arena.MAP_LEFT+24.0,arena.MAP_RIGHT-24.0),ArenaFighter.FLOOR_Y-22.0)
			bombs.append({"owner":owner,"target":arena.p2 if owner == arena.p1 else arena.p1,"start":start,"landing":landing,"at":start,"age":0.0,"fuse":0.0,"direction":direction})
			owner.special_shots = 1
	for index in range(bombs.size()-1,-1,-1):
		var bomb: Dictionary = bombs[index]
		var previous_age: float = bomb.age
		bomb.age += dt
		var progress := clampf(bomb.age/FLIGHT,0.0,1.0)
		bomb.at = bomb.start.lerp(bomb.landing,progress)-Vector2(0,sin(progress*PI)*100.0)
		bomb.fuse += maxf(0.0,bomb.age-maxf(previous_age,FLIGHT))
		if bomb.fuse+0.000001 < FUSE: continue
		bursts.append({"at":bomb.at,"age":0.0})
		var target: ArenaFighter = bomb.target
		var area := Rect2(bomb.at-Vector2(RADIUS,165.0),Vector2(RADIUS*2.0,190.0))
		var direction := signf(target.position.x-bomb.at.x)
		if direction == 0.0: direction = bomb.direction
		var definition := {"impact_style":"bomb","impact_at":bomb.at-Vector2(0,65),"name":"Bomba de ponto","damage":40.0,"push":780.0,"lift":-390.0,"down":true,"type":"mid","special":true,"direction":direction}
		if target.can_receive_move(definition) and area.intersects(target.hurt_rect()):
			arena.resolve_hit(bomb.owner,target,definition)
		bombs.remove_at(index)
	queue_redraw()

func _draw() -> void:
	for bomb in bombs:
		var at: Vector2 = bomb.at
		var warning: float = bomb.fuse/FUSE
		if bomb.age >= FLIGHT:
			draw_ellipse(at+Vector2(0,19),Vector2(RADIUS,10),Color(1.0,0.35,0.12,0.08+warning*0.12))
			draw_arc(at+Vector2(0,-38),27,-PI/2,-PI/2+TAU*(1-warning),32,Color("f9d36b"),3,true)
		draw_ellipse(Vector2(at.x,bomb.landing.y+20),Vector2(25,5),Color(0,0,0,0.25))
		draw_circle(at,24,Color("171d2c"))
		draw_circle(at,20,Color("627c32"))
		draw_arc(at+Vector2(-3,-3),15,PI,PI*1.65,12,Color("a9bb58"),4,true)
		draw_line(at+Vector2(-19,5),at+Vector2(19,5),Color("dca747"),7,true)
		draw_style_box(timer_style(),Rect2(at+Vector2(-12,-9),Vector2(24,17)))
		var flash := 0.5+0.5*sin(bomb.fuse*(12.0+warning*25.0))
		draw_circle(at+Vector2(0,-1),5,Color(1.0,0.15+flash*0.3,0.1))
		draw_line(at+Vector2(0,-22),at+Vector2(3,-30),Color("dca747"),4,true)
		draw_circle(at+Vector2(3,-30),3+flash*2,Color("fff1a0"))
	for burst in bursts:
		var t: float = burst.age/0.42
		var at: Vector2 = burst.at-Vector2(0,35)
		var points := PackedVector2Array()
		for i in range(20):
			points.append(at+Vector2.from_angle(i*TAU/20.0)*(RADIUS*(0.3+t)*(1.0 if i%2 == 0 else 0.55)))
		draw_colored_polygon(points,Color(1.0,0.35,0.08,1.0-t))
		draw_circle(at,65*(1-t),Color(1.0,0.88,0.4,1-t))
		draw_arc(at,RADIUS*t,0,TAU,48,Color(1,0.8,0.4,1-t),5,true)

func draw_ellipse(at: Vector2, size: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(32): points.append(at+Vector2.from_angle(i*TAU/32.0)*size)
	draw_colored_polygon(points,color)

func timer_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("202432")
	style.border_color = Color("b44b32")
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	return style
