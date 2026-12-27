'use strict';
let VW=640,VH=240,HY=156;
const cv=document.getElementById('tela'),g=cv.getContext('2d');g.imageSmoothingEnabled=false;
const $=i=>document.getElementById(i),R=(a,b)=>a+Math.random()*(b-a),cl=(v,a,b)=>v<a?a:v>b?b:v,ap=(v,t,d)=>v<t?Math.min(t,v+d):Math.max(t,v-d);
const I={};let pronto=0;
// ---------- som sintetizado
let ac=null,mudo=false,mestre;
function som(){if(ac)return;const A=window.AudioContext||window.webkitAudioContext;if(!A)return;ac=new A();mestre=ac.createGain();mestre.gain.value=mudo?0:.5;mestre.connect(ac.destination);
  const n=ac.createBuffer(1,ac.sampleRate*4,ac.sampleRate),d=n.getChannelData(0);for(let i=0;i<d.length;i++)d[i]=Math.random()*2-1;som.n=n;
  const s=ac.createBufferSource();s.buffer=n;s.loop=true;const f=ac.createBiquadFilter();f.type='lowpass';f.frequency.value=320;const v=ac.createGain();v.gain.value=.09;const o=ac.createOscillator(),og=ac.createGain();o.frequency.value=.09;og.gain.value=160;o.connect(og);og.connect(f.frequency);o.start();s.connect(f);f.connect(v);v.connect(mestre);s.start()}
