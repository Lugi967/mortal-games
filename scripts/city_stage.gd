@tool
extends Node2D
## Panorama opaco independente do HUD; deslocamento acompanha a câmera da arena.
const ART = preload("res://assets/arenas/city/city-v1.png")
var progress: float = 0.0

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("373b61"))
	var size := ART.get_size()*720.0/ART.get_height()
	var offset := -(size.x-1280.0)*clampf(progress,0.0,1.0)
	draw_texture_rect(ART,Rect2(Vector2(offset,0),size),false)
