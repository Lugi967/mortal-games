@tool
extends Node2D
## Prancha das três poses pedidas. Abrir a cena e executar com F6.
var font: Font = ThemeDB.fallback_font
var frames: int = 0
const POSES := ["punch", "kick", "jump"]
const TITLES := ["01  /  SOCO", "02  /  CHUTE", "03  /  SALTO"]

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("fdfdfb"))
	draw_string(font, Vector2(40, 54), "DOUG XBOX", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("203024"))
	draw_string(font, Vector2(40, 80), "POSES DO PERSONAGEM  /  MODELO OFICIAL CARTOON", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("6c806c"))
	for i in range(3):
		var texture: Texture2D = ArenaFighter.DOUG_ART[POSES[i]]
		var size := texture.get_size()
		var factor := 440.0 / (size.y - 20.0)
		var dimensions := size * factor
		var x: float = [35.0, 395.0, 915.0][i]
		var width: float = 480.0 if i == 1 else 330.0
		draw_texture_rect(texture, Rect2(Vector2(x + (width - dimensions.x) * 0.5, 160.0), dimensions), false)
		draw_line(Vector2(x, 642), Vector2(x + width, 642), Color("d9e3d6"), 1)
		draw_string(font, Vector2(x, 674), TITLES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("4c8e38"))

func _process(_dt: float) -> void:
	if Engine.is_editor_hint():
		return
	if "--capture" in OS.get_cmdline_user_args():
		frames += 1
		if frames == 12:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://preview-doug-poses.png")
			get_tree().quit()
