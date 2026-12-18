@tool
extends RefCounted
const Art = preload("res://scripts/agent101_art.gd")
const SHEET = preload("res://assets/fighters/agente-101/rope-entry.png")
const DROP := 0.72
const START := 0.95
const LAND := 2.36
const RELEASE := 2.57
const RETRACT := 3.24

static func length_ratio(age: float) -> float:
	if age < DROP: return pow(clampf(age/DROP,0.0,1.0),2)
	return 1.0 - smoothstep(RELEASE,RETRACT,age)

static func phase(age: float) -> String:
	if age < START: return "rope"
	if age < LAND: return "descend"
	if age < RELEASE: return "land"
	return "recover"

static func frame(age: float) -> int:
	if age < START: return -1
	if age < LAND - 0.4: return int((age-START)*5.0) % 2
	if age < LAND: return 2
	if age < RELEASE: return 3
	if age < 2.7: return 2
	if age < 2.88: return 124
	if age < 3.13: return 125
	return 0

static func position_at(entry: Dictionary, age: float) -> Vector2:
	var origin: Vector2 = entry.point
	var progress := smoothstep(START,LAND,age)
	return Vector2(origin.x,lerpf(entry.rope_top,origin.y,progress))

static func draw_rope(c: Node2D, top: float, bottom: float) -> void:
	if bottom <= top: return
	var a := Vector2(0,top)
	var b := Vector2(0,bottom)
	c.draw_line(a,b,Color("241622"),12.0,true)
	c.draw_line(a,b,Color("bd7934"),8.0,true)
	var y := bottom - 6.0
	while y > top + 3.0:
		c.draw_line(Vector2(-3,y+2),Vector2(3,y-2),Color("ffe2a0"),3.0,true)
		y -= 10.0
	c.draw_circle(b,8,Color("291b20"))
	c.draw_circle(b,5,Color("e2a85a"))

# Recortes com origem no eixo da corda. Durante a descida a altura
# das mãos é fixa em relação ao corpo, mesmo quando as pernas dobram.
const REGIONS := [
	Rect2(320,0,330,410), Rect2(1120,0,320,459),
	Rect2(320,459,310,428), Rect2(1130,505,330,382)
]
const PIVOTS := [Vector2(570,450),Vector2(1397,450),Vector2(570,875),Vector2(1414,875)]
const SCALE := 0.82
const OFFSET := 85.0

static func draw(c: Node2D, entry: Dictionary, age: float, point: Vector2, index: int) -> void:
	var mirror := Vector2(entry.facing,1)
	var origin: Vector2 = entry.point
	var top: float = entry.rope_top - origin.y
	var bottom := lerpf(top,-6.0,length_ratio(age))
	if age >= START and age < LAND:
		var shadow := smoothstep(LAND-0.5,LAND,age)
		if shadow > 0.0:
			c.draw_set_transform(origin,0,Vector2(1,0.15))
			c.draw_circle(Vector2.ZERO,75.0*shadow,Color(0.04,0.02,0.05,0.52))
	c.draw_set_transform(origin+Vector2(OFFSET*entry.facing,0),0,mirror)
	draw_rope(c,top,bottom)
	if age >= RELEASE:
		c.draw_set_transform(origin,0,mirror)
		Art.draw_frame(c,index)
	elif index >= 0:
		var region: Rect2 = REGIONS[index]
		var pivot: Vector2 = PIVOTS[index] - region.position
		c.draw_set_transform(point,0,mirror)
		var destination := Rect2(Vector2(OFFSET,0)-pivot*SCALE,region.size*SCALE)
		c.draw_texture_rect_region(SHEET,destination,region)
	c.draw_set_transform(Vector2.ZERO)
