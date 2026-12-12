extends SceneTree
var checks: int = 0
var failures: int = 0
var arena

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func setup() -> void:
	for prefix in ["p1_","p2_"]:
		for action in ["sword","grab","left","right","guard","duck"]:
			Input.action_release(prefix+action)
	arena.start_match(1,0,false)
	arena.p1.position.x = 1700
	arena.p2.position.x = 1830
	arena.p1.skill_charge = 100

func simulate(seconds: float) -> void:
	for step in range(ceili(seconds*120.0)):
		arena._physics_process(1.0/120.0)

func equip() -> void:
	arena.p1.toggle_sword()
	simulate(0.5)

func run() -> void:
	arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	setup()
	for kind in ["summon","combat"]:
		var texture: Texture2D = arena.p1.SwordAnimation.SUMMON if kind == "summon" else arena.p1.SwordAnimation.COMBAT
		check(texture.get_image().get_pixel(4,4).a < 0.4,"Espada possui fundo transparente")
		for frame in range(6 if kind == "summon" else 12):
			var data: Dictionary = arena.p1.SwordAnimation.frame_data(kind,frame)
			check(data["bounds"].size.y > 100,"Pose armada completa")
			check(data["scale"] == arena.p1.SwordAnimation.frame_data(kind,0)["scale"],"Escala constante em cada atlas")
	check(not arena.p2.toggle_sword(),"Degustador não invoca espada do Doug")
	arena.p1.skill_charge = 0
	check(not arena.p1.toggle_sword(),"Sem energia não ativa espada")
	arena.p1.skill_charge = 100
	check(arena.p1.toggle_sword() and arena.p1.skill_charge == 100,"Ativar não cobra taxa fixa")
	check(arena.p1.illustrated_pose() == "sword_summon" and not arena.p1.begin_attack("punch_light"),"Invocação tem animação própria e impede golpe prematuro")
	for tick in range(6):
		var remaining: float = arena.p1.SwordAnimation.SUMMON_TIME-tick/12.0
		check(arena.p1.SwordAnimation.summon_frame(remaining) == arena.p1.SwordAnimation.summon_frame(remaining-1.0/24.0),"Invocação mantém desenhos em duplas")
	simulate(0.5)
	check(arena.p1.sword_active and arena.p1.sword_summon_time == 0 and arena.p1.illustrated_pose() == "sword","Após meio segundo mantém espada equipada")
	check(is_equal_approx(arena.p1.skill_charge,95),"Invocação consome cinco por cento em meio segundo")
	simulate(0.5)
	check(is_equal_approx(arena.p1.skill_charge,90),"Consumo contínuo de dez por cento por segundo")
	arena.p1.begin_attack("punch_light")
	simulate(0.5)
	check(is_equal_approx(arena.p2.health,491.2),"Soco de oito passa a oito vírgula oito com espada")
	check(is_equal_approx(arena.p1.skill_charge,100-arena.p1.sword_age*10),"Dano de espada não reabastece barra")
	check(arena.Moves.get_move("punch_light")["damage"] == 8,"Bônus não altera banco de golpes permanentemente")
	check(arena.p1.toggle_sword() and not arena.p1.sword_active,"Segundo comando desliga espada")
	var before: float = arena.p1.skill_charge
	simulate(0.5)
	check(arena.p1.skill_charge == before,"Desligada para de consumir")
	setup()
	equip()
	Input.action_press("p2_guard")
	arena._physics_process(0.01)
	arena.p1.begin_attack("punch_light")
	simulate(0.5)
	check(is_equal_approx(arena.p2.health,500-8.8*0.12),"Defesa reduz dano já aumentado em dez por cento")
	check(is_equal_approx(arena.p1.skill_charge,100-arena.p1.sword_age*10),"Golpe armado bloqueado também não recarrega")
	setup()
	arena.p1.skill_charge = 6
	equip()
	simulate(0.1)
	check(arena.p1.skill_charge == 0 and not arena.p1.sword_active,"Ao zerar barra desliga automaticamente")
	check(not arena.p1.toggle_sword(),"Não reativa sem energia restante")
	setup()
	equip()
	arena.p1.begin_attack("punch_light")
	arena.p1.stop_sword()
	simulate(0.5)
	check(arena.p2.health == 492,"Golpe após desligar volta ao dano normal")
	setup()
	equip()
	before = arena.p1.skill_charge
	arena.toggle_pause()
	simulate(1.0)
	check(arena.p1.skill_charge == before,"Pausa congela consumo da espada")
	arena.toggle_pause()
	simulate(0.1)
	check(arena.p1.skill_charge < before,"Retomar continua consumo")
	arena.p1.receive_hit(8,-1,false)
	check(arena.p1.sword_active and arena.p1.illustrated_pose() == "hurt","Espada completa continua ativa durante reação de dor")
	arena.p1.receive_hit(500,-1,false)
	check(not arena.p1.sword_active,"Nocaute desativa espada")
	setup()
	arena.p1.toggle_sword()
	arena.p1.receive_hit(8,-1,false)
	check(not arena.p1.sword_active,"Golpe interrompe invocação ainda em formação")
	setup()
	Input.action_press("p1_sword")
	arena._physics_process(0.01)
	check(arena.p1.sword_active and arena.p1.attack_time == 0,"Comando de espada não vira agarrão")
	Input.action_release("p1_sword")
	await process_frame
	setup()
	arena.gamepads.slots[0] = 2
	arena.gamepads.rebuild_bindings()
	var press := InputEventJoypadButton.new()
	press.device = 2
	press.button_index = JOY_BUTTON_RIGHT_STICK
	press.pressed = true
	Input.parse_input_event(press)
	await process_frame
	arena._physics_process(0.01)
	check(arena.p1.sword_active and arena.p1.attack_time == 0,"RS do Xbox invoca espada sem agarrar")
	press.pressed = false
	Input.parse_input_event(press)
	await process_frame
	press.pressed = true
	Input.parse_input_event(press)
	await process_frame
	arena._physics_process(0.01)
	check(not arena.p1.sword_active,"Pressionar RS novamente desativa")
	press.pressed = false
	Input.parse_input_event(press)
	await process_frame
	arena.gamepads.slots[0] = -1
	arena.gamepads.rebuild_bindings()
	setup()
	equip()
	arena.reset_match()
	check(not arena.p1.sword_active and arena.p1.sword_summon_time == 0 and arena.p1.skill_charge == 0,"Revanche limpa espada e energia")
	arena.demo_move("special_sword")
	check(arena.p1.identity == 1 and arena.p1.sword_active,"F2 permite testar invocação")
	arena.queue_free()
	await process_frame
	print("ESPADA: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
