"""Compara a cabeça em coordenadas do corpo, em todas as vistas laterais."""
from pathlib import Path
from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path='/usr/bin/chromium', args=['--no-sandbox'])
    page = browser.new_page()
    page.set_content(Path('index.html').read_text())
    page.wait_for_function('pronto')
    changes = page.evaluate("""()=>{
      const diff=[];
      for(let i=8;i<=22;i++){
        const frames=['mira','tiro'].map(action=>{
          const c=peca('heroi',META.heroi[action][0]+i,nivel(ZO),0);
          return c.getContext('2d').getImageData(c.ax-4,c.ay-107,13,13).data
        });
        if(frames[0].some((v,k)=>v!==frames[1][k]))diff.push(i)
      }
      return diff
    }""")
    assert not changes,changes
    browser.close()
