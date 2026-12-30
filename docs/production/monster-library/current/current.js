// All distances are native pixels. The three routes share the fight clock
// and use the forward direction of the selected clip, including on replay.
const sprayTint=()=>({N07:'#ffe090',N12:'#8bf7ed',N04:'#effaff',N06:'#e9a14e',N10:'#b2f3ff',
  N14:'#ffba66',N05:'#c5eeff',N11:'#89efd9',N15:'#8cffff'})[f.site];
function routeHeight(action,age){
  const k=Math.floor(age/100);
  if(action==='defeat'&&f.lift){
    const falls=f.fall??[0,2,7,17,25,f.lift,f.lift,f.lift];
    return falls[Math.min(7,k)];
  }
  if(action!=='attack') return 0;
  if(f.effect==='dive') return 32-[32,33,36,39,40,37,24,10,10,16,24,31][Math.min(11,k)];
  if(f.effect==='leap'||f.effect==='breach'){
    const u=progress(530,380,age);
    return -Math.round(4*u*(1-u)*(f.effect==='breach'?13:16));
  }
  return 0;
}

function routeCover(){
  const local=(u,y,w,h,tint)=>rect(facing>0?300+u:340-u-w,y,w,h,tint);
  if(f.swim){
    local(-340,floor,355,94,'#235272');
    for(let i=0;i<130;i++){
      const u=-320+(i*29+Math.floor(t/65))%310;
      local(u,floor+1+i*31%93,5+i%22,1,i%3?'#3f8296':'#73b5c3');
    }
    local(-340,floor,355,2,'#b3fff2');
    if(f.id==='sailjaw'&&fight()){
      // Dry footing on the other side of the cut for the return jump.
      local(-108,floor,84,7,'#ffd583');
      local(-106,floor+7,80,12,'#b5735b');
      local(-103,floor+19,73,4,'#593e5a');
      local(-99,floor+23,66,2,'#9bffef');
      for(const u of [-100,-73,-55,-38]) local(u,floor,8,2,'#fffada');
    }
    local(11,floor,9,92,'#41283b');
    local(11,floor,10,12,'#dc974c');
    local(11,floor,10,2,'#fff9c1');
  }
  if(!fight()) return;
  const high=f.response==='Climb high';
  if(!high&&f.response!=='Take cover') return;
  const [ink,rock,light]=({
    N04:['#353e78','#6890ba','#e3ffff'],N06:['#612e40','#ac5a38','#ffbd5b'],
    N10:['#413554','#9c664d','#efbd7b'],N12:['#492538','#9c5535','#fcb460'],
    N14:['#271f42','#594974','#ffb761'],N05:['#293866','#677fb9','#f1ffff'],
    N11:['#162947','#427167','#ecdc87'],N15:['#24365c','#ae6553','#ffdf94']
  })[f.site];
  const w=high?74:17, top=high?217:202;
  if(f.site==='N04'||f.site==='N06'||f.site==='N14'){
    for(let y=top;y<floor;y+=10){
      const u=86+(y-top)%20/5;
      local(u,y,w,11,ink);
      local(u+1,y+1,w-3,9,rock);
      local(u+2,y+2,8,2,light);
    }
  }else{
    for(const u of high?[86,145]:[86]){
      local(u,top,12,floor-top,ink);
      local(u+2,top,9,floor-top,rock);
      local(u+2,top,2,floor-top,light);
      for(const y of [228,232,256]) local(u-1,y,14,3,ink);
    }
    local(84,top,w+5,9,ink);
    local(85,top+1,w+3,6,rock);
  }
  local(84,top,w+5,3,light);
}

function routeSurface(x,action,age){
  if(f.swim){
    rect(x-38,floor,76,8,'#3385b5bb');
    rect(x-37,floor,74,2,'#ddfffc');
    const wake=action==='attack'?clamp(age/700):0;
    for(const d of [-1,1]){
      const px=x+d*(15+wake*24+Math.sin(t/64)*3);
      rect(px-11,floor+1,22,2,'#caf8fb');
      rect(px-6,floor+4,11,1,'#82cdde');
      if(f.id==='bargewake'){
        rect(px-4,floor-7,8,7,'#762d39');
        rect(px-3,floor-7,6,6,'#ef643e');
        rect(px-2,floor-9,3,3,'#485d33');
      }
    }
  }
  if(f.effect==='dive'&&action==='attack'&&age<705) shadow(x+facing*34,16+age/15);
}

