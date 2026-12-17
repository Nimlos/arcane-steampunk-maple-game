// Adapt the concept controls to native source art. All coordinates are 640×360.
const A = parent.art
c.imageSmoothingEnabled=false
function cell(name,i,x,y,w,size=w){
 c.drawImage(A[name],i*w,0,w,w,Math.round(x-size/2),Math.round(y-size/2),size,size)
}
function underlay(){
 c.fillStyle='#100e24';c.fillRect(0,0,640,360)
}
function trim(s,t,w,h,x,y){c.drawImage(A.trim,s,t,w,h,x,y,w,h)}
function tile(s,t,w,h,x,y,W,H){
 for(let dy=0;dy<H;dy+=h)for(let dx=0;dx<W;dx+=w)trim(s,t,Math.min(w,W-dx),Math.min(h,H-dy),x+dx,y+dy)
}
function framePanel(x,w){
 const y=34,h=280,grad=c.createLinearGradient(x,y,x,y+h)
 grad.addColorStop(0,'#2b1d3e');grad.addColorStop(.68,'#17152e');grad.addColorStop(1,'#100e24')
 box(x,y,w,h,grad,null,11)
 for(let i=0;i<4;i++){
  const right=i%2,low=i>1
  trim(i*16,0,12,12,x+(right?w-12:0),y+(low?h-12:0))
  trim(0,32,7,7,x+(right?w-13:6),y+(low?h-14:7))
 }
 tile(64,0,8,4,x+12,y,w-24,4);tile(80,0,8,4,x+12,y+h-4,w-24,4)
 tile(96,0,4,8,x,y+12,4,h-24);tile(112,0,4,8,x+w-4,y+12,4,h-24)
}
function menuBar(){
 const active=[1,2,3,-1,4,5,6][screenIndex]
 box(0,0,640,31,'#100e24',null,0)
 trim(0,64,26,16,10,4);trim(32,64,26,16,609,4)
 word('L',23,12,12,gold,'center');word('R',622,12,12,gold,'center')
 const xs=[83,167,241,300,357,432,511,573],x=xs[active]
 ;['Character','Inventory','Skills','Journal','Map','Professions','Social','Settings'].forEach(
   (s,i)=>word(s,xs[i],11,13,i===active?gold:'#fff1d2','center'))
 for(const xx of [126,208,273,329,386,479,537])trim(48,32,1,15,xx,4)
 tile(80,32,8,1,x-24,23,48,1);trim(32,32,7,7,x-3,20)
}
function field(){
 c.drawImage(A.reedbank,0,0)
 cell('traveller',146,85,233,64)
 c.drawImage(A.warning,0,148)
 c.drawImage(A.dewclaw,0,0,64,64,116,145,128,128)
 c.drawImage(A.console,0,0)
 c.save()
 c.fillStyle='#182038';c.fillRect(12,11,111,40)
 for(const [x,y,w] of [[15,44,36],[51,41,12],[63,38,12],[75,35,12],[87,32,12],[99,29,21],[33,33,20],[65,26,10]]){
  c.fillStyle='#83bfae';c.fillRect(x,y,w,2)
 }
 for(const [x,y] of [[17,41],[116,26]]){
  c.beginPath();c.arc(x,y,2.6,0,7);c.fillStyle='#7bf9ff';c.fill()
 }
 c.fillStyle='#ffcf70';c.fillRect(27,39,4,5)
 const label=(s,x,y,sz=10)=>{
  c.textAlign='center';c.textBaseline='middle';c.font='bold '+sz+'px Cabinet,serif'
  c.lineWidth=2;c.strokeStyle='#120c24';c.strokeText(s,x,y);c.fillStyle='#fff4d9';c.fillText(s,x,y)
 }
 const keycap=(s,x,y,w=13)=>{
   c.fillStyle='#151329';c.fillRect(x-Math.floor(w/2),y-6,w,12)
   label(s,x,y,10)
 }
 label('Reedbank Trail',53,19)
 for(const [x,key,value] of [[48,'HP','94 / 120'],[592,'MP','52 / 80']]){
  label(key,x,304);label(value,x,318,12)
 }
 label('Lv. 5',154,353);label('67%',486,353)
 ;[236,261,379,404].forEach((x,i)=>{
   cell('goods',[0,1,2,3][i],x,320,28,18);keycap(['←','↑','↓','→'][i],x,339,17)
 })
 ;[[320,306],[304,319],[334,319]].forEach(([x,y],i)=>cell('actions',[0,4,2][i],x,y,24,18))
 keycap('X',320,289);keycap('Y',284,319);keycap('A',354,319);keycap('B   Jump',320,339,49)
 c.restore()
}
if(screenIndex!==3){
 if(screenIndex!==0)panel=framePanel
 const originalDraw=draw
 draw=()=>{
   originalDraw()
   if(ready&&!(screenIndex===2&&mode==='hud')){
     menuBar()
     for(const [x,width] of [[4,20],[616,20]]){
       trim(x===4?0:48,96,width,32,x,323)
     }
     tile(32,96,8,3,24,323,592,3);tile(32,125,8,3,24,352,592,3)
   }
 }
}
switch(screenIndex){
 case 0:
  symbol=([id],x,y,w)=>{
   const gear=typeof id==='number'
   const index=gear?[4,5,9,8,11,10,12,12,0,2,6,7][id]:
    ['red','blue','green','violet','amber','cyan','rose','letter','ticket','cog','shell','bell'].indexOf(id)
   cell(gear?'equipment':'goods',index,x+w/2,y+w/2,28,w>44?56:28)
  }
  break
 case 1:
  badge=(i,x,y,r)=>{
   c.beginPath();c.arc(x,y,r,0,7);c.fillStyle='#101027';c.fill()
   c.lineWidth=1;c.strokeStyle='#f0ba67';c.stroke()
   cell('actions',i,x,y,24)
  }
  break
 case 3:
  icon=(k,x,y,w)=>cell('actions',k,x,y,24,w)
  break
 case 5:
  icon=(row,x,y,w)=>cell('tools',catalogue.flat().indexOf(row),x+w/2,y+w/2,24,w>40?48:24)
  break
 case 6:
  seal=(x,y,id)=>cell('seals',id,x,y,24)
}
document.fonts.load('bold 13px Cabinet').then(()=>{if(ready)draw()})
