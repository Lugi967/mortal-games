@tool
extends RefCounted
## A prancha aprovada tem quatro modelos e seis poses por modelo.
const ATLAS = preload("res://assets/arenas/night-street/punk-crowd-v1.png")
const COLUMNS := 6
const ROWS := 4
const SPACING := 86.0
const SPECTATORS_PER_ROW := 48

static func model_for(index: int, row: int) -> int:
	# Distribuição estável: percorrer o mapa nunca troca a identidade do público.
	return posmod(index*7+floori(index/3.0)+row*11,ROWS)

static func frame_for(age: float, index: int, row: int) -> int:
	var fps := 5.0+float(posmod(index*13+row*7,9))*0.25
	var phase := float(posmod(index*17+row*23,37))*0.13
	return posmod(int(floor((age+phase)*fps)),COLUMNS)

static func draw(c: Node2D, age: float, camera: float, zoom: float) -> void:
	var cell := ATLAS.get_size()/Vector2(COLUMNS,ROWS)
	for row in range(2):
		for index in range(SPECTATORS_PER_ROW):
			var x := (index*SPACING+row*SPACING*0.5-camera)*zoom+640.0
			if x < -100.0 or x > 1380.0:
				continue
			var model := model_for(index,row)
			var frame := frame_for(age,index,row)
			var height := (130.0 if row == 0 else 148.0)+float(posmod(index*5,7)-3)
			var size := Vector2(height*cell.x/cell.y,height)
			var feet := 494.0 if row == 0 else 523.0
			var tint := Color(0.61,0.68,0.8) if row == 0 else Color(0.86,0.88,0.95)
			var facing := -1.0 if posmod(index+row,3) == 0 else 1.0
			c.draw_set_transform(Vector2(x,feet),0.0,Vector2(facing,1))
			# Um pivô fixo por célula conserva os pés apoiados durante o ciclo.
			c.draw_texture_rect_region(ATLAS,Rect2(Vector2(-size.x*0.5,-height*249.0/256.0),size),Rect2(Vector2(frame,model)*cell,cell),tint)
	c.draw_set_transform(Vector2.ZERO)
