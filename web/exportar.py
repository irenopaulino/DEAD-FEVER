"""Recria os recursos da Godot a partir do protótipo original."""
from playwright.sync_api import sync_playwright
from pathlib import Path
import json,base64
root=Path(__file__).resolve().parent
dest=root.parent/'arte'
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
    page=browser.new_page()
    page.set_content((root/'index.html').read_text())
    page.wait_for_function('pronto',timeout=8000)
    for name,expr in [('heroi','I.heroi'),('patio','fundo(0)'),('oficina','fundo(1)'),('doca','fundo(2)')]:
        data=page.evaluate(expr+'.toDataURL()')
        (dest/(name+'.png')).write_bytes(base64.b64decode(data.split(',')[1]))
    for name in ('morta','morto'):
        (dest/(name+'.png')).write_bytes((root/'provisorios'/(name+'.png')).read_bytes())
    data=page.evaluate('({poses:META,zonas,cano:CANO})')
    (dest/'dados.json').write_text(json.dumps(data,ensure_ascii=False))
    browser.close()
