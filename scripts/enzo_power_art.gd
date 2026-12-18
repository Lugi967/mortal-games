@tool
extends RefCounted
const Cut = preload("res://scripts/enzo_reactions.gd")
const Power = preload("res://scripts/enzo_power.gd")
const TEXTURES := [preload("res://assets/fighters/enzo-games/power-combat-atlas-v1.png"),preload("res://assets/fighters/enzo-games/power-special-atlas-v1.png"),preload("res://assets/fighters/enzo-games/fire-throw-atlas-v1.png")]
static var cache: Dictionary = {}

static func prewarm() -> void:
	frame_data(0,0)
	frame_data(1,0)
	frame_data(2,0)

static func throw_frame(age: float) -> int:
	if age < Power.RELEASE_TIME:
		return clampi(floori(age/Power.RELEASE_TIME*4.0),0,3)
	return 4+clampi(floori((age-Power.RELEASE_TIME)/(Power.THROW_DURATION-Power.RELEASE_TIME)*4.0),0,3)

static func frame_data(sheet: int, index: int) -> Dictionary:
	if not cache.has(sheet):
		var image: Image = TEXTURES[sheet].get_image()
		var row_count := 2 if sheet == 2 else 4
		var rows := [0]
		for row in range(1,row_count): rows.append(Cut.separator(image,floori(float(row)*image.get_height()/row_count),int(image.get_height()*0.035),0,image.get_width(),false))
		rows.append(image.get_height())
		var frames: Array[Dictionary] = []
		for row in range(row_count):
			var cols := [0]
			for col in range(1,4): cols.append(Cut.separator(image,floori(float(col)*image.get_width()/4.0),int(image.get_width()*0.035),rows[row],rows[row+1],true))
			cols.append(image.get_width())
			for col in range(4):
				var cell := Rect2i(cols[col],rows[row],cols[col+1]-cols[col],rows[row+1]-rows[row])
				var low := cell.size
				var high := Vector2i.ZERO
				for y in range(cell.size.y):
					for x in range(cell.size.x):
						if image.get_pixel(cell.position.x+x,cell.position.y+y).a > 0.6:
							low = low.min(Vector2i(x,y))
							high = high.max(Vector2i(x,y))
				frames.append({"region":Rect2(cell),"bounds":Rect2(Vector2(low),Vector2(high-low+Vector2i.ONE))})
		var reference: Dictionary = frames[7 if sheet == 2 else (0 if sheet == 0 else 3)]
		var base: Rect2 = reference["bounds"]
		var factor := 339.0/base.size.y
		var pivot_x := base.get_center().x+base.size.x*0.08
		for data in frames:
			data["scale"] = factor
			data["pivot"] = Vector2(pivot_x,data["bounds"].end.y)
		cache[sheet] = frames
	return cache[sheet][clampi(index,0,cache[sheet].size()-1)]

static func pose_for(f: Node2D) -> Vector2i:
	var form = f.enzo_form
	if f.is_hurt_animating(): return Vector2i(1,12 if f.hurt_kind == 0 else 13)
	if f.falling or f.down_time > 0.0:
		return Vector2i(1,14 if not f.grounded() else (15 if f.down_time > 0.22 else 9))
	if form.transform_left > 0.0: return Vector2i(1,clampi(int((1.0-form.transform_left/0.8)*4.0),0,3))
	if form.throw_age >= 0.0:
		return Vector2i(2,throw_frame(form.throw_age))
	if f.guard or f.block_age < 4.0/24.0: return Vector2i(1,11 if f.crouch or f.block_low and f.block_age < 4.0/24.0 else 10)
	if f.attack_time > 0.0:
		var kick: bool = f.move.get("pose","") in ["kick","spin","air_kick","knee","sweep","slide","descend"]
		var elapsed: float = f.attack_duration-f.attack_time
		var phase := 0 if elapsed < f.move["startup"] else (1 if elapsed < f.move["startup"]+f.move["active"] else (2 if f.attack_time > f.move["recovery"]*0.5 else 3))
		return Vector2i(0,(12 if kick else 8)+phase)
	if not f.grounded(): return Vector2i(1,8)
	if f.crouch or f.crouch_time > 0.0: return Vector2i(1,9)
	if f.walking: return Vector2i(0,4+clampi(int(f.walk_phase*4.0),0,3))
	return Vector2i(0,posmod(int(form.age*6.0),4))

static func draw(f: Node2D) -> void:
	var pose := pose_for(f)
	var data := frame_data(pose.x,pose.y)
	var region: Rect2 = data["region"]
	var pivot: Vector2 = data["pivot"]
	var factor: float = data["scale"]
	var direction: float = f.enzo_form.direction if f.enzo_form.throw_age >= 0.0 else f.facing
	if f.is_hurt_animating(): direction = f.hurt_facing
	elif f.falling: direction = f.fall_facing
	f.draw_set_transform(Vector2.ZERO,0,Vector2(direction,1.0))
	f.draw_texture_rect_region(TEXTURES[pose.x],Rect2(-pivot*factor,region.size*factor),region,Color(1,0.78,0.64) if f.flash > 0.0 else Color.WHITE)
