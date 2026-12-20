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
local function draw(body,nearArm,farArm,nearLeg,farLeg,crease)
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
 if crease then
  -- Hold the cloth close to the back as it changes direction.
  -- Shoulder, hanging fold, forked tip and lower edge travel separately.
  local j,l,h,z=table.unpack(crease)
  p('indigo',32+lean,17+b,28,u-2,j,l-3,x+2,y-6,x-2,y-2,
    x+4,y-4,x,y+2,h,z,29,u+6,32,23+b)
  p('iris',31+lean,17+b,28,u-1,j,l-2,x+3,y-6,x+1,y-4,
    x+6,y-5,x+2,y,h,z-1,28,u+4)
  line('sail',30+lean,17+b,28,u-2)
  line('sail',28,u-2,j,l-3)
  line('brass_l',j,l-3,x+2,y-6)
  line('blue',28,u,j,l)
  line('blue',j,l,x+1,y-3)
  line('blue',x+2,y,h,z-2)
  line('lilac',h,z-2,h+2,z-3)
 else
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

 end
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
local function moving(key,body,crease,nearArm,farArm,nearLeg,farLeg)
 draw(body,nearArm or relaxedArm(key-1,34),farArm or relaxedArm(key+5,38),
      nearLeg or relaxedLegs[key],farLeg or relaxedLegs[(key+5)%12+1],crease)
end
-- Drive from rest. Keep the four toes of D, exchange the suspended
-- free foot for the pushing boot, then let the rear knee catch up.
moving(1,{2,4,0,23,27,17,35},{23,27,25,33},
 {31,26,36,31},{39,26,43,27},{40,52,41,43,'flat'},{25,49,32,41,'push'})
moving(2,{2,5,0,24,28,16,36},{22,28,24,34},
 {29,25,32,27},{41,27,46,24},{34,52,40,43,'flat'},{24,46,34,42,'trail'})
moving(3,{1,4,1,23,27,13,35},{20,27,22,32},
 {30,27,35,29},{40,28,45,24},nil,{30,45,39,40,'trail'})
moving(4,{0,3,1,22,25,11,33})
s:tag('Drive',1,count)

-- Reorientation under support and during flight. The free heel
-- stays tucked until the next footfall. Both use D's distance clock.
moving(3,{2,0,-1,22,25,22,36},{25,26,27,34},
 {31,27,36,29},{36,26,42,26},{28,51,36,42,'toe1'},{30,46,41,39,'trail'})
moving(4,{1,2,-1,23,27,19,37},{24,28,25,34})
moving(5,{-1,3,0,22,27,14,35},{21,27,23,33})
moving(6,{-1,3,1,21,24,12,32})
s:tag('Pivot',5,count)

moving(6,{-1,0,0,20,24,21,34},{25,25,27,32},
 {34,25,40,24},{31,25,33,30},{22,43,30,39,'hang'},{41,49,41,38,'reach'})
moving(7,{1,2,0,22,26,18,36},{23,27,25,33},
 {35,26,41,23},{31,25,35,30},{23,43,34,41,'hang'},{40,52,40,42,'flat'})
moving(8,{1,3,0,23,27,14,35},{21,27,23,33})
moving(9,{1,3,1,22,25,12,33})
s:tag('TurnInFlight',9,count)

-- Stop after flight. The near foot receives the body, rear boot comes
-- down on its toe, hips settle and the ankle finishes under the belt.
draw({1,1,-1,20,22,11,27},{28,24,30,26},{38,26,43,26},
 {35,52,39,41,'flat'},{23,47,30,40,'trail'})
draw({3,2,-1,22,23,12,28},{31,26,36,30},{37,27,42,27},
 {35,52,40,43,'flat'},{25,49,33,42,'push'})
draw({2,1,0,24,26,15,32},{31,27,35,32},{36,26,39,30},
 {35,52,38,42,'flat'},{27,50,33,41,'toe2'},{22,26,23,31})
draw({1,0,1,23,27,18,35},{32,26,35,31},{35,26,37,31},
 {35,52,36,41,'flat'},{28,52,32,41,'flat'},{24,27,25,33})
s:tag('Catch',13,count)

-- At the block the far foot still holds the ground. Lower its heel
-- and check the front knee against the one-tile riser at local x44.
draw({2,2,-1,22,23,10,28},{34,27,41,25},{31,25,34,30},
 {34,51,40,41,'air'},{28,51,35,41,'toe1'})
draw({3,1,-1,23,24,12,30},{33,26,39,27},{32,25,35,31},
 {35,52,40,43,'flat'},{28,52,35,42,'flat'})
draw({2,0,0,24,26,15,33},{32,27,37,30},{34,25,36,31},
 {35,52,39,42,'flat'},{28,52,33,41,'flat'},{22,26,24,32})
draw({1,0,1,23,27,18,35},{32,26,35,31},{35,26,37,31},
 {35,52,36,41,'flat'},{28,52,32,41,'flat'},{24,27,25,33})
s:tag('Block',17,count)

-- Walk to D on the far support. Keep the support shape and carry
-- the walking sleeve and hanging cloth into the faster gait.
moving(9,{1,1,0,22,26,14,35},{21,27,23,33},{34,26,40,29},{31,26,35,30})
moving(10,{0,2,1,22,25,12,33},nil,{33,27,39,28},{35,27,40,28})
-- D back to walk. Copy unmodified walk supports 32–34, bridge the
-- lean and free knee and allow the mantle to hang under the collar.
moving(8,{1,2,0,22,24,11,31},nil,{35,27,41,25},{32,26,34,30},
 {24,46,34,41,'trail'},{37,52,37,41,'flat'})
moving(9,{0,1,1,22,26,12,33},{20,26,22,31},{34,27,39,28},{31,26,32,31},
 {28,46,38,39,'trail'},{34,52,36,41,'flat'})
moving(10,{0,0,1,22,26,13,34},{21,26,23,32},{33,26,35,30},{31,26,33,32},
 {35,48,40,39,'skim'},{31,52,34,41,'flat'})
s:tag('ChangePace',21,count)

-- Leave the near toe at x32 as the heel peels up. Plant the far heel
-- behind it before swinging the near boot clear of the standing shin.
draw({2,3,0,23,26,13,32},{32,27,37,29},{37,27,42,25},
 {30,49,39,41,'hang'},{28,52,30,42,'flat'})
draw({2,2,0,24,26,15,34},{33,27,37,30},{36,27,40,29},
 {34,48,40,41,'skim'},{28,52,31,42,'flat'},{22,26,23,31})
draw({1,0,1,23,27,17,36},{32,26,35,31},{35,26,37,31},
 {35,52,37,41,'flat'},{28,52,32,41,'flat'},{24,27,25,33})
s:tag('Tap',26,count)
-- One tick on the far foot alone as the near toes lift. Hold
-- the far heel, wrists and mantle in the release pose.
draw({2,3,0,23,26,13,32},{32,27,37,29},{37,27,42,25},
 {33,47,39,41,'hang'},{28,52,30,42,'flat'})
s:tag('TapLift',29,count)
return s