function ruido(t,f,q,v,f2){if(!ac)return;const s=ac.createBufferSource();s.buffer=som.n;const b=ac.createBiquadFilter();b.type='bandpass';b.Q.value=q;b.frequency.setValueAtTime(f,ac.currentTime);if(f2)b.frequency.exponentialRampToValueAtTime(f2,ac.currentTime+t);const a=ac.createGain();a.gain.setValueAtTime(v,ac.currentTime);a.gain.exponentialRampToValueAtTime(.001,ac.currentTime+t);s.connect(b);b.connect(a);a.connect(mestre);s.start(0,Math.random()*3,t+.05)}
function tom(t,f,f2,v,tp='sine',lp=0){if(!ac)return;const o=ac.createOscillator(),a=ac.createGain();o.type=tp;o.frequency.setValueAtTime(f,ac.currentTime);o.frequency.exponentialRampToValueAtTime(f2,ac.currentTime+t);a.gain.setValueAtTime(.001,ac.currentTime);a.gain.linearRampToValueAtTime(v,ac.currentTime+Math.min(.06,t*.2));a.gain.exponentialRampToValueAtTime(.001,ac.currentTime+t);let u=o;if(lp){const b=ac.createBiquadFilter();b.type='lowpass';b.frequency.value=lp;b.Q.value=5;o.connect(b);u=b}u.connect(a);a.connect(mestre);o.start();o.stop(ac.currentTime+t+.05)}
const S={tiro(){ruido(.09,2400,.5,1.3,700);ruido(.5,420,.5,.9,90);tom(.16,190,38,1,'triangle')},seco(){ruido(.04,2600,3,.5)},pente(){ruido(.05,1500,3,.5);tom(.05,300,180,.15,'square',900)},ferrolho(){ruido(.05,2100,3,.6);setTimeout(()=>ruido(.05,1300,3,.7),90)},saca(){ruido(.09,900,1.5,.25,1700)},pega(){tom(.09,520,520,.2,'triangle');setTimeout(()=>tom(.16,780,780,.2,'triangle'),80)},passo:()=>ruido(.07,R(300,460),1.2,.13),acerta(){ruido(.13,900,.8,.8,220);tom(.16,130,42,.8)},gemido:v=>tom(R(.7,1.3),R(80,112),R(52,70),v,'sawtooth',R(380,620)),dano(){ruido(.2,420,.8,.7,160);tom(.25,170,70,.5,'triangle')},pulo:()=>ruido(.12,380,1,.2,700),cai:()=>{ruido(.16,170,.8,.7);tom(.18,80,38,.5)},cura(){tom(.3,330,440,.2);setTimeout(()=>tom(.4,495,660,.2),130)},porta(){tom(.9,150,95,.2,'sawtooth',420);ruido(.2,200,1,.5)}};
// ---------- entrada
const K={},P1={};let toque=false;const mapa={ArrowLeft:'e',KeyA:'e',ArrowRight:'d',KeyD:'d',ArrowUp:'c',KeyW:'c',ArrowDown:'b',KeyS:'b',ShiftLeft:'run',ShiftRight:'run',KeyJ:'atk',KeyZ:'atk',Space:'dod',KeyK:'dod',KeyL:'dod',KeyX:'dod',KeyE:'usa',KeyI:'mira',KeyC:'mira',KeyR:'rec',Enter:'ok'};
addEventListener('keydown',e=>{if($('folha').open)return;const k=mapa[e.code];if(!k)return;if(e.target.tagName==='BUTTON'&&(e.code==='Enter'||e.code==='Space'))return;e.preventDefault();som();if(!e.repeat){P1[k]=.14;if(estado!=='joga'&&(k==='ok'||k==='atk'))$('jogar').click()}K[k]=1});
// ponteiro do mouse na tela do jogo: aponta o laser; as teclas de cima e baixo tomam o controle de volta
const MX={on:false,x:0,y:0};addEventListener('pointermove',e=>{if(e.pointerType!=='mouse')return;const r=cv.getBoundingClientRect();MX.x=(e.clientX-r.left)/r.width*VW;MX.y=(e.clientY-r.top)/r.height*VH;MX.on=true});
const SETA={};addEventListener('keydown',e=>{if(e.code.startsWith('Arrow'))SETA[e.code.slice(5)]=1});addEventListener('keyup',e=>{if(e.code.startsWith('Arrow'))SETA[e.code.slice(5)]=0});addEventListener('blur',()=>{for(const k in SETA)SETA[k]=0});
// toque: arrastar na metade direita, ou no próprio botão Atirar, move o ponto da mira
const DEDO={id:null,x:0,y:0,t:0};function puxa(e){if(e.pointerId!==DEDO.id)return;const f=VW/cv.getBoundingClientRect().width,dx=e.clientX-DEDO.x,dy=e.clientY-DEDO.y,dt=Math.max(4,e.timeStamp-DEDO.t),v=Math.hypot(dx,dy)/dt,s=f*(.75+Math.min(1.35,v*1.5));DEDO.x=e.clientX;DEDO.y=e.clientY;DEDO.t=e.timeStamp;if(estado==='joga'&&(K.mira||mirT)){her.ox+=dx*s;her.oy+=dy*s;MX.on=false}}
addEventListener('pointerdown',e=>{if(e.pointerType==='mouse'||DEDO.id!==null)return;const b=e.target.closest&&e.target.closest('button');if(aberto||(b?b.id!=='b1':!OP.arrasta||e.clientX<innerWidth*.42||e.target.closest('#alav,#alav2,#menu,#capa')))return;DEDO.id=e.pointerId;DEDO.x=e.clientX;DEDO.y=e.clientY;DEDO.t=e.timeStamp});
addEventListener('pointermove',e=>{if(e.pointerType!=='mouse')puxa(e)});for(const n of['pointerup','pointercancel'])addEventListener(n,e=>{if(e.pointerId===DEDO.id)DEDO.id=null});
addEventListener('keyup',e=>{const k=mapa[e.code];if(k)K[k]=0});addEventListener('blur',soltar);
// opções: as duas miras ligam e desligam; ficam guardadas neste aparelho
const OP={arrasta:true,analogico:true};try{Object.assign(OP,JSON.parse(localStorage.getItem('zonas-opcoes')||'{}'))}catch(_){}
let aberto=false;function opcoes(){document.body.classList.toggle('ana',OP.analogico);for(const k of['arrasta','analogico']){const b=$('op-'+k);b.setAttribute('aria-pressed',OP[k]);b.lastElementChild.textContent=OP[k]?'Ligado':'Desligado'}try{localStorage.setItem('zonas-opcoes',JSON.stringify(OP))}catch(_){}}
for(const k of['arrasta','analogico'])$('op-'+k).onclick=()=>{OP[k]=!OP[k];if(!OP.arrasta&&!OP.analogico)OP[k==='arrasta'?'analogico':'arrasta']=true;opcoes()};
function menu(v){if(v&&estado!=='joga')return;aberto=v;$('menu').hidden=!v;if(v)soltar()}
$('opc').onclick=()=>{som();$('opc').blur();menu(true)};$('volta').onclick=()=>menu(false);addEventListener('keydown',e=>{if(!$('folha').open&&(e.code==='Escape'||e.code==='KeyP'))menu(!aberto)});
// analógico da direita: move a mira; ao soltar, ela fica onde está
const sm={x:0,y:0,id:null,cx:0,cy:0};{const a=$('alav2'),p=$('pino2'),mv2=e=>{if(e.pointerId!==sm.id)return;const r=44;let x=(e.clientX-sm.cx)/r,y=(e.clientY-sm.cy)/r;const m=Math.hypot(x,y);if(m>1){x/=m;y/=m}sm.x=x;sm.y=y;p.style.transform=`translate(${x*r}px,${y*r}px)`};
a.addEventListener('pointerdown',e=>{e.preventDefault();som();const r=a.getBoundingClientRect();sm.id=e.pointerId;sm.cx=r.left+r.width/2;sm.cy=r.top+r.height/2;try{a.setPointerCapture(e.pointerId)}catch(_){}mv2(e)});a.addEventListener('pointermove',mv2);for(const n of['pointerup','pointercancel'])a.addEventListener(n,e=>{if(e.pointerId===sm.id){sm.id=null;sm.x=sm.y=0;p.style.transform=''}})}
addEventListener('contextmenu',e=>e.preventDefault());addEventListener('mouseup',e=>{if(e.button===2)K.mira=MX.bt=0;if(e.button===0)MX.disparo=false});cv.addEventListener('pointerdown',()=>som());cv.addEventListener('mousedown',e=>{if(e.button===2)K.mira=MX.bt=1;if(e.button===0&&!toque&&estado==='joga'){P1.atk=.14;MX.disparo=true;const r=cv.getBoundingClientRect();MX.x=(e.clientX-r.left)/r.width*VW;MX.y=(e.clientY-r.top)/r.height*VH}});
if(matchMedia('(pointer:coarse)').matches){toque=true;document.body.classList.add('toque')}
const st={x:0,y:0,id:null,cx:0,cy:0},al=$('alav'),pino=$('pino');
addEventListener('touchstart',()=>{if(!toque){toque=true;document.body.classList.add('toque');cabe()}},{passive:true});
al.addEventListener('pointerdown',e=>{som();const r=al.getBoundingClientRect();st.id=e.pointerId;st.cx=r.left+r.width/2;st.cy=r.top+r.height/2;al.setPointerCapture(e.pointerId);mv(e)});
function mv(e){if(e.pointerId!==st.id)return;const r=44;let x=(e.clientX-st.cx)/r,y=(e.clientY-st.cy)/r;const m=Math.hypot(x,y);if(m>1){x/=m;y/=m}st.x=x;st.y=y;pino.style.transform=`translate(${x*r}px,${y*r}px)`}
al.addEventListener('pointermove',mv);for(const n of['pointerup','pointercancel'])al.addEventListener(n,e=>{if(e.pointerId===st.id){st.id=null;st.x=st.y=0;pino.style.transform=''}});
for(const b of document.querySelectorAll('[data-k]'))b.addEventListener('pointerdown',e=>{e.preventDefault();som();P1[b.dataset.k]=.14});
let mirT=false,mirIni=0;
$('bmira').addEventListener('pointerdown',e=>{e.preventDefault();som();if(estado!=='joga')return;mirIni=mirT?-1:performance.now();mirT=!mirT;try{$('bmira').setPointerCapture(e.pointerId)}catch(_){}});
for(const n of['pointerup','pointercancel'])$('bmira').addEventListener(n,()=>{if(mirIni>0&&performance.now()-mirIni>450)mirT=false;mirIni=0});
$('mudo').onclick=()=>{mudo=!mudo;som();if(mestre)mestre.gain.value=mudo?0:.5;$('mudo').textContent=mudo?'Ligar som':'Desligar som';$('mudo').blur()};
// tela cheia, deitada quando o aparelho deixa
const cheia=()=>document.fullscreenElement||document.webkitFullscreenElement;async function telaCheia(){som();$('cheia').blur();try{if(cheia()){await(document.exitFullscreen||document.webkitExitFullscreen).call(document);return}const d=document.documentElement,f=d.requestFullscreen||d.webkitRequestFullscreen;if(!f)throw 0;await f.call(d,{navigationUI:'hide'});try{await screen.orientation.lock('landscape')}catch(_){}}catch(_){$('cheia').textContent='Só abre no navegador';setTimeout(()=>{if(!cheia())$('cheia').textContent='Tela cheia'},3500)}}
$('cheia').onclick=telaCheia;for(const n of['fullscreenchange','webkitfullscreenchange'])document.addEventListener(n,()=>{$('cheia').textContent=cheia()?'Sair da tela cheia':'Tela cheia';cabe()});
// ---------- câmera: projeção ortográfica a 14 graus. 42 pontos = 1 metro
const inclinacao=14*Math.PI/180,SA=Math.sin(inclinacao),CA=Math.cos(inclinacao),ZO=.70,LX=2300,LZ=1250,MEIO=700,PENTE=8,GR=180/Math.PI,HA=64,FA=32;
const DENSIDADE=2, ESCALA_PERSONAGEM=112/92;
let estado='menu',T=0,pausa=0,her,ini=[],part=[],pocas=[],onda=0,abates=0,msgT=0,clar=0,risco=null,entre=0,lento=0,ensinou=false,dicaEsq=false;
const cam={x:1150,z:MEIO};
// A profundidade pertence ao mapa. A câmera só desloca a grade em pixels inteiros.
const larguraMapa=Math.round(LX*ZO),escalaX=larguraMapa/LX;
const telaX=()=>VW/2-Math.round(cam.x*escalaX);
const telaY=()=>HY-Math.round((cam.z-MEIO)*SA*ZO);
// A mesma escala vale para qualquer distância. A mira usa a transformação inversa.
const escalaZ=SA*ZO;
const proj=(x,z,h=0)=>[telaX()+x*escalaX,telaY()+(z-MEIO)*escalaZ-h*CA*ZO,ZO];
const volta=(X,Y,h=0)=>[(X-telaX())/escalaX,MEIO+(Y-telaY()+h*CA*ZO)/escalaZ];
const ang=(x,z)=>(Math.atan2(x,z)*GR+360)%360,dif=(a,b)=>((a-b+540)%360)-180,sx_=a=>Math.sin(a/GR),cz_=a=>Math.cos(a/GR);
// ponto do corpo de alguém (para o lado, altura, para a frente da câmera) na tela
const doCorpo=(e,dx,h,dz)=>{const[X,Y,s]=proj(e.x,e.z);return[X+dx*s,Y+(dz*SA-h*CA)*s,s]};
function aviso(t,s){$('aviso').textContent=t;$('aviso').style.opacity=1;msgT=s}
function fim(t,s,b){$('titulo').textContent=t;$('texto').textContent=s;$('jogar').textContent=b;$('capa').hidden=false;$('capa').classList.add('fim')}
// ---------- mundo
const chao=document.createElement('canvas');chao.width=LX;chao.height=LZ;const dg=chao.getContext('2d');
const CORJ=['#89363f','#723039','#a04950','#461c27','#5d2430'];
function mancha(x,z,n){for(let i=0;i<n;i++){const r=Math.sqrt(Math.random())*n*.9,a=R(0,6.3),w=2+Math.random()*4|0;dg.fillStyle=CORJ[Math.random()*5|0];dg.fillRect(x+Math.cos(a)*r|0,z+Math.sin(a)*r|0,w,w)}}
function sangue(x,z,y,a,n){for(let i=0;i<n;i++){const k=Math.random(),v=k<.15?-R(10,50):R(20,k>.8?200:125),b=a+R(-22,22);part.push({x:x+R(-3,3),z:z+R(-3,3),y:y+R(-8,8),vx:sx_(b)*v,vz:cz_(b)*v,vy:R(-20,k>.7?140:90),c:CORJ[Math.random()*5|0],s:k>.95?3:k>.65?2:1,v:2,sg:1})}}
function poca(x,z,rr){pocas.push({x,z,rr,r:3,p:0,o:[R(0,6),R(0,6)]})}
function cresce(dt){for(const p of pocas){if(p.r>=p.rr)continue;p.r=Math.min(p.rr,p.r+(p.rr*1.15-p.r)*2*dt);if((p.r|0)===p.p)continue;p.p=p.r|0;for(const[c,m]of[['#4a0c13',0],['#74121a',4]]){dg.fillStyle=c;for(let j=-p.r;j<=p.r;j+=2){const A=Math.acos(cl(j/p.r,-1,1)),w=Math.sin(A)*p.r*(.85+.13*Math.sin(j*.35+p.o[0])+.1*Math.sin(j*.13+p.o[1]))-m;if(w>1)dg.fillRect(p.x-w|0,p.z+j|0,w*2|0,2)}}}}
function poeira(x,z,n){for(let i=0;i<n;i++)part.push({x:x+R(-7,7),z:z+R(-5,5),y:1,vx:R(-20,20),vy:R(6,26),vz:R(-14,14),c:Math.random()<.5?'#dcb088':'#cbb084',s:1,v:.4,po:1})}
function ente(n,x,z,o){return Object.assign({n,x,z,vx:0,vz:0,g:0,a:'idle',t:0,f:0,hp:3,inv:0,fl:0,cd:R(.3,1),ger:R(2,6),fase:Math.random(),vivo:true},o)}
function poe(e,a){if(e.a!==a||a==='atk'||a==='tiro'){e.a=a;e.t=0;e.f=0;e.hit=0}}
function novo(){her=ente('heroi',1150,720,{hp:6,max:6,g:40,pente:PENTE,ox:90,oy:-20,calmo:0,coice:0,fase:0,bal:[0,0]});ini=[];part=[];pocas=[];onda=abates=0;entre=1.2;lento=pausa=0;mirT=false;cam.x=1150;cam.z=MEIO}
const CICLO={walk:61.39,run:104,anda:61.39,morto:44.51,morta:39.53};
function pisa(e,a,cic,s=1,sx=1,sz=1){
  const dist=Math.hypot((e.x-(e.px??e.x))/sx,(e.z-(e.pz??e.z))/sz);
  if(dist<.001){poe(e,a==='anda'?'mira':'idle');return}
  e.fase=(e.fase+s*Math.min(6,dist)/cic+1)%1;
  poe(e,a)
}
const DZ=[.16,.17,.16,.16,.24],DM=[.1,.1,.1,.11,.13,.16,.2,.22],DH=[.1,.11,.12,.13,.12,.13,.14,.16];
const bote=h=>ini.find(z=>z.vivo&&z.a==='atk'&&!z.hit&&(z.f===2||(z.f===1&&z.t>.07))&&Math.hypot(z.x-h.x,z.z-h.z)<52);
function heroi(dt){const h=her;h.t+=dt;h.inv=Math.max(0,h.inv-dt);h.fl=Math.max(0,h.fl-dt);h.esp=Math.max(0,(h.esp||0)-dt);h.cdd=Math.max(0,(h.cdd||0)-dt);h.tt=Math.max(0,(h.tt||0)-dt);h.coice=ap(h.coice,0,(24+h.coice*9)*dt);
  if(h.a==='die'){let t=h.t,f=0;while(f<8&&t>DH[f])t-=DH[f++];if(f===5&&h.f!==5){S.cai();poeira(h.x,h.z,8)}h.f=f;h.vx=ap(h.vx,0,200*dt);h.vz=ap(h.vz,0,200*dt);move(h,dt);if(h.t>1.6&&!h.poca){h.poca=1;poca(h.x+sx_(h.g)*24,h.z+cz_(h.g)*24,22)}if(h.t>2.8)derrota();return}
  let ix=(K.d?1:0)-(K.e?1:0)+st.x,iz=(K.b?1:0)-(K.c?1:0)+st.y;const mira=K.mira||mirT;if(mira){if((SETA.Left||SETA.Right)&&!st.x)ix=0;if((SETA.Up||SETA.Down)&&!st.y)iz=0}let m=Math.hypot(ix,iz);if(m<.18)ix=iz=m=0;if(m>1){ix/=m;iz/=m;m=1}const para=m?ang(ix,iz):h.g;
  if(h.a==='hurt'){h.f=h.t>.1?1:0;h.vx=ap(h.vx,0,260*dt);h.vz=ap(h.vz,0,260*dt);if(h.t>.3)poe(h,'idle');move(h,dt);return}
  if(h.a==='dod'){const v=205*(1-h.t*1.4);h.vx=sx_(h.gd)*v;h.vz=cz_(h.gd)*v;h.px=h.x;h.pz=h.z;move(h,dt);if(h.t>.3){poe(h,'idle');h.cdd=.35}return}
  if(P1.dod>0&&!h.cdd){P1.dod=0;const z=bote(h);h.gd=m?para:(h.g+180)%360;if(!mira)h.g=h.gd;h.rec=0;if(z){lento=1.5;h.contra=z;h.gd=m?para:ang(h.x-z.x,h.z-z.z);h.g=ang(z.x-h.x,z.z-h.z);if(toque)mirT=true}poe(h,'dod');h.inv=Math.max(h.inv,z?.7:.3);S.pulo();poeira(h.x,h.z,8);return}
  if(h.rec>0){h.rec-=dt;if(h.rec<.45&&h.r1===1){h.r1=2;S.pente()}if(h.rec<=0){h.pente=PENTE;S.ferrolho()}}else if(P1.rec>0){P1.rec=0;recarrega(h)}
  if(mira&&!h.mirou){S.saca();if(!MX.bt)MX.on=false;h.calmo=0;const s=proj(h.x,h.z)[2];h.ox=sx_(h.g)*130*s;h.oy=(cz_(h.g)*130*SA-ALTURA_MIRA*CA)*s;if(h.contra&&h.contra.vivo&&lento>0){const q=doCorpo(h.contra,0,70,0),b=proj(h.x,h.z);h.ox=q[0]-b[0];h.oy=q[1]-b[1];h.calmo=1;MX.on=false}h.contra=null;if(!ensinou){ensinou=true;aviso(toque?(OP.arrasta?'Arraste na direita para mirar':'Mire com o analógico da direita'):'Mova o mouse para girar a arma. WASD anda',3)}}
  h.mirou=mira?(h.mirou||0)+dt:0;if(mira)aponta(h,dt);
  if((P1.atk>0||K.atk||MX.disparo||K.gatilho)&&!(h.rec>0)&&!h.esp){
    P1.atk=0;
    if(!h.pente){S.seco();recarrega(h)}
    else{
      if(!mira)disparoDireto(h);
      else h.mirou=Math.max(h.mirou,.14);
      atira(h)
    }
  }

  const ocup=mira||h.rec>0||h.tt>0,corre=!ocup&&m&&(K.run||Math.hypot(st.x,st.y)>.92),re=ocup&&m&&Math.abs(dif(para,h.g))>100,v=ocup?(re?32:42):corre?152:66,f=m?620:380;
  h.vx=ap(h.vx,ix*v,f*dt);h.vz=ap(h.vz,iz*v,f*dt);
  if(!ocup&&m){const d=dif(para,h.g);h.g=(h.g+cl(d,-900*dt,900*dt)+360)%360}
  h.px=h.x;h.pz=h.z;move(h,dt);const an=Math.hypot(h.x-h.px,h.z-h.pz)/dt,f0=h.fase;
  if(ocup){
    if(an>5){
      // A direção do deslocamento só controla o sentido do ciclo.
      // Uma faixa neutra evita inverter a passada a cada oscilação lateral.
      const frente=(h.x-h.px)*sx_(h.g)+(h.z-h.pz)*cz_(h.g);
      const limite=.10*an*dt;
      if(h.a!=='anda'||Math.abs(frente)>limite)h.recuando=frente < -limite;
      pisa(h,'anda',CICLO.anda,h.recuando?-1:1)
    }else poe(h,'mira')
  }
  else if(an>95)pisa(h,'run',CICLO.run);else if(an>5)pisa(h,'walk',CICLO.walk);else poe(h,'idle');
  if(an>5&&((f0+.75)%1*2|0)!==((h.fase+.75)%1*2|0)){S.passo();if(an>95)poeira(h.x,h.z,2)}}
