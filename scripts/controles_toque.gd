extends Control

signal movimento(valor: Vector2)
signal mira(posicao: Vector2)
signal gatilho(ativo: bool)
signal esquiva
signal recarga

const ALCANCE := 34.0
const COR := Color("ebd6abae")

var dedos: Dictionary = {}
var eixo := Vector2.ZERO
var atirando := false
var pode_iniciar: Callable

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)

func centro(controle: String) -> Vector2:
	match controle:
		"andar": return Vector2(63, size.y - 63)
		"atirar": return size - Vector2(55, 57)
		"esquiva": return size - Vector2(49, 130)
		"recarga": return size - Vector2(123, 56)
	return Vector2.ZERO

func limpar():
	dedos.clear()
	eixo = Vector2.ZERO
	atirando = false
	movimento.emit(eixo)
	gatilho.emit(false)
	queue_redraw()

func _input(event):
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			if pode_iniciar.is_valid() and not pode_iniciar.call(event.position):
				return
			iniciar(event.index, event.position)
		elif dedos.has(event.index):
			soltar(event.index)
		else:
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and dedos.has(event.index):
		arrastar(event.index, event.position)
		get_viewport().set_input_as_handled()

func iniciar(id: int, pos: Vector2):
	if pos.distance_to(centro("atirar")) <= 31.0 and not atirando:
		dedos[id] = ["atirar", pos]
		atirando = true
		gatilho.emit(true)
	elif pos.distance_to(centro("esquiva")) <= 25.0:
		esquiva.emit()
	elif pos.distance_to(centro("recarga")) <= 25.0:
		recarga.emit()
	elif pos.distance_to(centro("andar")) <= 54.0:
		for dedo in dedos.values():
			if dedo[0] == "andar":
				return
		dedos[id] = ["andar", pos]
		arrastar(id, pos)
	else:
		dedos[id] = ["mira", pos]
		mira.emit(pos)
	queue_redraw()

func soltar(id: int):
	if not dedos.has(id):
		return
	match dedos[id][0]:
		"andar":
			eixo = Vector2.ZERO
			movimento.emit(eixo)
		"atirar":
			atirando = false
			gatilho.emit(false)
	dedos.erase(id)
	queue_redraw()

func arrastar(id: int, pos: Vector2):
	var dedo: Array = dedos[id]
	match dedo[0]:
		"andar":
			eixo = ((pos - centro("andar")) / ALCANCE).limit_length()
			movimento.emit(Vector2.ZERO if eixo.length() < 0.12 else eixo)
		"mira": mira.emit(pos)
		"atirar":
			if pos.distance_to(dedo[1]) > 9:
				mira.emit(pos)
	queue_redraw()

func disco(pos: Vector2, raio: float, fundo: Color):
	draw_circle(pos, raio, fundo, true, -1, true)
	draw_arc(pos, raio, 0, TAU, 48, COR, 1.5, true)

func _draw():
	var base := centro("andar")
	disco(base, 48, Color("151d23a8"))
	draw_circle(base, 29, Color("a9afa033"), false, 1.0, true)
	disco(base + eixo * ALCANCE, 16, Color("bdb9a8de"))

	var pos := centro("atirar")
	disco(pos, 30, Color("b04c43ee") if atirando else Color("692e33ce"))
	draw_arc(pos, 11, 0, TAU, 24, COR, 2, true)
	for dir in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		draw_line(pos + dir * 7, pos + dir * 16, COR, 2, true)
	draw_circle(pos, 2, COR)

	pos = centro("esquiva")
	disco(pos, 24, Color("273239d9"))
	for x in [-7, 2]:
		draw_polyline(PackedVector2Array([pos + Vector2(x - 4, -7), pos + Vector2(x + 3, 0), pos + Vector2(x - 4, 7)]), COR, 2.5, true)

	pos = centro("recarga")
	disco(pos, 24, Color("273239d9"))
	draw_arc(pos, 9, -0.9 * PI, 0.7 * PI, 24, COR, 2, true)
	draw_colored_polygon(PackedVector2Array([pos + Vector2(-13, -10), pos + Vector2(-4, -7), pos + Vector2(-12, -2)]), COR)
