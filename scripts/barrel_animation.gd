@tool
extends RefCounted
## Oito desenhos próprios para cada lutador: pegar, segurar, andar e lançar.
const ATLASES = {
	7: preload("res://assets/fighters/gustavo-tigre/barril.png"),
	6: preload("res://assets/fighters/hatsune-neves/barril.png"),
	5: preload("res://assets/fighters/superkid/barril.png"),
	0: preload("res://assets/fighters/degustador/barrel-atlas-v1.png"),
	1: preload("res://assets/fighters/doug-xbox/barrel-atlas-v1.png"),
	2: preload("res://assets/fighters/homem-pao/barrel-atlas-v1.png"),
	4: preload("res://assets/fighters/agente-101/barrel-atlas-v1.png"),
}
static var alignment: Dictionary = {}

static func frame_index(pose: String, age: float, walking: bool = false) -> int:
	if pose == "pickup": return 0 if age < 0.12 else 1
	if pose == "carry": return 2+posmod(int(age/0.16),2) if walking else 2
	if pose == "throw":
		if age < 0.12: return 4
		if age < 0.24: return 5
		if age < 0.4: return 6
		return 7
	return 7

static func embeds_drum(pose: String, age: float, walking: bool = false) -> bool:
	return frame_index(pose,age,walking) in [1,2,3,4,5]

static func frame_data(identity: int, index: int) -> Dictionary:
	if not alignment.has(identity):
		var image: Image = ATLASES[identity].get_image()
		var frames: Array[Dictionary] = []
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
			frames.append({"region":Rect2(cell),"bounds":Rect2(Vector2(low),Vector2(high-low+Vector2i(2,2))),"bottom":float(high.y+2)})
		# Uma única escala e pivô horizontal por personagem evita saltos de tamanho.
		var standing: Rect2 = frames[2].bounds
		var feet_left := float(image.get_width())
		var feet_right := 0.0
		var standing_region: Rect2 = frames[2].region
		for y in range(int(standing.end.y)-18,int(standing.end.y),2):
			for x in range(int(standing.position.x),int(standing.end.x),2):
				if image.get_pixel(int(standing_region.position.x)+x,int(standing_region.position.y)+y).a > 0.6:
					feet_left = minf(feet_left,x)
					feet_right = maxf(feet_right,x)
		var pivot_x := (feet_left+feet_right)*0.5
		var factor := 339.0/standing.size.y
		for data in frames:
			data["pivot"] = Vector2(pivot_x,data.bottom)
			data["scale"] = factor
		alignment[identity] = frames
	return alignment[identity][clampi(index,0,7)]

static func draw(c: Node2D, identity: int, pose: String, age: float, walking: bool) -> void:
	var frame := frame_index(pose,age,walking)
	var data := frame_data(identity,frame)
	var region: Rect2 = data.region
	var factor: float = data.scale
	var pivot: Vector2 = data.pivot
	c.draw_texture_rect_region(ATLASES[identity],Rect2(-pivot*factor,region.size*factor),region)
