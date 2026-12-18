@tool
extends RefCounted
## Reações desenhadas; orientação e piso vêm da física do lutador.
const TEXTURES := {
	"hurt":preload("res://assets/fighters/enzo-games/hurt-atlas-v1.png"),
	"fall":preload("res://assets/fighters/enzo-games/fall-atlas-v1.png")
}
static var cache: Dictionary = {}

static func separator(image: Image, nominal: int, radius: int, start: int, end: int, vertical: bool) -> int:
	var best := nominal
	var best_ink := end-start+1
	var limit := image.get_width() if vertical else image.get_height()
	for at in range(maxi(1,nominal-radius),mini(limit-1,nominal+radius)+1):
		var ink := 0
		for cross in range(start,end):
			var pixel := image.get_pixel(at,cross) if vertical else image.get_pixel(cross,at)
			if pixel.a > 0.6: ink += 1
		if ink < best_ink or (ink == best_ink and absi(at-nominal) < absi(best-nominal)):
			best = at
			best_ink = ink
	return best

static func prewarm() -> void:
	for kind in TEXTURES: frame_data(kind,0)

static func frame_data(kind: String, index: int) -> Dictionary:
	if not cache.has(kind):
		var image: Image = TEXTURES[kind].get_image()
		var frames: Array[Dictionary] = []
		# Os desenhos ultrapassam alguns limites nominais da grade. Separar nos
		# espaços transparentes preserva orelhas, pés e cabeça sem alterar o PNG.
		var row_edges := [0]
		for row in range(1,3):
			row_edges.append(separator(image,floori(float(row)*image.get_height()/3.0),int(image.get_height()/3.0*0.20),0,image.get_width(),false))
		row_edges.append(image.get_height())
		var column_edges: Array = []
		for row in range(3):
			var edges := [0]
			for col in range(1,4):
				edges.append(separator(image,floori(float(col)*image.get_width()/4.0),int(image.get_width()/4.0*0.20),row_edges[row],row_edges[row+1],true))
			edges.append(image.get_width())
			column_edges.append(edges)
		for i in range(12):
			var row := i/4
			var left: int = column_edges[row][i%4]
			var top: int = row_edges[row]
			var right: int = column_edges[row][i%4+1]
			var bottom: int = row_edges[row+1]
			var cell := Rect2i(left,top,right-left,bottom-top)
			var low := cell.size
			var high := Vector2i.ZERO
			for y in range(cell.size.y):
				for x in range(cell.size.x):
					if image.get_pixel(left+x,top+y).a > 0.6:
						low = low.min(Vector2i(x,y))
						high = high.max(Vector2i(x,y))
			frames.append({"region":Rect2(cell),"bounds":Rect2(Vector2(low),Vector2(high-low+Vector2i.ONE))})
		for i in range(12):
			var reference: Dictionary = frames[3+i/4*4] if kind == "hurt" else frames[11]
			var bounds: Rect2 = frames[i]["bounds"]
			var base: Rect2 = reference["bounds"]
			# O centro dos pés da guarda exclui a cauda; escala comum em cada reação.
			var region: Rect2 = reference["region"]
			var foot_left := int(base.end.x)
			var foot_right := int(base.position.x)
			for y in range(int(base.end.y-base.size.y*0.06),int(base.end.y)):
				for x in range(int(base.position.x),int(base.end.x)):
					if image.get_pixel(int(region.position.x)+x,int(region.position.y)+y).a > 0.6:
						foot_left = mini(foot_left,x)
						foot_right = maxi(foot_right,x)
			frames[i]["scale"] = 339.0/base.size.y
			frames[i]["pivot"] = Vector2((foot_left+foot_right)*0.5,bounds.end.y)
		cache[kind] = frames
	return cache[kind][clampi(index,0,11)]

static func hurt_frame(kind: int, elapsed: float, duration: float) -> int:
	return clampi(kind,0,2)*4+clampi(int(elapsed/maxf(duration,0.01)*4.0),0,3)

static func fall_frame(f: Node2D) -> int:
	if not f.grounded():
		if f.fall_age < 0.22: return 0
		if f.velocity.y < 0.0: return 1
		return 2 if f.fall_age < 0.34 else 3
	if f.ground_age < 0.075: return 4
	if f.ground_age < 0.15: return 5
	if f.knocked_out: return 6 if f.ground_age < 0.28 else 7
	if f.down_time > 0.39: return 6
	if f.down_time > 0.29: return 8
	if f.down_time > 0.18: return 9
	if f.down_time > 0.07: return 10
	return 11

static func state_for(f: Node2D) -> Dictionary:
	if f.is_hurt_animating():
		var duration: float = minf(f.hurt_duration,4.0/24.0) if f.falling else f.hurt_duration
		return {"sheet":"hurt","frame":hurt_frame(f.hurt_kind,f.hurt_age,duration),"direction":f.hurt_facing}
	if f.falling or f.knocked_out or f.down_time > 0.0:
		return {"sheet":"fall","frame":fall_frame(f),"direction":f.fall_facing}
	return {}

static func draw(f: Node2D, state: Dictionary) -> void:
	var data := frame_data(state["sheet"],state["frame"])
	var region: Rect2 = data["region"]
	var pivot: Vector2 = data["pivot"]
	var factor: float = data["scale"]
	var direction: float = state["direction"]
	var bounds: Rect2 = data["bounds"]
	var half_width := bounds.size.x*factor*0.5
	var center: float = f.position.x+(bounds.get_center().x-pivot.x)*factor*direction
	var correction := clampf(center,f.arena_left-72.0+half_width,f.arena_right+72.0-half_width)-center
	f.draw_set_transform(Vector2(correction,0),0.0,Vector2(direction,1.0))
	f.draw_texture_rect_region(TEXTURES[state["sheet"]],Rect2(-pivot*factor,region.size*factor),region,Color(1.0,0.78,0.64) if f.flash > 0.0 else Color.WHITE)
