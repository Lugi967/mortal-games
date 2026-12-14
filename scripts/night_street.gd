@tool
extends Node2D
## Cenário desenhado em camadas; o relógio é conduzido pelo combate.
const ART = preload("res://assets/arenas/night-street/street-v1.png")
const PunkCrowd = preload("res://scripts/punk_crowd.gd")
const Helicopter = preload("res://scripts/helicopter_delivery.gd")
var progress: float = 0.5
var view_center: float = 1920.0
var view_zoom: float = 0.76
var age: float = 0.0
var courier_x: float = -1000.0
var courier_age: float = -1.0
var courier_drop_xs: Array = []
var delivery_y: float = 275.0
var font: Font = ThemeDB.fallback_font

func line(a: Vector2, b: Vector2, color: Color, width: float) -> void:
	draw_line(a,b,color,width,true)

func sign_text(text: String, at: Vector2, color: Color, size: int = 22) -> void:
	draw_string_outline(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,8,Color(color,0.12))
	draw_string(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("080e20"))
	var size := ART.get_size()*720.0/ART.get_height()
	var offset := -(size.x-1280.0)*clampf(progress,0.0,1.0)
	draw_texture_rect(ART,Rect2(Vector2(offset,0),size),false)
	var camera := view_center
	# Modelos aprovados, com fases, ritmos e espelhamentos variados.
	PunkCrowd.draw(self,age,camera,view_zoom)
	# Barreira separa a torcida da pista de combate.
	line(Vector2(0,502),Vector2(1280,502),Color("101725"),6)
	line(Vector2(0,519),Vector2(1280,519),Color("101725"),4)
	for i in range(39):
		var x := (i*110.0-camera)*view_zoom+640.0
		line(Vector2(x,498),Vector2(x,530),Color("141d2e"),5)
	if courier_age >= 0.0:
		Helicopter.draw(self,courier_x,courier_age,camera,view_zoom)
	# Chuva diagonal leve e giroflex distante durante a passagem de uma viatura.
	for i in range(75):
		var at := Vector2(fposmod(i*91.0-age*85.0,1320.0),fposmod(i*57.0+age*370.0,720.0))
		line(at,at+Vector2(-4,12),Color(0.6,0.74,0.9,0.12),1)
	var patrol := fposmod(age,24.0)
	if patrol > 18.0 and patrol < 22.0:
		var glow := Color(0.15,0.35,1.0,0.045) if sin(age*14) > 0 else Color(1.0,0.1,0.25,0.045)
		draw_rect(Rect2(0,170,1280,395),glow)