function recarrega(h){if(h.pente>=PENTE||h.rec>0)return;h.rec=1.3;h.r1=1;S.pente();part.push({x:h.x+sx_(h.g)*14,z:h.z+cz_(h.g)*14,y:42,vx:0,vy:0,vz:0,c:'#23242b',s:3,v:1,capsula:1})}
function aponta(h,dt){const a=h.ox,b=h.oy,[X,Y,s]=proj(h.x,h.z),kx=(SETA.Right?1:0)-(SETA.Left?1:0),ky=(SETA.Down?1:0)-(SETA.Up?1:0);
  if(kx||ky){MX.on=false;h.seg=(h.seg||0)+dt;const v=(27+175*Math.min(1,h.seg/.5)**1.6)*dt;h.ox+=kx*v;h.oy+=ky*v}else h.seg=0;
  {const m=Math.hypot(sm.x,sm.y);if(m>.2){MX.on=false;const g=ang(sm.x,sm.y),d=cl(m*190,70,190),q=[sx_(g)*d*s,(cz_(g)*d*SA-ALTURA_MIRA*CA)*s],k=Math.min(1,12*dt);h.ox+=(q[0]-h.ox)*k;h.oy+=(q[1]-h.oy)*k}}
  if(MX.on){const k=Math.min(1,20*dt);h.ox+=(MX.x-X-h.ox)*k;h.oy+=(MX.y-Y-h.oy)*k}
  h.ox=cl(h.ox,4-X,VW-4-X);h.oy=cl(h.oy,4-Y,VH-4-Y);
  const v=Math.hypot(h.ox-a,h.oy-b)/dt,an=Math.hypot(h.vx,h.vz)>8;h.calmo=cl(h.calmo+(v>60?-2.2:v>20?.1:an?(h.calmo>.45?-1.2:.5):.95)*dt,0,1);
  const D=cl(Math.hypot(h.ox,h.oy+34),34,200),q=(.3+1.5*(1-h.calmo)**1.4)/GR*D;h.bal=[q*(Math.sin(T*1.6+2)*.6+Math.sin(T*3.9)*.3),q*(Math.sin(T*2.1)*.62+Math.sin(T*4.7+1.3)*.34)];
  const {g:angulo}=direcaoDoAlvo(h);
  if(angulo!==null)h.g=angulo
}
// Ponta do cano em pixels da folha de 112, relativa ao pivô dos pés.
// As vistas de frente e costas são comuns aos dois lados.
const CANO={
  mira:[[0,-76],[4,-76],[9,-76],[13,-76],[17,-77],[22,-78],[26,-79],[30,-80],
        [33,-80],[37,-81],[40,-82],[42,-84],[44,-86],[46,-87],[47,-88],[48,-90],
        [48,-92],[48,-93],[47,-95],[46,-96],[44,-98],[43,-99],[41,-101],[38,-102],
        [35,-103],[31,-104],[27,-106],[24,-106],[20,-107],[15,-108],[10,-109],[6,-109],[0,-109]],
  tiro:[[0,-86],[4,-86],[8,-86],[12,-86],[16,-85],[21,-88],[25,-88],[29,-89],
        [31,-90],[33,-91],[37,-93],[38,-93],[41,-95],[42,-96],[43,-98],[43,-99],
        [44,-101],[44,-102],[43,-104],[43,-105],[42,-106],[40,-107],[37,-109],[35,-110],
        [32,-111],[30,-113],[26,-113],[23,-114],[19,-115],[14,-116],[10,-116],[5,-116],[0,-116]]
};
const ALTURA_MIRA=92/(DENSIDADE*ZO*CA);
function eixoDaArma(h){
  const [X,Y,s]=proj(h.x,h.z),a=h.tt>0?'tiro':'mira';
  const [k,m]=quadro('heroi',a,0,direcaoVisual(h)),j=k-META.heroi[a][0];
  const [dx,dy]=CANO[a][j],f=nivel(s)/nivel(ZO);
  const giro=(m?-1:1)*j*180/(META.heroi[a][2]-1);
  const x0=Math.round(X)+(m?-1:1)*dx*f/DENSIDADE,y0=Math.round(Y)+dy*f/DENSIDADE;
  // A animação do disparo eleva o cano 16 graus.
  const ux=sx_(giro)*escalaX,uy=cz_(giro)*escalaZ-(h.tt>0?Math.tan(16/GR)*CA*ZO:0);
  return {x0,y0,ux,uy,giro,s}
}
function boca(h){
  const b=eixoDaArma(h);
  return [b.x0,b.y0,b.s]
}
function direcaoDoAlvo(h){const[X,Y]=proj(h.x,h.z),px=X+h.ox+h.bal[0],py=Y+h.oy+h.bal[1]-h.coice;let alvo=null,parte='';
  for(const z of [...ini].sort((a,b)=>b.z-a.z)){if(!z.vivo)continue;const p=toca(z,px,py);if(p){alvo=z;parte=p;break}}
  let g=null;if(alvo)g=ang(alvo.x-h.x,alvo.z-h.z);else{const w=volta(px,py,ALTURA_MIRA),ex=w[0]-h.x,ez=w[1]-h.z;if(Math.hypot(ex,ez)>14)g=ang(ex,ez)}
  return {g,px,py,alvo,parte}
}
function laser(h){
  const {g,px,py,alvo,parte}=direcaoDoAlvo(h);
  const {x0,y0,ux,uy,giro}=eixoDaArma(h);
  const vx=sx_(giro),vz=cz_(giro);
  let hit=null,best=760;
  for(const z of ini){
    if(!z.vivo)continue;
    const ex=z.x-h.x,ez=z.z-h.z,t=ex*vx+ez*vz,l=Math.abs(ex*vz-ez*vx);
    if(t>4&&t<best&&l<(z===alvo?14:9)){best=t;hit=z}
  }
  let t=best;
  if(!hit)for(t=FA;t<760&&!fora(h.x+vx*t,h.z+vz*t);t+=6);
  // Só o comprimento muda ao encontrar um alvo. Nunca puxar o raio até o cursor.
  const comprimento=Math.max(1,t-48/(DENSIDADE*ZO));
  return {g,px,py,x0,y0,x1:x0+ux*comprimento,y1:y0+uy*comprimento,
          z:hit,p:hit?(hit===alvo?parte:'tronco'):'',t,giro}
}
function atira(h){const L=laser(h);h.pente--;h.esp=.34;clar=.07;h.tt=.13;S.tiro();h.calmo=0;h.coice=cl(Math.hypot(L.px-L.x0,L.py-L.y0)*.1,5,15);h.vx-=sx_(h.g)*22;h.vz-=cz_(h.g)*22;const c=cz_(h.g),s=sx_(h.g);
  part.push({x:h.x+s*22,z:h.z+c*22,y:HA,vx:-c*R(28,50),vz:s*R(28,50),vy:R(70,110),c:'#dcb060',s:2,v:1.4,capsula:1});for(let i=0;i<6;i++)part.push({x:h.x+s*FA,z:h.z+c*FA,y:HA,vx:s*R(4,40),vz:c*R(4,40),vy:R(4,22),c:i%2?'#b6b8ac':'#8f938c',s:i%3?1:2,v:R(.25,.6),po:1});
  risco={a:[L.x0,L.y0,L.x1,L.y1],v:.05};if(L.z)fere(L.z,L.p==='cabeca'?9:1,h.g,L.p==='cabeca'?68:L.p==='perna'?26:50,1,L.p)}
