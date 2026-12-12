@tool
extends Node2D
## Prancha de aprovação. Não altera a cena principal nem o combate.
const ATLAS := [preload("res://assets/fighters/degustador/drafts/crouch-atlas-v1.png"),preload("res://assets/fighters/doug-xbox/drafts/crouch-atlas-v1.png")]
var font: Font = ThemeDB.fallback_font
var poses: Array[Dictionary] = []
var frames: int = 0

func _ready() -> void:
	var cutout := ShaderMaterial.new()
	cutout.shader = preload("res://scripts/sprite_cutout.gdshader")
	material = cutout
	for identity in range(2):
		var image: Image = ATLAS[identity].get_image()
		var common_scale: float = 1.0
		for index in [0,5]:
			var cell := Rect2i((index%3)*image.get_width()/3,(index/3)*image.get_height()/2,image.get_width()/3,image.get_height()/2)
			var minimum := Vector2i(cell.size.x,cell.size.y)
			var maximum := Vector2i.ZERO
			for y in range(2,cell.size.y-2,2):
				for x in range(2,cell.size.x-2,2):
					if image.get_pixel(cell.position.x+x,cell.position.y+y).a > 0.75:
						minimum.x = mini(minimum.x,x)
						minimum.y = mini(minimum.y,y)
						maximum.x = maxi(maximum.x,x)
						maximum.y = maxi(maximum.y,y)
			var bounds := Rect2(Vector2(minimum),Vector2(maximum-minimum+Vector2i.ONE))
			if index == 0:
				common_scale = 339.0/bounds.size.y
			poses.append({"identity":identity,"region":Rect2(cell),"bounds":bounds,"scale":common_scale})
	queue_redraw()

func text(value: String, at: Vector2, size: int = 16, color: Color = Color("31432d")) -> void:
	draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("fbfcf8"))
	text("AGACHAMENTO  /  POSES PARA APROVAÇÃO",Vector2(36,48),27)
	text("Em duplas: 24 fps · cada desenho por 2 quadros · 12 poses por segundo",Vector2(36,80),15,Color("728168"))
	text("DEGUSTADOR DA NOITE",Vector2(64,145),22,Color("af7c30"))
	text("DOUG XBOX",Vector2(724,145),22,Color("528a3d"))
	draw_line(Vector2(640,120),Vector2(640,663),Color("e1e7db"),1)
	for index in range(poses.size()):
		var pose: Dictionary = poses[index]
		var identity: int = pose["identity"]
		var right := index%2
		var root := Vector2(174+identity*640+right*285,590)
		var bounds: Rect2 = pose["bounds"]
		var region: Rect2 = pose["region"]
		var factor: float = pose["scale"]
		var pivot := Vector2(bounds.get_center().x,bounds.end.y)
		draw_texture_rect_region(ATLAS[identity],Rect2(root-pivot*factor,region.size*factor),region)
		draw_line(root+Vector2(-125,1),root+Vector2(125,1),Color("bac7b0"),1)
		text("INÍCIO · EM PÉ" if right == 0 else "FIM · AGACHADO",root+Vector2(-100,47),15)
	text("Aguardando aprovação das poses antes de aplicar a animação à partida.",Vector2(36,692),14,Color("728168"))

func _process(_dt: float) -> void:
	if Engine.is_editor_hint():
		return
	if "--capture" in OS.get_cmdline_user_args():
		frames += 1
		if frames == 12:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://preview-crouch-keyframes.png")
			get_tree().quit()
