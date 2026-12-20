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

-- Build with D's profile, collar, boots and drawing function.
-- Each row contains torso and cloth, each arm, each leg. Numbering begins at 49.
local vertical={
 {{ 2,1, 0,23,27,17,34},{35,26,38,31},{33,26,29,31},{35,52,39,42,'flat'}, {28,51,32,41,'toe1'}},
 {{ 0,1, 1,23,29,17,36},{37,26,41,27},{32,26,27,31},{35,51,38,40,'air'},  {28,49,31,40,'trail'}},
 {{-1,1, 2,23,31,18,38},{38,25,43,23},{31,26,26,31},{35,49,38,38,'trail'},{27,49,30,39,'trail'}},
 {{-1,1, 3,23,32,19,40},{39,24,44,19},{30,26,25,30},{36,47,40,37,'trail'},{26,48,30,38,'trail'}},
 {{-1,1, 3,23,32,19,41},{40,22,44,15},{29,25,23,28},{37,43,42,34,'trail'},{24,45,31,38,'hang'}},
 {{-1,1, 3,23,31,19,40},{40,21,44,12},{28,24,22,26},{38,40,43,32,'trail'},{23,42,32,38,'hang'}},
 {{ 0,1, 2,22,29,17,39},{40,20,45,12},{28,23,21,25},{38,39,43,31,'trail'},{23,40,33,38,'hang'}},
 {{ 0,1, 1,21,27,16,36},{41,20,46,13},{28,22,21,23},{38,39,43,31,'trail'},{24,39,34,38,'hang'}},
 {{ 0,1, 1,21,26,15,35},{41,21,47,15},{28,22,21,23},{38,40,43,32,'trail'},{24,39,34,38,'hang'}},
 {{ 0,1, 0,20,24,13,33},{41,22,47,18},{28,23,22,26},{38,42,43,33,'trail'},{24,40,34,38,'hang'}},
 {{ 0,1,-1,18,21,11,29},{41,23,48,21},{28,24,21,28},{38,45,42,35,'skim'}, {24,42,33,39,'hang'}},
 {{ 0,1,-2,17,18,10,23},{40,24,47,24},{28,25,21,29},{37,48,40,37,'skim'}, {25,43,33,39,'trail'}},
 {{ 0,1,-3,17,15,10,17},{39,25,46,27},{28,25,21,29},{36,50,38,39,'air'},  {26,45,32,39,'trail'}},
 {{ 0,1,-3,16,14,11,12},{38,26,44,29},{28,25,22,29},{35,51,36,40,'air'},  {27,47,32,40,'trail'}},
 {{ 4,3,-3,19,14,11,12},{38,26,44,30},{29,25,23,29},{35,52,41,42,'flat'}, {28,50,34,43,'toe2'}},
 {{ 7,4,-3,24,18,11,13},{39,26,45,28},{30,25,23,28},{35,52,43,43,'flat'}, {28,52,36,45,'flat'}},
 {{ 3,2, 0,25,26,12,23},{37,26,42,30},{30,26,25,30},{35,52,40,42,'flat'}, {28,52,34,43,'flat'}},
 {{ 0,0, 2,22,29,17,37},{33,26,37,31},{33,26,31,31},{35,52,36,41,'flat'}, {28,52,31,41,'flat'}},
}
-- Forward leap, near leg opposed by the far fist. Slow the hand before
-- the descent and let the forward shin open when crossing the apex.
local travelling={
 {{ 2,3, 0,24,27,16,34},{32,27,25,31},{40,26,44,26},{36,51,40,41,'air'},  {27,49,31,40,'push'}},
 {{ 0,4, 1,23,28,15,36},{30,26,24,30},{41,25,46,23},{37,49,41,39,'skim'}, {25,49,30,39,'trail'}},
 {{-1,4, 2,23,29,14,37},{29,25,23,29},{42,24,47,20},{38,46,42,36,'skim'}, {24,48,29,38,'trail'}},
 {{-1,4, 3,22,29,13,38},{28,24,22,28},{43,23,48,18},{39,43,43,34,'trail'},{22,47,28,37,'trail'}},
 {{-1,4, 3,22,28,12,37},{27,23,21,27},{44,22,48,16},{40,41,44,32,'trail'},{20,44,28,36,'hang'}},
 {{-1,4, 2,21,26,10,34},{27,22,20,25},{44,21,49,15},{41,40,44,31,'trail'},{19,41,29,36,'hang'}},
 {{ 0,4, 2,20,24, 9,30},{27,21,20,23},{44,20,50,15},{42,40,44,31,'skim'}, {19,39,30,37,'hang'}},
 {{ 0,4, 1,20,23, 8,28},{27,21,20,22},{44,20,50,16},{43,40,44,31,'air'},  {20,39,31,38,'hang'}},
 {{ 0,4, 1,20,22, 8,27},{27,21,20,22},{44,20,51,17},{44,41,44,32,'air'},  {20,39,31,38,'hang'}},
 {{ 0,4, 0,19,21, 8,25},{27,22,20,23},{44,21,51,19},{45,42,44,33,'reach'},{20,40,31,38,'hang'}},
 {{ 0,4,-1,18,19, 8,22},{27,23,20,24},{44,22,51,21},{46,44,44,35,'reach'},{20,41,31,39,'hang'}},
 {{ 0,3,-2,17,17, 8,18},{27,24,20,26},{43,23,50,23},{45,47,43,37,'reach'},{21,42,32,40,'hang'}},
 {{ 0,3,-3,17,15, 9,15},{27,25,21,28},{42,24,49,25},{44,49,42,39,'reach'},{22,43,32,40,'hang'}},
 {{ 0,3,-3,16,14,10,12},{27,25,22,29},{41,25,48,26},{43,51,41,40,'air'},  {22,44,32,40,'hang'}},
 {{ 3,4,-3,19,14,10,12},{27,25,23,30},{41,25,47,26},{42,52,42,42,'flat'}, {22,44,33,42,'hang'}},
}
local function strip(keys)
 for i,key in ipairs(keys) do draw(table.unpack(key)) end
