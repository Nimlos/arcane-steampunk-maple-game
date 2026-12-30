// The release clock and facing come from the shared encounter player.
// Draw moving hazards in local coordinates so mirrors and scrubbing agree.
function coastalEffect(x,y,age,front,tint){
  if(age<0) return f.effect!=='breach';
  if(f.effect==='burst'){
    // A pressure front travels across the shelf. The second ring is its echo.
    for(const lag of [0,53]){
      const u=(age-lag)/270;
      if(u<0||u>=1) continue;
      const radius=14+(f.reach-14)*Math.min(1,(age-lag)/f.delay);
      const h=12+9*u;
      for(let j=0;j<110;j++){
        if((j+lag)%7<Math.floor(u*7)) continue;
        const a=j*2*Math.PI/110;
        const dx=radius*Math.cos(a);
        const top=floor-h+Math.sin(a)*h;
        rect(front(dx)-1,top,3,2,lag?'#6545a4':'#16649a');
        rect(front(dx)-1,top-1,2,1,lag?'#f8acff':tint);
        if(!lag&&j%10===0) rect(front(dx),top-8*u,2,2,'#fffada');
      }
    }
    return true;
  }
  if(f.effect!=='wave'&&f.effect!=='shot') return false;
  const kelp=f.effect==='wave';
  const [start,height]=kelp?[f.origin,f.height]:f.muzzle;
  const advance=(f.reach-start)*age/f.delay;
  const stop=!fight()?Infinity:dodgeAt===null?f.reach:kelp?Infinity:86;
  if(start+advance>=stop){
    const hit=age-f.delay*(stop-start)/(f.reach-start);
    spray(front(stop),y-height,hit,kelp?'#99e13c':'#fff1c9',19);
    return true;
  }
  const cx=front(start+advance), cy=y-height;
  const dot=(u,v,w,h,c)=>rect(cx+u-Math.floor(w/2),cy+v,w,h,c);
  if(kelp){
    // Visible winding and a trailing leaf make the direction of roll legible.
    const phase=facing*advance/10;
    for(const [w,h,c] of [[21,11,'#172741'],[15,17,'#172741'],[9,21,'#172741'],
                         [19,9,'#16745c'],[13,15,'#16745c'],[7,19,'#16745c']])
      dot(0,-(h>>1),w,h,c);
    for(let i=0;i<38;i++){
      const a=i*.34+phase, r=1+i*.21;
      dot(r*Math.cos(a),r*Math.sin(a),3,2,i%8<3?'#ffe26c':'#94cf31');
    }
    for(let i=0;i<10;i++)
      dot(-facing*(8+i),2+3*Math.sin(i*.48+age/48),2,3,i<7?'#235449':'#85d540');
    dot(0,9,10,1,'#213853');
  }else{
    dot(-10*facing,-1,10,2,'#ffe9b7');
    dot(-18*facing,-2,3,1,tint);
    for(const [w,h,c] of [[13,7,'#4e2957'],[9,11,'#4e2957'],[5,13,'#4e2957'],
                         [11,5,'#c38ac8'],[7,9,'#c38ac8'],[5,11,'#c38ac8']])
      dot(0,-(h>>1),w,h,c);
    dot(0,-3,9,5,'#ffe0bf');
    dot(-1,-4,4,3,'#fffbea');
    dot(2,2,3,2,'#7aeacf');
  }
  return true;
}
