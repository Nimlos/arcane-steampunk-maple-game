// All offsets use the right-facing local frame. Both directions share the same clock.
function shoreHeight(action,age){
  const pose=Math.min(11,Math.floor(age/100));
  if(action==='defeat'&&f.lift){
    const fall=f.id==='keelwing'?[0,0,4,11,20,27,28,28]:[0,3,11,21,26,28,28,28];
    return fall[Math.min(7,pose)];
  }
  if(action!=='attack') return 0;
  if(f.id==='keelwing') return [0,-3,-5,-3,-6,-10,-4,11,7,2,0,0][pose];
  if(f.id==='frost-keelwing') return [0,-1,-4,-6,-6,4,15,20,20,13,5,0][pose];
  if(f.id==='mudspring'||f.id==='glintfin'){
    const u=progress(550,350,age);
    return -Math.round(4*u*(1-u)*(f.id==='mudspring'?15:11));
  }
  return 0;
}

function shoreCover(){
  const local=(u,y,w,h,tint)=>rect(facing>0?300+u:340-u-w,y,w,h,tint);
  if(f.id==='glintfin'){
    // A solid take-off step beside a strip of water.
    local(-340,floor,343,94,'#296693');
    for(let i=0;i<78;i++)
      local(-315+(i*29+Math.floor(t/65))%280,floor+1+i*31%93,9+i%22,1,i%3?'#619bbe':'#9ae6ff');
    local(-341,floor,344,2,'#d7fafd');
    local(3,floor,7,88,'#403862');
    local(3,floor,10,9,'#e2ffff');
  }
  if(!fight()) return;
  if(f.response==='Climb high'){
    const icy=f.id==='frost-keelwing';
    const rock=icy?'#545787':'#834633', highlight=icy?'#d9fbff':'#ebbf60';
    for(let i=0;i<5;i++){
      local(89+i%2*4,217+i*11,75,12,'#302947');
      local(92+i%2*4,217+i*11,68,10,rock);
      local(95+i%2*4,217+i*11,15,2,icy?'#899dcc':'#c57042');
    }
    local(86,217,79,6,highlight);
    for(let i=0;i<7;i++) local(89+i*10,223,3,i*7%11+2,highlight);
  }
  if(f.response!=='Take cover') return;
  const roof=f.id==='keelwing';
  for(const u of roof?[86,146]:[88]){
    const h=roof?76:59;
    local(u,266-h,10,h,'#503741');
    local(u+1,266-h,6,h,'#ac6544');
    local(u+2,266-h,2,h,'#efaa5a');
    for(const y of [216,221,251]) local(u-1,y,12,3,'#57404a');
    local(u-2,263-h,14,4,'#ffcb73');
  }
  if(roof){
    local(79,187,86,9,'#3b2b40');
    local(78,187,88,3,'#ffd77c');
    for(let i=0;i<13;i++){
      local(82+i*6,186,4,8+i*7%10,'#426455');
      local(82+i*6,186,2,5,'#b4b552');
    }
  }
}

function shoreSurface(x,action,age){
  if(f.id==='glintfin'||f.id==='frost-keelwing'){
    if(f.id==='glintfin'){
      rect(x-36,floor,72,8,'#3385b5bb');
      rect(x-29,floor,58,2,'#ddfffc');
    }
    const warn=action==='attack'?clamp(age/700):0;
    for(let j=0;j<2;j++){
      const d=(j===0?-1:1);
      const px=x+d*(10+warn*24+Math.sin(t/64)*3);
      rect(px-11,floor+1,22,2,'#caf8fb');
      rect(px-6,floor+4,11,1,'#82cdde');
      if(warn>0&&age<700){
        for(let i=0;i<7;i++) rect(px+d*(i*3%13),floor-(age/14+i*6)%19,2,2,'#f3ffff');
      }
    }
  }
  if(action==='attack'&&f.id==='sodwheel'&&age>260&&age<930){
    for(let j=0;j<14;j++){
      const h=4+Math.sin(j*.8+age/34)*4;
      rect(x+facing*(22+j*2),floor-h,4,Math.round(h),'#663939');
    }
  }
}

function shoreEffect(x,y,age){
  const ahead=dx=>x+dx*facing;
  switch(f.id){
    case 'mudspring':
      spray(ahead(-20),floor,age+130,'#a4e6d6');
      spray(ahead(5),floor,age-200,'#ad684a');
      break;
    case 'sluicebell':
      if(age<0||age>350) break;
      for(let j=0;j<16;j++){
        const u=(age/190+j/16)%1;
        rect(ahead(39+50*(1-u)),floor-2-u*u*14-(j%4)*2,4+j%6,2,j%2?'#fffbd9':'#498d9c');
      }
      break;
    case 'tuftshot': {
      if(age<0) break;
      const hidden=fight()&&dodgeAt!==null;
      const limit=hidden?88:60, dx=40+age*.15;
      if(fight()&&dx>=limit){
        spray(ahead(limit),floor-36,age-(limit-40)/.15,'#ffd778',14);
        break;
      }
      const bx=ahead(dx), by=floor-36;
      rect(bx-5,by-2,10,5,'#54273c');
      rect(bx-2,by-5,5,10,'#54273c');
      rect(bx-3,by-3,7,7,'#ba603b');
      rect(bx-2,by-2,4,3,'#ffcf68');
      break;
    }
    case 'bank-dewclaw': spray(ahead(39),floor-4,age,'#9b6d59',20); break;
    case 'tidecomb': spray(ahead(44),floor-2,age,'#efbb68'); break;
    case 'keelwing': spray(ahead(42),floor-1,age,'#ffd579'); break;
    case 'vanehoof':
      spray(ahead(-26),floor,age+150,'#dfba65',36);
      spray(ahead(14),floor,age-80,'#f8d779');
      break;
    case 'sodwheel':
      spray(ahead(29),floor-4,age,'#934332',32);
      spray(ahead(21),floor-2,age-80,'#e29438');
      break;
    case 'glintfin':
      spray(ahead(-16),floor-1,age+155,'#e3ffff');
      spray(x,floor,age-200,'#7cdaff');
      break;
    case 'frost-keelwing':
      spray(ahead(27),floor-1,age,'#9df4ff',40);
      spray(ahead(-8),floor+1,age-80,'#c9eeff',34);
      break;
  }
}

// Traveller's existing aether overlay is authored around (55,22).
function shoreContact(x,age){
  const spark=data.player.impact;
  if(age<0||age>=length(spark)) return;
  const height=f.lift?36:Math.min(34,f.contact[1]);
  ctx.save();
  ctx.translate(x+facing*(f.approach-23),floor-height);
  ctx.scale(-facing,1);
  ctx.drawImage(hero,frame(spark,age)*64,0,64,64,-55,-22,64,64);
  ctx.restore();
}
