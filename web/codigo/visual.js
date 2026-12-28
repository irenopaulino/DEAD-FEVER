// Uma célula por pixel do atlas de 112 px. A vista esquerda é espelhada pelo motor.
const retratos=[
`....bbccc....
..abccddccb..
.abccbbbbcba.
.abbbbaabbba.
.abb233332ba.
.ad23334432d.
.ac23333332c.
.2baa232aab2.
.1bex232xeb1.
.ab2323422ba.
..b2212322b..
..bcbaaaabc..
..abb121bba..
...acbbbca...
...abccba....
....aaaa.....`,
`....bbccc....
..abccddccb..
.abbccbbbbba.
.abbbbbbaaba.
.abbba23332b.
.abcc2333443.
.abcdd233333.
.a2bdaaa32aa.
.a12b2ex232x.
.ab1b2332343.
..abcb222123.
..abcbaaaaab.
...abbb121ba.
...acbbbbca..
....abccba...
.....aaaa....`,
`....bbbbb....
..bbcccccbb..
.abbccbbbbba.
.abbbbbbbaaa.
.abbbba23332.
.abbbc233333.
.aabcc233333.
.aa22b2aaa23.
.aa32b22a233.
..a22b2333333
..aabb222332.
..aabbbbaaaa.
...1abbb222b.
...1abbbbbba.
....1aabbba..
......aaaa...`,
`....bbbbb....
..bbcccccbb..
.abbccbbbbba.
.abbbbbbbaaa.
.abbbbba2332.
.abbbbc23333.
.aabbcc23333.
.aaa22b2aaa3.
.aaa32b22a23.
..aa22b233333
..aaabb22332.
..aaabbbbaaa.
...11abbb22b.
...11abbbbba.
....11abbba..
......aaaa...`,
`....bbbbb....
..bbcccccbb..
.abbccbbbbba.
.abbbbbbbaaa.
.abbbbbba232.
.abbbbbc2333.
.aabbbcc2333.
.aaaa22b2aaa.
.aaaa32b22a3.
..aaa22b23333
..aaaabb2232.
..aaaabbbbaa.
...11abbb22b.
...11abbbbba.
....11abbba..
......aaaa...`,
`....bbbbb....
..bbcccccbb..
.abbccbbbbba.
.abbbbbbbaaa.
.abbbbbbbaaa.
.abbbbbbcc23.
.aabbbbbcc23.
.aaaaa22bb23.
.aaaaa32bb23.
..aaaa22bb233
..aaaaabbb22.
..aaaaabbbba.
...111abbbba.
...111aabba..
....111aaa...
......ooo....`,
`....bbccc....
...bccddccb..
..abbccbbbba.
.abbbbbbbabb.
.abbbaabbbbb.
.abbbbcccbbb.
.abbbbcccddd.
.aabbabbccd2.
.aaaabbbb232.
..aabbbbb12b.
..aaabbbbbba.
...aaaaaaab..
...1111111...
....ppppp....`,
`....bbccc....
...bccddccb..
..abbccbbbba.
.abbbbbbbabb.
.abbbaabbbbb.
.abbbbcccbbb.
.abbbbcccddb.
.adbbabbccdd.
.2dabbbbbbd2.
.1aabbbbbba1.
..aaabbbbba..
...aaaaaaa...
...1111111...
....ppppp....`
].map(s=>s.split('\n'));

