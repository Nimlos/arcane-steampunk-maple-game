-- First Crossing: approved beginner traveller, right-facing, 64x64 transparent.
-- Anchor (32,56), floor y56; no foot may reach below y55.
-- Original joint drawings; head, torso, collar and palette from approved pose 4.
local palette=require('palette')
for _,v in ipairs({
 {'ink','#21182f'},{'boot','#43263a'},{'hide','#874039'},{'red','#c35b39'},
 {'copper','#f39248'},{'sun','#ffdd8a'},{'milk','#fff1ce'},{'shade','#a76c63'},
 {'sand','#e8af83'},{'sail','#fcd598'},{'indigo','#292052'},{'iris','#433197'},
 {'blue','#6654cc'},{'lilac','#ac88ff'},{'purple','#b73aff'},{'ice','#ffd2ff'}
}) do palette[#palette+1]=v end
local s=px.sprite{w=64,h=64,palette=palette}
local motion=require('arcane.motion')
local function round(x) return math.floor(x+0.5) end

-- Phase 0..5: foot anchor x=40,37,34,31,28,25. Heel contact first,
-- then flat support, then toe support. Ground is y55 throughout stance.
-- Phase 6..11: lift, folded recovery, passing, extension, approach, heel lead.
-- x/y ankle; knee x/y; boot roll. The far leg is six frames out of phase.
local gait={
 {40,52,36,40,'heel'}, {37,52,36,42,'flat'},
 {34,52,34,42,'flat'}, {31,52,32,41,'flat'},
 {28,51,30,40,'toe1'}, {25,50,28,40,'toe2'},
 {22,49,27,40,'lift'}, {24,46,29,39,'lift'},
 {28,44,33,38,'air'}, {33,45,36,38,'air'},
 {37,48,37,39,'air'}, {40,50,37,40,'air'},
}
local weight={0,1,1,0,0,0}
local handx={26,27,29,32,36,39,40,39,37,34,30,27}
local elbowx={29,29,30,31,33,35,36,35,34,33,31,30}

local function draw(frame,walk,k)
 local phase=motion.phase(k+1,walk and 12 or 24)
 local b=walk and weight[k%6+1] or (motion.pulse(phase)>0.65 and 1 or 0)
 local lag=walk and motion.bob(phase-1/12,1) or (motion.pulse(phase-2/24)>0.65 and 1 or 0)
 local hairlag=walk and motion.bob(phase-2/12,1) or (motion.pulse(phase-3/24)>0.7 and 1 or 0)
 local c
 local function layer(name)c=s:cel(name,frame)end
 local function p(col,...)
  local xy={...}; local pts={}
  for j=1,#xy,2 do pts[#pts+1]={xy[j],xy[j+1]} end
  c:poly(pts,col)
 end
 local function r(col,x,y,w,h)c:fill(x,y,w,h,col)end
 local function d(col,x,y)c:px(x,y,col)end
 local function line(col,x,y,u,v)c:line(x,y,u,v,col)end

 local function arm(near)
  local q=near and k or (k+6)%12
  local hx=walk and handx[q+1] or (near and 34 or 36)
  local ex=walk and elbowx[q+1] or (near and 31 or 35)
  local hy=31+b
  local ey=26+b
  local sx=near and 31 or 35
  -- Sleeve and bent forearm are separate tapered polygons, never shifted bitmaps.
  p('ink',sx-1,20+b,sx+2,20+b,ex+1,ey,ex,ey+2,ex-2,ey,sx-1,22+b)
  line(near and 'linen_l' or 'linen_d',sx,21+b,ex-1,ey)
  line('shade',sx+1,22+b,ex,ey)
  p('ink',ex-1,ey,ex+1,ey,hx+1,hy-1,hx+1,hy+2,hx-1,hy+2,hx-2,hy)
  line(near and 'sand' or 'skin_d',ex,ey+1,hx,hy)
  line(near and 'brass' or 'brass_d',hx-1,hy-1,hx,hy-2)
  d(near and 'skin_l' or 'skin_d',hx,hy+1)
 end
 layer('far arm'); arm(false)
 layer('mantle')
 -- Idle folds hang closer to the body; walking opens the same plain wool mantle.
 local tip=walk and 10 or 19
 local hem=walk and 32+lag or 35+lag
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

 local function leg(near)
  local g
  if walk then g=gait[(k+(near and 0 or 6))%12+1]
  elseif near then g={35,52,35,41,'flat'}
  else g={28,52,27,40,'flat'} end
  local ax,ay,kx,ky,roll=table.unpack(g)
  local hx=near and 33 or 31
  local hy=29+b
  p('ink',hx-2,hy-1,hx+2,hy,kx+2,ky,ax+1,ay+1,ax-2,ay+1,kx-2,ky)
  p(near and 'pants' or 'pants_d',hx-1,hy,hx+1,hy,kx+1,ky,kx-1,ky)
  line(near and 'pants' or 'pants_d',kx,ky,ax,ay)
  -- A single lit seam, with the far leg held in shadow for depth.
  if near then line('pants_l',hx-1,hy+2,kx-1,ky-1) end
  local bx=round(kx+(ax-kx)*0.25)
  local by=round(ky+(ay-ky)*0.25)
  p('ink',bx-2,by,bx+1,by,ax+1,ay+2,ax-2,ay+2)
  line(near and 'hide' or 'boot',bx-1,by+1,ax-1,ay)
  line('boot',bx,by+1,ax,ay+1)
  line(near and 'leather_l' or 'leather_d',bx-1,by,bx+1,by)
  local strapx=round(bx+(ax-bx)*0.6)
  local strapy=round(by+(ay-by)*0.6)
  line(near and 'brass' or 'leather',strapx-1,strapy,strapx,strapy)
  local heel=ay+3
  local toe=ay+3
  if roll=='heel' then toe=54
  elseif roll=='toe1' then toe=55
  elseif roll=='toe2' then toe=55; heel=ay+2
  elseif roll=='lift' then toe=ay+4 end
  p('ink',ax-2,ay,ax,ay,ax+1,toe-2,ax+3,toe-1,ax+4,toe,ax+1,toe,ax-2,heel)
  line(near and 'hide' or 'boot',ax-1,ay+1,ax+1,toe-1)
  line(near and 'leather_l' or 'leather_d',ax+1,toe-1,ax+2,toe-1)
 end
 layer('far leg'); leg(false)
 layer('near leg'); leg(true)
 layer('torso')
 -- Approved torso and belt, translated only by the body's one-pixel compression.
 p('ink',32,14+b,35,14+b,35,17+b,37,19+b,36,23+b,35,27+b,36,31+b,
   30,30+b,29,25+b,30,18+b)
 r('skin_d',33,15+b,2,3)
 p('sand',32,18+b,35,18+b,36,20+b,34,27+b,31,26+b)
 line('milk',35,19+b,35,22+b)
 p('indigo',30,18+b,32,18+b,33,26+b,30,31+b,28,33+b,30,25+b)
 line('leather',31,18+b,35,25+b)
 r('ink',29,26+b,7,2);r('hide',30,26+b,5,1);d('sun',34,26+b)
 layer('head')
 p('hair_d',32,11+b,28,9+b,23,12+b+hairlag,26,12+b+hairlag,
   22,15+b+hairlag,28,13+b,27,15+b)
 line('red',24,12+b+hairlag,28,10+b)
 line('copper',26,10+b,28,9+b)
 r('sun',30,11+b,1,2)
 -- Verbatim approved eight-pixel profile, including the shortened nose.
 c:grid(31,8+b,{
  '..hrrh..', '.hcrrrh.', 'hrrhhrrh', 'hrhdslh.',
  'hhssseh.', '.hgdsss.', '..hgdsh.', '..hddh..'
 },{h='ink',r='hair',c='copper',d='skin_d',g='hair_d',s='skin',l='skin_l',e='outline'})
 layer('near arm'); arm(true)
 layer('collar')
 p('ink',28,16+b,33,17+b,36,16+b,36,19+b,32,19+b,27,21+b,29,18+b)
 p('shade',29,17+b,34,18+b,35,17+b,34,19+b,28,20+b)
 line('milk',29,17+b,33,18+b);line('linen_l',28,19+b,32,18+b)
 d('sail',35,17+b)
 r('brass',33,18+b,2,2);d('sun',33,18+b);d('lilac',34,18+b)
 layer('bag and vial')
 -- Keep the approved five-pixel satchel and three-pixel vial frame.
 local bagy=walk and lag or 0
 line('leather_l',30,24+b,28,28+b+bagy)
 r('ink',27,27+b+bagy,5,5);r('leather',28,28+b+bagy,3,3)
 line('leather_l',27,28+b+bagy,30,28+b+bagy);d('sun',29,29+b+bagy)
 local vy=30+b+bagy
 r('ink',31,vy,3,4);d('brass_l',32,vy-1)
 r('purple',32,vy,1,3)
 d(motion.pulse(phase)>0.65 and 'ice' or 'lilac',32,vy+1)
 d('lilac',33,vy+2);d('sun',32,vy+3)
end

for k=0,23 do draw(k+1,false,k); s:duration(k+1,100) end
for k=0,11 do draw(k+25,true,k); s:duration(k+25,70) end
s:tag('Idle',1,24)
s:tag('Walk',25,36)
return s
