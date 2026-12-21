-- First Crossing Traveller, facing right on a 64x64 canvas, floor at 56.
-- In-between drawings for play. Work in joint space before rasterisation.
-- Use the profile, layer order, materials and relaxed keys of motion.lua.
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
 local c=s:cel('back',frame)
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
 arm(false)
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
 -- Export both legs together for moving attacks.
 c=s:cel('legs',frame)
 pose.leg(c,false,31,29+b,farLeg,56)
 pose.leg(c,true,33,29+b,nearLeg,56)
 c=s:cel('front',frame)
 p('ink',32+lean,14+b,35+lean,14+b,35+lean,17+b,37+lean,19+b,36+round(lean/2),23+b,35,27+b,36,31+b,
   30,30+b,29,25+b,30,18+b)
 r('skin_d',33+lean,15+b,2,3)
 p('sand',32+lean,18+b,35+lean,18+b,36+lean,20+b,34,27+b,31,26+b)
 line('milk',35+lean,19+b,35+round(lean/2),22+b)
 p('indigo',30+lean,18+b,32+lean,18+b,33,26+b,30,31+b,28,33+b,30,25+b)
 line('leather',31+lean,18+b,35,25+b)
 r('ink',29,26+b,7,2);r('hide',30,26+b,5,1);d('sun',34,26+b)
 dx=lean+1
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
 arm(true)
 dx=lean
 p('ink',28,16+b,33,17+b,36,16+b,36,19+b,32,19+b,27,21+b,29,18+b)
 p('shade',29,17+b,34,18+b,35,17+b,34,19+b,28,20+b)
 line('milk',29,17+b,33,18+b);line('linen_l',28,19+b,32,18+b)
 d('sail',35,17+b)
 r('brass',33,18+b,2,2);d('sun',33,18+b);d('lilac',34,18+b)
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

-- Round only after sampling. A tangent shared by adjacent spans keeps a
-- swinging limb moving through the key, slowing as it changes direction.
local function tangent(a,b)
 if a*b<=0 then return 0 end
 return 2*a*b/(a+b)
end
local function curve(a,b,c,d,t)
 local u=1-t
 return round(b+(c-b)*t*t*(3-2*t)+u*t*(u*tangent(b-a,c-b)-t*tangent(c-b,d-c)))
