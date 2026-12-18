extends Node2D
## O fogo segue a idade do projétil: pausa congela forma, posição e quadro.
const ATLAS = preload("res://assets/fighters/enzo-games/meatball-fire-atlas-v1.png")
const FPS := 16.0
static var frames: Array[Dictionary] = []
var shots: Array[Dictionary] = []

func _ready() -> void:
	var cutout := ShaderMaterial.new()
	cutout.shader = preload("res://scripts/sprite_cutout.gdshader")
	material = cutout
	frame_data(0)

static func frame_index(age: float) -> int:
	return posmod(floori(age*FPS),8)

static func frame_data(index: int) -> Dictionary:
	if frames.is_empty():
		var image := ATLAS.get_image()
		for i in range(8):
			var left := floori(float(i%2)*image.get_width()/2.0)
			var top := floori(floorf(i/2.0)*image.get_height()/4.0)
			var right := floori(float(i%2+1)*image.get_width()/2.0)
			var bottom := floori((floorf(i/2.0)+1.0)*image.get_height()/4.0)
			var cell := Rect2i(left,top,right-left,bottom-top)
			var low := cell.size
			var high := Vector2i.ZERO
			# Registrar a parte arredondada da cabeça, não as pontas móveis da cauda.
			for y in range(cell.size.y):
				for x in range(int(cell.size.x*0.82),cell.size.x):
					var pixel := image.get_pixel(left+x,top+y)
					if pixel.a > 0.6 and pixel.r > 0.8 and pixel.g > 0.35:
						low = low.min(Vector2i(x,y))
						high = high.max(Vector2i(x,y))
			var head_height := float(maxi(1,high.y-low.y+1))
			var pivot := Vector2(high.x-head_height*0.5,(low.y+high.y)*0.5)
			frames.append({"region":Rect2(cell),"pivot":pivot,"scale":72.0/head_height,"head_height":head_height})
	return frames[clampi(index,0,7)]

func _draw() -> void:
	for shot in shots:
		var data := frame_data(frame_index(shot["age"]))
		var region: Rect2 = data["region"]
		var pivot: Vector2 = data["pivot"]
		var factor: float = data["scale"]
		draw_set_transform(shot["at"],0.0,Vector2(shot["direction"],1.0))
		draw_texture_rect_region(ATLAS,Rect2(-pivot*factor,region.size*factor),region)
	draw_set_transform(Vector2.ZERO)
