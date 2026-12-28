extends "res://scripts/mundo.gd"

var vida := 6
var pente := 8
var abates := 0
var esquiva := 0.0
var impulso := Vector2.ZERO
var toque := Vector2.ZERO
var pedido_tiro := 0.0
var alavanca := Vector2.ZERO
var arrasto := Vector2.ZERO
var deslocamento := Vector2.ZERO
var mouse_ativo := false
var coice := 0.0
var velocidade := Vector2.ZERO
var alvo_cursor := {}
var cabeca := false
var mascaras := {}
var lento := 0.0
var tempo_seta := 0.0
var manual := false
var mirando_antes := false
var som := AudioStreamPlayer.new()

func preparar_som():
	add_child(som)
	var onda := AudioStreamWAV.new()
	onda.format = AudioStreamWAV.FORMAT_16_BITS
	onda.mix_rate = 22050
	var bytes := PackedByteArray()
	bytes.resize(8800)
	for i in 4400:
		var t := i/22050.0
		var ruido := randf_range(-1,1)*exp(-36*t)
		bytes.encode_s16(i*2,int(16000*(ruido+sin(480*t)*exp(-19*t))))
	onda.data = bytes
	som.stream = onda
	som.volume_db = -9

func infectados():
	inimigos.clear()
	for a in dados.zonas[area].alvos:
		var rapida: bool = a[2]==1
		inimigos.append({"pos":Vector2(a[0],a[1]),"nome":"morta" if rapida else "morto",
			"hp":3 if rapida else 4,"vel":50 if rapida else 34,"dir":Vector2.LEFT,
			"acao":"walk","fase":0.0,"espera":0.0})

func recarregar():
	if recarga<=0 and pente<8:
		recarga=1.3

func esquivar():
	if esquiva>0:return
	esquiva=0.65
	invulneravel=0.3
	recarga=0
	impulso=movimento()
	for e in inimigos:
		if e.acao == "atk" and e.fase >= 1.42 and e.fase < 3 and jogador.distance_to(e.pos) < 52:
			lento = 1.5
			invulneravel = 0.7
			direcao = jogador.direction_to(e.pos)
			if DisplayServer.is_touchscreen_available():
				manual = true
			break
	if impulso.is_zero_approx():
		impulso = -direcao

func movimento() -> Vector2:
	var v := Vector2.ZERO
	for par in [[KEY_A,KEY_LEFT,Vector2.LEFT],[KEY_D,KEY_RIGHT,Vector2.RIGHT],[KEY_W,KEY_UP,Vector2.UP],[KEY_S,KEY_DOWN,Vector2.DOWN]]:
		if Input.is_key_pressed(par[0]) or (not mirando and Input.is_key_pressed(par[1])):v+=par[2]
	return (v+toque).limit_length()

func parte_do_corpo(e: Dictionary) -> String:
	var ficha: Dictionary = dados.poses[e.nome]
	var seq: Array = ficha[e.acao]
	var frame := clampi(int(e.fase), 0, int(seq[1]) - 1)
	var r: Array = ficha.r[int(seq[0]) + frame * int(seq[2]) + indice(e.dir, seq[2])]
	var local := (cursor - tela(e.pos)).floor()
	if e.dir.x < 0:
		local.x = -local.x - 1
	local += Vector2(r[4], r[5])
	if not Rect2(-2, -2, r[2] + 4, r[3] + 4).has_point(local):
		return ""
	if not mascaras.has(e.nome):
		var mascara := BitMap.new()
		mascara.create_from_image_alpha(ATLAS[e.nome].get_image())
		mascaras[e.nome] = mascara
	for j in range(-2, 3):
		for i in range(-2, 3):
			var pixel := Vector2i(local) + Vector2i(i, j)
			if Rect2i(0, 0, r[2], r[3]).has_point(pixel) and mascaras[e.nome].get_bit(pixel.x + int(r[0]), pixel.y + int(r[1])):
				var fracao: float = local.y / r[5]
				return "cabeca" if fracao < 0.2 else ("perna" if fracao > 0.62 else "tronco")
	return ""

