"""Conserva a geometria e o rosto do atlas original e aplica a roupa preta."""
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
atlas.convert("RGBA").save(arte / "heroi.png")
