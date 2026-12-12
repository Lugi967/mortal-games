@tool
extends Node2D
@export_enum("Degustador", "Doug Xbox") var identity: int = 0
var font: Font = ThemeDB.fallback_font
var frames: int = 0
var compare: bool = false
const NAMES := ["UPPERCUT","SOCO AGACHADO","RASTEIRA","COTOVELADA","JOELHADA","CHUTE GIRATÓRIO","SOCO AÉREO","CHUTE AÉREO","DESCENDENTE","OMBRADA","DESLIZAMENTO","AGARRÃO AÉREO"]

func _ready() -> void:
	var cutout := ShaderMaterial.new()
	cutout.shader = preload("res://scripts/sprite_cutout.gdshader")
	material = cutout
	if "--doug" in OS.get_cmdline_user_args():
		identity = 1
	compare = "--both" in OS.get_cmdline_user_args()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("fbfcf8"))
	draw_string(font,Vector2(35,45),("DEGUSTADOR × DOUG" if compare else ("DEGUSTADOR" if identity == 0 else "DOUG XBOX")) + "  /  NOVAS POSES",HORIZONTAL_ALIGNMENT_LEFT,-1,26,Color("28352a"))
	draw_string(font,Vector2(35,72),"LINHA 1: DEGUSTADOR · LINHA 2: DOUG XBOX · POSES DE COMBATE" if compare else "12 FAMÍLIAS VISUAIS PARA OS NOVOS GOLPES · IMAGEGEN + GODOT",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("6a7b60"))
	for index in range(12):
		var sheet: Texture2D = ArenaFighter.ADVANCED_ART[index/6 if compare else identity][0 if compare else index/6]
		var cell := sheet.get_size()/Vector2(3,2)
		var at := Vector2(30 + (index%6)*207,110+(index/6)*290)
		var region := Rect2(Vector2(index%3,(index%6)/3)*cell,cell)
		region.position += Vector2(24,8)*cell/Vector2(512,512)
		region.size -= Vector2(48,16)*cell/Vector2(512,512)
		draw_texture_rect_region(sheet,Rect2(at,Vector2(195,230)),region)
		draw_string(font,at+Vector2(0,254),NAMES[index%6 if compare else index],HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("597d43"))

func _process(_dt: float) -> void:
	if Engine.is_editor_hint():
		return
	if "--capture" in OS.get_cmdline_user_args():
		frames += 1
		if frames == 12:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://preview-moves-%s.png" % ("both" if compare else ("degustador" if identity == 0 else "doug")))
			get_tree().quit()
