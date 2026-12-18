@tool
extends RefCounted
## Dezesseis desenhos com registro no nariz e cadência de 12 fps, sem sobrepor rostos.
const ATLAS = preload("res://assets/fighters/enzo-games/selection-eating-atlas-v2.png")
const FPS := 12.0
const SEQUENCE := [0,0,1,2,3,4,5,6,7,8,9,10,10,11,11,12,12,12,12,13,13,13,13,14,14,14,15,15,15,0]
static var frames: Array[Dictionary] = []

static func frame_index(age: float) -> int:
	return SEQUENCE[posmod(floori(age*FPS),SEQUENCE.size())]

static func frame_data(index: int) -> Dictionary:
	if frames.is_empty():
		var image := ATLAS.get_image()
		for i in range(16):
			var left := floori(float(i%4)*image.get_width()/4.0)
			var top := floori(floorf(i/4.0)*image.get_height()/4.0)
			var right := floori(float(i%4+1)*image.get_width()/4.0)
			var bottom := floori((floorf(i/4.0)+1.0)*image.get_height()/4.0)
			var cell := Rect2i(left,top,right-left,bottom-top)
			var sum := Vector2.ZERO
			var count := 0
			# Rosa do nariz, restrito à região do rosto para ignorar molho e boca.
			for y in range(int(cell.size.y*0.20),int(cell.size.y*0.42)):
				for x in range(int(cell.size.x*0.46),int(cell.size.x*0.73)):
					var color := image.get_pixel(left+x,top+y)
					if color.a > 0.6 and color.r > 0.7 and color.g > 0.30 and color.b > 0.35 and color.b > color.g*0.9 and color.r > color.g*1.05:
						sum += Vector2(x,y)
						count += 1
			var anchor := sum/float(count) if count > 0 else Vector2(cell.size)*Vector2(0.60,0.33)
			frames.append({"region":Rect2(cell),"anchor":anchor,"anchor_pixels":count})
		var reference: Vector2 = frames[0]["anchor"]
		for data in frames:
			data["offset"] = reference-Vector2(data["anchor"])
	return frames[clampi(index,0,15)]