func apontar(dt: float):
	var pes := tela(jogador)
	var anterior := deslocamento
	var setas := Vector2(int(Input.is_key_pressed(KEY_RIGHT)) - int(Input.is_key_pressed(KEY_LEFT)), int(Input.is_key_pressed(KEY_DOWN)) - int(Input.is_key_pressed(KEY_UP)))
	if setas != Vector2.ZERO:
		mouse_ativo = false
		tempo_seta += dt
		deslocamento += setas * (27 + 175 * pow(minf(1, tempo_seta / 0.5), 1.6)) * dt * 2
	else:
		tempo_seta = 0
	if alavanca.length() > 0.2:
		mouse_ativo = false
		var distancia := clampf(alavanca.length() * 190, 70, 190)
		var destino := alavanca.normalized() * ESCALA * distancia - Vector2(0, 92)
		deslocamento = deslocamento.lerp(destino, minf(1, 12 * dt))
	if mouse_ativo:
		deslocamento = deslocamento.lerp(get_local_mouse_position() - pes, minf(1, 20 * dt))
	deslocamento += arrasto
	arrasto = Vector2.ZERO
	deslocamento = (pes + deslocamento).clamp(Vector2(8,8), campo_visivel() - Vector2(8,8)) - pes
	var rapidez := anterior.distance_to(deslocamento) / (2 * dt)
	var ajuste := 0.95
	if rapidez > 60:
		ajuste = -2.2
	elif rapidez > 20:
		ajuste = 0.1
	elif velocidade.length() > 8:
		ajuste = -1.2 if firmeza > 0.45 else 0.5
	firmeza = clampf(firmeza + ajuste * dt, 0, 1)
	var amplitude := deg_to_rad(0.3 + 1.5 * pow(1 - firmeza, 1.4)) * clampf((deslocamento + Vector2(0,68)).length(), 68, 400)
	var oscilacao := Vector2(sin(tempo * 1.6 + 2) * 0.6 + sin(tempo * 3.9) * 0.3, sin(tempo * 2.1) * 0.62 + sin(tempo * 4.7 + 1.3) * 0.34)
	cursor = pes + deslocamento + oscilacao * amplitude - Vector2(0, coice)
	alvo_cursor = {}
	cabeca = false
	for e in inimigos:
		if e.hp <= 0 or (not alvo_cursor.is_empty() and alvo_cursor.pos.y > e.pos.y):
			continue
		var parte := parte_do_corpo(e)
		if parte != "":
			alvo_cursor = e
			cabeca = parte == "cabeca"
	var delta := (cursor - pes + Vector2(0, 92)) / ESCALA
	if not alvo_cursor.is_empty():
		delta = alvo_cursor.pos - jogador
	if delta.length() > 14:
		direcao = delta.normalized()
	laser()

func laser():
	var angulo := roundf(atan2(direcao.x, direcao.y) * 32 / PI) * PI / 32
	var raio := Vector2(sin(angulo), cos(angulo))
	var alcance := 760.0
	alvo_atingido = {}
	for e in inimigos:
		if e.hp <= 0:
			continue
		var v: Vector2 = e.pos - jogador
		var d := v.dot(raio)
		if d > 4 and d < alcance and absf(v.cross(raio)) < (14 if e == alvo_cursor else 9):
			alvo_atingido = e
			alcance = d
	if alvo_atingido.is_empty():
		alcance = 32
		while alcance < 760 and (jogador + raio * alcance).clamp(MINIMO, MAXIMO) == jogador + raio * alcance:
			alcance += 6
	var eixo := raio * ESCALA
	if tiro > 0.21:
		eixo.y -= tan(deg_to_rad(16)) * ESCALA.x * cos(deg_to_rad(14))
	ponto_final = cano() + eixo * maxf(1, alcance - 48 / ESCALA.x)

