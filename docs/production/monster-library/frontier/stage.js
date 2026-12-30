'use strict';
const $=id=>document.getElementById(id);
const scene=$('screen').getContext('2d'), buffer=document.createElement('canvas');
buffer.width=640; buffer.height=360;
const ctx=buffer.getContext('2d'), floor=266;
scene.imageSmoothingEnabled=false;
const picture=base64=>'data:image/png;base64,'+base64;
function image(base64){
  const img=new Image();
  img.src=picture(base64);
  return img;
}
const routes=image(data.scenes), hero=image(data.hero);
const flash=data.flash?image(data.flash):hero;
const hasTerrain=data.series!=='frontier';
const sheets=data.batch.map(f=>image(f.sheet.image));
const relatives=data.batch.map(f=>f.relative&&image(f.relative.sheet.image));
const cards=data.batch.map((f,i)=>{
  const link=document.createElement('a');
  link.href='#'+f.id;
  link.innerHTML='<img alt=""><span class="index"></span><div class="caption"><strong></strong><span></span></div>';
  link.querySelector('img').src=picture(f.portrait);
  link.querySelector('.index').textContent=f.site+' · '+f.kind;
  link.querySelector('strong').textContent=f.id==='sunspot'?'Sunspot Moth':f.name;
  link.querySelector('.caption span').textContent=f.habitats[0];
  $('grid').append(link);
  return link;
});
const kinds=['Machine','Animal','Plant'].filter(kind=>data.batch.some(entry=>entry.kind===kind));
for(const kind of kinds.length>1?['All',...kinds]:[]){
  const button=document.createElement('button');
  const matches=f=>kind==='All'||f.kind===kind;
  const count=data.batch.filter(matches).length;
  button.textContent=(kind==='All'||count===1?kind:kind+'s')+' · '+count;
  button.setAttribute('aria-pressed',kind==='All');
  button.onclick=()=>{
    for(const node of $('filters').children) node.setAttribute('aria-pressed',node===button);
    cards.forEach((card,i)=>card.hidden=!matches(data.batch[i]));
  };
  $('filters').append(button);
}
let touring=false;
let n, f, mode='watch', facing=1, zoom=true, boxes=false, playing=false;
let t=0, started=0, duration=0, dodgeAt=null, take=0;
const fight=()=>mode==='watch'||mode==='trial';
function clip(action){
  if(action==='compare') action=f.relative.patrol?'patrol':'attack';
  return f.clips[action][facing===1?'right':'left'];
}
const clamp=x=>Math.max(0,Math.min(x,1));
const progress=(start,span,now=t)=>clamp((now-start)/span);
const length=c=>c.ms.reduce((a,b)=>a+b,0);
function frame(c,elapsed){
  for(let i=0;i<c.frames.length;i++){
    if(elapsed<c.ms[i]) return c.frames[i];
    elapsed-=c.ms[i];
  }
  return c.frames.at(-1);
}

let context, muted=false, generation=0;
const decoded=new Map(), sources=new Set();
function unlock(){
  if(!muted && window.AudioContext){
    context??=new AudioContext();
    context.resume();
  }
}
function stop(){
  generation++;
  for(const s of sources) s.stop();
  sources.clear();
}
function decode(key){
  if(!decoded.has(key)){
    const bytes=Uint8Array.from(atob(data.audio[key]),c=>c.charCodeAt(0));
    decoded.set(key, context.decodeAudioData(bytes.buffer));
  }
  return decoded.get(key);
}
function cue(key,when,level=1){
  if(muted||!context) return;
  const request=generation, at=context.currentTime+(when-t)/1000;
  decode(key).then(buffer=>{
    if(request!==generation) return;
    const offset=Math.max(0,context.currentTime-at);
    if(offset>=buffer.duration) return;
    const source=context.createBufferSource(), gain=context.createGain();
    gain.gain.value=level;
    source.buffer=buffer;
    source.connect(gain).connect(context.destination);
    source.onended=()=>sources.delete(source);
    sources.add(source);
    source.start(Math.max(context.currentTime,at),offset);
  });
}
function score(){
  stop();
  if(!playing) return;
  const s=f.sounds, attack=take%2?s.alternate:s.attack;
  if(fight()){
    cue(data.shared.swing,600,.62);
    cue(s.hurt,800);
    cue(s.pursuit,1050,.55);
    cue(s.pursuit,1250,.55);
    cue(attack,1450);
    cue(data.shared.swing,3150,.62);
    cue(s.defeat,3350);
  }else if(mode==='compare'){
    if(!f.relative.patrol) cue(attack,0);
  }else if(mode==='patrol'||mode==='pursuit'){
    cue(s[mode],0,.7);
    cue(s[mode],duration/2,.7);
  }else if(s[mode]) cue(mode==='attack'?attack:s[mode],0);
}

