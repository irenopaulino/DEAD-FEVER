extends "res://scripts/combate.gd"

var save_path := "user://progresso.json"
var progresso := {}
var hud := Control.new()
var painel := ColorRect.new()
var caixa := VBoxContainer.new()
var status := Label.new()
var usar_btn: Button
var controle_movel := DisplayServer.is_touchscreen_available()
var botoes := []
var etapa := ""

func _ready():
	scale = Vector2.ONE * ZOOM
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	preparar_som()
	$Interface.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud.add_child(status)
	status.position=Vector2(12,8)
	status.add_theme_color_override("font_shadow_color",Color.BLACK)
	status.add_theme_font_size_override("font_size",14)
	usar_btn=botao(hud,"Interagir",interagir)
	usar_btn.visible=false
	botao(hud,"II",pausar)
	if controle_movel:
		botao(hud,"Atirar",func(): pass)
		botao(hud,"Esquiva",esquivar)
		botao(hud,"Recarregar",recarregar)
		botao(hud,"Mirar",func(): pass)
		for b in botoes:
			if b.text in ["Atirar", "Mirar", "Recarregar", "Esquiva"]:
				estilizar_botao(b)
				b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.draw.connect(desenhar_alavancas)
	$Interface.add_child(painel)
	painel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	painel.color=Color("0b141ceb")
	var centro := CenterContainer.new()
	painel.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.add_child(caixa)
	caixa.custom_minimum_size.x=380
	caixa.add_theme_constant_override("separation",6)
	get_viewport().size_changed.connect(layout)
	get_window().focus_exited.connect(limpar_dedos)
	layout()
	menu()

func layout():
	var t := get_viewport_rect().size
	usar_btn.position=Vector2(t.x/2-100,38)
	usar_btn.custom_minimum_size=Vector2(200,34)
	for b in botoes:
		match b.text:
			"II":b.position=Vector2(t.x-55,6)
			"Atirar":b.position=t-Vector2(86,62)
			"Esquiva":b.position=t-Vector2(79,116)
			"Recarregar":b.position=t-Vector2(173,56)
			"Mirar":b.position=t-Vector2(159,116)
	queue_redraw()

func botao(pai: Node, texto: String, acao: Callable) -> Button:
	var b := Button.new()
	b.text=texto
	b.focus_mode=Control.FOCUS_NONE
	b.custom_minimum_size=Vector2(44,35)
	b.add_theme_font_size_override("font_size",15)
	b.add_theme_color_override("font_color",Color("ffe2b0"))
	b.pressed.connect(acao)
	pai.add_child(b)
	if pai==hud:botoes.append(b)
	return b

func janela(titulo: String, descricao: String, opcoes: Array=[]):
	limpar_dedos()
	toque=Vector2.ZERO
	hud.hide()
	painel.show()
	for node in caixa.get_children():
		caixa.remove_child(node)
		node.queue_free()
	for txt in [titulo,descricao]:
		var rotulo := Label.new()
		rotulo.text=txt
		rotulo.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		rotulo.add_theme_font_size_override("font_size",28 if txt==titulo else 15)
		rotulo.add_theme_color_override("font_color",Color("ffc472") if txt==titulo else Color("ede3cf"))
		caixa.add_child(rotulo)
	if opcoes.is_empty():opcoes=[["Voltar",continuar]]
	for op in opcoes:botao(caixa,op[0],op[1])

func continuar():
	etapa="jogo"
	painel.hide()
	hud.show()
	atualizar()

func menu():
	etapa="menu"
	var opcoes=[["Iniciar",novo]]
	if FileAccess.file_exists(save_path):opcoes.push_front(["Continuar",retomar])
	janela("DEAD FEVER","SETOR INDUSTRIAL    /    01 — 03\nAtravesse a quarentena até a doca.",opcoes)

func pausar():
	etapa="pausa"
	janela("Pausa","WASD · mover     Shift · correr     Espaço · esquivar\nJ · disparar     Mouse · mirar e atirar     R · recarregar\nE · interagir     Esc · pausa\nToque na mira para sacar ou guardar. Use o analógico direito para mirar.",[["Continuar",continuar],["Menu inicial",menu]])

func novo():
	progresso={"limpa":[false,false,false],"energia":false,"vapor":false}
	vida=6
	pente=8
	abates=0
	entrar(0)

func salvar():
	progresso.merge({"area":area,"vida":vida,"pente":pente,"abates":abates},true)
	var arquivo := FileAccess.open(save_path,FileAccess.WRITE)
	if arquivo:arquivo.store_string(JSON.stringify(progresso))

func retomar():
	var salvo = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not salvo is Dictionary or not salvo.has("limpa"):
		novo()
		return
	progresso=salvo
	vida=salvo.vida
	pente=salvo.pente
	abates=salvo.abates
	entrar(salvo.area,salvo.direita)

