extends Node2D
const Art = preload("res://scripts/victory_art.gd")
const WalkCycle = preload("res://scripts/walk_cycle.gd")
const IdleCycle = preload("res://scripts/idle_animation.gd")
const DougArt = preload("res://scripts/doug_victory_art.gd")
const TIGER_LOGO = preload("res://assets/fighters/gustavo-tigre/logo.png")
const CAR_PARK: float = 820.0
const GROUND: float = 610.0
const DURATION: float = 6.6
var active: bool = false
var car_mode: bool = false
var gaming_mode: bool = false
var retreat_direction: float = -1.0
var gaming_point := Vector2(320,610)
var age: float = 0.0
var title: String = ""
var actor: ArenaFighter
var actor_was_visible: bool = true
var start_point := Vector2(390,560)

func _ready() -> void:
	var cutout := ShaderMaterial.new()
	cutout.shader = preload("res://scripts/sprite_cutout.gdshader")
	material = cutout
	Art.frame_data("car",0)
	Art.frame_data("boarding",0)
	DougArt.frame_data(0)

func begin(winning_actor: ArenaFighter, name_text: String, screen_point: Vector2, rival_x: float = 640.0) -> void:
	reset()
	active = true
	age = 0.0
	title = name_text
	actor = winning_actor
	car_mode = is_instance_valid(actor) and actor.identity == 0
	gaming_mode = is_instance_valid(actor) and actor.identity == 1
	start_point = screen_point
	retreat_direction = -1.0 if screen_point.x <= rival_x else 1.0
	var target_x := clampf(screen_point.x+retreat_direction*220.0,180.0,1100.0)
	target_x = minf(screen_point.x,target_x) if retreat_direction < 0 else maxf(screen_point.x,target_x)
	gaming_point = Vector2(target_x,GROUND)
	if car_mode or gaming_mode:
		actor_was_visible = actor.visible
		actor.hide()
	queue_redraw()

func reset() -> void:
	if (car_mode or gaming_mode) and is_instance_valid(actor):
		actor.visible = actor_was_visible
	if is_instance_valid(actor) and actor.identity in [4,5,6,7]:
		actor.victory_pose_age = -1.0
		actor.queue_redraw()
	actor = null
	active = false
	car_mode = false
	gaming_mode = false
	age = 0.0
	title = ""
	queue_redraw()

func advance(dt: float) -> void:
	if active:
		age += dt
		if is_instance_valid(actor) and actor.identity in [4,5,6,7]:
			actor.victory_pose_age = age
			actor.queue_redraw()
		queue_redraw()

func phase() -> String:
	if not active:
		return "none"
	if gaming_mode:
		if age < 0.4:
			return "celebrate"
		if age < 1.9:
			return "retreat"
		if age < 2.9:
			return "summon_setup"
		if age < 3.6:
			return "sit"
		if age < 4.4:
			return "controller"
		return "gaming"
	if not car_mode:
		return "name"
	if age < 0.5:
		return "celebrate"
	if age < 2.0:
		return "arrival"
	if age < 3.4:
		return "approach"
	if age < 4.6:
		return "boarding"
	if age < 5.0:
		return "door_closed"
	return "departure" if age < DURATION else "done"

func doug_frame() -> int:
	# Tempo em duplas, sem interpolação entre desenhos.
	var tick := floorf((age+0.00001)/DougArt.HOLD_TIME)*DougArt.HOLD_TIME
	if tick < 2.4:
		return 0
	if tick < 2.9:
		return 1
	if tick < 3.25:
		return 2
	if tick < 3.9:
		return 3
	if tick < 4.4:
		return 4
	return 5

func doug_position() -> Vector2:
	var progress := clampf((age-0.4)/1.5,0.0,1.0)
	return start_point.lerp(gaming_point,progress)

func doug_walk_frame() -> int:
	var tick := floorf((age+0.00001)/DougArt.HOLD_TIME)*DougArt.HOLD_TIME
	var progress := clampf((tick-0.4)/1.5,0.0,1.0)
	return posmod(floori(start_point.distance_to(gaming_point)*progress/200.0*8.0),8)

func draw_doug_victory() -> void:
	if age < 0.4:
		draw_sprite(IdleCycle.ATLASES[1],IdleCycle.frame_data(1,IdleCycle.frame_index(age)),start_point,1.0,1.0,-retreat_direction)
	elif age < 1.9:
		var at := doug_position()
		var frame := doug_walk_frame()
		draw_sprite(WalkCycle.ATLASES[1],WalkCycle.frame_data(1,frame),at,1.0,1.0,retreat_direction)
	else:
		# TV fica voltada para o centro da arena e o Doug senta do lado externo.
		draw_sprite(DougArt.ATLAS,DougArt.frame_data(doug_frame()),gaming_point,1.0,1.0,-retreat_direction)
		if age < 2.9:
			var effect_age := floorf(age*12.0)/12.0
			for index in range(12):
				var point := gaming_point+Vector2(-retreat_direction*(30.0+index*32.0),-40.0-fposmod(index*39.0+effect_age*140.0,240.0))
				draw_line(point-Vector2(4,0),point+Vector2(4,0),Color("95ff73"),2.0,true)
				draw_line(point-Vector2(0,4),point+Vector2(0,4),Color("95ff73"),2.0,true)