function rect(x,y,w,h,colour){
  ctx.fillStyle=colour;
  ctx.fillRect(Math.round(x),Math.round(y),w,h);
}
function shadow(x,w){
  rect(x-w/2,floor-1,w,3,'#1514307a');
  rect(x-w/3,floor-2,Math.round(w*.66),5,'#15143055');
}
function place(){
  ctx.drawImage(routes,f.scene*640,0,640,360,0,0,640,360);
  if(f.id==='archmender'){
    for(let i=0;i<5;i++){
      const left=175-i%2*20, y=floor-80+16*i;
      for(let j=0;j<7;j++){
        const x=left+j*46;
        rect(x,y,46,16,'#603640');
        rect(x+1,y,44,14,['#ce8050','#c36a49','#b45e4c'][(i+j)%3]);
        rect(x+1,y,44,2,'#eeaa61');
        rect(x+3,y+3,7,2,'#e99859');
      }
    }
  }
  if(f.id==='moorjaw'){
    rect(0,floor,640,94,'#295677');
    for(let j=0;j<135;j++){
      rect((j*111+Math.floor(t/110)*(j%3+1))%640,floor+j*29%90,
           4+(j%17),1+j%2,j%2?'#437994':'#70a6ac');
    }
    rect(0,floor,640,2,'#fff0c1');
    // Traveller stands on the boardwalk at the edge of the dredging channel.
    for(let i=0;i<15;i++){
      const left=facing>0?311+i*24:305-i*24;
      if(i%3===0) rect(left+6,floor,10,46,'#523c46');
      rect(left,floor,24,9,'#51313d');
      rect(left+1,floor,22,6,'#a86645');
      rect(left+1,floor,22,2,'#f4b65d');
    }
  }
}
function spray(x,y,age,colour,spread=26){
  if(age<0||age>=350) return;
  const u=age/350;
  for(let i=0;i<16;i++){
    const dx=Math.cos(i*2.4)*spread, dy=-9-i*19%26;
    rect(x+facing*dx*u,y+dy*u*2+45*u*u,u<.6?3:1,2,i%3?colour:'#fff9cf');
  }
}
function effect(x,y,age){
  if(hasTerrain) return routeEffect(x,y,age);
  if(age<0) return;
  const front=dx=>x+dx*facing;
  switch(f.id){
    case 'podskip':
    case 'archmender': {
      const metal=f.id==='archmender', start=metal?46:15, height=y-(metal?11:15);
      const px=front(start+age*.24);
      spray(front(start),height,age,metal?'#ff9b40':'#fdcc72',12);
      if(fight()&&dodgeAt===null&&t>=strikeTime()) break;
      rect(px-4,height-3,8,6,'#392239');
      rect(px-3,height-2,6,4,metal?'#e59552':'#c97534');
      rect(px-2,height-2,4,1,'#ffecb3');
      break;
    }
    case 'sunspot':
      for(let i=0;i<42;i++){
        const a=i*2.4, r=8+Math.min(1,age/160)*(45-i%13);
        rect(x+Math.cos(a)*r,y-8+Math.sin(a)*r*.77+age/34,
             age<225?3:1,2,i%2?'#fff5b4':'#ffc83a');
      }
      break;
    case 'wrackpaw': spray(front(38),y-17,age,'#92f3ff'); break;
    case 'poolcurl': spray(front(40),y-23,age,'#44ece5'); break;
    case 'siltstilt': spray(front(39),floor-3,age,'#87d9e7'); break;
    case 'moorjaw': spray(front(51),floor-12,age,'#98eeff'); break;
    case 'slingray':
      for(const side of [-1,1]){
        const edge=x+side*(12+Math.min(1,age/90)*30);
        if(age<175) rect(edge-5,floor-3,10,3,'#ffecad');
        spray(edge,floor-2,age,'#dca76c',12);
      }
      break;
    case 'kilnback': spray(x,floor-4,age,'#ff7b32',45);
      spray(front(-12),floor-25,age-70,'#f9d5bd'); break;
    default: spray(x,floor,age,'#d6a957');
  }
}
const ranges={podskip:54,siltstilt:40,sunspot:38,poolcurl:41,pennantback:58,
              wrackpaw:39,slingray:36,archmender:69,moorjaw:44,kilnback:44};
