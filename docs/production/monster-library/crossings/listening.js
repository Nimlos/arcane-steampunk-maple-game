// The animation owns the clock. Play on a transition, never on a held pose.
let audio, replay, bank, loading, enabled=false, solo=false, request=0;
const counters={}, voices=new Map();
const levels={wing:.52, stone:.91, hook:.59, creak:.87, leaves:.94, hurt:.8, defeat:.82, contact:.56, run:.42};
async function unlock(){
  audio??=new AudioContext();
  await audio.resume();
  loading??=Promise.all(Object.entries({...bundle.audio,...data.audio}).map(async ([name,files])=>{
    const clips=await Promise.all(files.map(s=>audio.decodeAudioData(Uint8Array.from(atob(s),x=>x.charCodeAt(0)).buffer)));
    return [name,clips];
  }));
  bank??=Object.fromEntries(await loading);
}
function stopVoice(slot){
  const v=voices.get(slot);
  if(!v)return;
  const t=audio.currentTime;
  v.gain.gain.cancelScheduledValues(t);
  v.gain.gain.setTargetAtTime(0,t,.003);
  v.source.stop(t+.02);
  voices.delete(slot);
}
function hush(){
  for(const slot of voices.keys())stopVoice(slot);
}
function play(name,slot=name,level=levels[name],offset=0){
  stopVoice(slot);
  const clips=bank[name], n=counters[name]??0;
  counters[name]=n+1;
  const take=name==='hook'?[0,1,2,1][n%4]:n%clips.length;
  const source=audio.createBufferSource(), gain=audio.createGain();
  source.buffer=clips[take];
  source.loop=name==='falls';
  gain.gain.value=level;
  source.connect(gain).connect(audio.destination);
  source.onended=()=>{if(voices.get(slot)?.source===source)voices.delete(slot)};
  voices.set(slot,{source,gain});
  source.start(audio.currentTime+offset);
  return take+1;
}
function water(){
  const wanted=enabled&&!paused&&!solo&&$('water').checked;
  if(!wanted)stopVoice('falls');
  else if(!voices.has('falls'))play('falls','falls',.32);
}
function ambientDuck(){
  const volume=voices.get('falls')?.gain.gain;
  if(!volume)return;
  const now=audio.currentTime;
  volume.cancelScheduledValues(now);
  volume.setTargetAtTime(.14,now,.02);
  volume.setTargetAtTime(.32,now+.45,.1);
}
function crossingAudio(oldTime,time,dt){
  if(!enabled||paused||solo)return;
  const before=patrol(oldTime), now=patrol(time);
  const phase=time%half;
  if(bird){
    const prev=oldTime%half;
    if(prev<40&&phase>=40){
      play('stone');ambientDuck();
    }
    const beat=t=>t<traverse?Math.floor(t/gait):2+Math.floor((t-traverse)/idle);
    if(phase<traverse+rest && beat(prev)!==beat(phase) && !voices.has('contact')){
      play('wing','wing',phase<traverse ? .52 : .29);
    }
  }else if(before.bow===0&&now.bow>0){
    play('creak','branch');ambientDuck();
  }else if(before.bottom>floor-48&&now.bottom<=floor-48){
    play('leaves','branch');ambientDuck();
  }
  if(!bird && phase<traverse && phase>=gait/2 && Math.floor(phase/(gait/2))!==Math.floor((oldTime%half)/(gait/2))
      && !voices.has('branch')&&!voices.has('contact'))play('hook');
  if((state==='run'||state==='back')&&Math.floor(elapsed/300)!==Math.floor((elapsed-dt)/300))play('run');
  // Stress the warning with a second hunter off screen, without simulating a fight.
  if($('busy').checked&&Math.floor(oldTime/1220)!==Math.floor(time/1220)){
    play('swing','distantSwing',.13);
    play('hurt','distantHit',.24,.105);
  }
}
function jacket(){
  if(!enabled||paused||solo)return;
  for(const slot of ['hook','wing','run','distantHit','distantSwing'])stopVoice(slot);
  play('contact');
  ambientDuck();
}
function soundLabel(){
  $('sound').textContent=enabled?'Mute':'Play with sound';
  $('sound').setAttribute('aria-pressed',String(enabled));
}
async function listen(name){
  const token=++request;
  try{
    await unlock();
    if(token!==request||document.hidden)return;
    hush();
    if(!name){
      enabled=true;solo=false;soundLabel();
      // Start before the first warning.
      reset(0);pause(false);
      return;
    }
    pause(true);
    solo=true;
    const cue=name==='pursuit'?(bird?'wing':'hook'):name;
    const distance=name==='contact'?(bird?17:23):name==='dive'?43:name==='strike'?45:99;
    const attack=name==='dive'||name==='strike',impact=bird?700:750;
    const response=attack?$('response').value:null;
    replay={name,start:audio.currentTime,ms:0,hero:centre+side*distance,response,impact};
    const take=play(cue,'solo',name==='contact' ? .56 : 1);
    if(response==='hit')play('contact','reaction',.56,impact/1000);
    if(response==='interrupt'){
      const v=voices.get('solo'), at=replay.start+.39;
      v.gain.gain.setTargetAtTime(0,at,.003);
      v.source.stop(at+.02);
      play('hurt','reaction',.8,.39);
    }
    if(!bird&&name==='pursuit')play('hook','secondPlant',1,.4);
    draw();
    $('message').textContent=$('samples').querySelector('[data-cue="'+name+'"]').textContent+
      ' · Take '+take+' of '+bank[cue].length+' · Resume to return to the crossing.';
  }catch(e){
    loading=null;enabled=false;soundLabel();hush();
    $('message').textContent='Audio unavailable. Try again or continue silently.';
  }
}
$('sound').onclick=()=>{
  if(!enabled){listen();return}
  request++;enabled=false;hush();soundLabel();
};
$('response').onchange=()=>listen(bird?'dive':'strike');
$('water').onchange=water;
$('busy').onchange=()=>{
  if(!$('busy').checked){stopVoice('distantSwing');stopVoice('distantHit')}
};
for(const button of $('samples').querySelectorAll('button')){
  button.onclick=()=>listen(button.dataset.cue);
}
