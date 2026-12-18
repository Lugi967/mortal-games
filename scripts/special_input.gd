extends RefCounted
## Detecta bordas, sem repetir comandos enquanto as direções ficam pressionadas.
const WINDOW: float = 0.45
var clock: float = 0.0
var down_at: float = -10.0
var previous_down: bool = false
var previous_axis: float = 0.0
var double_down_at: float = -10.0

func reset() -> void:
	clock = 0.0
	down_at = -10.0
	double_down_at = -10.0
	previous_down = false
	previous_axis = 0.0

func update(dt: float, down: bool, axis: float, wall_button: bool = false, agent: bool = false) -> Dictionary:
	clock += dt
	var result := {}
	var down_edge := down and not previous_down
	var direction := signf(axis) if absf(axis) > 0.3 else 0.0
	var side_edge := direction != 0.0 and direction != previous_axis
	if side_edge and not down_edge and clock-down_at > 0.00001 and clock-down_at <= WINDOW:
		result = {"kind":"gun","direction":direction}
		down_at = -10.0
	if down_edge:
		if clock-down_at <= WINDOW:
			double_down_at = clock
		down_at = clock
		if agent and double_down_at == clock:
			result = {"kind":"hook","direction":0.0}
			down_at = -10.0
	if wall_button:
		if clock-double_down_at <= WINDOW:
			result = {"kind":"wall","direction":0.0}
		# Uma tentativa consome a sequência, inclusive sem energia.
		double_down_at = -10.0
		down_at = -10.0
	previous_down = down
	previous_axis = direction
	return result
