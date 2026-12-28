extends SceneTree

var jogo

func _initialize():
	call_deferred("testar")

func usar(x: int):
	jogo.jogador.x=x
	jogo.atualizar()
	jogo.interagir()

func escolher(texto: String):
	for b in jogo.caixa.get_children():
		if b is Button and b.text==texto:
			b.pressed.emit()
			return
	push_error("Opção ausente: "+texto)
	quit(1)

func testar():
	jogo=load("res://principal.tscn").instantiate()
	jogo.save_path="user://teste-campanha.json"
	root.add_child(jogo)
	jogo.set_physics_process(false)
	escolher("Iniciar")
	for zona in 3:
		if jogo.area!=zona:
			push_error("Zona inesperada")
			quit(1)
			return
		usar(1550)
		escolher("Voltar")
		jogo.jogador.x=845
		jogo.manual=true
		for i in 1800:
			if jogo.tempo_mira > 0.13:
				var menor := INF
				for e in jogo.inimigos:
					var dist: float = jogo.jogador.distance_to(e.pos)
					if e.hp > 0 and dist < menor:
						menor = dist
						jogo.deslocamento = jogo.tela(e.pos) - jogo.tela(jogo.jogador) - Vector2(0, 58)
				if jogo.tiro <= 0 and jogo.recarga <= 0:
					jogo.pedido_tiro = 0.14
			jogo.simular(1.0/60)
			jogo.atualizar()
			if i%20==0:await process_frame
			if jogo.progresso.limpa[zona] or jogo.vida<=0:break
		jogo.manual=false
		if jogo.vida<=0 or not jogo.progresso.limpa[zona]:
			push_error("Combate falhou na zona %d"%zona)
			quit(1)
			return
		if zona==0:
			usar(1040)
			escolher("Voltar")
			usar(1260)
			for item in ["Bomba","Motor","Luz","Voltar"]:escolher(item)
		if zona==1:
			usar(1200)
			for item in ["Admitir +3","Admitir +3","Aliviar −2","Admitir +3","Aliviar −2","Voltar"]:escolher(item)
			usar(750)
			jogo.retomar()
			if jogo.area!=0 or not jogo.progresso.vapor:
				push_error("Falha ao retomar")
				quit(1)
				return
			usar(1550)
		usar(1550)
	if jogo.etapa!="fim" or jogo.abates!=9 or FileAccess.file_exists(jogo.save_path):
		push_error("Extração incompleta")
		quit(1)
		return
	jogo.som.stop()
	await create_timer(0.35).timeout
	print("OK — três zonas, nove abates, dois puzzles, retorno, retomada e extração.")
	quit()