function projectile(x,y,age){
  if(age<0) return;
  const [start,height]=f.muzzle;
  const dx=start+(f.reach-start)*age/f.delay;
  const limit=!fight()?Infinity:dodgeAt===null?f.reach:f.response==='Take cover'?86:Infinity;
  const px=x+facing*Math.min(dx,limit), py=y-height;
  const shell=f.id==='lake-keelwing', flat=f.id==='silt-tuftshot';
  const colour=shell?'#ffdab7':flat?'#b5502d':'#a44a28';
  if(dx>=limit){
    spray(px,py,age-f.delay*(limit-start)/(f.reach-start),colour,18);
    return;
  }
  const r=flat?7:4;
  rect(px-r,py-3,r*2+1,7,'#3f2642');
  rect(px-r+1,py-2,r*2-1,5,colour);
  if(!flat){
    rect(px-3,py-5,7,11,'#3f2642');
    rect(px-2,py-4,5,9,colour);
  }
  if(f.id==='burr-puffmantle'){
    for(const d of [-1,1]){
      rect(px+d*4,py-5,2,3,'#5e3b32');
      rect(px+d*4,py+3,2,3,'#5e3b32');
    }
  }
  if(shell){
    // Continue the russet spiral from the bill through the flight.
    for(const [u,v] of [[-2,4],[-3,3],[-3,2],[-3,1],[-3,0],[-2,-1],[-1,-2],
                         [0,-2],[1,-2],[2,-1],[3,0],[3,1],[2,2],[1,3],[0,3],
                         [-1,2],[-1,1],[-1,0],[0,0],[1,0]]){
      rect(px+facing*u,py+v,1,1,'#963533');
    }
    rect(px-2,py-3,2,1,'#ffffff');
  }else rect(px-2+Math.floor(age/40)%3,py-2,3,2,'#fff9cc');
  rect(px-facing*10,py,3,1,'#ffecb3');
}

function stream(x,y,age,start,h){
  if(age<0) return;
  const end=f.response==='Take cover'&&fight()?86:f.reach+46;
  const speed=(f.reach-start)/f.delay;
  const span=f.id==='floatlace'?185:300;
  for(let dx=start;dx<end;dx+=3){
    const drift=age-(dx-start)/speed;
    if(drift<0||drift>span) continue;
    const px=x+facing*dx,py=y-h+Math.sin(dx*.16-age/34)*2;
    rect(px,py-3,4,7,'#307399');
    rect(px,py-1,4,4,'#75e4f6');
    rect(px,py-2,4,1,'#efffff');
    if(Math.round(drift/12)%4===0) rect(px,py-7,3,2,'#ffffff');
  }
}

function routeEffect(x,y,age){
  const front=dx=>x+dx*facing;
  const tint=sprayTint();
  if(typeof coastalEffect==='function'&&coastalEffect(x,y,age,front,tint)) return;
  switch(f.effect){
    case 'shot': projectile(x,y,age); break;
    case 'jet':
      stream(x,y,age,...f.muzzle);
      if(f.id==='root-sluicebell') stream(x,y,age,39,10);
      break;
    case 'burst':
      if(age<0||age>=395) break;
      for(let j=0;j<36;j++){
        const a=j*2.4,u=age/395,dx=Math.cos(a);
        const r=f.id==='pip-poolcurl'?28:9;
        const h=f.id==='pip-poolcurl'?41:f.id==='thawbud'?21:5;
        const offset=f.id==='pip-poolcurl'?Math.sign(dx)*r:dx*r;
        const px=front(offset+Math.min(1,age/123)*(dx*(f.reach+6-j%10)-offset));
        const py=floor-h*(1-u)-Math.abs(Math.sin(a))*u*(1-u)*70;
        rect(px,py,u<.6?3:2,3,j%3?f.id==='pip-poolcurl'?'#86bf35':tint:'#fff7b2');
      }
      break;
    case 'wave': {
      if(f.id==='rafttail') spray(front(-31),floor-2,age,tint);
      if(age<0||age>350) break;
      const origin=f.origin??13;
      if(f.id==='ice-beadjack'){
        const distance=(f.reach-origin)*Math.min(2.5,age/f.delay);
        for(let j=0;j<distance;j++){
          const px=front(origin+j), py=floor+3+Math.round(Math.sin(j*.42)*2);
          rect(px,py,2,3,'#263062');
          rect(px,py-1,2,1,'#ecffff');
          if(j%17===0) for(let d=0;d<9;d++) rect(px+d,py+d,1,1,'#263062');
        }
      }
      for(let j=0;j<20;j++){
        const u=(age-2*j)/f.delay;
        if(u<=0) continue;
        const px=front(origin+u*(f.reach-origin)), py=floor-3-j%7-Math.sin(j+age/28)*3;
        rect(px,py,6,6,f.site==='N12'?'#3986aa':f.site==='N04'?'#6888c7':'#964635');
        rect(px,py-2,6,2,tint);
      }
      break;
    }
    case 'leap': case 'breach':
      spray(front(-13),floor-1,age+170,tint);
      spray(front(7),floor-1,age-210,tint);
      if(f.effect==='breach'){
        spray(front(39),floor-8,age+65,tint,42);
        spray(front(26),floor-5,age+10,'#ffffff',56);
      }
      break;
    case 'rush':
      spray(front(-18),floor,age+148,tint);
      spray(front(27),floor-2,age,tint);
      break;
    case 'dive': spray(front(38),floor-2,age,tint,31); break;
    case 'lash': spray(front(f.origin),floor-f.height,age,tint,12); break;
    case 'slam': spray(front(f.origin??f.reach-4),floor-3,age,f.id==='pressbill'?'#ffbf43':tint,25); break;
  }
}
