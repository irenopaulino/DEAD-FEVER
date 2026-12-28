"""Gera a folha de sprites compartilhada pela Godot e pela versão web."""
from pathlib import Path
import subprocess
from PIL import Image

root = Path(__file__).resolve().parent
with Image.open(root / "provisorios/heroi.png") as original:
    fonte = original.convert("RGBA")
resultado = subprocess.run(
    ["node", root / "codigo/visual.js", str(fonte.width)],
    input=fonte.tobytes(), stdout=subprocess.PIPE, check=True,
)
atlas = Image.frombytes("RGBA", fonte.size, resultado.stdout)
atlas.save(root.parent / "arte/heroi.png")