function fere(z,n,a,alt,tiro,p){z.hp-=n;z.fl=.09;const mo=z.hp<=0,f=tiro?(mo?95:55):mo?175:155;z.vx=sx_(a)*f;z.vz=cz_(a)*f;z.g=(a+180)%360;z.dura=p==='perna'?.75:.34;S.acerta();sangue(z.x,z.z,alt,a,mo?(p==='cabeca'?36:24):13);pausa=p==='cabeca'?.12:tiro?.06:.09;if(mo){z.vivo=false;abates++;if(lento>.3)lento=.3;poe(z,'die');S.gemido(.25)}else poe(z,'hurt')}
function zumbi(z,dt){const h=her;z.t+=dt;z.fl=Math.max(0,z.fl-dt);const frea=k=>{z.vx=ap(z.vx,0,k*dt);z.vz=ap(z.vz,0,k*dt);move(z,dt)};
  if(z.a==='die'){let t=z.t,f=0;while(f<7&&t>DM[f])t-=DM[f++];if(f===5&&z.f!==5){S.cai();poeira(z.x,z.z,8);mancha(z.x-sx_(z.g)*22,z.z-cz_(z.g)*22,9)}z.f=f;frea(190);if(f===7&&!z.poca){z.poca=1;poca(z.x-sx_(z.g)*30,z.z-cz_(z.g)*30,R(15,22))}return}
  if(z.a==='hurt'){frea(340);if(z.t>z.dura){poe(z,'idle');z.cd=Math.max(z.cd,.3)}return}
  const dx=h.x-z.x,dz=h.z-z.z,D=Math.hypot(dx,dz)||1;
  if(z.a==='atk'){if(z.t>DZ[z.f]){z.t-=DZ[z.f];z.f++;if(z.f===3){z.vx=sx_(z.g)*120;z.vz=cz_(z.g)*120}if(z.f>4){z.f=4;poe(z,'idle');z.cd=R(.8,1.5);z.vx=z.vz=0;return}}frea(300);
    if(z.f===3&&!z.hit&&D<40&&Math.abs(dif(ang(dx,dz),z.g))<50&&h.inv<=0&&h.a!=='die'){z.hit=1;h.hp--;h.inv=1.1;h.fl=.1;h.rec=0;h.vx=sx_(z.g)*130;h.vz=cz_(z.g)*130;h.g=(z.g+180)%360;S.dano();pausa=.08;sangue(h.x,h.z,56,z.g,h.hp<=0?26:14);poe(h,h.hp<=0?'die':'hurt');if(h.hp>0&&!dicaEsq){dicaEsq=true;aviso(toque?'Aperte Esquiva na hora do bote':'Espaço na hora do bote: esquiva',3)}}return}
  if(h.a==='die'){poe(z,'idle');return}
  z.cd-=dt;if((z.ger-=dt)<0){z.ger=R(4,9);S.gemido(.2)}if(D<35&&z.cd<=0&&ini.filter(q=>q.vivo&&q.a==='atk').length<2){z.g=ang(dx,dz);poe(z,'atk');S.gemido(.3);return}
  let tx=0,tz=0;if(D>27){tx=dx/D;tz=dz/D}if(z.cd>.25&&D<48){tx*=-.6;tz*=-.6}for(const q of ini)if(q!==z&&q.vivo){const ex=z.x-q.x,ez=z.z-q.z,r=Math.hypot(ex,ez);if(r<30&&r>0){tx+=ex/r*.7;tz+=ez/r*.7}}
  if(z.desv>0){z.desv-=dt;tx+=-dz/D*z.dl;tz+=dx/D*z.dl}
  const r=Math.hypot(tx,tz);z.g=(z.g+cl(dif(ang(dx,dz),z.g),-190*dt,190*dt)+360)%360;
  if(r>.25){z.vx=ap(z.vx,tx/r*z.vel,160*dt);z.vz=ap(z.vz,tz/r*z.vel,160*dt);z.px=z.x;z.pz=z.z;if(move(z,dt)&&!(z.desv>0)){z.desv=.9;z.dl=Math.random()<.5?1:-1}pisa(z,'walk',CICLO[z.n])}else{z.vx=z.vz=0;poe(z,'idle')}}
