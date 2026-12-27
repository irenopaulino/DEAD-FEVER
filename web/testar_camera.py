from pathlib import Path
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
    t=b.new_page()
    t.set_content(Path('index.html').read_text())
    t.wait_for_function('pronto')
    t.click('#jogar')
    for w,h in [(844,390),(390,844),(1280,720),(360,800)]:
        t.set_viewport_size(dict(width=w,height=h))
        print(w,h,t.evaluate("""()=>{
          cabe()
          let count=0
          for(const x of [695,1605])for(const z of [565,890]){
            her.x=x;her.z=z;cam.x=1150;ini=[];passo(1/60)
            const [px,py,s]=proj(x,z)
            const [wx,wz]=volta(px,py)
            if(Math.hypot(x-wx,z-wz)>.001)throw Error('projeção')
            for(let i=0;i<64;i++)for(const a of ['mira','tiro']){
              const [k,m]=quadro('heroi',a,0,i*360/64)
              const c=peca('heroi',k,nivel(s),0)
              const l=Math.round(px)-(m?c.width-c.ax:c.ax)/2,top=Math.round(py)-c.ay/2
              if(l<0||l+c.width/2>VW||top<0||top+c.height/2>VH)throw Error('corte '+[i,x,z,l,top])
              count++
            }
          }
          return count
        }"""))