func entrar(i: int, direita:=false):
	area=i
	progresso.direita=direita
	jogador=Vector2(1460 if direita else 845,710)
	camera_x=jogador.x
	direcao=Vector2.LEFT if direita else Vector2.RIGHT
	invulneravel=1
	recarga=0
	tiro=0
	esquiva=0
	manual=false
	limpar_dedos()
	velocidade = Vector2.ZERO
	andando=false
	inimigos.clear()
	if not progresso.limpa[area]:infectados()
	salvar()
	continuar()

func atualizar():
	var zona=dados.zonas[area]
	var vivos := inimigos.filter(func(e):return e.hp>0).size()
	if vivos==0 and not progresso.limpa[area]:
		progresso.limpa[area]=true
		salvar()
	liberada=[progresso.energia,progresso.vapor,progresso.limpa[2]][area]
	var objetivo="Saída →"
	if vivos:objetivo="Infectados · %d"%vivos
	elif not liberada:
		objetivo="Registro de pressão" if area==1 else ("Quadro elétrico" if progresso.has("fusivel") else "Busque o fusível")
	status.text="%s   /   %s      Vida %d/6     Pente %s"%[zona.nome,objetivo,vida,"…" if recarga>0 else str(pente)]
	foco=[]
	for p in zona.pontos:
		if absf(p[0]-jogador.x)<62:
			foco=p
			break
	usar_btn.visible=not foco.is_empty()
	if usar_btn.visible:usar_btn.text=("E · " if not controle_movel else "")+foco[2]
	queue_redraw()

func interagir():
	if foco.is_empty():return
	var id=foco[1]
	if not progresso.limpa[area]:
		janela("Área insegura","Elimine os infectados antes de prosseguir.")
		return
	match id:
		"voltar":entrar(area-1,true)
		"ir":
			if not liberada:janela("Passagem bloqueada","Confira o painel à esquerda do portão.")
			elif area<2:entrar(area+1)
			else:
				etapa="fim"
				if FileAccess.file_exists(save_path):DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
				janela("Extração","Três zonas liberadas · %d infectados abatidos"%abates,[["Jogar de novo",novo],["Menu inicial",menu]])
		"fusivel":
			progresso.fusivel=true
			salvar()
			janela("Fusível de cerâmica","Bilhete no estojo\nPrimeiro a bomba, por último a luz.\nO motor fica entre os dois.")
		"painel":
			if liberada:janela("Quadro elétrico","Energia restaurada.")
			elif not progresso.has("fusivel"):janela("Circuito aberto","Busque o fusível no estojo à esquerda.")
			else:circuito([])
		"registro":
			if liberada:janela("Pressão estável","A passagem está livre.")
			else:pressao(0)
		"kit","municao":
			if progresso.has(id):janela("Vazio","Você já recolheu este item.")
			elif id=="kit" and vida==6:janela("Armário médico","Vida completa.")
			else:
				if id=="kit":vida=mini(6,vida+3)
				else:pente=8
				progresso[id]=true
				salvar()
				janela("Suprimentos","Curativo aplicado." if id=="kit" else "Pente cheio.")

func circuito(seq: Array):
	if seq.size()==3:
		if seq==["Bomba","Motor","Luz"]:
			progresso.energia=true
			salvar()
			janela("Energia restaurada","Portão da oficina liberado.")
		else:janela("Sobrecarga","Confira o bilhete no estojo.",[["Tentar novamente",circuito.bind([])],["Voltar",continuar]])
		return
	var opcoes=[]
	for item in ["Luz","Bomba","Motor"]:
		if item not in seq:opcoes.append([item,circuito.bind(seq+[item])])
	opcoes.append(["Voltar",continuar])
	janela("Partida manual","Acione os circuitos na ordem correta.\n"+"  ›  ".join(seq),opcoes)

func pressao(n: int):
	if n==5:
		progresso.vapor=true
		salvar()
		janela("Pressão estável","A doca está acessível.")
		return
	var opcoes=[]
	if n<=5:opcoes.append(["Admitir +3",pressao.bind(n+3)])
	if n>=2:opcoes.append(["Aliviar −2",pressao.bind(n-2)])
	opcoes.append(["Voltar",continuar])
	janela("Registro de pressão","Estabilize em 5 bar sem ultrapassar 8 bar.\nPressão atual · %d bar"%n,opcoes)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		if not painel.visible:pausar()
		elif etapa in ["jogo","pausa"]:continuar()
		return
	if painel.visible:return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_E:interagir()
			KEY_R:recarregar()
			KEY_SPACE:esquivar()
			KEY_J, KEY_Z: pedido_tiro = 0.14
	if event is InputEventMouseMotion and not controle_movel:
		mouse_ativo = true
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not controle_movel:
		pedido_tiro = 0.14

var dedos := {}
var inicio_mira := -1
var ultimo_arrasto := 0

func limpar_dedos():
	dedos.clear()
	inicio_mira = -1
	toque = Vector2.ZERO
	alavanca = Vector2.ZERO
	arrasto = Vector2.ZERO
	manual = false
	pedido_tiro = 0

func base_direita() -> Vector2:
	return hud.size - Vector2(227, 68)