function passo(dt){if(aberto||$('folha').open)return;T+=dt;if(msgT>0){msgT-=dt;if(msgT<=0)$('aviso').style.opacity=0}clar=Math.max(0,clar-dt);if(risco&&(risco.v-=dt)<=0)risco=null;if(pausa>0){pausa-=dt;return}if(estado!=='joga')return;
  heroi(dt);
  explorar();
  if($('folha').open||estado!=='joga')return;
  const real=dt;if(lento>0){lento-=dt;dt*=.3}for(const z of ini)zumbi(z,dt);
  cresce(dt);for(const p of part){p.v-=dt;p.x+=p.vx*dt;p.y+=p.vy*dt;p.z+=p.vz*dt;p.vy-=(p.po?40:420)*dt;if(p.y<=0){if(p.capsula&&!p.q){p.q=1;p.y=.1;p.vy=38;p.vx*=.4;p.vz*=.4;continue}p.v=0;if(!p.po){dg.fillStyle=p.c;const w=p.s+(p.sg?Math.random()*3|0:0);dg.fillRect(p.x|0,p.z|0,w+1,w+1)}}}part=part.filter(p=>p.v>0);dt=real;for(const k in P1)P1[k]=Math.max(0,P1[k]-dt);
  // Zona livre para pequenos passos e recuo. Girar e mirar não movem o mapa.
  const margem=Math.min(40,Math.max(20,VW*.12))/escalaX;
  const limite=VW/(2*escalaX);
  cam.x=cl(cl(cam.x,her.x-margem,her.x+margem),limite,LX-limite);
  cam.z=MEIO;
  hud()}
