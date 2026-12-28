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
var cursor := Vector2.ZERO
var ponto_final := Vector2.ZERO
var alvo_atingido := {}
var tempo_mira := 0.0
var firmeza := 0.0
var corrida := false
var tempo := 0.0
var liberada := false
var foco: Array = []

const ZOOM := 2.0

func campo_visivel() -> Vector2:
	return get_viewport_rect().size / ZOOM

func tela(p: Vector2) -> Vector2:
	return (campo_visivel() / 2 + Vector2(0,54) + (p - Vector2(camera_x,jogador.y))*ESCALA).round()

func placa(p: Array) -> Vector2:
	return tela(Vector2(p[0],565))

func indice(dir: Vector2, vistas: int) -> int:
	return roundi(absf(atan2(dir.x,dir.y)) * (vistas-1) / PI)

const CORRIDA := [0, 1, 3, 5, 6, 7, 9, 11]
const PIVO := Vector2i(80, 120)
var atlas_heroi: Image
var poses_completas := {}

func indice_pose(nome: String, acao: String, fase: int, dir: Vector2) -> int:
	var seq: Array = dados.poses[nome][acao]
	return int(seq[0]) + clampi(fase, 0, int(seq[1])-1) * int(seq[2]) + indice(dir, seq[2])

func quadro(nome: String, acao: String, fase: int, dir: Vector2, ponto: Vector2):
	var k := indice_pose(nome, acao, fase, dir)
	var r: Array = dados.poses[nome].r[k]
	var tam := Vector2(r[2],r[3])
	draw_set_transform(ponto,0,Vector2(-1 if dir.x < 0 else 1,1))
	draw_texture_rect_region(ATLAS[nome],Rect2(Vector2(-r[4],-r[5]),tam),Rect2(Vector2(r[0],r[1]),tam))
	draw_set_transform(Vector2.ZERO)

func passada_armada(acao: String, fase: int, ponto: Vector2):
	var corpo := indice_pose("heroi", acao, fase, direcao)
	var pernas := indice_pose("heroi", "anda", int(passo * 12), direcao)
	var chave := Vector2i(corpo, pernas)
	if not poses_completas.has(chave):
		if atlas_heroi == null:
			atlas_heroi = ATLAS.heroi.get_image()
		var pose := Image.create(160, 144, false, atlas_heroi.get_format())
		# Alinhar os dois quadros pelos pés. A jaqueta cobre o cós.
		for id in [pernas, corpo]:
			var r: Array = dados.poses.heroi.r[id]
			var inicio := int(r[5]) - 45 if id == pernas else 0
			var fim := int(r[3]) if id == pernas else int(r[5]) - (36 if acao == "rec" and fase == 1 else 43)
			var origem := Rect2i(r[0], int(r[1]) + inicio, r[2], fim - inicio)
			var destino := PIVO - Vector2i(r[4], int(r[5]) - inicio)
			pose.blit_rect_mask(atlas_heroi, atlas_heroi, origem, destino)
		if poses_completas.size() >= 96:
			poses_completas.erase(poses_completas.keys()[0])
		poses_completas[chave] = ImageTexture.create_from_image(pose)
	draw_set_transform(ponto, 0, Vector2(-1 if direcao.x < 0 else 1, 1))
	draw_texture(poses_completas[chave], -Vector2(PIVO))
	draw_set_transform(Vector2.ZERO)

func cano() -> Vector2:
	var v = dados.cano["tiro" if tiro > 0.21 else "mira"][indice(direcao,33)]
	return tela(jogador)+Vector2(-v[0] if direcao.x<0 else v[0],v[1])

func _draw():
	var tamanho := campo_visivel()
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
			# Sem mirar, a arma baixa: corpo inteiro em idle/walk.
			# A pose "mira" so entra mirando (ou no instante do tiro/recarga).
			if saque>0:
				# sacando do coldre ao ligar a mira, guardando ao desligar
				quadro("heroi","saca",0 if (saque>0.09)==mirando else 1,direcao,pos)
			elif recarga>0 or mirando or tiro>0.21:
				var acao := "rec" if recarga>0 else ("tiro" if tiro>0.21 else "mira")
				var f := int((1.3-recarga)*3.07) if recarga>0 else 0
				if andando:
					passada_armada(acao, f, pos)
				else:
					quadro("heroi",acao,f,direcao,pos)
			elif andando:
				var fase: int = CORRIDA[int(passo * 8)] if corrida else int(passo * 12)
				quadro("heroi","run" if corrida else "walk",fase,direcao,pos)
			else:
				quadro("heroi","idle",int(Time.get_ticks_msec()/280)%4,direcao,pos)
			if invulneravel>0.4:
				draw_arc(pos,19,0,PI,12,Color("efbc89"),1)
		else:
			quadro(e.nome,e.acao,int(e.fase),e.dir,pos)
	if tiro > 0.27:
		draw_circle(cano(), 4, Color("ffce72"))
	if not mirando or tempo_mira <= 0.09 or recarga > 0:
		return
	var boca := cano()
	var comprimento := int(boca.distance_to(ponto_final))
	for i in range(1, comprimento):
		var ponto := boca.lerp(ponto_final, float(i) / comprimento).round()
		var alpha := 0.55 - 0.22 * i / comprimento + 0.09 * (sin(i * 0.37 + tempo * 5) + sin(i * 0.11 - tempo * 3.1))
		draw_rect(Rect2(ponto, Vector2.ONE), Color(1, 0.18, 0.13, alpha))
	if not alvo_atingido.is_empty():
		draw_circle(ponto_final, 3, Color("ff2f22"))
		draw_circle(ponto_final, 1, Color("ffe3da"))
	var abertura := 4 + roundi((1 - firmeza) * 4) * 2
	for lado in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var inicio: Vector2 = cursor.round() + lado * abertura
		draw_line(inicio, inicio + lado * 6, Color("1a1518bb"), 4)
		draw_line(inicio, inicio + lado * 6, Color("fff1dc"), 2)