func desenhar_alavancas():
	for par in [[Vector2(65, hud.size.y - 68), toque], [base_direita(), alavanca]]:
		hud.draw_circle(par[0], 49, Color("14202a70"))
		hud.draw_arc(par[0], 49, 0, TAU, 48, Color("ffe6bc80"), 2)
		hud.draw_circle(par[0] + par[1] * 36, 16, Color("ffe6bcaa"))

func _input(event):
	if not controle_movel or painel.visible:
		return
	if event is InputEventScreenTouch and event.pressed:
		var acao := ""
		for b in botoes:
			if b.visible and b.get_global_rect().has_point(event.position):
				if b == usar_btn or b.text == "II":
					return
				acao = b.text
				break
		if acao == "":
			if event.position.distance_to(base_direita()) <= 51:
				acao = "analogico"
			elif event.position.x < hud.size.x * 0.42:
				acao = "andar"
			else:
				acao = "arrastar"
		if dedos.values().has(acao):
			return
		dedos[event.index] = acao
		match acao:
			"Mirar":
				inicio_mira = -1 if manual else Time.get_ticks_msec()
				manual = not manual
			"Atirar": pedido_tiro = 0.14
			"Recarregar": recarregar()
			"Esquiva": esquivar()
			"andar": toque = ((event.position - Vector2(65, hud.size.y - 68)) / 44).limit_length()
			"analogico": alavanca = ((event.position - base_direita()) / 44).limit_length()
		if acao in ["arrastar", "Atirar"]:
			ultimo_arrasto = Time.get_ticks_msec()
	elif event is InputEventScreenTouch and dedos.has(event.index):
		match dedos[event.index]:
			"andar": toque = Vector2.ZERO
			"analogico": alavanca = Vector2.ZERO
			"Mirar":
				if inicio_mira >= 0 and Time.get_ticks_msec() - inicio_mira > 450:
					manual = false
				inicio_mira = -1
		dedos.erase(event.index)
	elif event is InputEventScreenDrag and dedos.has(event.index):
		match dedos[event.index]:
			"andar": toque = ((event.position - Vector2(65, hud.size.y - 68)) / 44).limit_length()
			"analogico": alavanca = ((event.position - base_direita()) / 44).limit_length()
			"arrastar", "Atirar":
				var agora := Time.get_ticks_msec()
				var rapidez: float = event.relative.length() / maxi(4, agora - ultimo_arrasto)
				ultimo_arrasto = agora
				if manual:
					arrasto += event.relative / ZOOM * (0.75 + minf(1.35, rapidez * 1.5))
	else:
		return
	hud.queue_redraw()
	get_viewport().set_input_as_handled()

func _physics_process(dt):
	if painel.visible:return
	simular(dt)
	if vida<=0:
		etapa="morte"
		janela("Você caiu","Retome na entrada da zona.",[["Tentar de novo",retomar],["Menu inicial",menu]])
		return
	atualizar()

func estilizar_botao(b: Button):
	var diametro := 54 if b.text == "Atirar" else 46
	b.custom_minimum_size = Vector2.ONE * diametro
	b.add_theme_font_size_override("font_size", 1)
	for estado in ["normal", "hover", "pressed", "hover_pressed"]:
		var estilo := StyleBoxFlat.new()
		estilo.set_corner_radius_all(30)
		estilo.set_border_width_all(1)
		estilo.border_color = Color("e9d4aeb0")
		estilo.bg_color = Color("872f35da") if b.text == "Atirar" else Color("18232bd0")
		if estado.contains("pressed"):
			estilo.bg_color = estilo.bg_color.lightened(0.35)
		b.add_theme_stylebox_override(estado, estilo)
		b.add_theme_color_override("font_" + estado + "_color", Color.TRANSPARENT)
	b.add_theme_color_override("font_color", Color.TRANSPARENT)
	b.size = b.custom_minimum_size
	b.draw.connect(desenhar_icone.bind(b))

func desenhar_icone(b: Button):
	var c := b.size / 2
	var cor := Color("ffe6bc")
	match b.text:
		"Mirar":
			b.draw_arc(c, 9, 0, TAU, 32, cor, 2, true)
			for lado in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				b.draw_line(c + lado * 6, c + lado * 13, cor, 2, true)
			b.draw_circle(c, 1.5, cor)
		"Atirar":
			for x in [-6, 2]:
				b.draw_rect(Rect2(c + Vector2(x, -6), Vector2(5, 14)), cor)
				b.draw_circle(c + Vector2(x + 2.5, -6), 2.5, cor)
				b.draw_line(c + Vector2(x, 10), c + Vector2(x + 5, 10), cor, 2)
		"Esquiva":
			for x in [-5, 3]:
				b.draw_polyline(PackedVector2Array([c + Vector2(x - 3, -7), c + Vector2(x + 4, 0), c + Vector2(x - 3, 7)]), cor, 2.5, true)
		"Recarregar":
			b.draw_arc(c, 9, -0.9 * PI, 0.7 * PI, 32, cor, 2, true)
			b.draw_colored_polygon(PackedVector2Array([c + Vector2(-13, -10), c + Vector2(-4, -7), c + Vector2(-12, -2)]), cor)
