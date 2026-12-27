extends "res://scripts/mundo.gd"

var vida := 6
var pente := 8
var abates := 0
var esquiva := 0.0
var impulso := Vector2.ZERO
var toque := Vector2.ZERO
var gatilho := false
var manual := false
var alvo_manual := Vector2.ZERO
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
	var delta := (alvo-tela(jogador)+Vector2(0,92))/ESCALA
	if delta.length()>2:direcao=delta.normalized()
	for e in inimigos:
		var offset := alvo-tela(e.pos)
		if e.hp>0 and absf(offset.x)<19 and offset.y<0 and offset.y>=-112:
			direcao=jogador.direction_to(e.pos)
			return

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
	origem=cano()
	var alcance := 760.0
	var atingido: Dictionary={}
	for e in inimigos:
		var v: Vector2=e.pos-jogador
		var d := v.dot(direcao)
		if e.hp>0 and d>=0 and d<alcance and absf(v.cross(direcao))<16:
			atingido=e
			alcance=d
	var ang := roundf(atan2(direcao.x,direcao.y)*32/PI)*PI/32
	rastro=origem+Vector2(sin(ang),cos(ang))*ESCALA*maxf(1,alcance-34)
	if atingido.is_empty():return
	var cabeca := not automatico and alvo_manual.y<tela(atingido.pos).y-90 and alvo_manual.distance_to(tela(atingido.pos)-Vector2(0,100))<15
	atingido.hp-=9 if cabeca else 1
	atingido.pos=(atingido.pos+direcao*10).clamp(MINIMO,MAXIMO)
	atingido.espera=0.34
	atingido.fase=0
	atingido.acao="hurt" if atingido.hp>0 else "die"
	if atingido.hp<=0:abates+=1

func simular(dt: float):
	impulso=impulso.limit_length()
	esquiva=maxf(0,esquiva-dt)
	invulneravel=maxf(0,invulneravel-dt)
	tiro=maxf(0,tiro-dt)
	if recarga>0:
		recarga=maxf(0,recarga-dt)
		if recarga==0:pente=8
	var v := movimento()
	mirando=manual or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_key_pressed(KEY_I)
	if mirando!=mirando_antes:
		saque=0.18
		mirando_antes=mirando
	saque=maxf(0,saque-dt)
	var mouse := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not DisplayServer.is_touchscreen_available()
	if mouse or (mirando and not manual):alvo_manual=get_local_mouse_position()
	if mirando or mouse:apontar(alvo_manual)
	elif v.length()>0.12 and tiro<0.18:direcao=v.normalized()
	if mouse or gatilho or Input.is_key_pressed(KEY_J):disparar(not mirando and not mouse)
	var velocidade := 40 if mirando else (152 if Input.is_key_pressed(KEY_SHIFT) or toque.length()>0.92 else 66)
	var antes := jogador
	jogador=(jogador+(impulso*205 if esquiva>0.4 else v*velocidade)*dt).clamp(MINIMO,MAXIMO)
	andando=antes!=jogador
	passo=fposmod(passo+jogador.distance_to(antes)/62,1)
	camera_x=clampf(camera_x,jogador.x-45,jogador.x+45)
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