const strikeTime=()=>2150+(f.delay??{podskip:130,slingray:65,archmender:65}[f.id]??0);
function fightState(){
  for(const [start,action] of [[3350,'defeat'],[2650,'idle'],[1450,'attack'],
                               [1050,'pursuit'],[800,'hurt'],[0,'idle']]){
    if(t>=start) return [action,t-start];
  }
}
function traveller(){
  let action='idle', age=t, lift=0, turn=1;
  let gap=30+Math.round((f.contact[0]-30)*.4);
  const target=32+(f.reach??ranges[f.id]);
  if(f.id==='moorjaw') gap=47;
  gap=f.approach??gap;
  let dx=gap+(target-gap)*progress(860,590);
  if(t>2580) dx+=(gap+32-target)*progress(2580,555);
  if(t>=600&&t<1030){action='basicattack'; age=t-600}
  else if(t>=1030&&t<1450 || t>=2580&&t<3150) action='run';
  else if(t>=3150&&t<3650){action='basicattack'; age=t-3150}
  if(dodgeAt!==null && t>=dodgeAt && t<2900){
    const u=progress(dodgeAt,830);
    if(f.response==='Jump'){
      lift=4*u*(1-u)*73;
      if(f.id==='kilnback'){
        // Clear the tall shell as the roll finishes under the landing foot.
        dx+=34*progress(2100,260)*(1-progress(2600,280));
      }
      if(u<1){action=u<.45?'jump':'fall'; age=Math.abs(u-.45)*680}
    }else if(f.response==='Climb high'){
      const up=progress(dodgeAt,220), down=progress(2500,310);
      dx+=50*(up-down);
      lift=49*(up-down)+68*(up*(1-up)+down*(1-down));
      if(up<1||down>0) action=up<1?'jump':'fall';
    }else if(f.response==='Slip behind'){
      const arc=progress(dodgeAt,520);
      // Vault over the drum and turn back as the rake lands.
      dx-=(f.reach+66)*(arc-progress(2470,430));
      const back=progress(2470,430);
      lift=356*(arc*(1-arc)+back*(1-back));
      if(arc>.5&&back<.5) turn=-1;
      if(lift>0) action=arc<.5||(back>0&&back<.5)?'jump':'fall';
    }else{
      dx+=60*Math.min(progress(dodgeAt,195),1-progress(2490,400));
      if(t<dodgeAt+195||t>2490) action='run';
    }
  }else if(dodgeAt===null && t>=strikeTime()&&t<strikeTime()+430){
    action='hurt'; age=t-strikeTime();
    dx+=15*Math.sin(age*Math.PI/430);
  }
  const x=Math.round(320+facing*(dx-52)), y=floor-Math.round(lift);
  shadow(x,22);
  if(hasTerrain&&action==='basicattack'&&f.contact[1]<=22&&!f.lift){
    action=data.player.sweep?'sweep':'heavystrike';
    if(action==='heavystrike') age+=140;
  }
  const c=data.player[action], i=frame(c,action==='run'||action==='idle'?age%length(c):age);
  ctx.save();
  ctx.translate(x,y);
  ctx.scale(-facing*turn,1);
  ctx.drawImage(hero,i*64,0,64,64,-32,-56,64,64);
  ctx.restore();
  if(dodgeAt===null) spray(x,y-20,t-strikeTime(),'#ff7850',16);
}
// Traveller's existing aether overlay is authored around (55,22).
function routeContact(x,age){
  const spark=data.player.impact;
  if(age<0||age>=length(spark)) return;
  const height=f.lift?36:Math.min(34,f.contact[1]);
  ctx.save();
  ctx.translate(x+facing*(f.approach-23),floor-height);
  ctx.scale(-facing,1);
  ctx.drawImage(flash,frame(spark,age)*64,0,64,64,-55,-22,64,64);
  ctx.restore();
}

