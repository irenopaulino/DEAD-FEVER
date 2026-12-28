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

# Traços internos alinhados à têmpora em cada vista. A silhueta, o cabelo,
# a gola e o canal alfa vêm integralmente do sprite original.
poses = json.loads((arte / "dados.json").read_text())["poses"]["heroi"]
cores = {"s": 8, "m": 9, "a": 10, "l": 11, "o": 19, "b": 12}
tracos = [
    ("maallllam", "mssalaasm", "asolllosm", "maalallam", "msamsaama", "mmalllaa.", "ssmsssam.", "bsmaaas.."),
    ("maallla", "ssmlass", "aollamo", "mallala", "maamsal", "maallla", "ssmsssa", "bsmaam."),
    ("maall", "mssam", "saolm", "maala", "maaml", "maall", "ssmss", "bsmaa"),
    ("maall", "mssam", "saolm", "maala", "maaml", "maall", "ssmss", "bsmaa"),
    ("mal", "ssa", "aol", "maa", "mal", "aal", "mss", "maa"),
]
for acao in ("idle", "walk", "run", "anda", "saca", "mira", "tiro", "rec"):
    inicio, fases, vistas = poses[acao]
    for fase in range(fases):
        for vista in range(vistas):
            angulo = vista * 32 // (vistas - 1)
            if angulo >= 19:
                continue
            x, y, largura, *_ = poses["r"][inicio + fase * vistas + vista]
            lado = sum(angulo >= limite for limite in (3, 6, 11, 14))
            pele = [u for u in range(largura) if 8 <= atlas.getpixel((x + u, y + 7)) <= 11]
            borda = x + max(pele)
            for j, linha in enumerate(tracos[lado]):
                for i, tom in enumerate(linha):
                    ponto = (borda - len(linha) + 1 + i, y + 6 + j)
                    if tom != "." and 8 <= atlas.getpixel(ponto) <= 11:
                        atlas.putpixel(ponto, cores[tom])

atlas.convert("RGBA").save(arte / "heroi.png")
