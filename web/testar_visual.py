from playwright.sync_api import sync_playwright
from pathlib import Path
with sync_playwright() as p:
 b=p.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
 t=b.new_page()
 t.set_content(Path('index.html').read_text());t.wait_for_function('pronto',timeout=4000)
 assert not t.evaluate("""()=>{
 let result=[]
 for(let k of [...Array(66).keys()].map(k=>k+315).concat([...Array(72).keys()].map(k=>k+489))){
 let c=peca('heroi',k,nivel(ZO),0),m=c.m.slice(),w=c.width,cs=[]
 for(let j=0;j<m.length;j++)if(m[j]){
 let q=[j],n=0;m[j]=0;while(q.length){let p=q.pop();n++;for(let d of [-w-1,-w,-w+1,-1,1,w-1,w,w+1])if(m[p+d]){q.push(p+d);m[p+d]=0}}
 cs.push([n,j%w-c.ax,Math.floor(j/w)])}
 if(cs.length>1)result.push([k,cs])}
 return result}""")