// Use each original strip’s own clock. Patrol studies loop beside the revised gait.
function comparison(){
  place();
  if(f.relative.patrol&&f.id==='dewclaw-tough') routeCover();
  const face=facing===1?'right':'left';
  const original=f.relative.patrol||f.relative.attack;
  for(const [x,actor,img,pose] of [[238,f.relative,relatives[n],original[face]],
                                     [402,f,sheets[n],clip('compare')]]){
    const {w,h}=actor.sheet;
    shadow(x,f.relative.patrol?f.contact[0]+6:40);
    const age=f.relative.patrol?t%length(pose):t;
    ctx.drawImage(img,frame(pose,age)*w,0,w,h,x-actor.anchor[0],floor-actor.anchor[1]-f.lift,w,h);
  }
}
function draw(){
  const [action,age]=fight()?fightState():[mode,t];
  if(action==='compare') comparison();
  else encounter(action,age);
  if(zoom) scene.drawImage(buffer,160,119,320,180,0,0,640,360);
  else scene.drawImage(buffer,0,0);
  let caption=$('clip').selectedOptions[0].textContent;
  if(fight()) caption=action==='defeat'?'Defeat':t<800?'Approach':t<1050?'Hurt':t<1450?'Pursuit':'Counter';
  if(action==='attack'||(action==='compare'&&!f.relative.patrol)){
    caption=age<500?'Warning':age<700?'Commit':age<855?'Strike':'Recovery';
    if(fight()&&t>=strikeTime()) caption=dodgeAt===null?'Hit':'Dodged';
    else if(mode==='trial'&&dodgeAt!==null) caption='Evading';
    else if(mode==='trial') caption=f.response+' now';
  }
  $('phase').textContent=caption;
  $('dodge').disabled=!canDodge();
  $('timeline').value=t;
  $('time').textContent=(t/1000).toFixed(2)+' s';
}

function encounter(action,age){
  const stride=action==='patrol'?100:50;
  let shift=fight()?(t<1050?0:32):16;
  if(action==='pursuit'||action==='patrol') shift=4*Math.min(7,Math.floor(age/stride));
  if(action==='attack'){
    const travel=f.travel??{pennantback:15,kilnback:36}[f.id]??0;
    shift+=travel*(progress(500,200,age)-progress(850,350,age));
  }
  const x=320+facing*(Math.round(shift)-(fight()?52:36));
  const drop=action==='defeat'&&f.id==='sunspot'?progress(100,400,age):0;
  const y=floor-Math.round(f.lift*(1-drop))+(hasTerrain?routeHeight(action,age):0);
  place();
  if(hasTerrain) routeCover();
  shadow(x,f.contact[0]+6);
  const {w,h}=f.sheet, i=frame(clip(action),age);
  ctx.drawImage(sheets[n],i*w,0,w,h,x-f.anchor[0],y-f.anchor[1],w,h);
  if(f.id==='moorjaw'){
    rect(x-52,floor+1,108,11,'#295677aa');
    for(let j=0;j<13;j++) rect(x-49+8*j,floor+Math.sin(j*3+t/180)*2,9,2,'#abf7ea');
  }
  if(hasTerrain) routeSurface(x,action,age);
  if(fight()) traveller();
  if(action==='attack') effect(x,y,age-700);
  if(fight()&&hasTerrain){
    for(const hit of [800,3350]) routeContact(x,t-hit);
  }else if(fight()){
    for(const hit of [800,3350]) spray(x+facing*12,y-12,t-hit,'#ffbe4d',15);
  }
  if(boxes&&action!=='defeat'){
    const [width,height]=f.contact;
    ctx.strokeStyle='#ff4879';
    ctx.strokeRect(Math.floor(x-width/2)+.5,y-height+.5,width,height);
  }
}

