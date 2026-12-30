// Three familiar monsters on the original contact boxes. The backgrounds
// suggest their habitats. None of the strips or effects change the game.
const fruit=image(data.fruit);
function routeHeight(action,age){
  if(action!=='attack'||f.id!=='leaf-tailed-dormouse') return 0;
  const u=progress(560,320,age);
  return -Math.round(32*u*(1-u));
}
function routeCover(){
  if(f.id==='leaf-tailed-dormouse'){
    // Ripe, scarred, then bitten. Keep the centre clear for the leap.
    for(const [frame,x] of [[0,115],[1,194],[2,236]]){
      const px=facing===1?x:640-x;
      ctx.drawImage(fruit,frame*16,0,16,16,px-8,floor-15,16,16);
    }
  }
  if(f.id==='dewclaw-tough'){
    rect(0,floor,640,45,'#48283a');
    for(const [y,h,c] of [[0,2,'#ffd57b'],[2,5,'#c46337'],[7,4,'#e69850'],
                          [11,3,'#ffb963'],[14,10,'#c26641'],[24,7,'#994039'],[31,8,'#743441']])
      rect(0,floor+y,640,h,c);
    for(let x=28;x<640;x+=116){
      rect(x,floor,16,45,'#522636');
      rect(x+2,floor,12,39,'#537773');
      rect(x+3,floor,4,36,'#84b297');
      rect(x+2,floor,12,3,'#ffe2a1');
      for(const h of [6,21,34]){
        rect(x+5,floor+h,7,6,'#392734');
        rect(x+5,floor+h,5,4,'#d28143');
        rect(x+5,floor+h,4,2,'#ffea9d');
      }
    }
  }
}
function routeSurface(x,action,age){
  if(f.id==='dewclaw-ordinary'&&action==='attack'&&age<700){
    const u=progress(180,500,age);
    for(const dx of [-1,1]) rect(x+dx*(10+u*12)-3,floor+1,6,1,'#b3ffff');
  }
}
function routeEffect(x,y,age){
  if(age<0||age>=340) return;
  if(f.id==='dewclaw-tough'){
    const centre=x+35*facing;
    spray(centre,floor,age,'#ffab47',24);
    for(const d of [-1,1]) rect(centre+d*(age*.15)-4,floor+1,8,2,'#ffefa5');
  }else if(f.id==='dewclaw-ordinary'){
    spray(x+17*facing,y-6,age,'#79edff',13);
  }else{
    spray(x-9*facing,floor,age,'#f3aa54',10);
  }
}
