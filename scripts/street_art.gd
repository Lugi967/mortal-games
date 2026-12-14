@tool
extends RefCounted
## Artes aprovadas, recortadas apenas na renderização; PNGs originais preservados.

const DRUM = preload("res://assets/arenas/night-street/steel-drum-v1.png")
static var drum_bounds: Dictionary = {}

static func drum_region(view: int = 0) -> Rect2:
	if not drum_bounds.has(view):
		var image := DRUM.get_image()
		var cell := Vector2i(image.get_width()/3,image.get_height())
		var origin := Vector2i(view*cell.x,0)
		var minimum := cell
		var maximum := Vector2i.ZERO
		for y in range(0,cell.y,2):
			for x in range(0,cell.x,2):
				if image.get_pixelv(origin+Vector2i(x,y)).a > 0.4:
					minimum = minimum.min(Vector2i(x,y))
					maximum = maximum.max(Vector2i(x,y))
		var bounds := Rect2i(origin+minimum,maximum-minimum+Vector2i(2,2)).grow(1)
		drum_bounds[view] = Rect2(bounds.intersection(Rect2i(origin,cell)))
	return drum_bounds[view]

static func draw_drum(c: Node2D, at: Vector2, rotation: float, half_size: Vector2, dented: bool) -> void:
	c.draw_set_transform(at.round(),snappedf(rotation,PI/2.0))
	c.draw_texture_rect_region(DRUM,Rect2(-half_size,half_size*2.0),drum_region(2 if dented else 0))
	c.draw_set_transform(Vector2.ZERO)

