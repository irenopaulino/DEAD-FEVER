extends "res://scripts/combate.gd"

var save_path := "user://progresso.json"
var progresso := {}
var hud := Control.new()
var painel := ColorRect.new()
var caixa := VBoxContainer.new()
var status := Label.new()
var usar_btn: Button
var controles := preload("res://scripts/controles_toque.gd").new()
var controle_movel := DisplayServer.is_touchscreen_available()
var pausa_btn: Button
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
	hud.add_child(controles)
	controles.hide()
	controles.movimento.connect(func(valor: Vector2): toque = valor)
	controles.mira.connect(mirar_toque)
	controles.gatilho.connect(func(ativo: bool): gatilho = ativo)
	controles.esquiva.connect(esquivar)
	controles.recarga.connect(recarregar)
	controles.pode_iniciar = toque_no_cenario
	pausa_btn = botao(hud, "Ⅱ", pausar)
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
	get_window().focus_exited.connect(controles.limpar)
	layout()
	menu()

func layout():
	var t := get_viewport_rect().size
	usar_btn.position=Vector2(t.x/2-100,38)
	usar_btn.custom_minimum_size=Vector2(200,34)
	pausa_btn.position = Vector2(t.x - 55, 6)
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
	return b

func janela(titulo: String, descricao: String, opcoes: Array=[]):
	gatilho=false
	toque=Vector2.ZERO
	controles.limpar()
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
	controles.visible = controle_movel
	atualizar()

func menu():
	etapa="menu"
	var opcoes=[["Iniciar",novo]]
	if FileAccess.file_exists(save_path):opcoes.push_front(["Continuar",retomar])
	janela("DEAD FEVER","SETOR INDUSTRIAL    /    01 — 03\nAtravesse a quarentena até a doca.",opcoes)

func pausar():
	etapa="pausa"
	janela("Pausa","WASD · mover     Shift · correr     Espaço · esquivar\nJ · disparar     Mouse · mirar e atirar     R · recarregar\nE · interagir     Esc · pausa\nNo celular, use o joystick para andar. Arraste no cenário para mirar.",[["Continuar",continuar],["Menu inicial",menu]])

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
	mirando=false
	mirando_antes=false
	saque=0.0
	controles.limpar()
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
	if event is InputEventScreenTouch and event.pressed and toque_no_cenario(event.position):
		controle_movel = true
		controles.show()
		controles.iniciar(event.index, event.position)

func toque_no_cenario(pos: Vector2) -> bool:
	for botao_hud in [pausa_btn, usar_btn]:
		if botao_hud.visible and botao_hud.get_global_rect().has_point(pos):
			return false
	return true

func mirar_toque(posicao: Vector2):
	manual = true
	alvo_manual = posicao

func _physics_process(dt):
	if painel.visible:return
	simular(dt)
	if vida<=0:
		etapa="morte"
		janela("Você caiu","Retome na entrada da zona.",[["Tentar de novo",retomar],["Menu inicial",menu]])
		return
	atualizar()
