from playwright.sync_api import sync_playwright
from pathlib import Path
with sync_playwright() as p:
 b=p.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
 for w,h in [(844,390),(390,844)]:
  t=b.new_page(viewport={'width':w,'height':h},is_mobile=True,has_touch=True)
  t.set_default_timeout(3000)
  errors=[]
  t.on('pageerror',lambda e:errors.append(str(e)))
  t.set_content(Path('index.html').read_text());t.wait_for_function("pronto");t.tap('#jogar');t.wait_for_timeout(250)
  t.screenshot(path=f'/tmp/z{w}.png')
  t.tap('#b1');t.wait_for_timeout(120)
  print(errors[:2],t.evaluate('[her.a,her.pente,her.x,her.z,ini[0].hp]'))
  assert t.evaluate('her.pente===7&&ini[0].hp===3')
  t.tap('#b2');t.wait_for_function('her.pente===8');t.tap('#bmira');t.wait_for_timeout(250);t.tap('#b1');t.wait_for_function('her.pente===7')
  assert not errors,errors[:2]
  t.close()
