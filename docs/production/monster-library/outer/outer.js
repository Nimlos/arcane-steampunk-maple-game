// The first pixel of a shot leaves its authored muzzle at frame eight.
// All positions below use the same local forward axis in either facing.
function coastalEffect(x,y,age,front,tint){
  const high = f.response==='Climb high';
  const fog = f.site==='N11';
  if(f.effect==='shot'){
    if(age<0) return true;
    const [start,height]=f.muzzle;
    const dx=start+(f.reach-start)*age/f.delay;
    const limit=!fight()?Infinity:dodgeAt===null?f.reach:f.response==='Take cover'?86:Infinity;
    const flight=(Math.min(dx,limit)-start)/(f.reach-start);
    const py=y-height+(f.drop??0)*flight*flight;
    if(dx>=limit){
      spray(front(limit),py,age-f.delay*(limit-start)/(f.reach-start),tint,17);
      return true;
    }
    const p=(u,v,w,h,c)=>rect(front(dx+u)-Math.floor(w/2),py+v,w,h,c);
    const ink='#242038';
    if(f.id==='lagoon-reedfin'){
      for(const [w,h,c] of [[16,10,'#125280'],[10,16,'#125280'],[14,8,'#7bfff5'],[8,14,'#7bfff5'],[7,9,'#199ebe']])
        p(0,-(h>>1),w,h,c);
      p(2,-4,3,2,'#fffada');
      p(-9,3,3,3,'#b3fcf4');
    }else if(f.id==='sleet-tetherkite'){
      p(0,-2,17,5,ink);
      p(0,-1,15,2,'#ffb65c');
      p(-5,-4,3,9,ink);
      p(-5,-3,2,7,'#dd7652');
      p(8,0,3,1,'#fffdee');
    }else{
      const [dark,light]=({
        'conefoot':['#753924','#ee9941'], 'pumice-sandroll':['#b43121','#ff7e29'],
        'ash-pearlcrane':['#363556','#9badd4'],'fog-duskfan':['#34429a','#82c4ff']
      })[f.id];
      p(0,-3,13,7,ink);
      p(0,-5,9,11,ink);
      p(0,-4,7,9,dark);
      p(0,-3,11,6,dark);
      p(1,-4,5,3,light);
      p(2,-4,2,1,'#fffbbd');
      if(f.id==='fog-duskfan'||f.id==='conefoot'){
        for(let i=0;i<5;i++){
          const a=age*.045+i*1.257;
          p(6*Math.cos(a),6*Math.sin(a)-1,3,3,ink);
          p(5*Math.cos(a),5*Math.sin(a),2,1,light);
        }
      }
    }
    p(-12,-1,5,1,'#fffccb');
    return true;
  }
  if(f.id==='reed-clackleshell'){
    for(const dy of [-5,5]) stream(x,y,age,f.muzzle[0],f.muzzle[1]+dy);
    return true;
  }
  if(f.effect==='jet'&&f.site==='N14'){
    if(age<0) return true;
    const [start,height]=f.muzzle;
    const end=f.response==='Take cover'&&fight()?86:f.reach+38;
    for(let d=start;d<end;d+=3){
      const dt=age-f.delay*(d-start)/(f.reach-start);
      if(dt<0||dt>190) continue;
      const rise=Math.floor(dt/24), py=y-height-rise+Math.sin(d*.24-age*.04)*2;
      rect(front(d)-3,py-3,6,8,'#773c54');
      rect(front(d)-3,py-2,6,5,'#ffad52');
      rect(front(d)-3,py-2,6,2,'#fffcd7');
      if((d-start)%12===0) rect(front(d)-2,py-6,5,4,'#fff3d4');
    }
    return true;
  }
  if(f.effect==='wave'){
    if(age<0||age>400) return true;
    const stop=fight()&&dodgeAt===null?f.reach:f.reach+65;
    if(f.id==='canopy-archmender'){
      const h=floor-f.height;
      const pulse=f.origin+(f.reach-f.origin)*age/f.delay;
      for(let d=f.origin;d<stop;d+=2){
        const offset=Math.abs(pulse-d);
        const rise=offset<14?Math.round((14-offset)*.6):0;
        const px=front(d);
        rect(px,h-1,2,4,'#352844');
        rect(px,h,2,1,'#da8344');
        if(rise>0){
          rect(px,h-rise,3,rise*2+1,'#ac4cff');
          rect(px,h-Math.ceil(rise/2),3,rise+1,'#ffeaff');
        }
      }
      return true;
    }
    for(let d=f.origin;d<=stop;d+=3){
      const dt=age-f.delay*(d-f.origin)/(f.reach-f.origin);
      if(dt<0||dt>142) continue;
      const depth=Math.sin(Math.PI*dt/142);
      const h=2+Math.round(depth*((high?20:11)+6*Math.cos(d*.55)));
      const px=front(d)-2;
      if(f.id==='gustmill'){
        // Track the rotor stream from the tilted hub down to the snow.
        const h0=Math.round(f.height*Math.max(0,1-(d-f.origin)/30));
        for(let lane=0;lane<3;lane++){
          const py=floor-h0-4-lane*6+Math.round(Math.sin(.22*d-age*.04+lane)*3);
          rect(px,py,6,2,lane===1?'#e4fffd':'#88dff4');
          if((d-f.origin)%12===0) rect(px,py-2,2,2,'#ffffff');
        }
        continue;
      }
      rect(px,floor-h,4,h,f.site==='N14'?'#d86f46':fog?'#266475':'#5170a6');
      rect(px,floor-h,4,Math.min(h,6),tint);
      rect(px,floor-h,4,2,'#fffcea');
      if((d-f.origin)%9===0) rect(px,floor-h-3-Math.round(6*depth),2,4,'#e1fcff');
    }
    return true;
  }
  if(f.effect==='burst'){
    if(age<0||age>365) return true;
    const h=f.id==='dripglide'?f.lift+12:30;
    for(let j=0;j<28;j++){
      const u=age/365,dx=Math.cos(j*2.4);
      const px=front(dx*(15+Math.min(1,age/119)*(f.reach-12-j%8)));
      const py=floor-h*(1-u)-Math.abs(Math.sin(j*2.4))*u*(1-u)*73;
      rect(px,py,4,5,fog?'#17678a':f.site==='N14'?'#c13427':'#4666a7');
      rect(px,py,3,3,j%3?tint:'#fff7b2');
    }
    return true;
  }
  return false;
}
