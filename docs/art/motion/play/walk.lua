-- First Crossing: approved beginner traveller, right-facing, 64x64 transparent.
-- Anchor (32,56), floor y56; no foot may reach below y55.
-- Original joint drawings; head, torso, collar and palette from approved pose 4.
local palette=require('palette')
for _,v in ipairs({
 {'blood','#a40f30'},{'ruby','#ed3040'},{'wine','#560e2c'},
 {'ink','#21182f'},{'boot','#43263a'},{'hide','#874039'},{'red','#c35b39'},
 {'copper','#f39248'},{'sun','#ffdd8a'},{'milk','#fff1ce'},{'shade','#a76c63'},
 {'sand','#e8af83'},{'sail','#fcd598'},{'indigo','#292052'},{'iris','#433197'},
 {'blue','#6654cc'},{'lilac','#ac88ff'},{'purple','#b73aff'},{'ice','#ffd2ff'}
}) do palette[#palette+1]=v end
local s=px.sprite{w=64,h=64,palette=palette}
local motion=require('arcane.motion')
local pose=require('arcane.pose')
local function round(x) return math.floor(x+0.5) end

-- Phase 0..5: foot anchor x=40,37,34,31,28,25. Heel contact first,
-- then flat support, then toe support. Ground is y55 throughout stance.
-- Phase 6..11: lift, folded recovery, passing, extension, approach, heel lead.
-- x/y ankle; knee x/y; boot roll. The far leg is six frames out of phase.
local gait={
 {40,52,37,40,'heel'}, {37,52,38,41,'flat'},
 {34,52,37,41,'flat'}, {31,52,35,41,'flat'},
 {28,51,33,40,'toe1'}, {25,49,31,40,'push'},
 {22,48,30,40,'push'}, {23,46,33,40,'trail'},
 {26,45,37,39,'trail'}, {35,46,41,38,'skim'},
 {40,49,40,39,'reach'}, {42,51,38,40,'reach'},
}
local weight={0,1,0,0,-1,-1}
local handx={26,26,28,31,35,38,40,40,38,35,31,28}
local elbowx={29,29,30,31,33,35,36,35,34,33,31,30}


local function draw(frame,walk,k)
 local phase=motion.phase(k+1,walk and 12 or 24)
 local sink=({0,0,0,0,0,0,0,0,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0})[k+1]
 local b=walk and weight[k%6+1] or sink
 local hairlag=walk and motion.bob(phase-2/12,1) or motion.bob(phase-4/24,1)
 local lean,shift=0,0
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
  local q=near and k or (k+6)%12
  local hx=walk and handx[q+1] or (near and 35 or 36)
  local ex=walk and elbowx[q+1] or (near and 32 or 35)
  local hy=(walk and ({30,31,32,34,32,31,29,29,30,31,34,32})[q+1] or 31)+b
  local ey=26+b
  local sx=near and 31 or 35
  p('ink',sx-1,20+b,sx+2,20+b,ex+1,ey,ex,ey+2,ex-2,ey,sx-1,22+b)
  line(near and 'linen_l' or 'linen_d',sx,21+b,ex-1,ey)
  line('shade',sx+1,22+b,ex,ey)
  p('ink',ex-1,ey,ex+1,ey,hx+1,hy-1,hx+1,hy+2,hx-1,hy+2,hx-2,hy)
  line(near and 'sand' or 'skin_d',ex,ey+1,hx,hy)
  line(near and 'brass' or 'brass_d',hx-1,hy-1,hx,hy-2)
  d(near and 'skin_l' or 'skin_d',hx,hy+1)
  if near and not walk then
   -- Match the hand volume on the last recovery pose.
   r('ink',hx-1,hy-1,4,4)
   r('sand',hx,hy,2,2)
   d('brass_l',hx-1,hy)
  end
 end
 layer('far arm'); arm(false)
 layer('mantle')
 -- Idle folds hang closer to the body; walking opens the same plain wool mantle.
 if walk then
  -- The shoulder pulls first. Each fold carries that pull farther down
  -- the cloth, with a slower unfurl and return over the full stride.
  local upper,mid,trail=pose.folds(weight,k+1)
  local drift=({0,1,2,2,2,1,0,-1,-2,-2,-2,-1})[k+1]
  local x=14+drift
  local y=34+trail+({-1,-1,0,1,2,2,1,1,0,-1,-2,-2})[k+1]
  local fold=27+mid+round(drift/2)
  p('indigo',32,17+b,26,20+upper,21,fold-3,x+1,y-7,x-3,y-3,
    x+3,y-4,x,y+1,21,fold+5,26,27+upper,30,24+b)
  p('iris',31,17+b,26,21+upper,21,fold-2,x+2,y-7,x-1,y-4,
    x+5,y-6,x+2,y-1,21,fold+3,26,25+upper)
  line('sail',30,17+b,25,21+upper)
  line('sail',25,21+upper,21,fold-3)
  line('brass_l',21,fold-3,x+1,y-7)
  line('blue',27,21+upper,22,fold-1)
  line('blue',22,fold-1,x,y-4)
  line('blue',x+2,y-1,21,fold+3)
  line('lilac',21,fold+3,23,fold+1)
 else
  local tip=19+motion.bob(phase-7/24,2)
  local hem=35+motion.bob(phase-5/24,2)
  p('indigo',32,17+b,25,21+b,tip+5,25+b,tip+1,26+b,tip-2,hem-3,
    tip+4,hem-5,tip,hem+1,tip+10,hem-2,27,26+b)
  p('iris',31,17+b,24,22+b,tip+3,27+b,tip,hem-2,tip+7,hem-5,
    tip+2,hem,tip+11,hem-4,27,24+b)
  line('blue',28,20+b,tip+5,26+b)
  line('sail',tip+5,25+b,30,17+b)
  line('brass_l',tip+1,26+b,tip+4,25+b)
  line('blue',tip+2,hem,tip+9,hem-3)
  line('lilac',tip+9,hem-3,tip+11,hem-4)
  line('indigo',tip+7,hem-6,tip+11,hem-7)
 end

 local function leg(near)
  local g
  if walk then g=gait[(k+(near and 0 or 6))%12+1]
  elseif near then g={35,52,35,41,'flat'}
  else g={28,52,31,40,'flat'} end
  local hx=(near and 33 or 31)+shift
  local hy=29+b
  pose.leg(c,near,hx,hy,g,56)
 end
 layer('far leg'); leg(false)
 layer('near leg'); leg(true)
 layer('torso')
 -- Translate the belt with the hips while keeping the shoulders on their keys.
 dx=shift
 lean=lean-shift
 p('ink',32+lean,14+b,35+lean,14+b,35+lean,17+b,37+lean,19+b,36+round(lean/2),23+b,35,27+b,36,31+b,
   30,30+b,29,25+b,30,18+b)
 r('skin_d',33+lean,15+b,2,3)
 local recoil=0
 p('sand',32+recoil,18+b,35+recoil,18+b,36+recoil,20+b,34,27+b,31,26+b)
 line('milk',35+lean,19+b,35+round(lean/2),22+b)
 p('indigo',30+lean,18+b,32+lean,18+b,33,26+b,30,31+b,28,33+b,30,25+b)
 line('leather',31+lean,18+b,35,25+b)
 r('ink',29,26+b,7,2);r('hide',30,26+b,5,1);d('sun',34,26+b)
 lean=lean+shift
 dx=0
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
 dx=shift
 layer('bag and vial')
 -- Keep the approved five-pixel satchel and three-pixel vial frame.
 local bagy=walk and motion.bob(phase-1/12,1) or 0
 line('leather_l',30,24+b,28,28+b+bagy)
 r('ink',27,27+b+bagy,5,5);r('leather',28,28+b+bagy,3,3)
 line('leather_l',27,28+b+bagy,30,28+b+bagy);d('sun',29,29+b+bagy)
 local vy=30+b+bagy
 r('ink',31,vy,3,4);d('brass_l',32,vy-1)
 r('purple',32,vy,1,3)
 d(motion.pulse(phase)>0.65 and 'ice' or 'lilac',32,vy+1)
 d('lilac',33,vy+2);d('sun',32,vy+3)
 dx=0
 -- Keep the near arm outside the belt gear through the return to idle.
 layer('near arm'); arm(true)
 dx=lean
 layer('collar')
 p('ink',28,16+b,33,17+b,36,16+b,36,19+b,32,19+b,27,21+b,29,18+b)
 p('shade',29,17+b,34,18+b,35,17+b,34,19+b,28,20+b)
 line('milk',29,17+b,33,18+b);line('linen_l',28,19+b,32,18+b)
 if not walk then
  -- Transfer brightness down the crease on either side of the chest dip.
  local tuck=({0,0,0,0,1,1,2,2,3,3,3,3,3,3,3,3,2,2,1,1,1,0,0,0})[k+1]
  if tuck>=1 then line('linen',28,19+b,30,19+b) end
  if tuck>=2 then line('shade',29,17+b,30,17+b); d('linen_l',28,20+b) end
  if tuck==3 then line('milk',28,19+b,31,19+b); d('shade',31,18+b) end
 end
 d('sail',35,17+b)
 r('brass',33,18+b,2,2);d('sun',33,18+b);d('lilac',34,18+b)
end

for k=0,11 do draw(k+1,true,k); s:duration(k+1,70) end
s:tag('Walk',1,12)
return s
