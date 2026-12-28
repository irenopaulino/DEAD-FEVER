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
| Disparar com a mira ativa | J ou clique esquerdo |
| Mirar | Segure o botão direito ou I. Mova o mouse ou use as setas |
| Recarregar | R |
| Esquivar | Espaço |
| Interagir perto do sinal + | E |
| Pausar | Esc |

No celular, toque na mira para sacar ou guardar a pistola. Ao segurar por mais de 450 ms, a mira baixa quando você solta. Ande com o analógico esquerdo. Arraste à direita para sacar e mover a mira. Solte para manter a posição. Cada toque no botão de munição dispara uma vez com a mira ativa.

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
