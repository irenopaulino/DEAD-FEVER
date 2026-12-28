extends "res://scripts/mundo.gd"

var vida := 6
var pente := 8
var abates := 0
var esquiva := 0.0
var impulso := Vector2.ZERO
var toque := Vector2.ZERO
var gatilho := false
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
	esquiva=0.7
	invulneravel=0.36
	recarga=0
	impulso=movimento()
	if impulso.is_zero_approx():impulso=-direcao

func movimento() -> Vector2:
	var v := Vector2.ZERO
	for par in [[KEY_A,KEY_LEFT,Vector2.LEFT],[KEY_D,KEY_RIGHT,Vector2.RIGHT],[KEY_W,KEY_UP,Vector2.UP],[KEY_S,KEY_DOWN,Vector2.DOWN]]:
		if Input.is_key_pressed(par[0]) or Input.is_key_pressed(par[1]):v+=par[2]
	return (v+toque).limit_length()

func apontar(alvo: Vector2):
	var ombro := tela(jogador) - Vector2(0, 92)
	if alvo.distance_to(ombro) < 14.0:
		return
	var preferida := ((alvo - ombro) / ESCALA).normalized()
	var erro_minimo := INF
	for i in 64:
		var angulo := TAU * i / 64.0
		var vista := Vector2(sin(angulo), cos(angulo))
		var eixo := eixo_da_arma(vista, false).normalized()
		var delta := alvo - cano(vista)
		var distancia := maxf(delta.dot(eixo), 0.0)
		var erro := (delta - eixo * distancia).length_squared()
		erro += 24.0 * (1.0 - vista.dot(preferida))
		if erro < erro_minimo:
			erro_minimo = erro
			direcao = vista

func disparar(automatico: bool):
	if tiro>0 or recarga>0 or esquiva>0.4:return
	if pente<=0:
		recarregar()
		return
	if automatico:
		var melhor := INF
		for e in inimigos:
			var dist := jogador.distance_to(e.pos)
			if e.hp>0 and dist<melhor and get_viewport_rect().has_point(tela(e.pos)):
				melhor=dist
				direcao=jogador.direction_to(e.pos)
	pente-=1
	tiro=0.34
	som.play()
	direcao_tiro = direcao_da_vista(direcao)
	var alcance := 760.0
	var atingido: Dictionary = {}
	var cabeca := false
	var boca := cano(direcao_tiro)
	var eixo := eixo_da_arma(direcao_tiro, false)
	for e in inimigos:
		if e.hp <= 0:
			continue
		var d: float
		var acertou_cabeca := false
		if automatico:
			var delta: Vector2 = e.pos - jogador
			d = delta.dot(direcao_tiro)
			if d < 0 or absf(delta.cross(direcao_tiro)) >= 16:
				continue
			d = maxf(1.0, d - 34.0)
		else:
			var pes := tela(e.pos)
			var tronco := cruzar_alvo(boca, eixo, pes - Vector2(0, 52), Vector2(14, 43))
			var rosto := cruzar_alvo(boca, eixo, pes - Vector2(0, 98), Vector2(10, 13))
			acertou_cabeca = rosto < tronco
			d = minf(tronco, rosto)
		if d < alcance:
			atingido = e
			alcance = d
			cabeca = acertou_cabeca
	alcance_tiro = alcance
	if atingido.is_empty():
		return
	atingido.hp-=9 if cabeca else 1
	atingido.pos=(atingido.pos+direcao*10).clamp(MINIMO,MAXIMO)
	atingido.espera=0.34
	atingido.fase=0
	atingido.acao="hurt" if atingido.hp>0 else "die"
	if atingido.hp<=0:abates+=1

func cruzar_alvo(boca: Vector2, eixo: Vector2, centro: Vector2, raios: Vector2) -> float:
	var origem_local := (boca - centro) / raios
	var eixo_local := eixo / raios
	var a := eixo_local.length_squared()
	var b := origem_local.dot(eixo_local)
	var c := origem_local.length_squared() - 1.0
	var discriminante := b * b - a * c
	if discriminante < 0.0:
		return INF
	var raiz := sqrt(discriminante)
	if (-b + raiz) / a < 0.0:
		return INF
	return maxf(1.0, (-b - raiz) / a)

func simular(dt: float):
	impulso=impulso.limit_length()
	esquiva=maxf(0,esquiva-dt)
	invulneravel=maxf(0,invulneravel-dt)
	tiro=maxf(0,tiro-dt)
	if recarga>0:
		recarga=maxf(0,recarga-dt)
		if recarga==0:pente=8
	var v := movimento()
	var mouse := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not DisplayServer.is_touchscreen_available() and not manual
	mirando = manual or mouse or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_key_pressed(KEY_I)
	if mirando != mirando_antes:
		saque = 0.12
		mirando_antes = mirando
	saque = maxf(0.0, saque - dt)
	if mirando and not manual:
		alvo_manual = get_local_mouse_position()
	if not mirando and v.length() > 0.12 and tiro < 0.18:
		direcao = v.normalized()
	var velocidade := 40 if mirando else (152 if Input.is_key_pressed(KEY_SHIFT) or toque.length()>0.92 else 66)
	var antes := jogador
	jogador=(jogador+(impulso*205 if esquiva>0.4 else v*velocidade)*dt).clamp(MINIMO,MAXIMO)
	andando=antes!=jogador
	passo=fposmod(passo+jogador.distance_to(antes)/62,1)
	camera_x=clampf(camera_x,jogador.x-45,jogador.x+45)
	if mirando:
		apontar(alvo_manual)
	if mouse or gatilho or Input.is_key_pressed(KEY_J):
		disparar(not mirando)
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
