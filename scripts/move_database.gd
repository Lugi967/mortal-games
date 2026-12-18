@tool
extends RefCounted
## Catálogo único: mecânica, desenho, nome e comando dos 35 movimentos.
# id, nome, grupo, pose, dano, preparação, ativo, recuperação, alcance,
# altura da caixa, impulso horizontal, impulso vertical, derruba, avanço, tipo.
const SPECS := [
	["punch_light","Soco leve",0,"punch",8,0.12,0.14,0.12,155,-270,420,0,false,0,"high"],
	["punch_medium","Soco médio",0,"punch",12,0.17,0.15,0.19,175,-265,650,-100,false,0,"high"],
	["punch_heavy","Soco pesado",0,"punch",18,0.24,0.17,0.28,190,-260,1050,-300,true,0,"high"],
	["kick_light","Chute leve",0,"kick",13,0.12,0.25,0.18,205,-223,460,0,false,0,"mid"],
	["kick_medium","Chute médio",0,"kick",17,0.20,0.18,0.25,225,-215,760,-170,false,0,"mid"],
	["kick_heavy","Chute pesado",0,"spin",23,0.29,0.18,0.33,250,-220,1150,-340,true,0,"mid"],
	["crouch_punch","Soco agachado",0,"low_punch",7,0.10,0.14,0.17,145,-165,370,0,false,0,"mid"],
	["crouch_kick","Chute agachado",0,"sweep",9,0.13,0.17,0.21,185,-75,460,0,false,0,"low"],
	["uppercut","Soco ascendente · Uppercut",0,"uppercut",21,0.22,0.22,0.34,150,-310,480,-860,true,0,"high"],
	["sweep","Rasteira",0,"sweep",15,0.24,0.19,0.30,225,-65,740,-120,true,0,"low"],
	["elbow","Cotovelada",0,"elbow",13,0.14,0.15,0.23,115,-250,660,-70,false,0,"mid"],
	["knee","Joelhada",0,"knee",15,0.18,0.18,0.25,130,-210,560,-330,false,0,"mid"],
	["spin_punch","Soco giratório",0,"elbow",19,0.26,0.20,0.31,180,-255,1050,-250,true,0,"high"],
	["spin_kick","Chute giratório",0,"spin",22,0.28,0.22,0.34,255,-220,1150,-320,true,0,"mid"],
	["air_punch_light","Pulo + Soco leve",1,"air_punch",9,0.10,0.18,0.15,150,-190,440,100,false,0,"overhead"],
	["air_punch_heavy","Pulo + Soco pesado",1,"air_punch",18,0.19,0.20,0.27,180,-175,850,260,true,0,"overhead"],
	["air_kick","Pulo + Chute",1,"air_kick",14,0.13,0.22,0.18,230,-180,650,120,false,0,"overhead"],
	["air_spin_kick","Pulo + Chute giratório",1,"spin",20,0.22,0.25,0.26,255,-190,1000,-150,true,0,"overhead"],
	["air_down_kick","Pulo + Chute descendente",1,"descend",22,0.19,0.24,0.30,185,-115,850,540,true,0,"overhead"],
	["air_down_punch","Pulo + Soco descendente",1,"air_punch",19,0.19,0.23,0.27,165,-105,760,490,true,0,"overhead"],
	["air_knee","Pulo + Joelhada",1,"knee",16,0.14,0.21,0.23,140,-180,670,160,false,0,"overhead"],
	["air_forward_kick","Pulo para frente + Chute",1,"air_kick",16,0.15,0.22,0.22,240,-180,840,100,false,260,"overhead"],
	["air_back_kick","Pulo para trás + Chute",1,"air_kick",13,0.13,0.21,0.20,225,-180,600,80,false,-200,"overhead"],
	["air_grab","Pulo + Agarrão aéreo",1,"grab",24,0.17,0.16,0.38,110,-240,950,650,true,160,"air_grab"],
	["forward_punch","Frente + Soco",2,"punch",12,0.17,0.17,0.22,175,-265,700,-100,false,220,"high"],
	["forward_kick","Frente + Chute",2,"kick",17,0.20,0.20,0.25,230,-220,900,-200,false,220,"mid"],
	["back_punch","Trás + Soco",2,"elbow",12,0.15,0.18,0.22,160,-255,620,-80,false,-160,"high"],
	["back_kick","Trás + Chute",2,"spin",17,0.22,0.21,0.27,235,-215,820,-160,false,-180,"mid"],
	["down_punch","Baixo + Soco",2,"low_punch",11,0.15,0.16,0.21,160,-150,530,-150,false,0,"mid"],
	["down_kick","Baixo + Chute",2,"sweep",12,0.18,0.18,0.24,210,-65,620,0,false,0,"low"],
	["run_punch","Corrida + Soco",2,"punch",17,0.19,0.20,0.27,185,-255,1000,-250,true,520,"high"],
	["run_kick","Corrida + Chute",2,"air_kick",21,0.23,0.22,0.30,240,-200,1120,-320,true,560,"mid"],
	["run_shoulder","Corrida + Ombro",2,"shoulder",24,0.27,0.24,0.36,145,-240,1300,-390,true,720,"mid"],
	["advance_grab","Avanço + Agarrão",2,"grab",24,0.18,0.17,0.40,105,-245,1200,-520,true,360,"grab"],
	["slide_kick","Deslizamento + Chute",2,"slide",18,0.20,0.24,0.34,235,-65,970,-140,true,620,"low"],
]

