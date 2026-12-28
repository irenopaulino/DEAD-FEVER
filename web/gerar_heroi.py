"""Conserva a geometria e o rosto do atlas original e aplica a roupa preta."""
import json
from pathlib import Path

from PIL import Image

root = Path(__file__).resolve().parent
arte = root.parent / "arte"
with Image.open(root / "provisorios/heroi.png") as fonte:
    atlas = fonte.copy()

# Os índices da roupa são comuns a todas as poses. A transparência vem da fonte.
paleta = atlas.getpalette()
tons = (
    "090b10 15181e 252930 40454c 0b0d12 181b21 292d35 3f454d "
    "743e30 ad6848 d59465 efbd8b 352722 5c4639 958578 101116 "
    "36383c 090b10 22252c 140f12"
)
paleta[:60] = bytes.fromhex(tons)
atlas.putpalette(paleta)

# A pose parada fornece uma cabeça rígida por direção. O pivô acompanha
# o deslocamento da cabeça no quadro, sem esticar a imagem com o tronco.
dados = json.loads((arte / "dados.json").read_text())["poses"]["heroi"]
folha = atlas.convert("RGBA")
altura = 14


def cabeca(indice, topo=0):
    x, y, largura, _, _, _ = dados["r"][indice]
    # O cabelo separa a silhueta da cabeça da arma durante o recuo.
    cabelo = [i for i in range(largura) for j in range(10)
              if 12 <= atlas.getpixel((x + i, y + topo + j)) <= 14]
    meio = cabelo[len(cabelo) // 2]
    linha = [i for i in range(max(0, meio - 8), min(largura, meio + 9))
             if folha.getpixel((x + i, y + topo + 6))[3]]
    esquerda = direita = min(linha, key=lambda i: abs(i - meio))
    while esquerda - 1 in linha:
        esquerda -= 1
    while direita + 1 in linha:
        direita += 1
    return x + (esquerda + direita + 1) // 2, y + topo


def retrato(vista):
    cx, y = cabeca(dados["idle"][0] + vista)
    return folha.crop((cx - 7, y, cx + 7, y + altura))


rostos = [retrato(i) for i in range(9)]
for acao in ("walk", "run", "anda", "saca", "mira", "tiro", "rec"):
    inicio, fases, vistas = dados[acao]
    for fase in range(fases):
        for vista in range(vistas):
            indice = inicio + fase * vistas + vista
            angulo = vista * 32 // (vistas - 1)
            direcao = sum(angulo >= limite for limite in (3, 6, 11, 14, 19, 22, 27, 31))
            topo = 0
            if acao == "tiro" and angulo >= 22:
                topo = (2, 3, 3, 5, 6, 6, 7, 8, 8, 8, 9)[angulo - 22]
            cx, y = cabeca(indice, topo)
            x, _, largura, *_ = dados["r"][indice]
            esquerda = max(x, min(cx - 7, x + largura - 14))
            folha.paste(rostos[direcao], (esquerda, y))

folha.save(arte / "heroi.png")