let hudA='';function hud(){const m=!!(K.mira||mirT),t=[her.pente,her.rec>0,m,her.hp].join();if(t===hudA)return;hudA=t;$('vida').style.width=her.hp/her.max*100+'%';$('pente').textContent=her.rec>0?'..':her.pente;$('res').textContent='∞';$('pente').classList.toggle('vazio',her.pente<=2);document.body.classList.toggle('mirando',m);$('b1').textContent='Atirar';$('b2').textContent='Recar\u00adregar';$('bmira').textContent=m?'Baixar':'Mirar'}
// ---------- desenho
// pixel art de verdade: no tamanho final cada ponto escolhe uma cor de rampa curta, ponto solto some e a beirada ganha contorno
const CX=new Map(),PM={};const nivel=s=>Math.max(4,Math.round(s*50));
// A mesma escala nos dois eixos e em todas as poses. O pivô vem da folha original.
// Suavizar só o salto vertical do pivô na corrida, sem interpolar os pixels.
function ajusteCorrida(n,k,f){
  if(n!=='heroi')return 0;
  const [inicio,total,vistas]=META.heroi.run;
  if(k<inicio||k>=inicio+total*vistas)return 0;
  const i=Math.floor((k-inicio)/vistas),j=(k-inicio)%vistas;
  const altura=d=>Math.round(META.heroi.r[inicio+((i+d+total)%total)*vistas+j][5]*f);
  return Math.round((altura(-1)+2*altura(0)+altura(1))/4)-altura(0)
}
function peca(n,k,lv,fl){
  const id=n+k+'_'+lv+fl;
  let c=CX.get(id);if(c)return c;
  const [x,y,w,h,ax,ay]=META[n].r[k],f=lv/nivel(ZO),W=Math.round(w*f)+2,H=Math.round(h*f)+2;
  c=document.createElement('canvas');c.width=W;c.height=H;
  const q=c.getContext('2d',{willReadFrequently:true});q.imageSmoothingEnabled=false;
    // Alinhar pela origem comum evita que a largura do recorte desloque os detalhes.
    c.ax=Math.round(ax*f)+1;c.ay=Math.round(ay*f)+1;
    q.drawImage(I[n],x,y,w,h,c.ax-ax*f,c.ay-ay*f,w*f,h*f);
    // A folha já contém as cores e os traços finais dos personagens.
    const rgba=q.getImageData(0,0,W,H).data;
    c.m=new Uint8Array(W*H);
    for(let j=0;j<c.m.length;j++)c.m[j]=rgba[4*j+3]?1:0;
    if(fl){
      q.globalCompositeOperation='source-atop';
      q.fillStyle='#e9dcc0';q.fillRect(0,0,W,H)
    }
    c.ay+=ajusteCorrida(n,k,f);
    c.fr=f;
    CX.set(id,c);
    return c
  }
