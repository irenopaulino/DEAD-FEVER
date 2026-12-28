extends Node2D

const DADOS = preload("res://arte/dados.json")
const FUNDOS = [preload("res://arte/patio.png"), preload("res://arte/oficina.png"), preload("res://arte/doca.png")]
const ATLAS = {
	"heroi": preload("res://arte/heroi.png"),
	"morto": preload("res://arte/morto.png"),
	"morta": preload("res://arte/morta.png")
}
const ESCALA = Vector2(1.4, 0.33869)
const MINIMO = Vector2(695,565)
const MAXIMO = Vector2(1605,890)
var dados: Dictionary = DADOS.data
var area := 0
var jogador := Vector2(845,710)
var camera_x := 845.0
var direcao := Vector2.RIGHT
var inimigos: Array[Dictionary] = []
var passo := 0.0
var andando := false
var mirando := false
var invulneravel := 0.0
var recarga := 0.0
var tiro := 0.0
var saque := 0.0
var alvo_manual := Vector2.ZERO
var direcao_tiro := Vector2.RIGHT
var alcance_tiro := 0.0
var liberada := false
var foco: Array = []

func tela(p: Vector2) -> Vector2:
	return (get_viewport_rect().size / 2 + Vector2(0,64) + (p - Vector2(camera_x,700))*ESCALA).round()

func placa(p: Array) -> Vector2:
	return tela(Vector2(p[0],565))

func indice(dir: Vector2, vistas: int) -> int:
	return roundi(absf(atan2(dir.x,dir.y)) * (vistas-1) / PI)

func quadro(nome: String, acao: String, fase: int, dir: Vector2, ponto: Vector2, corte := 0):
	var ficha = dados.poses[nome]
	var seq = ficha[acao]
	var k := int(seq[0])+clampi(fase,0,int(seq[1])-1)*int(seq[2])+indice(dir,seq[2])
	var r = ficha.r[k]
	var pos := Vector2(-r[4],-r[5])
	var tam := Vector2(r[2],r[3])
	var uv := Vector2(r[0],r[1])
	if corte < 0:
		tam.y = clampf(-pos.y-45,0,tam.y)
	elif corte > 0:
		var salto := clampf(-pos.y-45,0,tam.y)
		uv.y += salto
		pos.y += salto
		tam.y -= salto
	draw_set_transform(ponto,0,Vector2(-1 if dir.x < 0 else 1,1))
	draw_texture_rect_region(ATLAS[nome],Rect2(pos,tam),Rect2(uv,tam))
	draw_set_transform(Vector2.ZERO)

func direcao_da_vista(dir: Vector2) -> Vector2:
	var angulo := roundf(atan2(dir.x, dir.y) * 32.0 / PI) * PI / 32.0
	return Vector2(sin(angulo), cos(angulo))

func cano(vista: Vector2, pose := "mira") -> Vector2:
	var ponto: Array = dados.cano[pose][indice(vista, 33)]
	return tela(jogador) + Vector2(-ponto[0] if vista.x < 0 else ponto[0], ponto[1])

func eixo_da_arma(vista: Vector2, recuo: bool) -> Vector2:
	var eixo := vista * ESCALA
	if recuo:
		eixo.y -= tan(deg_to_rad(16.0)) * ESCALA.x
	return eixo

func desenhar_mira():
	var vista := direcao_da_vista(direcao)
	if tiro > 0.27:
		var boca := cano(direcao_tiro, "tiro")
		var fim := boca + eixo_da_arma(direcao_tiro, true) * alcance_tiro
		draw_line(boca, fim, Color("ffd08a"), 2)
		draw_circle(boca, 4, Color("fff2ab"))
	elif mirando and recarga <= 0 and saque <= 0:
		var boca := cano(vista)
		var eixo := eixo_da_arma(vista, false)
		var distancia := clampf((alvo_manual - boca).dot(eixo) / eixo.length_squared(), 2, 760)
		var ponto := (boca + eixo * distancia).round()
		draw_line(boca, ponto, Color("ed5745cc"), 1.5)
		for lado in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			draw_line(ponto + lado * 4, ponto + lado * 9, Color("fff2cb"), 2)

func _draw():
	var tamanho := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO,tamanho),Color("141e29"))
	var fundo: Texture2D = FUNDOS[area]
	var base := tela(Vector2(0,565))
	draw_texture_rect_region(fundo,Rect2(base-Vector2(0,554),Vector2(3220,554)),Rect2(0,0,1610,277))
	draw_texture_rect_region(fundo,Rect2(base,Vector2(3220,132)),Rect2(0,277,1610,93))
	draw_texture_rect_region(fundo,Rect2(base+Vector2(0,132),Vector2(3220,220)),Rect2(0,370,1610,110))
	for p in dados.zonas[area].pontos:
		var a := placa(p)
		if p[1]=="voltar" or (p[1]=="ir" and liberada):
			draw_rect(Rect2(a-Vector2(64,156),Vector2(128,156)),Color("111b25"))
			draw_rect(Rect2(a-Vector2(22,149),Vector2(44,4)),Color("89e0bc"))
		draw_rect(Rect2(a-Vector2(10,0),Vector2(21,21)),Color("14202b"))
		a.y += 10
		var cor := Color("fff7cc") if p==foco else Color("efab57")
		draw_line(a-Vector2(7,0),a+Vector2(7,0),cor,3)
		draw_line(a-Vector2(0,7),a+Vector2(0,7),cor,3)
	var fila := inimigos.duplicate()
	fila.append({"pos":jogador,"nome":"heroi"})
	fila.sort_custom(func(a,b):return a.pos.y<b.pos.y)
	for e in fila:
		var pos := tela(e.pos)
		if e.get("hp",1)>0:
			draw_set_transform(pos,0,Vector2(1,0.25))
			draw_circle(Vector2.ZERO,22,Color("10141a88"))
			draw_set_transform(Vector2.ZERO)
		if e.nome=="heroi":
			if recarga > 0 or tiro > 0.21 or (mirando and saque <= 0):
				var acao := "rec" if recarga > 0 else ("tiro" if tiro > 0.21 else "mira")
				var f := int((1.3 - recarga) * 3.07) if recarga > 0 else 0
				var vista := direcao_tiro if acao == "tiro" else direcao
				if andando:
					quadro("heroi", "anda", int(passo * 12), direcao, pos, 1)
				quadro("heroi", acao, f, vista, pos, -1 if andando else 0)
			elif saque > 0:
				var f := 0 if (saque > 0.09) == mirando else 1
				quadro("heroi", "saca", f, direcao, pos)
			elif andando:
				quadro("heroi", "walk", int(passo * 12), direcao, pos)
			else:
				quadro("heroi", "idle", int(Time.get_ticks_msec() / 280.0) % 4, direcao, pos)
			if invulneravel>0.4:
				draw_arc(pos,19,0,PI,12,Color("efbc89"),1)
		else:
			quadro(e.nome,e.acao,int(e.fase),e.dir,pos)
	desenhar_mira()
