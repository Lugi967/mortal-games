extends Node2D
const BreadArt = preload("res://scripts/bread_art.gd")
var waves: Array[Dictionary] = []

func _ready() -> void:
	# A onda recebe o mesmo recorte de alpha do personagem. O HUD não usa shader.
	var cutout := ShaderMaterial.new()
	cutout.shader = preload("res://scripts/sprite_cutout.gdshader")
	material = cutout

func _draw() -> void:
	for wave in waves:
		var at: Vector2 = wave["origin"]+Vector2(wave["direction"]*minf(300.0,wave["age"]*1200.0),0)
		draw_set_transform(at,0.0,Vector2(wave["direction"],1.0))
		BreadArt.draw_pose(self,"special",5,0.0)
	draw_set_transform(Vector2.ZERO)