end
local function sample(keys,q,loop)
 local i=math.floor(q)
 local function at(j)
  return keys[loop and j%#keys+1 or math.max(1,math.min(#keys,j+1))]
 end
 local a,b,c,d=at(i-1),at(i),at(i+1),at(i+2)
 local result={}
 for j,v in ipairs(b) do
  if type(v)=='number' then result[j]=curve(a[j],v,c[j],d[j],q-i)
  else result[j]=q-i<0.5 and v or c[j] end
 end
 return result
end
local function clip(name,n,ms,make)
 local first=count+1
 for t=0,n-1 do
  draw(make(t))
  s:duration(count,round((t+1)*ms)-round(t*ms))
 end
 s:tag(name,first,count)
end

-- Travel in whole pixels, measured from the instant of heel contact.
-- The support slides back *exactly* as far as the host moves forward.
-- Do not ease the planted toe as it rolls up off the ground.
local function runLeg(x)
 x=x%72
 local leg=sample(relaxedLegs,x/6,true)
 if x<=19 then
  leg[1]=40-x
  leg[5]=x<=8 and 'flat' or x<=13 and 'toe1' or x<=15 and 'toe2' or 'push'
  if x<=8 then leg[2]=52 end
 elseif x<27 then
  leg[2]=math.min(48,leg[2])
  leg[5]='trail'
 elseif x>=63 then
  leg[2]=math.min(51,leg[2])
  leg[5]='reach'
 end
 return leg
end
local function runArm(x,shoulder)
 local a=sample(relaxedArms,x/6,true)
 a[1],a[3]=shoulder+a[1],shoulder+a[3]
 return a
end
local function dip(x)
 return round(math.sin(x*math.pi/18)*1.15)
end
local function run(x)
 local body={dip(x),3,dip(x-12),21+dip(x-6),24+dip(x-12),11,30+dip(x-18)}
 return body,runArm(x,34),runArm(x+36,38),runLeg(x),runLeg(x+36)
end
clip('Run',72,1000/150,run)

-- The walk rolls from heel to toe without an airborne beat. Open the
-- arm swing below the satchel and let the mantle drift once per stride.
local walking={
 {40,52,37,40,'heel'}, {37,52,38,41,'flat'},
 {34,52,37,41,'flat'}, {31,52,35,41,'flat'},
 {28,51,33,40,'toe1'}, {25,49,31,40,'push'},
 {22,48,30,40,'push'}, {23,46,33,40,'trail'},
 {26,45,37,39,'trail'}, {35,46,41,38,'skim'},
 {40,49,40,39,'reach'}, {42,51,38,40,'reach'},
}
local swing={
 {29,26,26,30},{29,26,26,31},{30,26,28,32},{31,26,31,33},
 {33,26,35,32},{35,26,38,31},{36,26,40,29},{35,26,40,29},
 {34,26,38,30},{33,26,35,31},{31,26,31,33},{30,26,28,32},
}
local function walkLeg(x)
 x=x%36
 local leg=sample(walking,x/3,true)
 if x<=18 then
  leg[1]=40-x
  leg[5]=x<2 and 'heel' or x<=10 and 'flat' or x<14 and 'toe1' or 'push'
  if x<=10 then leg[2]=52 end
 elseif x>=34 then leg[2],leg[5]=51,'reach' end
 return leg
end
clip('Walk',36,1000/60,function(x)
 local q=x/3
 local h=math.pi*x/18
 local b=round(math.sin(h*2+0.4)*0.85)
 local m=round(math.sin(h-0.8))
 local body={b,0,m,22+dip(2*x-5),27+m,14+round(math.sin(h)*2),34+round(2*math.sin(h-1))}
 return body,sample(swing,q,true),sample(swing,q+6,true),walkLeg(x),walkLeg(x+18),{21,27+m,22,32+m}
end)

-- Drive and landing join the exact support of D by pixel 18.
-- Arms open on the push. On landing the high hem follows the shoulder
-- down, then unfurls behind the satchel while the knee straightens.
local drive={
 {2,3,0,23,27,17,35},{2,5,0,24,28,16,36},
 {1,4,1,23,27,13,35},{0,3,1,22,25,11,30},
}
local catch={
 {3,4,-3,19,14,10,12},{3,4,-2,23,18,10,14},
 {2,3,0,24,24,11,23},{0,3,1,22,25,11,30},
}
local function firstStep(land)
 return function(x)
  local q=x/6
  local body=sample(land and catch or drive,q)
  local near=runLeg(x)
  near[3]=near[3]+math.max(0,body[1]-1)
  near[4]=near[4]+math.max(0,body[1]-1)
  if land then
   return body,sample({{27,25,23,30},{28,26,26,31},{31,27,32,30},runArm(18,34)},q),
    sample({{41,25,47,26},{40,26,46,24},{38,27,44,24},runArm(54,38)},q),near,runLeg(x+36)
  end
  local far=sample({{27,49,32,41,'push'},{24,46,34,42,'trail'},
   {30,45,39,40,'trail'},runLeg(54)},q)
  if x>1 and x<9 then far[5]='trail' end
  local fold=x<13 and sample({{23,27,25,33},{22,28,24,34},{20,27,22,32}},q)
  return body,sample({{32,26,35,31},{29,25,32,27},{30,27,35,29},runArm(18,34)},q),
   sample({{36,26,38,31},{41,27,46,24},{40,28,45,24},runArm(54,38)},q),near,far,fold
 end
end
clip('Drive',18,1000/150,firstStep(false))
clip('Recover',18,1000/150,firstStep(true))

-- The direction changes immediately. The mantle continues on the old
-- side, passes behind the hips, opens and finally stretches out. Keep
-- every phase available so the boots never have to skip into a fixed pose.
local turn={
 {0,-1,22,26,45,30,39,24,37,31},
 {1,0,23,28,24,37,26,28,28,34},
 {3,1,22,26,14,34,21,26,22,32},
}
for i,t in ipairs(turn) do
 clip('Turn'..i,72,1000/150,function(x)
  local body,a,b,near,far=run(x)
  local lean,hair,u,m,tip,y,j,l,h,z=table.unpack(t)
  body={body[1],lean,hair,u,m,tip,y}
  return body,a,b,near,far,{j,l,h,z}
 end)
end

-- Rows below follow the key poses in motion/play/air.lua. Each part
-- travels on its own curve. Preserve sharp launch and contact changes.
local function between(keys,q)
 local result={}
 for part=1,5 do
  local track={}
  for i,key in ipairs(keys) do track[i]=key[part] end
  result[part]=sample(track,q)
 end
 return result
end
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
 {{ 3,4,-3,19,14,10,12},{27,25,23,30},{41,25,47,26},{40,52,42,42,'flat'}, {22,44,33,42,'hang'}},
}
-- Air ticks 0..18 rise, 19..39 fall. Ease through the apex. Reach
-- out for the landing without compressing until actual ground contact.
local function jump(keys)
 return function(t)
  local q
  if t<3 then q=t
  elseif t<18 then q=3+(t-3)/3
  elseif t<20 then q=8+(t-18)/2
  else q=9+(t-20)*4/19 end
  local row=between(keys,q)
  -- At the end of a vertical drop level the boot progressively. The
  -- shorter sole of the flat roll would otherwise lift two pixels.
  if keys==vertical and t>=30 then
   row[4][2]=math.min(51,48+t-30)
   row[4][5]=t<32 and 'skim' or 'air'
  end
  if t>0 then
   for i=4,5 do
    local leg=row[i]
    if leg[5]=='trail' or leg[5]=='hang' then leg[2]=math.min(48,leg[2]) end
    if leg[5]=='skim' then leg[2]=math.min(49,leg[2]) end
   end
  end
  return table.unpack(row)
 end