func disparar():
	if pente == 0:
		recarregar()
		return
	pente -= 1
	coice = clampf(cursor.distance_to(cano()) * 0.1, 10, 30)
	tiro = 0.34
	som.play()
	velocidade -= direcao * 22
	if alvo_atingido.is_empty():
		return
	var e := alvo_atingido
	e.hp -= 9 if cabeca and e == alvo_cursor else 1
	e.pos = (e.pos + direcao * 10).clamp(MINIMO, MAXIMO)
	e.espera = 0.34
	e.fase = 0
	e.acao = "hurt" if e.hp > 0 else "die"
	if e.hp <= 0:
		abates += 1

func simular(dt: float):
	tempo += dt
	lento = maxf(0, lento - dt)
	esquiva = maxf(0, esquiva - dt)
	invulneravel = maxf(0, invulneravel - dt)
	tiro = maxf(0, tiro - dt)
	coice = move_toward(coice, 0, (48 + coice * 9) * dt)
	if recarga > 0:
		recarga = maxf(0, recarga - dt)
		if recarga == 0:
			pente = 8
	mirando = manual or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_key_pressed(KEY_I)
	if mirando != mirando_antes:
		saque = 0.18
		mirando_antes = mirando
		firmeza = 0
		deslocamento = direcao * ESCALA * 130 - Vector2(0,92)
		mouse_ativo = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	saque = maxf(0, saque - dt)
	tempo_mira = tempo_mira + dt if mirando else 0.0
	var v := movimento()
	if v.length() < 0.18:
		v = Vector2.ZERO
	var ocupado := mirando or recarga > 0
	corrida = not ocupado and (Input.is_key_pressed(KEY_SHIFT) or toque.length() > 0.92)
	var re := v != Vector2.ZERO and absf(v.angle_to(direcao)) > deg_to_rad(100)
	var ritmo := (32 if re else 42) if ocupado else (152 if corrida else 66)
	var aceleracao := (620 if v != Vector2.ZERO else 380) * dt
	velocidade.x = move_toward(velocidade.x, v.x * ritmo, aceleracao)
	velocidade.y = move_toward(velocidade.y, v.y * ritmo, aceleracao)
	if not mirando and v != Vector2.ZERO:
		direcao = Vector2.from_angle(rotate_toward(direcao.angle(), v.angle(), deg_to_rad(900) * dt))
	if esquiva > 0.35:
		velocidade = impulso * 205 * (1 - (0.65 - esquiva) * 1.4)
	var antes := jogador
	jogador = (jogador + velocidade * dt).clamp(MINIMO, MAXIMO)
	andando = jogador.distance_to(antes) > 5 * dt
	passo = fposmod(passo + jogador.distance_to(antes) * (-1 if ocupado and re else 1) / (104 if corrida else 62), 1)
	camera_x = clampf(camera_x, jogador.x - 45 / ZOOM, jogador.x + 45 / ZOOM)
	if mirando:
		apontar(dt)
		if pedido_tiro > 0 and tempo_mira > 0.13 and tiro <= 0 and recarga <= 0 and esquiva <= 0.35:
			pedido_tiro = 0
			disparar()
	else:
		pedido_tiro = 0
	pedido_tiro = maxf(0, pedido_tiro - dt)
	if lento > 0:
		dt *= 0.3
	for e in inimigos:
		if e.hp<=0:
			e.fase=minf(7,e.fase+dt*7)
			continue
		e.espera-=dt
		var d := jogador.distance_to(e.pos)
		if e.acao=="atk":
			e.fase+=dt*6
			if e.fase>=3:
				if d<42 and invulneravel<=0:
					vida-=1
					invulneravel=1.1
				e.acao="idle"
				e.fase=0
				e.espera=0.65
		elif e.espera<=0:
			e.dir=e.pos.direction_to(jogador)
			if d<35:
				e.acao="atk"
				e.fase=0
			else:
				e.acao="walk"
				e.pos+=e.dir*e.vel*dt
				e.fase=fposmod(e.fase+e.vel*dt/3.7,12)
