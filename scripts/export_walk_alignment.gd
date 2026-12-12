extends SceneTree
const WalkCycle = preload("res://scripts/walk_cycle.gd")

func _initialize() -> void:
	for identity in range(2):
		WalkCycle.build_alignment(identity)
		var values := []
		for frame in range(8):
			var data: Dictionary = WalkCycle.frame_data(identity,frame)
			var region: Rect2 = data["region"]
			var pivot: Vector2 = data["pivot"]
			var bounds: Rect2 = data["bounds"]
			values.append([region.position.x,region.position.y,region.size.x,region.size.y,pivot.x,pivot.y,data["scale"],bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y])
		var path := "res://assets/fighters/%s/walk-alignment.json" % ("degustador" if identity == 0 else "doug-xbox")
		var file := FileAccess.open(path,FileAccess.WRITE)
		file.store_string(JSON.stringify(values,"\t"))
		file.close()
		print("Alinhamento salvo: ",path)
	quit()
