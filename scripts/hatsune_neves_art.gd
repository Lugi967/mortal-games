@tool
extends "res://scripts/atlas_motion.gd"
## As quatro últimas poses de dano iniciam a queda. O impacto e a volta usam a folha horizontal.
const SHEETS := {
	"aereo": preload("res://assets/fighters/hatsune-neves/aereo.png"),
	"avanco": preload("res://assets/fighters/hatsune-neves/avanco.png"),
	"baixos": preload("res://assets/fighters/hatsune-neves/baixos.png"),
	"base": preload("res://assets/fighters/hatsune-neves/base.png"),
	"dano": preload("res://assets/fighters/hatsune-neves/dano.png"),
	"defesa": preload("res://assets/fighters/hatsune-neves/defesa.png"),
	"evento": preload("res://assets/fighters/hatsune-neves/evento.png"),
	"golpes": preload("res://assets/fighters/hatsune-neves/golpes.png"),
	"medios": preload("res://assets/fighters/hatsune-neves/medios.png"),
	"queda": preload("res://assets/fighters/hatsune-neves/queda.png"),
	"salto": preload("res://assets/fighters/hatsune-neves/salto.png"),
}
const REGIONS := {
	"aereo": [
		Rect2(24,7,212,287), Rect2(327,12,259,286), Rect2(634,18,300,276), Rect2(961,16,221,279),
		Rect2(30,318,214,293), Rect2(334,316,239,293), Rect2(651,329,244,275), Rect2(975,328,213,278),
		Rect2(14,633,233,288), Rect2(321,637,229,285), Rect2(621,640,308,262), Rect2(956,631,217,289),
		Rect2(27,943,205,286), Rect2(332,951,267,269), Rect2(646,954,259,294), Rect2(966,948,186,276),
	],
	"avanco": [
		Rect2(59,12,187,296), Rect2(352,15,222,293), Rect2(644,15,282,292), Rect2(990,14,199,294),
		Rect2(43,343,191,262), Rect2(332,358,226,246), Rect2(632,361,281,244), Rect2(992,330,187,276),
		Rect2(43,638,195,281), Rect2(309,640,272,277), Rect2(619,653,316,265), Rect2(985,637,205,282),
		Rect2(54,954,190,293), Rect2(342,950,192,296), Rect2(662,945,191,303), Rect2(998,953,188,296),
	],
	"baixos": [
		Rect2(40,35,192,259), Rect2(348,38,242,256), Rect2(661,44,288,250), Rect2(981,37,187,257),
		Rect2(32,327,190,282), Rect2(332,333,270,275), Rect2(634,361,307,247), Rect2(976,328,183,282),
		Rect2(55,657,176,270), Rect2(352,646,207,281), Rect2(662,622,204,306), Rect2(979,647,186,281),
		Rect2(37,960,195,280), Rect2(354,960,193,280), Rect2(668,960,209,280), Rect2(981,958,185,282),
	],
	"base": [
		Rect2(63,16,191,286), Rect2(359,9,205,293), Rect2(668,20,209,283), Rect2(991,17,199,286),
		Rect2(55,326,221,290), Rect2(367,323,178,293), Rect2(672,326,188,290), Rect2(989,326,210,290),
		Rect2(42,647,230,285), Rect2(348,646,247,279), Rect2(662,648,264,272), Rect2(979,652,229,281),
		Rect2(54,1030,202,216), Rect2(365,959,196,285), Rect2(665,945,212,222), Rect2(979,1028,198,218),
	],
	"dano": [
		Rect2(61,9,176,299), Rect2(355,11,227,297), Rect2(666,14,209,293), Rect2(996,10,172,298),
		Rect2(61,323,176,298), Rect2(361,348,191,273), Rect2(671,335,184,285), Rect2(996,323,172,298),
		Rect2(61,636,176,300), Rect2(345,652,219,284), Rect2(671,638,169,298), Rect2(996,636,173,300),
		Rect2(31,957,246,281), Rect2(321,963,267,252), Rect2(599,999,315,170), Rect2(926,1153,318,89),
	],
	"defesa": [
		Rect2(62,7,171,300), Rect2(364,26,180,281), Rect2(670,56,190,251), Rect2(981,93,198,213),
		Rect2(63,319,179,301), Rect2(369,324,178,296), Rect2(678,349,182,271), Rect2(991,327,179,293),
		Rect2(59,675,178,252), Rect2(368,691,177,235), Rect2(671,713,186,213), Rect2(993,669,177,257),
		Rect2(76,941,159,305), Rect2(375,941,162,305), Rect2(689,945,161,301), Rect2(998,961,166,285),
	],
	"evento": [
		Rect2(64,13,182,294), Rect2(377,13,188,294), Rect2(688,13,179,294), Rect2(1002,12,190,295),
		Rect2(47,317,227,282), Rect2(361,405,219,215), Rect2(684,357,199,262), Rect2(1004,326,189,294),
		Rect2(46,716,204,213), Rect2(371,643,201,260), Rect2(677,633,191,187), Rect2(990,715,236,214),
		Rect2(64,947,181,302), Rect2(378,945,179,304), Rect2(684,943,198,306), Rect2(986,944,226,305),
	],
	"golpes": [
		Rect2(48,12,194,296), Rect2(362,14,212,294), Rect2(664,17,265,291), Rect2(989,13,194,295),
		Rect2(46,326,207,296), Rect2(354,328,214,294), Rect2(662,329,273,292), Rect2(995,326,195,296),
		Rect2(58,636,185,298), Rect2(361,635,193,299), Rect2(656,636,269,298), Rect2(999,638,173,296),
		Rect2(32,954,211,291), Rect2(326,951,236,294), Rect2(633,955,293,290), Rect2(987,952,204,293),
	],
	"medios": [
		Rect2(32,16,198,286), Rect2(345,16,219,286), Rect2(651,16,269,286), Rect2(975,16,200,286),
		Rect2(39,327,186,289), Rect2(341,327,208,288), Rect2(644,327,287,289), Rect2(966,326,191,289),
		Rect2(42,655,204,277), Rect2(351,635,226,266), Rect2(659,630,276,254), Rect2(979,646,206,285),
		Rect2(48,964,202,278), Rect2(341,954,203,289), Rect2(641,954,271,288), Rect2(966,954,187,291),
	],
	"queda": [
		Rect2(12,86,413,287), Rect2(450,168,394,243), Rect2(891,174,404,229), Rect2(1328,267,436,133),
		Rect2(8,606,428,257), Rect2(513,549,286,311), Rect2(964,499,262,361), Rect2(1398,453,264,407),
	],
	"salto": [
		Rect2(32,16,215,303), Rect2(335,11,249,251), Rect2(638,13,302,271), Rect2(968,16,214,284),
		Rect2(23,325,219,297), Rect2(333,320,219,295), Rect2(645,320,227,278), Rect2(973,330,212,285),
		Rect2(32,641,219,294), Rect2(328,638,264,280), Rect2(640,642,292,288), Rect2(970,646,216,282),
		Rect2(21,994,204,228), Rect2(315,999,287,219), Rect2(624,1009,315,204), Rect2(972,994,193,229),
	],
}
const HEIGHTS := {
	"aereo": 294.0,
	"avanco": 303.0,
	"baixos": 306.0,
	"base": 293.0,
	"dano": 300.0,
	"defesa": 305.0,
	"evento": 306.0,
	"golpes": 299.0,
	"medios": 291.0,
	"queda": 407.0,
	"salto": 303.0,
}

static func draw_frame(canvas: Node2D, sheet: String, index: int, tint := Color.WHITE, airborne := false) -> void:
	var falling := sheet == "queda"
	if falling:
		if index == 7:
			# O desenho deitado na folha de dano conserva os óculos.
			sheet = "dano"
			index = 15
		elif index < 4:
			sheet = "dano"
			index += 12
		else:
			index -= 4
	# As folhas do Neves trocam a joelhada no chão e o chute deslizante.
	elif index >= 12 and sheet in ["salto","avanco"]:
		sheet = "avanco" if sheet == "salto" else "salto"
	var rect: Rect2 = REGIONS[sheet][index]
	var size := rect.size*(339.0/float(HEIGHTS[sheet]))
	var pivot := Vector2(size.x*0.5,size.y)
	if not falling:
		# Compensa o volume das mechas atrás do tronco e o alcance na frente.
		pivot.x = size.x*0.60
		if sheet in ["golpes","medios","baixos","avanco","salto","aereo"] and index%4 == 2:
			pivot.x = minf(pivot.x,127.0)
		if airborne: pivot.y = 339.0
	canvas.draw_texture_rect_region(SHEETS[sheet],Rect2(-pivot,size),rect,tint)
