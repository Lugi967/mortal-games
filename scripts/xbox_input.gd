@tool
extends RefCounted
## Atribui o primeiro controle livre a P1 e o segundo a P2.
## Mantém o controle de P2 no seu lado se P1 desconectar.
const ACTIONS := ["left", "right", "jump", "duck", "punch", "kick", "guard", "punch_medium", "punch_heavy", "kick_medium", "kick_heavy", "run", "technique", "grab", "sword", "agent_pad"]
const DEADZONE: float = 0.24
var slots: Array[int] = [-1, -1]

func sync(connected: Array) -> void:
	for index in range(2):
		if slots[index] >= 0 and not connected.has(slots[index]):
			for action in ACTIONS:
				Input.action_release("p%d_%s" % [index + 1, action])
			slots[index] = -1
	for device in connected:
		if slots.has(device):
			continue
		var free := slots.find(-1)
		if free >= 0:
			slots[free] = device
	rebuild_bindings()

func rebuild_bindings() -> void:
	for index in range(2):
		var prefix := "p%d_" % (index + 1)
		for suffix in ACTIONS:
			var action: String = prefix + suffix
			if not InputMap.has_action(action):
				InputMap.add_action(action, DEADZONE)
			InputMap.action_set_deadzone(action, DEADZONE)
			for event in InputMap.action_get_events(action):
				if event is InputEventJoypadButton or event is InputEventJoypadMotion:
					InputMap.action_erase_event(action, event)
		var device := slots[index]
		if device < 0:
			continue
		add_axis(prefix + "left", device, JOY_AXIS_LEFT_X, -1.0)
		add_axis(prefix + "right", device, JOY_AXIS_LEFT_X, 1.0)
		add_axis(prefix + "duck", device, JOY_AXIS_LEFT_Y, 1.0)
		add_axis(prefix + "guard", device, JOY_AXIS_TRIGGER_LEFT, 1.0)
		add_axis(prefix + "kick_heavy", device, JOY_AXIS_TRIGGER_RIGHT, 1.0)
		add_button(prefix + "left", device, JOY_BUTTON_DPAD_LEFT)
		add_button(prefix + "right", device, JOY_BUTTON_DPAD_RIGHT)
		add_button(prefix + "duck", device, JOY_BUTTON_DPAD_DOWN)
		add_button(prefix + "jump", device, JOY_BUTTON_A)
		add_button(prefix + "punch", device, JOY_BUTTON_X)
		add_button(prefix + "kick", device, JOY_BUTTON_B)
		add_button(prefix + "punch_medium", device, JOY_BUTTON_Y)
		add_button(prefix + "agent_pad", device, JOY_BUTTON_Y)
		add_button(prefix + "punch_heavy", device, JOY_BUTTON_RIGHT_SHOULDER)
		add_button(prefix + "kick_medium", device, JOY_BUTTON_LEFT_SHOULDER)
		add_button(prefix + "run", device, JOY_BUTTON_LEFT_STICK)
		add_button(prefix + "grab", device, JOY_BUTTON_RIGHT_STICK)
		add_button(prefix + "sword", device, JOY_BUTTON_RIGHT_STICK)
		add_button(prefix + "technique", device, JOY_BUTTON_DPAD_UP)

func add_button(action: String, device: int, button_index: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = button_index
	InputMap.action_add_event(action, event)

func add_axis(action: String, device: int, axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = device
	event.axis = axis
	event.axis_value = value
	InputMap.action_add_event(action, event)
