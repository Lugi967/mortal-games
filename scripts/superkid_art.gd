@tool
extends "res://scripts/atlas_motion.gd"
## Recortes em pixels dos desenhos aprovados. Barril usa o controlador comum.
const SHEETS := {
	"base": preload("res://assets/fighters/superkid/base.png"),
	"dano": preload("res://assets/fighters/superkid/dano.png"),
	"queda": preload("res://assets/fighters/superkid/queda.png"),
	"golpes": preload("res://assets/fighters/superkid/golpes.png"),
	"baixos": preload("res://assets/fighters/superkid/baixos.png"),
	"defesa": preload("res://assets/fighters/superkid/defesa.png"),
	"evento": preload("res://assets/fighters/superkid/evento.png"),
	"avanco": preload("res://assets/fighters/superkid/avanco.png"),
	"aereo": preload("res://assets/fighters/superkid/aereo.png"),
	"medios": preload("res://assets/fighters/superkid/medios.png"),
	"salto": preload("res://assets/fighters/superkid/salto.png"),
}
const REGIONS := {
	"base": [
		Rect2(26,10,222,299), Rect2(338,6,224,303), Rect2(658,18,217,291), Rect2(969,13,219,296),
		Rect2(33,320,218,301), Rect2(357,320,214,299), Rect2(677,321,179,299), Rect2(1007,321,163,299),
		Rect2(24,639,244,292), Rect2(337,639,227,290), Rect2(654,641,245,287), Rect2(963,644,231,288),
		Rect2(22,1011,211,239), Rect2(344,945,196,297), Rect2(646,942,231,227), Rect2(965,1013,208,237),
	],
	"dano": [
		Rect2(35,10,244,346), Rect2(406,13,265,343), Rect2(766,14,254,342), Rect2(1124,10,241,346),
		Rect2(53,371,229,345), Rect2(402,418,242,297), Rect2(765,402,227,313), Rect2(1125,373,241,343),
		Rect2(34,731,255,351), Rect2(407,735,277,346), Rect2(755,748,257,334), Rect2(1123,735,244,347),
	],
	"queda": [
		Rect2(40,44,273,310), Rect2(382,33,294,284), Rect2(740,93,327,155), Rect2(1108,155,321,185),
		Rect2(26,470,297,223), Rect2(389,499,289,190), Rect2(732,502,330,170), Rect2(1100,568,336,106),
		Rect2(20,869,325,196), Rect2(410,800,250,271), Rect2(765,759,265,314), Rect2(1132,732,235,346),
	],
	"golpes": [
		Rect2(50,9,189,294), Rect2(349,10,222,292), Rect2(659,11,265,291), Rect2(1004,11,178,291),
		Rect2(57,330,190,279), Rect2(346,330,209,278), Rect2(652,330,280,279), Rect2(991,325,194,283),
		Rect2(38,626,178,298), Rect2(348,627,181,296), Rect2(645,627,271,295), Rect2(990,626,174,296),
		Rect2(51,943,197,297), Rect2(332,940,249,296), Rect2(635,947,296,292), Rect2(983,943,183,295),
	],
	"baixos": [
		Rect2(39,14,201,282), Rect2(340,26,227,270), Rect2(642,44,294,250), Rect2(982,18,206,278),
		Rect2(32,313,204,281), Rect2(324,340,281,252), Rect2(638,380,299,218), Rect2(992,319,179,275),
		Rect2(45,651,178,272), Rect2(354,631,205,292), Rect2(658,619,207,307), Rect2(984,630,192,293),
		Rect2(48,939,182,293), Rect2(341,948,204,284), Rect2(660,953,216,280), Rect2(993,941,188,293),
	],
	"defesa": [
		Rect2(45,2,196,313), Rect2(343,17,202,298), Rect2(645,37,206,278), Rect2(952,66,206,249),
		Rect2(59,320,182,317), Rect2(343,339,203,296), Rect2(651,337,212,297), Rect2(967,325,193,310),
		Rect2(40,657,203,285), Rect2(347,678,203,264), Rect2(652,665,205,276), Rect2(954,659,204,282),
		Rect2(66,962,175,311), Rect2(355,979,187,293), Rect2(652,965,194,307), Rect2(950,961,203,311),
	],
	"evento": [
		Rect2(61,7,172,307), Rect2(348,7,211,306), Rect2(653,8,200,306), Rect2(956,7,200,307),
		Rect2(33,330,247,279), Rect2(332,398,235,232), Rect2(647,362,209,266), Rect2(963,339,200,292),
		Rect2(44,680,209,247), Rect2(328,651,243,236), Rect2(648,640,193,212), Rect2(950,711,224,214),
		Rect2(27,961,219,312), Rect2(338,960,221,312), Rect2(636,955,220,317), Rect2(951,956,224,316),
	],
	"avanco": [
		Rect2(61,12,187,300), Rect2(360,10,207,301), Rect2(662,9,258,303), Rect2(989,11,206,301),
		Rect2(35,339,211,272), Rect2(351,345,238,266), Rect2(652,374,275,237), Rect2(988,335,206,277),
		Rect2(40,636,212,290), Rect2(330,637,248,288), Rect2(638,640,286,286), Rect2(991,637,190,289),
		Rect2(24,971,225,246), Rect2(296,973,276,242), Rect2(594,995,343,221), Rect2(981,968,223,247),
	],
	"aereo": [
		Rect2(42,10,188,282), Rect2(350,10,219,279), Rect2(654,9,261,281), Rect2(984,11,188,281),
		Rect2(36,324,189,271), Rect2(333,328,208,271), Rect2(652,345,212,247), Rect2(976,329,188,267),
		Rect2(33,636,197,275), Rect2(325,641,257,260), Rect2(636,643,290,234), Rect2(970,641,192,265),
		Rect2(25,945,203,238), Rect2(328,957,238,251), Rect2(640,965,252,278), Rect2(960,956,217,243),
	],
	"medios": [
		Rect2(41,10,199,291), Rect2(351,10,226,291), Rect2(669,11,252,290), Rect2(987,10,202,291),
		Rect2(38,317,186,295), Rect2(343,317,198,295), Rect2(657,317,265,295), Rect2(986,317,187,295),
		Rect2(21,634,202,281), Rect2(331,630,242,285), Rect2(652,630,280,259), Rect2(984,636,191,277),
		Rect2(28,933,204,299), Rect2(335,932,210,301), Rect2(650,932,240,302), Rect2(978,932,173,302),
	],
	"salto": [
		Rect2(49,10,201,293), Rect2(339,9,200,268), Rect2(628,10,280,249), Rect2(948,16,199,287),
		Rect2(51,328,180,280), Rect2(345,320,197,281), Rect2(642,318,208,291), Rect2(952,326,179,286),
		Rect2(48,635,187,285), Rect2(348,634,225,278), Rect2(632,636,249,277), Rect2(938,640,186,278),
		Rect2(41,950,211,303), Rect2(343,940,209,312), Rect2(644,933,206,318), Rect2(963,939,201,313),
	],
}
# Altura em pixels da referência de cada folha, para uma guarda de 339 unidades.
const HEIGHTS := {
	"base": 303.0,
	"dano": 351.0,
	"queda": 346.0,
	"golpes": 298.0,
	"baixos": 307.0,
	"defesa": 317.0,
	"evento": 317.0,
	"avanco": 303.0,
	"aereo": 282.0,
	"medios": 302.0,
	"salto": 318.0,
}

static func draw_frame(canvas: Node2D, sheet: String, index: int, tint := Color.WHITE, airborne := false) -> void:
	var rect: Rect2 = REGIONS[sheet][index]
	var factor: float = 339.0/HEIGHTS[sheet]
	var size := rect.size*factor
	var pivot := Vector2(size.x*0.5,size.y)
	if airborne and sheet != "queda":
		pivot.y = 339.0
	# A capa fica atrás do corpo. Fixar o quadril evita que o apoio deslize no golpe.
	if sheet == "base" and index < 4: pivot.x = size.x*0.61
	if sheet in ["golpes","medios","baixos","avanco","salto","aereo"] and index%4 == 2:
		pivot.x = minf(pivot.x,115.0)
	canvas.draw_texture_rect_region(SHEETS[sheet],Rect2(-pivot,size),rect,tint)