// a mesma vista serve para os dois lados, espelhada
const vista=(a,v)=>{const n=(v-1)*2,k=Math.round(a/360*n)%n;return k<v?[k,false]:[n-k,true]};
const quadro=(n,a,f,g)=>{const q=META[n][a],[j,m]=vista((g+360)%360,q[2]);return[q[0]+Math.min(f,q[1]-1)*q[2]+j,m]};
// Contato, passagem, impulso e suspensão para cada perna.
// A fase continua ligada à distância percorrida, inclusive ao mudar de ritmo.
const corrida=[0,1,3,5,6,7,9,11];
function pose(e){
  let a=e.a,f=e.f;
  if(a==='run'&&e.n==='heroi')f=corrida[Math.floor(e.fase*corrida.length)%corrida.length];
  else if(a==='walk'||a==='run'||a==='anda')f=Math.floor(e.fase*META[e.n][a][1]);
  else if(a==='idle')f=0;
  else if(a==='dod'){a='run';f=1}
  return [a,f]
}
function toca(z,px,py){
  const [X,Y,s]=proj(z.x,z.z),[a,f]=pose(z),[k,m]=quadro(z.n,a,f,z.g);
  const c=peca(z.n,k,nivel(s),0);
  const dx=Math.floor((px-Math.round(X))*DENSIDADE);
  const u=c.ax+(m?-dx-1:dx),v=c.ay+Math.floor((py-Math.round(Y))*DENSIDADE);
  for(let j=-2;j<=2;j++)for(let i=-2;i<=2;i++){
    const x=u+i,y=v+j;
    if(x>=0&&y>=0&&x<c.width&&y<c.height&&c.m[y*c.width+x]){
      const r=v/c.ay;
      return r<.2?'cabeca':r>.62?'perna':'tronco'
    }
  }
  return ''
}
function cola(n,k,m,X,Y,s,fl,y0=-999,y1=999){
  const c=peca(n,k,nivel(s),fl);
  const a=Math.max(0,c.ay+Math.round(y0*c.fr*1.25*ESCALA_PERSONAGEM)),b=Math.min(c.height,c.ay+Math.round(y1*c.fr*1.25*ESCALA_PERSONAGEM));
  if(b<=a)return;
  g.save();g.translate(Math.round(X),Math.round(Y));
  g.scale((m?-1:1)/DENSIDADE,1/DENSIDADE);
  g.drawImage(c,0,a,c.width,b-a,-c.ax,a-c.ay,c.width,b-a);
  g.restore()
}
const CINT=-37;
function sombra(e){const[X,Y,s]=proj(e.x,e.z);if(e.a==='die'&&e.f>3)return;g.fillStyle='#141b23aa';const r=15*s,q=Math.round(r*SA);for(let j=-q;j<=q;j++){const w=Math.round(r*Math.sqrt(1-(j/(q+.5))**2));g.fillRect(Math.round(X)-w,Math.round(Y)+j,w*2,1)}}
// A mesma margem contra oscilações do analógico na rua, cabana e combate.
function direcaoVisual(e){
  const mirando=e.a==='mira'||['anda','idle','walk','run'].includes(e.a);
  const passo=360/(mirando?64:16);
  if(e.vista===undefined||e.passoVista!==passo||Math.abs(dif(e.g,e.vista))>passo/2+(mirando?.25:2)){
    e.vista=Math.round(e.g/passo)*passo;
    e.passoVista=passo
  }
  return e.vista
}
function corpo(e){const[X,Y,s]=proj(e.x,e.z);if(X<-90||X>VW+90||Y<-20||Y>VH+120)return;const he=e===her,fl=!he&&e.fl>0?1:0;
  if(he)direcaoVisual(e);
  if(he&&(e.a==='mira'||['anda','idle','walk','run'].includes(e.a))){
    const a=e.rec>0?'rec':e.tt>0?'tiro':e.mirou>0&&e.mirou<.09?'saca':'mira';
    const f=a==='rec'?cl((1.3-e.rec)/1.3*4|0,0,3):a==='saca'?(e.mirou/.045|0):0;
    const [k,m]=quadro('heroi',a,f,e.vista);
    if(!['anda','walk','run'].includes(e.a)){cola('heroi',k,m,X,Y,s,fl);return}
    // O quadril acompanha a mesma vista que o tronco, mesmo em marcha à ré.
    // As 16 vistas da passada ficam a no máximo 11,25° das 64 da pistola.
    const [pernas,inverte]=quadro('heroi','anda',e.fase*META.heroi.anda[1]|0,e.vista);
    // A barra do casaco cobre a cintura. Preservar a mão baixa ao sacar ou recarregar.
    const barra=a==='rec'&&f===1?-30:a==='saca'&&f===0?-33:CINT+1;
    cola('heroi',pernas,inverte,X,Y,s,fl,CINT);
    cola('heroi',k,m,X,Y,s,fl,-999,barra);
    return
  }
  const[a,f]=pose(e),[k,m]=quadro(e.n,a,f,he?e.vista:e.g);cola(e.n,k,m,X,Y,s,fl)}
