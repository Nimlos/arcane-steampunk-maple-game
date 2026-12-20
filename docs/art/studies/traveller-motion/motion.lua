-- First Crossing locomotion comparisons, 64x64, right facing, soles at y55.
-- Reuse the study's palette, profile, collar, satchel and boot construction.
local palette=require('palette')
for _,v in ipairs({
 {'ink','#21182f'},{'boot','#43263a'},{'hide','#874039'},{'red','#c35b39'},
 {'copper','#f39248'},{'sun','#ffdd8a'},{'milk','#fff1ce'},{'shade','#a76c63'},
 {'sand','#e8af83'},{'sail','#fcd598'},{'indigo','#292052'},{'iris','#433197'},
 {'blue','#6654cc'},{'lilac','#ac88ff'},{'purple','#b73aff'}
}) do palette[#palette+1]=v end
local s=px.sprite{w=64,h=64,palette=palette}
local pose=require('arcane.pose')
local function round(x) return math.floor(x+0.5) end

-- Chest dip, shoulder lead, hair lag, cape folds and hem. Joint coordinates
-- follow the First Crossing keys, with arm heights relative to the chest.
local count=0
local function draw(body,nearArm,farArm,nearLeg,farLeg)
 count=count+1
 local frame=count
 local b,lean,hairlag,u,m,x,y=table.unpack(body)
 for i,leg in ipairs({nearLeg,farLeg}) do
  local bend=pose.bend(i==1 and 33 or 31,29+b,leg)
  assert(bend>=0,'backward knee in pose '..frame)
 end
 local dx=0
 local c
 local function layer(name)c=s:cel(name,frame)end
 local function p(col,...)
  local xy={...}; local pts={}
  for j=1,#xy,2 do pts[#pts+1]={xy[j]+dx,xy[j+1]} end
  c:poly(pts,col)
 end
 local function r(col,x,y,w,h)c:fill(x+dx,y,w,h,col)end
 local function d(col,x,y)c:px(x+dx,y,col)end
 local function line(col,x,y,u,v)c:line(x+dx,y,u+dx,v,col)end

 local function arm(near)
  local sx=(near and 31 or 35)+lean
  local ex,ey,hx,hy=table.unpack(near and nearArm or farArm)
  local sy=20+b
  ey,hy=ey+b,hy+b
  for offset=-1,1 do
   line('ink',sx,sy+offset,ex,ey+offset)
   line('ink',ex,ey+offset,hx,hy+offset)
  end
  p('ink',sx-2,sy,sx+1,sy,ex+2,ey,ex,ey+2,ex-2,ey)
  line(near and 'linen_l' or 'linen_d',sx,sy,ex,ey)
  p('ink',ex-1,ey,ex+1,ey,hx+1,hy-2,hx+2,hy+1,hx-1,hy+2,hx-2,hy)
  line('shade',ex,ey,hx,hy)
  r('ink',hx-1,hy-1,4,4)
  r(near and 'sand' or 'skin_d',hx,hy,2,2)
  d('brass_l',hx-1,hy)
 end
 layer('far arm'); arm(false)
 layer('mantle')
 p('indigo',32+lean,17+b,28,u-2,19,m-3,x+4,y-5,x-2,y-2,
    x+5,y-2,x,y+2,19,m+5,28,u+6,32,23+b)
 p('iris',31+lean,17+b,28,u-1,19,m-2,x+4,y-4,x+1,y-3,
    x+8,y-3,x+3,y,19,m+3,28,u+4)
 line('sail',30+lean,17+b,28,u-2)
 line('sail',28,u-2,19,m-3)
 line('brass_l',19,m-3,x+4,y-5)
 line('blue',28,u,19,m)
 line('blue',19,m,x+2,y-3)
 line('blue',x+3,y,19,m+3)
 line('lilac',19,m+3,22,m+2)

 layer('far leg'); pose.leg(c,false,31,29+b,farLeg,56)
 layer('near leg'); pose.leg(c,true,33,29+b,nearLeg,56)
 layer('torso')
 p('ink',32+lean,14+b,35+lean,14+b,35+lean,17+b,37+lean,19+b,36+round(lean/2),23+b,35,27+b,36,31+b,
   30,30+b,29,25+b,30,18+b)
 r('skin_d',33+lean,15+b,2,3)
 p('sand',32+lean,18+b,35+lean,18+b,36+lean,20+b,34,27+b,31,26+b)
 line('milk',35+lean,19+b,35+round(lean/2),22+b)
 p('indigo',30+lean,18+b,32+lean,18+b,33,26+b,30,31+b,28,33+b,30,25+b)
 line('leather',31+lean,18+b,35,25+b)
 r('ink',29,26+b,7,2);r('hide',30,26+b,5,1);d('sun',34,26+b)
 dx=lean+1
 layer('head')
 p('hair_d',32,11+b,28,9+b,23,12+b+hairlag,26,12+b+hairlag,
   22,15+b+hairlag,28,13+b,27,15+b)
 line('red',24,12+b+hairlag,28,10+b)
 line('copper',26,10+b,28,9+b)
 r('sun',30,11+b,1,2)
 -- Verbatim approved eight-pixel profile, including the shortened nose.
 c:grid(31+dx,8+b,{
  '..hrrh..', '.hcrrrh.', 'hrrhhrrh', 'hrhdslh.',
  'hhssseh.', '.hgdsss.', '..hgdsh.', '..hddh..'
 },{h='ink',r='hair',c='copper',d='skin_d',g='hair_d',s='skin',l='skin_l',e='outline'})
 dx=0
 layer('bag and vial')
 local bagy=math.max(-1,math.min(1,hairlag))
 line('leather_l',30,24+b,28,28+b+bagy)
 r('ink',27,27+b+bagy,5,5);r('leather',28,28+b+bagy,3,3)
 line('leather_l',27,28+b+bagy,30,28+b+bagy);d('sun',29,29+b+bagy)
 local vy=30+b+bagy
 r('ink',31,vy,3,4);d('brass_l',32,vy-1)
 r('purple',32,vy,1,3)
 d('lilac',32,vy+1)
 d('lilac',33,vy+2);d('sun',32,vy+3)
 dx=0
 -- Keep the near arm outside the belt gear through the return to idle.
 layer('near arm'); arm(true)
 dx=lean
 layer('collar')
 p('ink',28,16+b,33,17+b,36,16+b,36,19+b,32,19+b,27,21+b,29,18+b)
 p('shade',29,17+b,34,18+b,35,17+b,34,19+b,28,20+b)
 line('milk',29,17+b,33,18+b);line('linen_l',28,19+b,32,18+b)
 d('sail',35,17+b)
 r('brass',33,18+b,2,2);d('sun',33,18+b);d('lilac',34,18+b)
 s:duration(frame,40)
end

-- Ankle x/y, knee x/y, boot roll. Support travels exactly 5 or 6 px
-- backwards per key. Hands pass the belt as the opposite knee drives.
local agile={
 {39,52,39,41,'flat'},{34,52,38,42,'flat'},
 {29,51,36,41,'toe1'},{24,48,31,40,'push'},
 {20,45,28,38,'trail'},{20,41,31,38,'hang'},
 {22,39,34,40,'hang'},{26,41,38,40,'hang'},
 {31,44,41,38,'trail'},{37,44,43,35,'skim'},
 {42,45,43,35,'air'},{43,49,41,38,'reach'},
}
local expressive={
 {41,52,40,41,'flat'},{35,52,40,43,'flat'},
 {29,51,37,42,'toe1'},{23,48,31,39,'push'},
 {17,44,25,36,'trail'},{15,39,26,36,'hang'},
 {19,36,31,39,'hang'},{24,38,36,41,'hang'},
 {30,42,42,38,'trail'},{37,43,44,34,'skim'},
 {45,43,45,32,'air'},{48,47,44,36,'reach'},
}
local arms={
 {26,23,29,30},{28,25,32,31},{32,27,38,29},
 {37,28,44,24},{41,27,47,19},{44,26,47,17},
 {45,24,47,16},{44,25,47,17},{41,27,46,22},
 {35,28,41,26},{30,26,34,31},{27,24,30,31},
}
local function study(name,e,legs,dips)
 local base=count
 for k=0,11 do
  local u,m,t=pose.folds(dips,k+1)
  local function pump(i)
   local x,y,h,v=table.unpack(arms[i%12+1])
   local reach=e*(x>37 and 2 or -2)
   return {x+reach,y,h+reach,v}
  end
  draw({dips[k%6+1],4+e,round(m/2),21+u,23+m,8-e,26+t-e},
   pump(k),pump(k+6),legs[k+1],legs[(k+6)%12+1])
 end
 s:tag(name..'Run',base+1,count)

 -- First push, reverse (cloth bunches up against the back), brake, settle.
 draw({2+e,5+e,1,24,27,13,32},{42,25,48,19},{26,23,21,28},
  {24,48,31,41,'push'},{39,46,42,36,'skim'})
 draw({3+2*e,3+e,-2,23,25,16,30},{31,27,37,30},{40,24,46,21},
  {40,52,41,42,'flat'},{23,50,31,42,'toe2'})
 draw({2+e,-1,-1,22,22,10,22-e},{27,25,31,31},{39,24,44,28},
  {40,52,39,41,'heel'},{26,50,32,42,'toe2'})
 draw({1,0,1,22,26,15,32+e},{30,26,34,32},{36,26,39,31},
  {36,52,36,41,'flat'},{28,52,31,41,'flat'})
 s:tag(name..'Transitions',base+13,count)

 -- Absorb the landing with the cape still rising, then uncoil.
 draw({4+2*e,4+e,-3,20,17,10,16-2*e},{34,27,41,31},{28,24,22,26},
  {38,52,42,43+e,'flat'},{26,50,35,43+e,'toe2'})
 draw({1,2,1,22,24,12,26+e},{34,27,39,31},{31,26,27,31},
  {35,52,37,41,'flat'},{28,52,32,41,'flat'})
 s:tag(name..'Land',base+17,count)

 -- Straight up. The leg extends immediately, then tucks beneath the chest.
 draw({-1,1,2,22,28,17,36},{37,24,41,18},{31,26,26,32},
  {36,48,38,39,'trail'},{28,48,32,39,'hang'})
 draw({-2,1,3,23,31,19,40},{40,19,41,11-e},{28,25,24,31},
  {38,43,43,34,'trail'},{24,45,32,39,'hang'})
 draw({-1,1,1,22,27,14,34},{41,19,44,12-e},{27,23,20,25},
  {38,41-e,43,32-e,'trail'},{23,41,33,38,'hang'})
 draw({0,1,-1,20,22,11,26},{41,21,48,18},{26,22,20,21},
  {38,43,42,34,'trail'},{24,42,33,39,'hang'})
 draw({0,1,-2,18,18,10,20-e},{40,23,47,24},{26,23,20,22},
  {37,46,41,37,'skim'},{26,45,32,40,'trail'})
 draw({1,1,-3,17,16,11,15-e},{39,25,45,28},{27,24,21,25},
  {36,51,38,41,'air'},{28,48,32,41,'trail'})
 s:tag(name..'Vertical',base+19,count)

 -- Running leap. Drive through the front knee, trail the rear boot.
 draw({-1,4+e,2,23,28,12,35},{28,25,23,30},{41,24,46,17},
  {39,45,44,35,'skim'},{24,48,31,39,'trail'})
 draw({-2,4+e,2,22,27,10,34},{27,22,21,26},{44,22,47,14},
  {41,40,44,31,'trail'},{19,44,27,36,'trail'})
 draw({-1,4+e,1,20,23,8,27},{27,21,20,23},{44,22,50,16},
  {44+2*e,41,45,31,'reach'},{17-e,41,25,36,'hang'})
 draw({0,4+e,0,20,20,7,23},{27,22,20,22},{45,22,52,19},
  {47+2*e,43,44,34,'reach'},{18-e,40,27,37,'hang'})
 draw({0,3,-2,18,18,8,19-e},{26,23,20,22},{42,24,49,24},
  {45,47,43,37,'reach'},{21,43,30,39,'hang'})
 draw({1,3,-3,18,16,9,16-e},{27,24,21,25},{41,25,47,28},
  {40,51,41,41,'air'},{24,47,31,40,'trail'})
 s:tag(name..'Leap',base+25,count)
end
study('Agile',0,agile,{0,1,1,0,-1,-1})
study('Expressive',1,expressive,{1,4,3,0,-3,-2})

-- D keeps the First Crossing foot placements and phase. A shallower
-- compression keeps the head level while the hands stay below the collar.
local relaxedLegs={
 {40,52,39,41,'flat'},{34,52,39,42,'flat'},
 {28,51,35,41,'toe1'},{22,49,30,40,'push'},
 {18,46,26,37,'trail'},{19,43,29,39,'hang'},
 {22,42,33,41,'hang'},{26,44,37,42,'hang'},
 {31,46,41,39,'trail'},{37,46,43,36,'skim'},
 {43,46,43,35,'air'},{44,49,41,38,'reach'},
}
-- Elbow and hand relative to the near shoulder's column. Offset the
-- far arm with its own shoulder so both arms keep their length.
local relaxedArms={
 {-6,25,-1,29},{-5,26,1,29},{-4,27,3,28},
 {-2,28,5,26},{0,28,6,24},{1,27,7,23},
 {2,27,7,22},{1,27,7,23},{0,28,6,24},
 {-2,28,5,26},{-4,27,3,28},{-5,26,1,29},
}
local function relaxedArm(k,shoulder)
 local ex,ey,hx,hy=table.unpack(relaxedArms[k%12+1])
 return {shoulder+ex,ey,shoulder+hx,hy}
end
local dip={0,1,1,0,-1,-1}
local function relaxedRun(name,legs)
 for k=0,11 do
  local u,m,t=pose.folds(dip,k+1)
  draw({dip[k%6+1],3,m,21+u,24+m,11,30+t},
   relaxedArm(k,34),relaxedArm(k+6,38),legs[k+1],legs[(k+6)%12+1])
 end
 s:tag(name,count-11,count)
end
relaxedRun('RelaxedRun',relaxedLegs)

-- E keeps D's four support keys. Once the toe lifts, recover under
-- the hip with a lower heel, then bring the boot forward close to the floor.
relaxedRun('CompactRun',{
 relaxedLegs[1],relaxedLegs[2],relaxedLegs[3],relaxedLegs[4],
 {21,48,28,39,'trail'},{22,46,30,40,'hang'},
 {25,46,33,41,'hang'},{29,47,36,41,'trail'},
 {33,47,38,40,'skim'},{37,47,40,39,'skim'},
 {40,48,40,38,'air'},{41,50,39,40,'reach'},
})
return s
