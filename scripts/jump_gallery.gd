extends Node2D
## Prancha dos desenhos iniciais e finais sem modificar os PNGs originais.
const JumpArt = preload("res://scripts/jump_animation.gd")
var frames: int = 0

func _ready() -> void:
	var cutout := ShaderMaterial.new()
	cutout.shader = preload("res://scripts/sprite_cutout.gdshader")
	material = cutout
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("edf1f6"))
	var font := ThemeDB.fallback_font
	draw_string(font,Vector2(36,32),"SALTOS / QUADROS INICIAIS E FINAIS",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("182740"))
	for column in range(4):
		draw_string(font,Vector2(145+column*290,65),("DEGUSTADOR" if column < 2 else "DOUG XBOX")+ (" / INÍCIO" if column%2 == 0 else " / POUSO"),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("344966"))
	for row in range(3):
		var baseline := 265.0+row*210.0
		draw_string(font,Vector2(20,baseline-135),["RETO","FRENTE","TRÁS"][row],HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("344966"))
		for column in range(4):
			var identity := column/2
			var data: Dictionary = JumpArt.frame_data(identity,row*4+(0 if column%2 == 0 else 3))
			var factor: float = data["scale"]*0.49
			var region: Rect2 = data["region"]
			var pivot: Vector2 = data["pivot"]
			var center := Vector2(235+column*290,baseline)
			draw_line(center+Vector2(-100,2),center+Vector2(100,2),Color("a5b5c9"),1.0)
			var direction := -1.0 if identity == 0 and row == 2 else 1.0
			draw_set_transform(center,0.0,Vector2(direction,1.0))
			draw_texture_rect_region(JumpArt.ATLASES[identity],Rect2(-pivot*factor,region.size*factor),region)
			draw_set_transform(Vector2.ZERO)

func _process(_dt: float) -> void:
	if "--capture" not in OS.get_cmdline_user_args():
		return
	frames += 1
	if frames >= 8:
		set_process(false)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://preview-jump-start-end.png")
		get_tree().quit()
