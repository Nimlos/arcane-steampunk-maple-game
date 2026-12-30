// Coordinates in the study are relative to the monster at its release mark.
// Motion follows the pose clock, including when a single clip is scrubbed.
function routeHeight(action,age){
  const k=Math.min(11,Math.floor(age/100));
  if(f.id==='duskfan'){
    if(action==='attack') return 32-[32,33,36,39,40,37,24,10,10,16,24,31][k];
    if(action==='defeat') return 32-[32,34,32,25,14,0,0,0][Math.min(7,k)];
  }
  if(f.id==='tetherkite'&&action==='defeat') return [0,3,9,17,25,25,25,25][Math.min(7,k)];
  if(f.id==='crag-podskip'&&action==='attack'){
    const u=progress(530,380,age);
    return -Math.round(4*u*(1-u)*14);
  }
  return 0;
}

function routeCover(){
  const local=(u,y,w,h,tint)=>rect(facing>0?300+u:340-u-w,y,w,h,tint);
  if(f.site==='N09'){
    // The beads remain behind the glider so its wings briefly interrupt the stream.
    for(let i=0;i<16;i++){
      const right=f.id==='duskfan'?20:139;
      const u=(i%2?right:-94)+Math.sin(i*37+t/460)*7;
      const y=260-(Math.floor(t/24)+i*33)%183;
      local(u-2,y,5,6,'#38174d');
      local(u-1,y-2,3,9,'#461579');
      local(u-1,y-1,2,2,'#efe0ff');
    }
  }
  if(!fight()) return;
  if(f.id==='duskfan'){
    local(143,140,21,126,'#392445');
    local(145,140,5,122,'#70416a');
    local(80,186,74,11,'#472443');
    local(80,187,74,4,'#894567');
    for(let i=0;i<17;i++){
      local(75+i*5,180-i%4,9,10+i%6,'#226066');
      local(75+i*5,179-i%4,8,4,'#6da06d');
    }
    return;
  }
  const shelf=f.response==='Climb high';
  if(!shelf&&f.response!=='Take cover') return;
  const ice=f.id==='rime-mudspring', w=shelf?76:19;
  const top=shelf?217:206, left=shelf?88:86;
  for(let i=0;top+i*12<floor;i++){
    const u=left+i%2*2, y=top+i*12;
    local(u,y,w,12,ice?'#33436c':'#482642');
    local(u+1,y+1,w-3,10,ice?'#6199c4':'#965551');
    local(u+1,y+1,w-6,3,ice?'#c3f4fd':'#db8050');
    local(u+2,y+2,3,7,ice?'#92daf8':'#c47053');
  }
  local(left-2,top,w+4,4,ice?'#ecffff':'#ffd072');
  if(ice) for(let j=0;j<4;j++) local(left+j*5,top+3,3,5+j*7%11,'#e1ffff');
}

function routeSurface(x,action,age){
  if(action!=='attack') return;
  if(f.id==='duskfan'){
    const width=Math.round(36+62*progress(0,440,age)-92*progress(510,290,age));
    if(age<800) shadow(x+facing*12,width);
  }
  if(f.id==='rime-mudspring'&&age<700){
    for(let i=0;i<8;i++){
      const u=1-(age+i*31)%210/210;
      rect(x+facing*(12+u*24),floor-12-u*(8+i%4*4),2,2,'#ffffff');
    }
  }
}

function launch(x,age,offset,height,tint){
  if(age<0) return;
  const dx=offset+(f.reach-offset)*age/f.delay;
  const stopped=fight()&&dodgeAt===null, blocked=fight()&&f.response==='Take cover';
  const limit=stopped?f.reach:blocked?86:Infinity;
  const px=x+facing*Math.min(dx,limit);
  const u=(Math.min(dx,limit)-offset)/(f.reach-offset);
  const py=floor-height+(f.id==='scree-sodwheel'?Math.min(49,26*u*u):0);
  if(dx>=limit){
    spray(px,py,age-f.delay*(limit-offset)/(f.reach-offset),tint,17);
    return;
  }
  if(f.id==='scree-sodwheel'){
    for(let i=0;i<5;i++){
      const u=px-facing*(4*i);
      const v=py+(i%2?1:-1)*i;
      rect(u-2,v-2,6,5,'#402640');
      rect(u-1,v-1,4,3,tint);
    }
    return;
  }
  rect(px-6,py-3,12,7,'#332046');
  rect(px-4,py-5,8,11,'#332046');
  rect(px-4,py-3,9,7,tint);
  rect(px-3,py-4,5,2,'#ffffff');
  rect(px-facing*9,py,4,2,tint);
}

function routeEffect(x,y,age){
  const front=dx=>x+dx*facing;
  switch(f.id){
    case 'beadjack': launch(x,age,43,25,'#8e39de'); break;
    case 'rime-mudspring': launch(x,age,36,14,'#c8faff'); break;
    case 'scree-sodwheel': launch(x,age,44,59,'#f99349'); break;
    case 'puffmantle':
      if(age<0||age>390) break;
      for(let i=0;i<60;i++){
        const a=i*2.4, r=13+clamp(age/92)*(36-i%17);
        const px=x+Math.cos(a)*r, py=y-7-Math.abs(Math.sin(a))*age/13;
        rect(px,py,age>245?1:3,2,i%3?'#fff5b4':'#e86a65');
      }
      break;
    case 'duskfan':
      spray(front(39),floor-6,age,'#fff5af',24);
      break;
    case 'silk-vanehoof':
      spray(front(47),floor-39,age,'#e7d6ff',16);
      break;
    case 'terrace-pennantback':
      if(age<0||age>230) break;
      for(let i=0;i<16;i++){
        const u=(age-i*3)/230;
        if(u>0){
          const px=front(18+u*100);
          rect(px,floor-3-Math.sin(i*17+u*5)*5,6,4,i%2?'#7b4836':'#b89148');
          rect(px,floor-5-Math.sin(i*17+u*5)*5,6,2,'#d9ed79');
        }
      }
      break;
    case 'crag-podskip':
      spray(front(-14),floor-2,age+170,'#f8e98f');
      spray(front(6),floor-1,age-194,'#db8733');
      break;
    case 'belltusk':
      spray(front(45),floor-2,age+54,'#8ec037',31);
      spray(front(39),floor-19,age,'#8a4c34',22);
      break;
    case 'tetherkite': {
      if(age<0||age>=400) break;
      const reel=progress(235,165,age);
      const d=9+96*progress(0,200,age)-93*reel;
      const start=y-21, end=floor-7-23*reel;
      const steps=Math.ceil(Math.max(d,end-start));
      for(let j=0;j<=steps;j++){
        const u=j/steps, h=start+(end-start)*u;
        rect(front(d*u),h,2,3,'#462a42');
        rect(front(d*u),h,1,1,'#ffb644');
      }
      rect(front(d)-5,end-5,11,11,'#342442');
      rect(front(d)-4,end-4,9,8,'#da7335');
      rect(front(d)-2,end-3,5,2,'#fff69c');
      break;
    }
  }
}
