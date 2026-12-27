from playwright.sync_api import sync_playwright
from pathlib import Path
with sync_playwright() as p:
 b=p.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
 for mobile in [False,True]:
  t=b.new_page(viewport={'width':844,'height':390},is_mobile=mobile,has_touch=mobile)
  t.set_default_timeout(3500)
  erros=[]
  t.on('pageerror',lambda e:erros.append(str(e)))
  t.set_content(Path('index.html').read_text())
  click=t.tap if mobile else t.click
  t.wait_for_timeout(300)
  print(erros[:2])
  click('#jogar')
  t.wait_for_timeout(120)
  print(erros[:2])
  def sim(code):return t.evaluate('()=>{'+code+'}')
  def use(x):
   sim(f"her.x={x};her.z=710;explorar();desenha()")
   click('#interagir')
   t.wait_for_timeout(90)
  def option(n=1):click(f'#respostas button:nth-child({n})')
  def clear():
   print(sim("""for(let i=0;i<3000&&ini.some(z=>z.vivo)&&her.hp>0;i++){
    K.atk=1;passo(1/60)
   }
   K.atk=0;for(let j=0;j<60;j++)passo(1/60);
   desenha();return [her.hp,abates,area,progresso.limpa]"""))
   assert sim('return progresso.limpa[area]')
  clear()
  use(1550);option()
  use(1040);option()
  use(1260);option(2);option(2);option();option()
  use(1550);clear()
  use(1200);option();option();option(1);option();option(1);option()
  use(750);assert sim('return area===0&&ini.length===0')
  use(1550);use(1550);clear()
  use(1550);assert sim("return estado==='venceu'")
  assert not erros,erros[:2]
  print('ok',mobile)
  t.close()
