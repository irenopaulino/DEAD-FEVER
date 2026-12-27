// Todo o fundo fica em uma única grade de pixels por zona.
const fundos=[];
function fundo(i){
  const c=document.createElement('canvas');c.width=1610;c.height=480;
  const q=c.getContext('2d');
  let seed=1081+i;
  const rnd=n=>((seed=seed*16807%2147483647)/2147483647*n)|0;
  function r(x,y,w,h,cor){q.fillStyle=cor;q.fillRect(x|0,y|0,w|0,h|0)}
  function linha(x,y,a,b,cor,t=1){
    const n=Math.max(Math.abs(a-x),Math.abs(b-y));
    for(let k=0;k<=n;k++)r(x+(a-x)*k/n,y+(b-y)*k/n,t,t,cor)
  }
  const [ceu,longe,meio,perto,metal,luz]=[
    ['#cec3a1','#9a9c8d','#657779','#394854','#27323b','#f3b663'],
    ['#a0b5ac','#758c88','#536970','#36454d','#252e37','#e89254'],
    ['#aa9a9e','#827e8b','#565d74','#37415a','#242c41','#ebb37a']][i];
  const breu='#141e29';
  r(0,0,1610,480,ceu);
  for(let k=0;k<155;k++)r(rnd(1610),70+rnd(130),20+rnd(103),2+rnd(6),longe+'60');
  for(const [layer,col] of [longe,meio].entries()){
    for(let x=0;x<1610;x+=16+rnd(28)){
      let y=130+layer*42+rnd(60),w=20+rnd(38);
      r(x,y,w,130,col);r(x+5,y-7,7,9,col);r(x+w-6,y-17,1,20,col);
      for(let a=x+3;a<x+w-3;a+=6)for(let b=y+4;b<244;b+=10)if(rnd(4)===1)r(a,b,3,5,ceu+'60')
    }
  }
  for(let x=360;x<1410;x+=263){
    if(i===2){
      r(x,124,8,140,perto);r(x-42,127,165,5,perto);
      linha(x-36,128,x+4,101,perto,2);linha(x+4,101,x+114,128,perto,2);
      r(x+89,130,1,43,perto);r(x+86,172,7,6,perto)
    }else{
      r(x,110,15,154,perto);r(x-1,110,17,4,metal);
      for(let j=0;j<4;j++)r(x,119+17*j,15,6,meio);
      for(let j=0;j<29;j++)r(x+j*3,103-j-rnd(8),11+rnd(14),4+rnd(10),meio+'77')
    }
  }
  for(let x=0;x<1610;x+=232){
    r(x,156,4,135,metal);r(x-9,160,24,3,metal);
    for(let j=0;j<232;j++)for(const dy of [0,6])r(x+j,162+dy+Math.sin(j/232*Math.PI)*21,1,1,metal)
  }
  if(i===1){
    r(0,0,1610,127,metal);
    for(let x=0;x<1610;x+=76){
      r(x,124,6,146,metal);linha(x,127,x+76,164,metal,4);linha(x,164,x+76,127,metal,4);
      r(x,162,76,4,metal);r(x,194,76,3,metal);r(x+36,165,2,36,metal)
    }
  }
  r(0,208,1610,68,perto);
  for(let x=0;x<1610;x+=9){
    r(x,208,2,67,metal);r(x+2,208,1,66,meio);
    r(x+3,211,2,rnd(31),metal+'77')
  }
  r(0,205,1610,4,metal);r(0,204,1610,1,meio);
  r(0,253,1610,21,metal);r(0,269,1610,8,breu);
  for(let x=0;x<1610;x+=108){
    r(x,201,9,75,metal);r(x,201,2,72,meio);
    r(x+16,216,38,20,metal);r(x+18,218,34,16,breu);
    for(let j=0;j<4;j++)if(rnd(3))r(x+19+8*j,219,6,12,rnd(5)?perto:luz);
    r(x+18,225,34,2,metal)
  }
  for(let x=0;x<1610;x+=300){
    r(x+48,184,4,85,metal);r(x+20,183,32,3,metal);
    linha(x+33,185,x+50,202,metal,2);r(x+18,185,10,3,luz);
    for(let j=1;j<13;j++)r(x+20-j,188+j*7,6+2*j,7,luz+'14')
  }
  r(0,277,1610,150,perto);
  for(let y=280;y<367;y+=18)for(let x=0;x<1610;x+=72){
    r(x+(y%4)*8,y,71,17,meio+'4c');r(x+(y%4)*8,y,71,1,meio+'77')
  }
  for(let x=0;x<1610;x+=39)for(const y of [288,356])r(x,y,29,2,'#d0b27a9f');
  for(let j=0;j<2400;j++)r(rnd(1610),278+rnd(91),1+rnd(14),1+rnd(2),rnd(2)?metal+'66':meio+'77');
  for(let x=0;x<1610;x+=21){
    r(x,370,21,60,metal);r(x,371,19,3,meio);r(x,379,17,32,breu)
  }
  r(0,399,1610,81,breu);
  for(const [px,id] of zonas[i].pontos){
    const x=Math.round(px*ZO);
    if(id==='ir'||id==='voltar'){
      r(x-39,187,78,90,breu);r(x-34,194,68,81,metal);
      for(let y=199;y<273;y+=6){r(x-32,y,64,2,perto);r(x-32,y+2,64,1,breu)}
      for(let j=-36;j<36;j+=8)linha(x+j,193,x+j+3,189,luz,2);
      q.fillStyle=meio;q.font='bold 28px monospace';q.textAlign='center';q.fillText(id==='ir'?'0'+(i+1):'‹',x,246)
    }else{
      r(x-15,235,30,41,breu);r(x-14,236,27,34,meio);r(x-12,239,23,29,metal);
      r(x-9,242,17,4,luz);
      for(let y=258;y<265;y+=3)r(x-8,y,15,1,perto);
      if(id==='registro')for(let a=0;a<32;a++)r(x+Math.sin(a*.2)*9,254+Math.cos(a*.2)*9,2,2,'#d76e52');
      if(id==='kit'){r(x-2,248,4,13,'#ffe5ce');r(x-7,253,14,4,'#ffe5ce')}
    }
  }
  return c
}
function cenario(){
  // A base da parede acompanha a borda do piso. Só o piso encurta em profundidade.
  const x=telaX(),borda=277,frente=370;
  const y=Math.round(proj(0,565)[1])-borda;
  const altura=Math.round((frente-borda)*SA/Math.sin(20*Math.PI/180));
  const mapa=fundos[area]??=fundo(area);
  g.drawImage(mapa,0,0,mapa.width,borda,x,y,mapa.width,borda);
  g.drawImage(mapa,0,borda,mapa.width,frente-borda,x,y+borda,mapa.width,altura);
  g.drawImage(mapa,0,frente,mapa.width,mapa.height-frente,x,y+borda+altura,mapa.width,mapa.height-frente);
  if(estado==='menu')return;
  g.drawImage(chao,x,telaY()-Math.round(MEIO*escalaZ),larguraMapa,Math.round(LZ*escalaZ));
  for(const p of zonas[area].pontos){
    const a=x+Math.round(p[0]*ZO);
    const livre=p[1]==='voltar'||p[1]==='ir'&&[progresso.energia,progresso.vapor,progresso.limpa[2]][area];
    if(livre){
      g.fillStyle='#111b25';g.fillRect(a-32,y+199,64,78);
      g.fillStyle='#89e0bc';g.fillRect(a-11,y+202,22,2);
      for(let j=0;j<8;j++)for(const s of [-1,1])g.fillRect(a+(p[1]==='ir'?1:-1)*j,y+235+s*(7-j),3,3)
    }
    g.fillStyle='#14202b';g.fillRect(a-5,y+278,11,11);
    g.fillStyle=foco===p?'#fff7cc':livre?'#89e0bc':'#efab57';
    g.fillRect(a-3,y+283,7,1);g.fillRect(a,y+280,1,7)
  }
}
