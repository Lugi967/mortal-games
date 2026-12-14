@tool
extends RefCounted
## Um helicóptero, um operador e exatamente dois lançamentos por passagem.
const ATLAS = preload("res://assets/arenas/night-street/helicopter-delivery-v1.png")
const WINDUP := 1.4
const DROP_GAP := 0.6
const DURATION := 5.2
const OPERATOR_COUNT := 1

static func drop_time(index: int) -> float:
	return WINDUP+index*DROP_GAP

static func flight_x(center: float, age: float) -> float:
	if age < 1.1:
		var t := clampf(age/1.1,0,1)
		return center-220.0-1480.0*pow(1.0-t,2)
	if age < 2.3:
		return center-220.0+(age-1.1)*(220.0/DROP_GAP)
	var t := clampf((age-2.3)/(DURATION-2.3),0,1)
	return center+220.0+1900.0*t*t

static func flight_y(age: float) -> float:
	return 275.0+sin(age*4.0)*3.0

static func frame_index(age: float) -> int:
	if age < 1.15: return 0
	if age < WINDUP: return 1
	if age < WINDUP+0.35: return 2
	if age < WINDUP+DROP_GAP: return 1
	return 3

static func draw(c: Node2D, center: float, age: float, camera: float, zoom: float) -> void:
	if age < 0 or age >= DURATION:
		return
	var point := Vector2(640.0+(flight_x(center,age)-camera)*zoom,flight_y(age))
	var cell := ATLAS.get_size()/Vector2(2,2)
	var frame := frame_index(age)
	var factor := 460.0/cell.x
	var pivot := Vector2(cell.x*0.58,cell.y*0.685)
	c.draw_set_transform(point,sin(age*3.0)*0.009)
	c.draw_texture_rect_region(ATLAS,Rect2(-pivot*factor,cell*factor),Rect2(Vector2(frame%2,floori(frame/2.0))*cell,cell))
	var mast := (Vector2(cell.x*0.56,cell.y*0.205)-pivot)*factor
	# Disco e pás independentes do atlas, animados pelo relógio da luta.
	var disk := PackedVector2Array()
	for step in range(33):
		var angle := step*TAU/32.0
		disk.append(mast+Vector2(cos(angle)*190,sin(angle)*10))
	c.draw_colored_polygon(disk,Color(0.6,0.7,0.76,0.09))
	for blade in range(2):
		var angle := age*72.0+blade*PI/2.0
		var arm := Vector2(cos(angle)*190,sin(angle)*10)
		c.draw_line(mast-arm,mast+arm,Color("0d1824"),6,true)
		c.draw_line(mast-arm,mast+arm,Color("a5b4bd"),2,true)
	c.draw_circle(mast,5,Color("334957"))
	var tail := (Vector2(cell.x*0.127,cell.y*0.48)-pivot)*factor
	for blade in range(2):
		var arm := Vector2.from_angle(age*95+blade*PI/2)*11
		c.draw_line(tail-arm,tail+arm,Color("9baab6"),2,true)
	var light := Color("ff7252") if sin(age*12) > 0 else Color("702923")
	c.draw_circle(tail+Vector2(-5,-15),2.5,light)
	c.draw_set_transform(Vector2.ZERO)
