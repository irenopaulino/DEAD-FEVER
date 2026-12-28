extends "res://scripts/combate.gd"

var save_path := "user://progresso.json"
var progresso := {}
var hud := Control.new()
var painel := ColorRect.new()
var caixa := VBoxContainer.new()
var status := Label.new()
var usar_btn: Button
var toque_id := -1
var toque_origem := Vector2.ZERO
var controle_movel := DisplayServer.is_touchscreen_available()
var botoes := []
var etapa := ""

func _ready():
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
		var disparo := botao(hud,"Atirar",func(): pass)
		disparo.button_down.connect(func():gatilho=true)
		disparo.button_up.connect(func():gatilho=false)
		botao(hud,"Esquiva",esquivar)
		botao(hud,"Recarregar",recarregar)
		botao(hud,"Mirar",func():
			manual=not manual
			alvo_manual=tela(jogador)+direcao*ESCALA*130-Vector2(0,92))
		for b in botoes:
			if b.text in ["Atirar", "Mirar", "Recarregar", "Esquiva"]:
				estilizar_botao(b)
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
	gatilho=false
	toque=Vector2.ZERO
	toque_id=-1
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
	janela("Pausa","WASD · mover     Shift · correr     Espaço · esquivar\nJ · disparar     Mouse · mirar e atirar     R · recarregar\nE · interagir     Esc · pausa\nNo celular, arraste à esquerda para se mover.",[["Continuar",continuar],["Menu inicial",menu]])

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
			KEY_J:disparar(not mirando)
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and not controle_movel:
		alvo_manual=event.position
		apontar(alvo_manual)
		disparar(false)
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x<get_viewport_rect().size.x*0.45:
			toque_id=event.index
			toque_origem=event.position
		elif not event.pressed and event.index==toque_id:
			toque_id=-1
			toque=Vector2.ZERO
		elif event.pressed and manual:alvo_manual=event.position
	if event is InputEventScreenDrag:
		if event.index==toque_id:toque=((event.position-toque_origem)/42).limit_length()
		elif manual:alvo_manual=event.position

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
