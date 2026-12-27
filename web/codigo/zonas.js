const zonas=[
 {nome:'Pátio',alvos:[[950,774,0],[1430,590,1]],pontos:[[1040,'fusivel','Caixa de fusíveis'],[1260,'painel','Quadro elétrico'],[1550,'ir','Oficina']]},
 {nome:'Oficina',alvos:[[1060,638,1],[1240,812,0],[1540,710,0]],pontos:[[750,'voltar','Pátio'],[960,'kit','Armário médico'],[1200,'registro','Registro de pressão'],[1550,'ir','Doca']]},
 {nome:'Doca',alvos:[[1100,700,0],[1300,812,1],[1490,600,1],[1560,752,0]],pontos:[[750,'voltar','Oficina'],[1110,'municao','Munição'],[1550,'ir','Extração']]}
];
const chave='zonas-v1';
let progresso=null,marco=null,area=0,foco=null;
try{marco=JSON.parse(localStorage.getItem(chave))}catch{}
function salvar(p){
  marco=structuredClone(p);
  try{if(p)localStorage.setItem(chave,JSON.stringify(p));else localStorage.removeItem(chave)}catch{}
}
const fora=(x,z)=>x<695||x>1605||z<565||z>890;
function move(e,dt){
  const x=e.x+e.vx*dt,z=e.z+e.vz*dt;
  e.x=cl(x,695,1605);e.z=cl(z,565,890);
  return fora(x,z)
}
$('b1').addEventListener('pointerdown',e=>{
  K.gatilho=1;$('b1').setPointerCapture(e.pointerId)
});
for(const n of ['pointerup','pointercancel','lostpointercapture'])$('b1').addEventListener(n,()=>K.gatilho=0);
// Sem a mira de precisão, o mouse determina o ponto ou o toque busca um alvo visível.
function disparoDireto(h){
  const [x,y]=proj(h.x,h.z);
  h.coice=0;h.bal=[0,0];h.mirou=.14;
  if(MX.disparo){h.ox=MX.x-x;h.oy=MX.y-y}
  else{
    const dist=z=>Math.hypot(z.x-h.x,z.z-h.z);
    const alvo=ini.filter(z=>{
      const [px,py]=proj(z.x,z.z);
      return z.vivo&&px>=0&&px<VW&&py>=0&&py<VH
    }).sort((a,b)=>dist(a)-dist(b))[0];
    if(alvo){
      const [px,py]=proj(alvo.x,alvo.z,42);
      h.ox=px-x;h.oy=py-y
    }else{
      h.ox=sx_(h.g)*130*ZO;h.oy=(cz_(h.g)*130*SA-ALTURA_MIRA*CA)*ZO
    }
  }
  h.g=direcaoDoAlvo(h).g??h.g;poe(h,'mira')
}
function soltar(){
  for(const k in K)K[k]=0;
  for(const k in P1)P1[k]=0;
  st.x=st.y=sm.x=sm.y=MX.bt=0;mirT=MX.disparo=false
}
function dialogo(titulo,corpo,opcoes=[['Fechar',()=>{}]]){
  soltar();
  $('folhaTitulo').textContent=titulo;$('relato').textContent=corpo;
  $('respostas').replaceChildren();
  for(const [nome,fn] of opcoes){
    const b=document.createElement('button');b.textContent=nome;
    b.onclick=()=>{$('folha').close();soltar();fn()};
    $('respostas').append(b)
  }
  $('folha').showModal();$('folha').scrollTop=0
}
function inicio(){
  menu(false);soltar();estado='menu';cam.x=1150;area=0;novo();her.g=90;
  fim('Zonas','SETOR INDUSTRIAL   /   01 — 03\nAtravesse o perímetro de quarentena até a doca.',marco?'Continuar':'Iniciar');
  $('capa').classList.remove('fim');$('jogar').disabled=false;
  $('reiniciar').hidden=!marco
}
function derrota(){
  estado='morreu';soltar();
  fim('Você caiu',zonas[area].nome+' · Retome na entrada da zona.','Tentar de novo')
}
function jogar(){
  som();novo();soltar();
  progresso=structuredClone(marco)||{indice:0,limpa:[false,false,false],hp:6,pente:8,abates:0};
  Object.assign(her,{hp:progresso.hp,pente:progresso.pente});
  abates=progresso.abates;estado='joga';$('capa').hidden=true;
  entrar(progresso.indice,progresso.direita);
  desenha()
}
function guardar(){
  Object.assign(progresso,{hp:her.hp,pente:her.pente,abates,indice:area});
  salvar(progresso)
}
function entrar(i,direita=false){
  area=i;progresso.direita=direita;soltar();
  part=[];pocas=[];risco=null;clar=lento=pausa=msgT=0;$('aviso').style.opacity=0;
  dg.clearRect(0,0,LX,LZ);foco=null;
  Object.assign(her,{x:direita?1460:845,z:710,g:direita?270:90,vx:0,vz:0,inv:1,mirou:0,rec:0,contra:null});
  poe(her,'idle');
  // Na tela estreita, reservar espaço à frente ao atravessar uma porta.
  cam.x=her.x+(direita?-1:1)*cl(80-VW/2,0,20)/escalaX;
  ini=progresso.limpa[i]?[]:zonas[i].alvos.map(([x,z,r])=>ente(r?'morta':'morto',x,z,{hp:r?3:4,vel:r?50:34,g:270}));
  guardar();hud();explorar()
}
function objetivo(){
  if(!progresso.limpa[area])return 'Infectados · '+ini.filter(z=>z.vivo).length;
  if(area===0&&!progresso.energia)return progresso.fusivel?'Quadro elétrico':'Busque o fusível';
  if(area===1&&!progresso.vapor)return 'Ajuste a pressão';
  return area===2?'Extração →':zonas[area+1].nome+' →'
}
function explorar(){
  if(her.a==='die'||estado!=='joga'){$('interagir').hidden=true;return}
  if(!progresso.limpa[area]&&!ini.some(z=>z.vivo)){
    progresso.limpa[area]=true;guardar();S.pega();aviso('Área segura',1.4)
  }
  foco=zonas[area].pontos.find(([x])=>Math.abs(her.x-x)<62);
  $('interagir').hidden=!foco;
  if(foco)$('interagir').textContent=(toque?'':'E · ')+foco[2];
  $('caderno').hidden=false;
  $('caderno').textContent=zonas[area].nome+' / '+objetivo();
  if(P1.usa>0&&foco){P1.usa=0;usar(foco[1])}
}
function usar(id){
  if(id==='voltar')return entrar(area-1,true);
  if(!progresso.limpa[area])return aviso('Elimine os infectados primeiro',1);
  if(id==='ir'){
    if(area===0&&!progresso.energia)return dialogo('Sem energia','O quadro elétrico fica à esquerda do portão.');
    if(area===1&&!progresso.vapor)return dialogo('Vapor na passagem','Ajuste o registro de pressão da oficina.');
    if(area<2)return entrar(area+1);
    estado='venceu';salvar(null);soltar();$('reiniciar').hidden=true;
    return fim('Extração','3 zonas liberadas   /   '+abates+' infectados abatidos\n'+her.pente+' no pente','Jogar de novo')
  }
  if(id==='fusivel'){
    progresso.fusivel=true;guardar();S.pega();
    return dialogo('Fusível de cerâmica','Um bilhete no estojo informa a ordem de partida.\n\n“Primeiro a bomba, por último a luz. O motor fica entre os dois.”')
  }
  if(id==='painel'){
    if(progresso.energia)return dialogo('Quadro elétrico','Portão da oficina energizado.');
    if(!progresso.fusivel)return dialogo('Circuito aberto','Falta um fusível. Procure o estojo à esquerda.');
    return painel([])
  }
  if(id==='registro')return progresso.vapor?dialogo('Pressão estável','O caminho para a doca está livre.'):pressao(0);
  if(progresso[id])return aviso('Vazio',1);
  if(id==='kit'&&her.hp===her.max)return aviso('Vida completa',1);
  progresso[id]=true;
  if(id==='kit')her.hp=Math.min(her.max,her.hp+3);else{her.pente=PENTE;her.rec=0};
  S.pega();hud();guardar();aviso(id==='kit'?'Curativo aplicado':'Pente cheio',1.5)
}
function painel(seq){
  const ordem=['Bomba','Motor','Luz'];
  if(seq.length===3){
    if(seq.join()===ordem.join()){progresso.energia=true;guardar();S.ferrolho();return dialogo('Energia restaurada','Portão da oficina liberado.')}
    S.seco();return dialogo('Sobrecarga','O disjuntor caiu. Consulte o bilhete no estojo.',[['Tentar de novo',()=>painel([])],['Sair',()=>{}]])
  }
  dialogo('Partida manual','Acione os três circuitos na ordem do bilhete.\n\n'+[...seq,...Array(3-seq.length).fill('—')].join('  ›  '),[
    ...['Luz','Bomba','Motor'].filter(n=>!seq.includes(n)).map(n=>[n,()=>{S.seco();painel([...seq,n])}]),['Sair',()=>{}]])
}
function pressao(n){
  if(n===5){progresso.vapor=true;guardar();S.ferrolho();return dialogo('Pressão estável','O vapor se dissipou. A doca está acessível.')}
  dialogo('Registro de pressão','Estabilize em 5 bar. O limite é 8 bar.\n\n'+('■'.repeat(n)+'□'.repeat(8-n))+'   '+n+' bar',[
    ...(n<=5?[['Admitir +3',()=>pressao(n+3)]]:[]),...(n>=2?[['Aliviar −2',()=>pressao(n-2)]]:[]),['Sair',()=>{}]])
}
$('caderno').onclick=()=>dialogo('Rota de extração',zonas.map((z,i)=>(area===i?'▸ ':'  ')+z.nome+' · '+(progresso.limpa[i]?'segura':i===0||[false,progresso.energia,progresso.vapor][i]?'acessível':'bloqueada')).join('\n')+'\n\n'+objetivo()+(progresso.fusivel?'\nBilhete · Bomba → Motor → Luz':''));
$('interagir').onclick=()=>{P1.usa=.2;$('interagir').blur()};
$('jogar').onclick=jogar;$('inicio').onclick=inicio;
$('reiniciar').onclick=()=>dialogo('Recomeçar?','O progresso atual será apagado.',[['Cancelar',()=>{}],['Recomeçar',()=>{salvar(null);jogar()}]]);
