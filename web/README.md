# Dead Fever

Protótipo de tiro e exploração pós-apocalíptica em pixel art. Atravesse o pátio, a oficina e a doca. Os puzzles liberam a passagem entre as zonas.

## Jogar

Abra `index.html` no navegador. O jogo inclui imagens, áudio sintetizado e controles para teclado, mouse e toque. O progresso fica no armazenamento local quando o navegador permite.

## Trabalhar no projeto

A versão inicial mantém o nome provisório Zonas na tela do jogo. A tag `zonas-alinhado` guarda o ponto de partida.

| Arquivo | Conteúdo |
| --- | --- |
| codigo/pagina.html | Interface e controles |
| codigo/motor.js | Movimento, câmera, tiros e inimigos |
| codigo/zonas.js | Progressão, puzzles e salvamento |
| codigo/cenario.js | Cenários |
| gerar_heroi.py | Paleta e geração do atlas compartilhado do protagonista |
| codigo/poses.js e provisorios/ | Poses e sprites de base |

Edite os arquivos em `codigo/` e os recursos em `provisorios/`. Na raiz, execute `python3 montar.py` para reconstruir o HTML. Inclua o arquivo gerado no commit com as alterações de origem.

Para testar em Linux com Python, Playwright e Chromium em `/usr/bin/chromium`, execute os comandos abaixo.

```sh
python3 testar.py
python3 testar_camera.py
python3 testar_perfil.py
python3 testar_toque.py
python3 testar_visual.py
```

O arquivo LICENCA.txt acompanha a fonte Courier Prime.
