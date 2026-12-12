extends Control
## Relógio visual independente: só avança nos menus, nunca movimenta o combate.
const BACKGROUND = preload("res://assets/menus/night-city-v1.png")
var age: float = 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	age += dt
	queue_redraw()

func _draw() -> void:
	draw_texture_rect(BACKGROUND,Rect2(0,0,1280,720),false)
	# Nuvens finas passam diante da lua e das torres, mantendo o fundo estável.
	for index in range(5):
		var x := fposmod(age*(4.0+index)+index*310.0,1680.0)-200.0
		var y := 36.0+index*33.0
		draw_set_transform(Vector2(x,y),0,Vector2(4.0,0.5))
		draw_circle(Vector2.ZERO,42,Color(0.09,0.2,0.36,0.14))
	draw_set_transform(Vector2.ZERO)
	for index in range(7):
		var lamp := Vector2(645+index*75,205+posmod(index*37,140))
		var brightness := 0.18+0.13*sin(age*0.8+index*1.7)
		draw_rect(Rect2(lamp,Vector2(3,5)),Color(1,0.75,0.3,brightness))
	for index in range(3):
		var x: float = [144.0,638.0,1121.0][index]
		for line in range(6):
			var width := 16.0+sin(age*1.7+line+index)*8.0+line*7.0
			draw_line(Vector2(x-width,582+line*9),Vector2(x+width,582+line*9),Color(1,0.58,0.16,0.07+0.035*sin(age*2+line)),1,true)