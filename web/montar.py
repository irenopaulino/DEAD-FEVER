from pathlib import Path
import base64
root=Path(__file__).resolve().parent
def ler(nome):return (root/'codigo'/nome).read_text()
js='\n'.join(ler(n+'.js') for n in ('poses','visual','motor','zonas','cenario'))
for p in (root/'provisorios').glob('*.png'):
    js=js.replace('provisorios/'+p.name,'data:image/png;base64,'+base64.b64encode(p.read_bytes()).decode())
(root/'index.html').write_text(ler('pagina.html').replace('/*JOGO*/',js))
