extends RefCounted
## Detecta bordas, sem repetir comandos enquanto as direções ficam pressionadas.
const WINDOW: float = 0.45
var clock: float = 0.0
var down_at: float = -10.0
var previous_down: bool = false
var previous_axis: float = 0.0

func reset() -> void:
	clock = 0.0
	down_at = -10.0
	previous_down = false
	previous_axis = 0.0

func update(dt: float, down: bool, axis: float) -> Dictionary:
	clock += dt
	var result := {}
	var down_edge := down and not previous_down
	var direction := signf(axis) if absf(axis) > 0.3 else 0.0
	var side_edge := direction != 0.0 and direction != previous_axis
	if side_edge and not down_edge and clock-down_at > 0.00001 and clock-down_at <= WINDOW:
		result = {"kind":"gun","direction":direction}
		down_at = -10.0
	if down_edge:
		down_at = clock
	previous_down = down
	previous_axis = direction
	return result
