@tool
extends RefCounted
const ATLAS = preload("res://assets/fighters/doug-xbox/work-transformation-atlas-v1.png")
const TRANSFORM_START := 2.05
const TRANSFORM_END := 2.85
static var frames: Array[Dictionary] = []

static func phase(age: float) -> String:
	if age < 0.95: return "work_arrival"
	if age < 1.3: return "take_controller"
	if age < 1.65: return "hold_controller"
	if age < 2.05: return "raise_controller"
	if age < TRANSFORM_END: return "transform"
	if age < 3.05: return "transformed"
	return "guard"

static func frame_index(age: float) -> int:
	match phase(age):
		"work_arrival": return posmod(floori(age*8.0),2)
		"take_controller": return 2
		"hold_controller": return 3
		"raise_controller": return 4
		"transform": return 5
		"transformed": return 6
		_: return 7

static func frame_data(index: int) -> Dictionary:
	if frames.is_empty():
		var image := ATLAS.get_image()
		for frame in range(8):
			var row := floori(frame/4.0)
			var left := floori(float(frame%4)*image.get_width()/4.0)
			var top := floori(float(row)*image.get_height()/2.0)
			var right := floori(float(frame%4+1)*image.get_width()/4.0)
			var bottom := floori(float(row+1)*image.get_height()/2.0)
			var cell := Rect2i(left,top,right-left,bottom-top)
			var low := cell.size
			var high := Vector2i.ZERO
			for y in range(2,cell.size.y-2,2):
				for x in range(2,cell.size.x-2,2):
					if image.get_pixel(left+x,top+y).a > 0.6:
						low = low.min(Vector2i(x,y))
						high = high.max(Vector2i(x,y))
			var head_top := float(low.y)
			if frame in [4,5,6]:
				# Os braços/controle ficam acima da cabeça; não diminuem a altura do corpo.
				head_top += cell.size.y*0.115
			var factor := 339.0/(high.y+2-head_top)
			frames.append({"region":Rect2(cell),"bounds":Rect2(Vector2(low),Vector2(high-low+Vector2i(2,2))),"scale":factor,"pivot":Vector2(cell.size.x*0.49,high.y+2),"controller":Vector2(cell.size.x*0.5,low.y+14)})
	return frames[clampi(index,0,7)]

static func draw(c: Node2D, index: int) -> void:
	var data := frame_data(index)
	var region: Rect2 = data.region
	var pivot: Vector2 = data.pivot
	var factor: float = data.scale
	c.draw_texture_rect_region(ATLAS,Rect2(-pivot*factor,region.size*factor),region)

static func transform_y(age: float) -> float:
	return lerpf(-435.0,12.0,clampf((age-TRANSFORM_START)/(TRANSFORM_END-TRANSFORM_START),0.0,1.0))

static func slice_data(index: int, cutoff: float, upper: bool) -> Dictionary:
	var data := frame_data(index)
	var region: Rect2 = data.region
	var factor: float = data.scale
	var pivot: Vector2 = data.pivot
	var destination := Rect2(-pivot*factor,region.size*factor)
	var top := destination.position.y if upper else maxf(destination.position.y,cutoff)
	var bottom := minf(destination.end.y,cutoff) if upper else destination.end.y
	if bottom <= top:
		return {}
	var source_y := region.position.y+(top-destination.position.y)/factor
	return {"destination":Rect2(destination.position.x,top,destination.size.x,bottom-top),"source":Rect2(region.position.x,source_y,region.size.x,(bottom-top)/factor)}

static func draw_entry(c: Node2D, age: float) -> void:
	if age < TRANSFORM_START or age >= TRANSFORM_END:
		draw(c,frame_index(age))
		return
	# A mesma pose com controle erguido: armadura acima do aro, terno abaixo.
	var cutoff := transform_y(age)
	for slice in [slice_data(4,cutoff,false),slice_data(6,cutoff,true)]:
		if not slice.is_empty():
			c.draw_texture_rect_region(ATLAS,slice.destination,slice.source)

static func draw_energy(c: Node2D, point: Vector2, facing: float, age: float) -> void:
	if age < 1.85 or age >= 3.05:
		return
	var strength := clampf((age-1.85)/0.3,0,1)*clampf((3.05-age)/0.2,0,1)
	var data := frame_data(4 if age < TRANSFORM_END else 6)
	var controller: Vector2 = (data.controller-data.pivot)*data.scale
	controller.x *= facing
	controller += point
	for glow in range(3):
		c.draw_circle(controller,18+glow*15,Color(0.45,1.0,0.48,strength*(0.12-glow*0.03)))
	for ray in range(8):
		var direction := Vector2.from_angle(ray*TAU/8.0+age*0.7)
		c.draw_line(controller+direction*12,controller+direction*(30+sin(age*12)*8),Color(0.82,1,0.77,strength*0.8),2,true)
	if age < TRANSFORM_START:
		return
	# Um único aro percorre o corpo de cima a baixo e revela a armadura.
	var center := point+Vector2(0,transform_y(age))
	var radius := 112.0+sin(age*15.0)*3.0
	var points := PackedVector2Array()
	for step in range(65):
		var angle := step*TAU/64.0
		points.append(center+Vector2(cos(angle)*radius,sin(angle)*radius*0.22))
	c.draw_polyline(points,Color(0.24,1,0.27,strength*0.13),15,true)
	c.draw_polyline(points,Color(0.28,1,0.32,strength*0.45),7,true)
	c.draw_polyline(points,Color(0.68,1,0.63,strength*0.95),3,true)
	c.draw_polyline(points,Color(0.93,1,0.9,strength),1,true)
	for spark in range(20):
		var angle := spark*TAU/20.0+age*0.8
		var t := fposmod(age*2.0+spark*0.137,1.0)
		var at := center+Vector2(cos(angle)*radius,sin(angle)*radius*0.22-t*22)
		c.draw_line(at,at+Vector2(0,-5-t*7),Color(0.71,1,0.55,strength*(1.0-t)*0.85),2,true)