end
strip(vertical) -- 1-18
strip(travelling) -- 19-33
-- Carry the hip down over D's exact front supporting boot, then unbend.
local function recover(turn)
 draw({3,4,-2,22,turn and 21 or 17,turn and 15 or 10,turn and 22 or 13},
  {27,25,24,30},{41,25,46,25},{40,52,41,42,'flat'},{22,43,33,42,'hang'})
 draw({2,3,-1,24,24,12,turn and 27 or 20},
  {29,26,25,31},{40,26,45,24},{34,52,39,42,'flat'},{26,44,37,42,'hang'})
 draw({1,3,1,22,26,11,29},
  {30,27,36,29},{38,27,44,24},{28,51,35,41,'toe1'},{31,46,41,39,'trail'})
end
recover(false) -- 34-36
-- Reversal on touchdown. Catch the cloth high and close before opening.
draw({4,2,-3,20,18,17,17},{28,25,22,28},{40,25,46,27},
 {43,52,43,42,'flat'},{23,47,33,43,'trail'})
recover(true) -- 38-40
-- Re-jump from the loaded knee, preserving the airborne tip.
for i,cloth in ipairs({
 {2,2,-3,21,17,11,13},{0,1,-2,22,21,12,16},{-1,1,-1,22,25,13,20},
 {-1,1,1,23,28,14,28},{-1,1,3,23,31,17,38},
}) do
 draw(cloth,table.unpack(vertical[i],2))
end -- 41-45
-- Reversal during flight, keeping the airborne arc.
for i,cloth in ipairs({{0,2,1,21,25,17,31},{0,3,1,21,24,14,29},{0,4,1,20,23,11,28}}) do
 draw(cloth,table.unpack(travelling[i+6],2))
end -- 46-48
-- Low ceiling. Arrest the wrist below the head. Fold the legs in place.
draw({2,1,2,24,31,19,39},{38,25,43,21},{30,26,25,30},
 {36,46,40,37,'trail'},{26,47,31,39,'trail'})
draw({1,1,0,22,27,16,35},{39,25,45,22},{29,25,23,29},
 {38,44,42,35,'trail'},{25,44,32,39,'trail'})
draw({0,1,-1,19,23,12,29},{40,24,47,23},{28,25,21,29},
 {38,46,42,36,'skim'},{25,43,33,39,'trail'})
-- Walk off the lip via a running scissor, passing the near leg under the hips.
draw({0,3,0,21,23,10,28},{34,27,40,24},{33,26,37,30},
 {23,43,32,40,'hang'},{43,48,42,37,'reach'})
draw({0,3,0,20,22,9,26},{32,27,37,28},{36,27,42,26},
 {31,45,41,37,'trail'},{37,48,40,38,'skim'})
draw({0,3,-1,18,20,8,23},{29,26,25,30},{40,26,46,23},
 {40,45,44,35,'air'},{28,46,35,39,'trail'})
-- Isolated Land into D starts in the original Fall, with the near hand
-- leading. Swing it across the chest above the vial while the far hand
-- passes behind the belt. Keep the legs and cloth of cells 31 and 32.
local function swing(i,near,far)
 local key=travelling[i]
 draw(key[1],near,far,key[4],key[5])
end
swing(13,{39,24,45,25},{30,26,25,31}) -- 55
swing(13,{35,26,40,26},{32,26,30,31})
swing(13,{30,26,35,25},{37,27,37,30})
swing(14,{27,24,29,23},{39,26,42,29})
swing(14,{27,24,24,26},{40,26,46,27}) -- 59
return s