function pontilha(x0,y0,x1,y1){const n=Math.hypot(x1-x0,y1-y0)|0,dx=(x1-x0)/n,dy=(y1-y0)/n;g.fillStyle='#ff2f22';for(let i=1;i<n;i++){g.globalAlpha=cl(.55-.22*i/n+(Math.sin(i*.37+T*5)+Math.sin(i*.11-T*3.1))*.09,.2,.8);g.fillRect(Math.round(x0+dx*i),Math.round(y0+dy*i),1,1)}g.globalAlpha=1}
function desenha(){
  if(!pronto)return;
  cenario();
  if(estado==='menu'){cola('heroi',...quadro('heroi','mira',0,90),VW*.74, VH*.75,Math.min(1.5,VH/120),0);return}
  const mi=(K.mira||mirT)&&(her.a==='mira'||her.a==='anda')&&!(her.rec>0)&&her.mirou>.09,L=mi?laser(her):null,atras=cz_(L?L.giro:her.g)<-.2,luz=()=>{if(L)pontilha(L.x0,L.y0,L.x1,L.y1);if(clar>0){const b=boca(her),x=Math.round(b[0]),y=Math.round(b[1]),r=clar>.035?5:3;for(const[c,q]of[['#e8893a',r],['#ffd27a',r-2],['#fff4d8',r-4]])if(q>0)for(let i=-q;i<=q;i++){const w=Math.round((q-Math.abs(i))*R(.7,1.3));g.fillStyle=c;g.fillRect(x-w,y+i,w*2+1,1)}}};
  for(const e of[...ini,her])sombra(e);
  for(const e of [...ini,her].sort((a,b)=>a.z-b.z)){
    if(e===her&&atras)luz();
    corpo(e);
    if(e===her&&!atras)luz()
  }
  for(const p of part){const q=proj(p.x,p.z,p.y),w=Math.max(1,Math.round(p.s*q[2]));g.fillStyle=p.c;g.fillRect(Math.round(q[0]),Math.round(q[1]),w,w)}
  if(risco&&!L){const[a,b,c,d]=risco.a,n=Math.ceil(Math.hypot(c-a,d-b)/3);for(let i=0;i<n;i++)if((i*7)%5>1){const k=i/n;g.fillStyle=k<.3?'#fff0c0':'#e3c98f';g.fillRect(Math.round(a+(c-a)*k),Math.round(b+(d-b)*k),2,1)}}
  if(L){if(L.z){const x=Math.round(L.x1),y=Math.round(L.y1);g.fillStyle='#ff2f22';g.fillRect(x-1,y-1,3,3);g.fillStyle='#ffe3da';g.fillRect(x,y,1,1)}const x=Math.round(L.px),y=Math.round(L.py),k=2+Math.round((1-her.calmo)*4);for(const[w,a,o]of[['#1a1518',.7,1],['#fff1dc',1,0]]){g.globalAlpha=a;g.fillStyle=w;const q=(X,Y,l,m)=>g.fillRect(x+X-o,y+Y-o,l+2*o,m+2*o);q(-k-3,0,3,1);q(k+1,0,3,1);q(0,-k-3,1,3);q(0,k+1,1,3)}g.globalAlpha=1}
  if(lento>0){const v=cl(lento*4,0,1);g.fillStyle=`rgba(38,62,92,${.22*v})`;g.fillRect(-9,-9,VW+18,VH+18)}}
function cabe(){const w=innerWidth,h=innerHeight;
  // Aproxime pelo campo visível para manter os pixels e os pivôs do atlas.
  VH=w<h?Math.min(308,Math.max(168,Math.round(120*h/w))):168;
  HY=Math.round(VH*.5+32);
  const q=cl(Math.round(VH*w/h/2)*2,120,550);if(q!==VW||cv.width!==q*DENSIDADE||cv.height!==VH*DENSIDADE){VW=q;cv.width=q*DENSIDADE;cv.height=VH*DENSIDADE;g.setTransform(DENSIDADE,0,0,DENSIDADE,0,0);g.imageSmoothingEnabled=false}const e=Math.min(w/VW,h/VH);$('palco').style.width=Math.ceil(VW*e)+'px';$('palco').style.height=Math.ceil(VH*e)+'px'}
addEventListener('resize',cabe);cabe();
let ult=0,acu=0;function laco(t){const d=Math.min(.1,(t-ult)/1000);ult=t;acu+=d;while(acu>=1/60){passo(1/60);acu-=1/60}desenha();requestAnimationFrame(laco)}

opcoes();
Promise.all(Object.entries(ARQ).map(([n,u])=>new Promise((ok,no)=>{
  const i=new Image();i.onload=()=>{I[n]=i;ok()};i.onerror=no;i.src=u
}))).then(()=>{
  vestir();novo();pronto=1;inicio();requestAnimationFrame(t=>{ult=t;laco(t)})
}).catch(()=>{$('texto').textContent='Falha ao abrir os sprites.'});
