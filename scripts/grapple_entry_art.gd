@tool
extends RefCounted
const ATLAS = preload("res://assets/fighters/degustador/grapple-entry-atlas-v1.png")
static var frames: Array[Dictionary] = []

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
			var orange_low := cell.size
			var orange_high := Vector2i.ZERO
			for y in range(2,cell.size.y-2,2):
				for x in range(2,cell.size.x-2,2):
					var color := image.get_pixel(left+x,top+y)
					if color.a > 0.6:
						low = low.min(Vector2i(x,y))
						high = high.max(Vector2i(x,y))
						if x > cell.size.x*0.55 and y < cell.size.y*0.5 and color.r > 0.65 and color.g > 0.18 and color.b < 0.3 and color.r > color.g*1.45:
							orange_low = orange_low.min(Vector2i(x,y))
							orange_high = orange_high.max(Vector2i(x,y))
			var source_muzzle := Vector2((orange_low.x+orange_high.x)*0.5,orange_low.y-18)
			if orange_high.y > orange_low.y:
				for y in range(maxi(0,orange_low.y-65),orange_low.y):
					var tip_left := cell.size.x
					var tip_right := 0
					for x in range(maxi(0,int(source_muzzle.x)-12),mini(cell.size.x,int(source_muzzle.x)+13)):
						if image.get_pixel(left+x,top+y).a > 0.6:
							tip_left = mini(tip_left,x)
							tip_right = maxi(tip_right,x)
					if tip_right >= tip_left:
						source_muzzle = Vector2((tip_left+tip_right)*0.5,y)
						break
			frames.append({"region":Rect2(cell),"bounds":Rect2(Vector2(low),Vector2(high-low+Vector2i(2,2))),"orange_low":orange_low,"orange_high":orange_high,"source_muzzle":source_muzzle})
		var standing: Rect2 = frames[0].bounds
		var factor := 339.0/standing.size.y
		var pivot := Vector2(standing.get_center().x,standing.end.y)
		for data in frames:
			data["pivot"] = pivot
			data["scale"] = factor
			var orange_low: Vector2i = data.orange_low
			var orange_high: Vector2i = data.orange_high
			var muzzle: Vector2 = data.source_muzzle
			data["muzzle"] = (muzzle-pivot)*factor if orange_high.y > orange_low.y else Vector2(45,-350)
	return frames[clampi(index,0,7)]

static func draw(c: Node2D, index: int) -> void:
	var data := frame_data(index)
	var region: Rect2 = data.region
	var factor: float = data.scale
	var pivot: Vector2 = data.pivot
	c.draw_texture_rect_region(ATLAS,Rect2(-pivot*factor,region.size*factor),region)
