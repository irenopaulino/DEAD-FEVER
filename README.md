# Dead Fever

Jogo de tiro e exploração pós-apocalíptica em pixel art. Atravesse o pátio, restabeleça a energia, controle a pressão na oficina e alcance a extração na doca.

## Abrir na Godot

1. Clone este repositório ou extraia o ZIP.
2. Na Godot 4.7.2, escolha **Importar** e selecione o arquivo `project.godot` da raiz.
3. Aguarde a importação das imagens e pressione **F5**. Selecione **Iniciar**.

O jogo salva o progresso em `user://progresso.json`. **Continuar** retoma a partir da entrada da zona. Iniciar uma nova partida substitui o progresso anterior.

## Controles

| Ação | Tecla ou botão |
| --- | --- |
| Andar e correr | WASD ou setas, Shift para correr |
| Atirar com mira automática | J |
| Mirar e disparar manualmente | Botão direito ou I para mirar, esquerdo para atirar |
| Recarregar | R |
| Esquivar | Espaço |
| Interagir perto do sinal + | E |
| Pausar | Esc |

Em telas sensíveis ao toque, arraste do lado esquerdo para andar e use os botões à direita para as ações.

## Editar

- `principal.tscn` é a cena inicial. A interface é construída em `scripts/jogo.gd`, junto com a progressão, os puzzles e o salvamento.
- `scripts/combate.gd` controla o movimento, a mira, os disparos e os infectados.
- `scripts/mundo.gd` desenha os cenários e os personagens usando os atlas PNG e os dados de poses e zonas de `arte/`.
- `web/` guarda o protótipo anterior. A Godot usa os recursos já exportados. Para recriá-los a partir da versão web, execute `python3 web/montar.py` e depois `python3 web/exportar.py` com Playwright e Chromium em `/usr/bin/chromium`. Isso substitui os PNG e o JSON de `arte/`. A licença em `web/LICENCA.txt` se refere à fonte.

## Testar no Linux

Com a Godot no PATH, execute na raiz do projeto

```sh
godot --headless --editor --import
godot --headless --script res://testes/campanha.gd
```

O teste simula o combate, posiciona o jogador nos pontos de interação e aciona os botões dos puzzles. Usa um arquivo de teste separado do progresso do jogador.