end
clip('Jump',40,1000/60,jump(vertical))
clip('Leap',40,1000/60,jump(travelling))

-- Neutral landing and release after a travelling jump. On the latter
-- bring the rear foot through first, then step the leading boot back.
local rest={{0,0,0,22,27,17,34},{32,26,35,31},{35,26,36,31},
 {35,52,35,41,'flat'},{28,52,31,40,'flat'}}
local function land(keys)
 return function(t)
  local q=t<3 and t/3 or 1+(t-3)/4
  local row=between(keys,q)
  if keys[1]==travelling[15] and t>=4 and t<=6 then row[5][5]='toe2' end
  return table.unpack(row)
 end
end
clip('Land',15,1000/60,land({vertical[15],vertical[16],vertical[17],vertical[18],rest}))
clip('BrakeLeap',15,1000/60,land({travelling[15],
 {{6,4,-3,24,18,11,13},{28,26,25,28},{40,26,45,26},{40,52,43,44,'flat'},{25,49,34,44,'push'}},
 {{3,2,0,25,26,12,23},{31,27,31,30},{38,26,41,29},{39,50,42,42,'air'},{28,52,34,43,'flat'}},
 vertical[18],rest}))

-- Catch with one foot, lower the other heel, then unfold to the idle
-- silhouette. The last two beats belong to the cloth, not the knees.
local function brake(keys)
 return function(t)
  local q=t/2.5
  local row=between(keys,q)
  if t>=5 then row[6]=sample({{21,26,22,32},{24,27,25,33},{24,27,26,33}},q-2) end
  return table.unpack(row)
 end
end
local settle={{1,0,1,23,27,18,35},{32,26,35,31},{35,26,37,31},
 {35,52,36,41,'flat'},{28,52,32,41,'flat'}}
clip('Catch',11,1000/60,brake({
 {{1,1,-1,20,22,11,27},{28,24,30,26},{38,26,43,26},{35,52,39,41,'flat'},{23,47,30,40,'trail'}},
 {{3,2,-1,22,23,12,28},{31,26,36,30},{37,27,42,27},{35,52,40,43,'flat'},{25,49,33,42,'push'}},
 {{2,1,0,24,26,15,32},{31,27,35,32},{36,26,39,30},{35,52,38,42,'flat'},{27,50,33,41,'toe2'}},
 settle,rest}))
clip('Block',11,1000/60,brake({
 {{2,2,-1,22,23,10,28},{34,27,41,25},{31,25,34,30},{34,51,40,41,'air'},{28,51,35,41,'toe1'}},
 {{3,1,-1,23,24,12,30},{33,26,39,27},{32,25,35,31},{35,52,40,43,'flat'},{28,52,35,42,'flat'}},
 {{2,0,0,24,26,15,33},{32,27,37,30},{34,25,36,31},{35,52,39,42,'flat'},{28,52,33,41,'flat'}},
 settle,rest}))
-- Quick release. Lift the toe, tuck the knee, and set the foot down.
clip('Tap',8,1000/60,function(t)
 local keys={
  {{2,3,0,23,26,13,32},{32,27,37,29},{37,27,42,25},{30,49,39,41,'hang'},{28,52,30,42,'flat'}},
  {{2,3,0,23,26,13,32},{32,27,37,29},{37,27,42,25},{33,47,39,41,'hang'},{28,52,30,42,'flat'}},
  {{2,2,0,24,26,15,34},{33,27,37,30},{36,27,40,29},{34,48,40,41,'skim'},{28,52,31,42,'flat'}},
  settle,rest}
 local row=between(keys,t<2 and t or 2+(t-2)*0.4)
 if t>=2 then row[6]=sample({{22,26,23,31},{24,27,25,33}},(t-2)/4) end
 return table.unpack(row)
end)
return s