const FLUID_LIGHT_TIMING := {
	"punch_light":Vector4(0.08,0.08,0.12,220.0),
	"kick_light":Vector4(0.10,0.10,0.18,360.0),
	"forward_punch":Vector4(0.10,0.10,0.16,340.0),
	"forward_kick":Vector4(0.12,0.13,0.20,550.0),
}

const FLUID_AIR_TIMING := {
	"air_punch_light":Vector4(0.07,0.16,0.12,320.0),
	"air_punch_heavy":Vector4(0.13,0.18,0.20,680.0),
	"air_kick":Vector4(0.09,0.18,0.14,440.0),
	"air_forward_kick":Vector4(0.10,0.18,0.17,600.0),
	"air_back_kick":Vector4(0.09,0.18,0.15,420.0),
	"air_spin_kick":Vector4(0.17,0.22,0.21,850.0),
	"air_down_kick":Vector4(0.13,0.20,0.23,720.0),
	"air_down_punch":Vector4(0.13,0.18,0.21,650.0),
	"air_knee":Vector4(0.10,0.16,0.18,520.0),
}

static func get_move(id: String, identity: int = -1) -> Dictionary:
	var key := "punch_light" if id == "punch" else ("kick_light" if id == "kick" else id)
	for row in SPECS:
		if row[0] == key:
			var definition := {"id":row[0],"name":row[1],"group":row[2],"pose":row[3],"damage":float(row[4]),"startup":float(row[5]),"active":float(row[6]),"recovery":float(row[7]),"reach":float(row[8]),"height":float(row[9]),"push":float(row[10]),"lift":float(row[11]),"down":row[12],"dash":float(row[13]),"type":row[14]}
			if identity in [0,1,2,3,4,5,6,7] and (FLUID_LIGHT_TIMING.has(key) or FLUID_AIR_TIMING.has(key)):
				var timing: Vector4 = FLUID_LIGHT_TIMING[key] if FLUID_LIGHT_TIMING.has(key) else FLUID_AIR_TIMING[key]
				definition.startup = timing.x
				definition.active = timing.y
				definition.recovery = timing.z
				definition.push = timing.w
				definition["cooldown_extra"] = 0.02
			return definition
	return {}

static func choose(button: String, direction: float, duck: bool, running: bool, technique: bool, airborne: bool) -> String:
	if button == "grab":
		return "air_grab" if airborne else "advance_grab"
	var punch := button.begins_with("punch")
	var strength := 1 if button.ends_with("light") else (2 if button.ends_with("medium") else 3)
	if airborne:
		if punch:
			return "air_down_punch" if duck or technique else ("air_punch_light" if strength == 1 else "air_punch_heavy")
		if technique and strength == 1:
			return "air_knee"
		if strength == 3 or duck:
			return "air_down_kick"
		if strength == 2:
			return "air_spin_kick"
		return "air_forward_kick" if direction > 0.3 else ("air_back_kick" if direction < -0.3 else "air_kick")
	if technique:
		return ("elbow" if strength == 1 else "spin_punch") if punch else ("knee" if strength == 1 else "spin_kick")
	if duck:
		if not punch and strength == 3 and direction > 0.3:
			return "slide_kick"
		return ["crouch_punch","down_punch","uppercut"][strength-1] if punch else ["crouch_kick","down_kick","sweep"][strength-1]
	if running and absf(direction) > 0.3:
		return ("run_shoulder" if strength == 3 else "run_punch") if punch else "run_kick"
	if strength == 1:
		if direction > 0.3:
			return "forward_punch" if punch else "forward_kick"
		if direction < -0.3:
			return "back_punch" if punch else "back_kick"
	return button

static func command(id: String) -> String:
	var commands := {
		"punch_light":"SL", "punch_medium":"SM", "punch_heavy":"SP", "kick_light":"CL", "kick_medium":"CM", "kick_heavy":"CP",
		"crouch_punch":"↓ + SL", "crouch_kick":"↓ + CL", "uppercut":"↓ + SP", "sweep":"↓ + CP",
		"elbow":"Técnica + SL", "knee":"Técnica + CL", "spin_punch":"Técnica + SM", "spin_kick":"Técnica + CM",
		"air_punch_light":"Pulo + SL", "air_punch_heavy":"Pulo + SP", "air_kick":"Pulo + CL", "air_spin_kick":"Pulo + CM",
		"air_down_kick":"Pulo + CP", "air_down_punch":"Pulo + ↓ + SM", "air_knee":"Pulo + Técnica + CL",
		"air_forward_kick":"Pulo + Frente + CL", "air_back_kick":"Pulo + Trás + CL", "air_grab":"Pulo + Agarrar",
		"forward_punch":"Frente + SL", "forward_kick":"Frente + CL", "back_punch":"Trás + SL", "back_kick":"Trás + CL",
		"down_punch":"↓ + SM", "down_kick":"↓ + CM", "run_punch":"Correr + Frente + SL", "run_kick":"Correr + Frente + CL",
		"run_shoulder":"Correr + Frente + SP", "advance_grab":"Agarrar (avança)", "slide_kick":"↓ + Frente + CP",
	}
	return commands.get(id, "")