function canDodge(){
  return mode==='trial' && playing && dodgeAt===null && t>=1450 && t<2150;
}
function dodge(){
  if(!canDodge()) return;
  // The button queues an evasive pose through the release.
  const latest={kilnback:1900,'Slip behind':1790,'Climb high':1910,'Take cover':1940};
  dodgeAt=Math.min(latest[f.id]??latest[f.response]??2030,Math.max(t,1740));
  draw();
}
function pause(value){
  playing=!value;
  $('pause').textContent=playing?'Pause':'Play';
  started=performance.now()-t;
  score();
  draw();
}
function start(choice,continueTour=false){
  touring=continueTour;
  $('watch').textContent=touring?'Stop tour':'Watch fight';
  mode=choice;
  $('clip').value=mode;
  $('watch').setAttribute('aria-pressed',mode==='watch');
  $('trial').setAttribute('aria-pressed',mode==='trial');
  $('dodge').hidden=mode!=='trial';
  $('boxes').disabled=mode==='compare';
  $('dodge').textContent=f.response+' · Space';
  $('help').textContent=touring?'Playing all {{count}}. Pause here or choose a clip to inspect this study.':
    mode==='compare'&&f.relative.patrol?'Left · Playtest　　　　 Right · New study. Both patrol in place at their own speed.':
    mode==='compare'?`Left · ${f.relative.name}　　 Right · ${f.name} with sound. Both stay in place.`:
    mode==='trial'?'Press during the warning. You have 0.7 seconds.':
    mode==='watch'&&f.relative?.patrol?'Choose Before & after to see the two patrols side by side.':
    mode==='watch'&&f.relative?`Choose Compare tells to see ${f.relative.name} beside this form.`:
    mode==='watch'?'The Traveller dodges automatically. Choose Try dodge to take over.':
    'Scrub to inspect each pose. Replay alternates the two attack sounds.';
  duration=fight()?4450:length(clip(mode));
  if(mode==='compare'&&f.relative.patrol) duration*=4;
  $('timeline').max=duration;
  t=0;
  dodgeAt=mode==='watch'?1760:null;
  pause(false);
}
function tick(now){
  if(playing){
    const before=t;
    t=Math.min(duration,Math.max(0,now-started));
    if(mode==='trial' && dodgeAt===null && before<strikeTime() && t>=strikeTime()){
      cue(data.shared.contact,t,.75);
      $('help').textContent='Hit. Replay and '+f.response.toLowerCase()+' as the warning starts.';
    }
    if(mode==='trial'&&dodgeAt!==null&&t>=strikeTime()) $('help').textContent='Dodged! The recovery leaves time to strike.';
    if(t===duration){
      if(touring&&n+1<cards.length) showStudy(n+1,true);
      else{
        pause(true);
        if(touring){
          touring=false;
          $('watch').textContent='Watch fight';
          $('help').textContent='Tour complete. Return to All {{count}} to replay the set.';
        }
      }
    }
    else draw();
  }
  requestAnimationFrame(tick);
}
function replay(){take++; start(mode)}
function step(by){location.hash=data.batch[(n+by+cards.length)%cards.length].id}
function openStudy(){
  const tour=location.hash==='#tour';
  showStudy(tour?0:data.batch.findIndex(entry=>'#'+entry.id===location.hash),tour);
}
function showStudy(index,tour){
  playing=false;
  stop();
  n=index;
  $('detail').hidden=n<0;
  $('all').hidden=n>=0;
  scrollTo(0,0);
  if(n<0) return;
  f=data.batch[n]; take=0;
  $('clip').querySelector('[value=compare]').hidden=!f.relative;
  $('counter').textContent=(n+1)+' / '+cards.length;
  $('prev').href=cards[(n+cards.length-1)%cards.length].hash;
  $('next').href=cards[(n+1)%cards.length].hash;
  $('painting').src=cards[n].querySelector('img').src;
  $('region').textContent=f.site+'　 /　 '+f.habitats.join(' · ');
  $('kind').textContent=f.rank+' · '+f.kind+'　 /　 '+f.response;
  for(const key of ['name','ecology','tell','tip','action']) $(key).textContent=f[key];
  start('watch',tour);
}
$('portrait').onclick=()=>{
  if(playing) pause(true);
  $('large').src=$('painting').src;
  $('light').showModal();
};
$('light').onclick=()=>$('light').close();
$('trial').onclick=()=>start('trial');
$('watch').onclick=()=>{if(touring) location.hash=''; else start('watch')};
$('dodge').onclick=dodge;
$('replay').onclick=replay;
$('pause').onclick=()=>t===duration?replay():pause(playing);
$('clip').onchange=event=>start(event.target.value);
$('timeline').oninput=event=>{
  t=+event.target.value;
  if(mode==='trial'&&t<dodgeAt) dodgeAt=null;
  pause(true);
};
$('flip').onclick=()=>{
  facing*=-1;
  $('flip').textContent=facing===1?'Face left':'Face right';
  draw();
};
$('zoom').onclick=()=>{
  zoom=!zoom;
  $('zoom').textContent=zoom?'Wide':'Zoom 2×';
  draw();
};
$('boxes').onclick=()=>{
  boxes=!boxes;
  $('boxes').setAttribute('aria-pressed',boxes);
  draw();
};
$('mute').onclick=()=>{
  muted=!muted;
  $('mute').textContent=muted?'Sound off':'Sound on';
  unlock();
  score();
};
document.addEventListener('click',unlock,true);
document.addEventListener('keydown',e=>{
  if(n<0||$('light').open||e.altKey||e.ctrlKey||e.metaKey) return;
  unlock();
  if(e.code==='Escape') location.hash='';
  if(e.target.matches('select,input')) return;
  if(e.code==='ArrowRight') step(1);
  if(e.code==='ArrowLeft') step(-1);
  if(e.code==='Space'&&mode==='trial'){
    e.preventDefault();
    if(!e.repeat) t===duration?replay():dodge();
  }
});
document.addEventListener('visibilitychange',()=>{
  if(document.hidden&&playing) pause(true);
});
window.addEventListener('hashchange',openStudy);
openStudy();
requestAnimationFrame(tick);
