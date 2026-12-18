extends Node2D
var fighter: Node2D

func _draw() -> void:
	if not is_instance_valid(fighter) or not fighter.enzo_form.active: return
	var form = fighter.enzo_form
	var age: float = form.age
	var transforming: bool = form.transform_left > 0.0
	var strength := 1.15 if transforming else 1.0
	# Chamas longas e transparentes atrás do corpo, sem esconder a silhueta.
	for layer in range(3):
		var points := PackedVector2Array()
		var width := 130.0-layer*23.0
		var height := 355.0-layer*20.0
		points.append(Vector2(-width*0.75,0))
		for i in range(25):
			var angle := PI-float(i)*PI/24.0
			var flicker := sin(age*10.0+i*2.7+layer)*12.0+sin(age*17.0+i)*6.0
			var spike := 1.0+(0.12 if i%2 == 0 else -0.05)+flicker/height
			points.append(Vector2(cos(angle)*width*spike,-sin(angle)*height*spike))
		points.append(Vector2(width*0.75,0))
		var color: Color = [Color(1.0,0.39,0.02,0.28),Color(1.0,0.74,0.06,0.32),Color(1.0,0.96,0.56,0.25)][layer]
		color.a *= strength*(0.85+sin(age*7.0)*0.15)
		draw_colored_polygon(points,color)
		if layer == 1: draw_polyline(points,Color(1.0,0.82,0.24,0.35),2,true)
	for i in range(14):
		var y := -fposmod(age*110.0+i*29.0,370.0)
		var x := sin(i*5.1+age)*100.0
		draw_line(Vector2(x,y),Vector2(x+2,y-10),Color(1.0,0.85,0.31,0.55),2,true)
	if not transforming: return
	# Raios ramificados saem do torso. O relógio é o mesmo do combate/pausa.
	var tick := floorf(age*24.0)
	for bolt in range(7):
		var angle := float(bolt)*TAU/7.0+tick*0.055
		var direction := Vector2(cos(angle),sin(angle)*0.80)
		var origin := Vector2(0,-170)
		var points := PackedVector2Array([origin])
		for segment in range(1,6):
			var jag := sin(tick*1.9+bolt*7.3+segment*5.2)*18.0
			points.append(origin+direction*float(segment)*43.0+direction.orthogonal()*jag)
		draw_polyline(points,Color(1.0,0.57,0.08,0.45),9,true)
		draw_polyline(points,Color("fff4b4"),3,true)
		var branch := PackedVector2Array([points[3],points[3]+direction.rotated(0.7)*42.0,points[3]+direction.rotated(0.4)*76.0])
		draw_polyline(branch,Color("fff4b4"),2,true)