func car_frame() -> int:
	if age < 2.0:
		return 0
	if age < 3.75:
		return 1
	return 2 if age < 4.6 else 3

func car_position() -> Vector2:
	var x := CAR_PARK
	if age < 2.0:
		var progress := clampf((age-0.5)/1.5,0.0,1.0)
		x = lerpf(-500.0,CAR_PARK,1.0-pow(1.0-progress,3.0))
	elif age >= 5.0:
		var progress := clampf((age-5.0)/(DURATION-5.0),0.0,1.0)
		x = lerpf(CAR_PARK,1800.0,progress*progress)
	return Vector2(x,GROUND)

func draw_sprite(texture: Texture2D, data: Dictionary, at: Vector2, factor: float = 1.0, alpha: float = 1.0, facing: float = 1.0) -> void:
	var scale_factor: float = data["scale"]*factor
	var region: Rect2 = data["region"]
	var pivot: Vector2 = data["pivot"]
	draw_set_transform(at,0.0,Vector2(facing,1.0))
	draw_texture_rect_region(texture,Rect2(-pivot*scale_factor,region.size*scale_factor),region,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)

func draw_actor() -> void:
	if age >= 3.75:
		return
	if age < 2.1:
		var frame := IdleCycle.frame_index(age)
		draw_sprite(IdleCycle.ATLASES[0],IdleCycle.frame_data(0,frame),start_point,1.0,1.0,actor.facing if is_instance_valid(actor) else 1.0)
	elif age < 3.4:
		var progress := clampf((age-2.1)/1.3,0.0,1.0)
		var at := start_point.lerp(Vector2(CAR_PARK-110.0,GROUND),progress)
		var distance := start_point.distance_to(at)
		var frame := posmod(floori(distance/200.0*8.0),8)
		var direction := 1.0 if CAR_PARK-110.0 >= start_point.x else -1.0
		draw_sprite(WalkCycle.ATLASES[0],WalkCycle.frame_data(0,frame),at,1.0,1.0,direction)
	else:
		var progress := clampf((age-3.4)/0.8,0.0,1.0)
		var pose_time := floorf(maxf(0.0,age-3.4)*12.0+0.00001)/12.0
		var frame := clampi(floori(pose_time*6.0+0.00001),0,3)
		var at := Vector2(CAR_PARK-110.0,GROUND).lerp(Vector2(CAR_PARK-10.0,GROUND-45.0),progress)
		draw_sprite(Art.BOARDING,Art.frame_data("boarding",frame),at,lerpf(1.0,0.7,progress),1.0 if progress < 0.75 else 1.0-(progress-0.75)*2.0)

func draw_wheels(at: Vector2) -> void:
	if age < 0.5 or (age >= 2.0 and age < 5.0) or age >= DURATION:
		return
	for offset in [Vector2(-278,-62),Vector2(75,-59)]:
		var center: Vector2 = at+offset
		for index in range(5):
			var angle := age*22.0+index*TAU/5.0
			draw_line(center,center+Vector2(cos(angle)*19,sin(angle)*24),Color("a5adb8"),2.0,true)

func draw_gold_name() -> void:
	var font := ThemeDB.fallback_font
	var size := 40
	var width := font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var at := Vector2(640-width*0.5,185)
	draw_string_outline(font,at+Vector2(0,3),title,HORIZONTAL_ALIGNMENT_LEFT,-1,size,9,Color("2d1a13"))
	draw_string_outline(font,at,title,HORIZONTAL_ALIGNMENT_LEFT,-1,size,2,Color("a06514"))
	draw_string(font,at,title,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("ffd361"))
	var caption := "EMPATE" if title == "EMPATE" else "VENCEDOR"
	if title != "EMPATE":
		var caption_width := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
		draw_string_outline(font,Vector2(640-caption_width*0.5,145),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15,4,Color("211b22"))
		draw_string(font,Vector2(640-caption_width*0.5,145),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ffe8ac"))
	var hint := "R / A · REVANCHE     TAB / VIEW · PERSONAGENS"
	var hint_width := font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
	draw_string_outline(font,Vector2(640-hint_width*0.5,213),hint,HORIZONTAL_ALIGNMENT_LEFT,-1,12,4,Color("211b22"))
	draw_string(font,Vector2(640-hint_width*0.5,213),hint,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("ffe8ac"))
	for side in [-1.0,1.0]:
		var center := Vector2(640+side*(width*0.5+30.0),170)
		var length := 7.0+sin(age*4.0)*2.0
		draw_line(center-Vector2(length,0),center+Vector2(length,0),Color("ffde85"),2.0,true)
		draw_line(center-Vector2(0,length),center+Vector2(0,length),Color("ffde85"),2.0,true)

func _draw() -> void:
	if not active:
		return
	if car_mode:
		var at := car_position()
		if age < 3.75:
			draw_sprite(Art.CAR,Art.frame_data("car",car_frame()),at)
			draw_wheels(at)
			draw_actor()
		else:
			draw_actor()
			draw_sprite(Art.CAR,Art.frame_data("car",car_frame()),at)
			draw_wheels(at)
	if gaming_mode:
		draw_doug_victory()
	if is_instance_valid(actor) and actor.identity == 7:
		draw_texture_rect(TIGER_LOGO,Rect2(582,10,116,116),false)
	draw_gold_name()