// O mesmo retrato por direção é gravado no atlas de ambas as versões.
function vestir(heroi, largura, d){
  // Jaqueta, calça, pele, cabelo, camiseta, botas e contorno.
  const tons='090b10 15181e 252930 40454c 0b0d12 181b21 292d35 3f454d 743e30 ad6848 d59465 efbd8b 352722 5c4639 958578 101116 36383c 090b10 22252c 140f12'.split(' ').map(hex=>parseInt(hex,16));
  const pares=new Map(heroi.p.map(([r,g,b],i)=>[r*65536+g*256+b,tons[i]]));
  const tinta={o:tons[0],p:tons[1],x:0x170f13,e:0xc38968,a:0x241b1d,b:0x49342c,c:0x725444,d:0x998979,1:tons[8],2:tons[9],3:tons[10],4:tons[11]};

  function pintar(j,v){d[j]=v>>16;d[j+1]=v>>8&255;d[j+2]=v&255;d[j+3]=255}
  for(let j=0;j<d.length;j+=4){
    if(!d[j+3])continue;
    const v=pares.get(d[j]*65536+d[j+1]*256+d[j+2]);
    if(v!==undefined)pintar(j,v)
  }
  // Após a primeira pose de queda, a cabeça gira junto com o corpo.
  // Pivôs da cabeça quando o braço elevado cruza a linha dos olhos.
  const impacto={
    hurt:[[5,0],[5,0],[6,0],[4,0],[4,2],[5,6],[3,7],[3,8],[2,8]],
    die:[[11,0],[20,0],[17,1],[20,0],[24,0]]
  };
  const limites={idle:4,walk:12,run:12,anda:12,mira:1,tiro:1,rec:4,saca:2,hurt:2,die:1};
  for(const [nome,quadros] of Object.entries(limites)){
    const [inicio,n,vistas]=heroi[nome];
    if(quadros>n)throw Error(nome);
    for(let f=0;f<quadros;f++)for(let v=0;v<vistas;v++){
      const [x,y,w,h,ax,ay]=heroi.r[inicio+f*vistas+v];
      const angulo=Math.round(v*32/(vistas-1));
      const face=retratos[angulo<3?0:angulo<8?1:angulo<12?2:angulo<15?3:angulo<19?4:angulo<23?5:angulo<28?6:7];
      // Fixar a cabeça na origem comum do corpo. O recuo altera o recorte do atlas.
      const lateral=angulo>=8&&angulo<=22;
      const fixa=lateral&&(nome==='mira'||nome==='tiro');
      const pivo=f===0 && impacto[nome]?.[v];
      const topo=pivo?pivo[1]:fixa?ay-107:nome==='tiro'&&v>=23?[2,3,4,5,5,6,7,7,7,8][v-23]:0;
      const pos=(a,b)=>4*((y+topo+b)*largura+x+a);
      let l=0;
      while(l<w&&!d[pos(l,6)+3])l++;
      if(l>=w)throw Error([nome,f,v].join("/"));
      const origem=pivo?pivo[0]:fixa?ax-4:l-(angulo>=28?2:1);
      const esquerda=Math.max(0,Math.min(w-13,origem));
      // Limpar apenas a silhueta anterior. A arma pode subir além da cabeça.
      if(lateral){
        for(let j=-topo;j<=12;j++){
          for(let k=-2;k<=14;k++){
            const a=esquerda+k;
            if(a>=0&&a<w)d[pos(a,j)+3]=0
          }
        }
      }
      // Gola de malha sob a jaqueta. Segue o pescoço, sem pintar o fundo.
      const centro=esquerda+6;
      for(let j=12;j<=24;j++)for(let k=-8;k<=8;k++){
        if(centro+k<0||centro+k>=w)continue;
        const p=pos(centro+k,j);
        if(!d[p+3])continue;
        const valor=(d[p]<<16)|(d[p+1]<<8)|d[p+2];
        if(!tons.slice(8,12).includes(valor))continue;
        const profundidade=j-(angulo>=23?14:16);
        pintar(p,profundidade<0&&Math.abs(k)<4?tons[8]:tons[0])
      }
      const gola=lateral?[
        '..gg111111...',
        '.gppgg1111...',
        '.oppopgggggo.',
        '..oppopppppo.',
        '...oopooooo..',
        '.....oooo....'
      ]:angulo<3?[
        '.....111.....',
        '..g1111111g..',
        '.gpo11111opg.',
        '.pgooooooogp.',
        '..pgpppppgp..',
        '...ogggggo...',
        '....oogoo....'
      ]:angulo<19?[
        '.ggo11.......',
        '.pggo111.....',
        '.opgggo1111..',
        '..opppggoooo.',
        '...ooppgggpp.',
        '.....oooppo..',
        '........oo...'
      ]:[
        '...1111111...',
        '.gg1111111gg.',
        '.ppgggggggpp.',
        '.opppppppppo.',
        '..ooooooooo..'
      ];
      const malha={o:tons[0],p:tons[1],g:tons[2],1:tons[8]};
      gola.forEach((linha,r)=>{
        for(let k=0;k<13;k++){
          const a=esquerda+k,j=r+(angulo>=19&&!lateral?12:13);
          if(a<0||a>=w||linha[k]==='.')continue;
          const p=pos(a,j);
          if(lateral||d[p+3])pintar(p,malha[linha[k]])
        }
      });
      // Na diagonal posterior, a orelha original alcança a coluna seguinte.
      if(angulo<=23&&esquerda+13<w){
        for(let j=0;j<12;j++)d[pos(esquerda+13,j)+3]=0
      }
      for(let j=0;j<face.length;j++)for(let k=0;k<13;k++){
        const a=esquerda+k;
        if(a<0||a>=w||topo+j>=h)continue;
        const p=pos(a,j),ch=face[j][k];
        if(ch!=='.')pintar(p,tinta[ch]);
        else if(angulo>=8&&angulo<=22&&j===12)d[p+3]=0;
        else if(j<12&&!(angulo>=26&&k>10))d[p+3]=0
      }
    }
  }
}

const fs=require('node:fs');
const {heroi}=JSON.parse(fs.readFileSync(__dirname+'/../../arte/dados.json')).poses;
const pixels=fs.readFileSync(0);
vestir(heroi,Number(process.argv[2]),pixels);
process.stdout.write(pixels);
