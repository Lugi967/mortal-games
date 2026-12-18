@tool
extends "res://scripts/atlas_motion.gd"

const SHEETS := {
	"aereo": preload("res://assets/fighters/gustavo-tigre/aereo.png"),
	"avanco": preload("res://assets/fighters/gustavo-tigre/avanco.png"),
	"baixos": preload("res://assets/fighters/gustavo-tigre/baixos.png"),
	"base": preload("res://assets/fighters/gustavo-tigre/base.png"),
	"dano": preload("res://assets/fighters/gustavo-tigre/dano.png"),
	"defesa": preload("res://assets/fighters/gustavo-tigre/defesa.png"),
	"evento": preload("res://assets/fighters/gustavo-tigre/evento.png"),
	"golpes": preload("res://assets/fighters/gustavo-tigre/golpes.png"),
	"katana": preload("res://assets/fighters/gustavo-tigre/katana.png"),
	"medios": preload("res://assets/fighters/gustavo-tigre/medios.png"),
	"queda": preload("res://assets/fighters/gustavo-tigre/queda.png"),
	"salto": preload("res://assets/fighters/gustavo-tigre/salto.png"),
}
const REGIONS := {
	"aereo": [
		Rect2(39,8,242,284), Rect2(342,17,275,275), Rect2(646,17,308,275), Rect2(992,19,255,273),
		Rect2(43,305,233,283), Rect2(363,314,233,274), Rect2(680,326,240,262), Rect2(1002,317,235,271),
		Rect2(36,613,247,271), Rect2(344,614,271,270), Rect2(652,616,296,268), Rect2(999,611,241,273),
		Rect2(44,915,232,265), Rect2(359,930,241,250), Rect2(671,903,258,277), Rect2(1001,923,238,257),
	],
	"avanco": [
		Rect2(45,5,238,287), Rect2(370,6,243,286), Rect2(675,7,289,285), Rect2(1026,7,244,285),
		Rect2(44,303,239,285), Rect2(359,314,265,274), Rect2(668,336,303,252), Rect2(1026,304,244,284),
		Rect2(44,602,239,282), Rect2(356,605,272,279), Rect2(662,616,315,268), Rect2(1024,602,247,282),
		Rect2(46,898,235,282), Rect2(369,903,245,277), Rect2(663,930,313,250), Rect2(1030,902,236,278),
	],
	"baixos": [
		Rect2(49,16,245,284), Rect2(372,17,288,283), Rect2(693,23,333,277), Rect2(1079,19,249,281),
		Rect2(51,328,242,276), Rect2(374,332,284,272), Rect2(700,345,319,259), Rect2(1080,332,247,272),
		Rect2(45,633,254,275), Rect2(384,625,264,283), Rect2(730,617,260,291), Rect2(1076,621,256,287),
		Rect2(51,934,241,278), Rect2(383,931,265,281), Rect2(725,929,270,283), Rect2(1080,929,247,283),
	],
	"base": [
		Rect2(10,8,244,292), Rect2(273,7,246,293), Rect2(538,6,244,294), Rect2(801,9,245,291),
		Rect2(9,314,246,290), Rect2(272,314,248,290), Rect2(544,313,231,291), Rect2(801,317,245,287),
		Rect2(5,630,253,278), Rect2(269,664,253,244), Rect2(533,640,253,268), Rect2(796,632,256,276),
		Rect2(12,972,240,240), Rect2(274,925,243,287), Rect2(548,964,223,248), Rect2(804,974,239,238),
	],
	"dano": [
		Rect2(17,6,293,350), Rect2(339,5,306,351), Rect2(677,5,286,351), Rect2(1005,5,286,351),
		Rect2(15,376,298,340), Rect2(332,396,319,320), Rect2(671,382,298,334), Rect2(1002,369,291,347),
		Rect2(23,728,282,348), Rect2(338,724,307,352), Rect2(682,730,275,346), Rect2(1005,728,285,348),
	],
	"defesa": [
		Rect2(18,12,228,296), Rect2(279,27,233,281), Rect2(542,59,235,249), Rect2(798,88,252,220),
		Rect2(16,324,232,296), Rect2(280,343,231,277), Rect2(539,336,242,284), Rect2(810,324,228,296),
		Rect2(9,673,246,259), Rect2(270,692,251,240), Rect2(534,673,251,259), Rect2(800,681,248,251),
		Rect2(19,947,226,297), Rect2(274,954,243,290), Rect2(535,988,250,256), Rect2(806,953,235,291),
	],
	"evento": [
		Rect2(19,11,241,297), Rect2(292,11,255,297), Rect2(575,12,250,296), Rect2(851,11,258,297),
		Rect2(6,368,268,252), Rect2(288,373,264,247), Rect2(580,322,239,298), Rect2(860,323,239,297),
		Rect2(15,704,249,228), Rect2(291,671,258,261), Rect2(585,723,230,209), Rect2(854,684,251,248),
		Rect2(19,947,241,297), Rect2(293,946,253,298), Rect2(570,946,260,298), Rect2(846,946,268,298),
	],
	"golpes": [
		Rect2(33,8,238,284), Rect2(324,9,263,283), Rect2(617,9,286,283), Rect2(947,8,233,284),
		Rect2(36,303,232,285), Rect2(335,311,241,277), Rect2(616,310,288,278), Rect2(948,304,232,284),
		Rect2(41,605,222,279), Rect2(349,605,213,279), Rect2(624,603,271,281), Rect2(954,605,219,279),
		Rect2(29,899,245,281), Rect2(339,893,234,287), Rect2(614,895,292,285), Rect2(947,897,234,283),
	],
	"katana": [
		Rect2(13,18,405,402), Rect2(445,14,405,406), Rect2(877,19,405,401), Rect2(1310,18,404,402),
		Rect2(42,429,347,415), Rect2(442,456,411,388), Rect2(870,466,419,378), Rect2(1310,444,403,400),
	],
	"medios": [
		Rect2(38,10,227,290), Rect2(338,10,236,290), Rect2(625,10,270,290), Rect2(949,9,230,291),
		Rect2(38,316,227,288), Rect2(345,317,222,287), Rect2(617,316,286,288), Rect2(955,318,217,286),
		Rect2(30,631,243,277), Rect2(327,646,258,262), Rect2(612,628,295,280), Rect2(947,629,234,279),
		Rect2(29,928,246,284), Rect2(339,921,234,291), Rect2(624,922,271,290), Rect2(949,922,230,290),
	],
	"queda": [
		Rect2(32,11,352,305), Rect2(445,33,357,283), Rect2(850,75,379,241), Rect2(1279,51,354,265),
		Rect2(31,395,353,241), Rect2(460,372,328,264), Rect2(843,407,393,229), Rect2(1253,431,405,205),
		Rect2(25,718,366,238), Rect2(469,689,309,267), Rect2(892,668,296,288), Rect2(1325,653,262,303),
	],
	"salto": [
		Rect2(39,29,242,279), Rect2(345,30,270,278), Rect2(647,30,305,278), Rect2(996,24,247,284),
		Rect2(43,339,234,281), Rect2(362,332,236,288), Rect2(677,332,245,288), Rect2(998,334,243,286),
		Rect2(42,652,236,280), Rect2(342,660,275,272), Rect2(656,686,287,246), Rect2(1002,639,235,293),
		Rect2(41,959,237,285), Rect2(365,949,230,295), Rect2(685,946,230,298), Rect2(1000,958,240,286),
	],
}
const HEIGHTS := {
	"aereo": 284.0,
	"avanco": 287.0,
	"baixos": 291.0,
	"base": 294.0,
	"dano": 352.0,
	"defesa": 297.0,
	"evento": 298.0,
	"golpes": 287.0,
	"katana": 415.0,
	"medios": 291.0,
	"queda": 305.0,
	"salto": 298.0,
}

static func draw_frame(canvas: Node2D, sheet: String, index: int, tint := Color.WHITE, airborne := false) -> void:
	var rect: Rect2 = REGIONS[sheet][index]
	var size := rect.size * (339.0 / float(HEIGHTS[sheet]))
	var pivot := Vector2(size.x * 0.54, size.y)
	if sheet == "queda":
		pivot.x = size.x * 0.5
	elif sheet == "katana":
		# O comprimento da lâmina muda ao longo do corte. Fixar o centro entre os pés.
		pivot.x = size.x * [0.47,0.47,0.47,0.47,0.56,0.47,0.46,0.47][index]
	elif index % 4 == 2 and sheet in ["golpes","medios","baixos","avanco","salto","aereo"]:
		pivot.x = minf(pivot.x,135.0)
	if airborne and sheet != "queda":
		pivot.y = 339.0
	canvas.draw_texture_rect_region(SHEETS[sheet],Rect2(-pivot,size),rect,tint)
