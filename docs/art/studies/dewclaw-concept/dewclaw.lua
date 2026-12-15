-- Dewclaw: original organic freshwater crab, left-facing 64x64 study.
-- Root (32,56); soles y55. Walk host advances -2 px per pose.
local s=px.sprite{w=64,h=64,palette=require('palette')}
local curves=require('arcane.curves')
local function draw(f,q)
 local c=s:cel('crab',f)
 local dx,b,tip,flat=q.dx or 0,q.b or 0,q.tip or 0,q.flat or 0
 local function p(col,...)
  local a,t={...},{}; for j=1,#a,2 do t[#t+1]={a[j]+dx,a[j+1]+b} end
  c:poly(t,col)
 end
 local function l(col,x,y,X,Y)c:line(x+dx,y+b,X+dx,Y+b,col)end
 local function r(col,x,y,w,h)c:fill(x+dx,y+b,w,h,col)end
 -- Alternating tripods. Local +2 px stance cancels host travel.
 local function leg(x,near,phase)
  local tx,ty=x+(near and -3 or 2),55
  if phase then
   local k=(phase+(near and 0 or 4))%8
   if k<4 then tx=x-5+2*k else
    tx=x+({2,0,-3,-5})[k-3];ty=({53,51,52,54})[k-3]
   end
  end
  if q.dead then tx=x+(near and -6 or 5);ty=55 end
  local hx,hy=x+dx,47+b
  local kx,ky=x+(near and -4 or 4)+dx,49+b
  c:poly({{hx-2,hy-1},{hx+2,hy},{kx+2,ky},{tx+1,ty-1},{tx,ty},{kx-1,ky+1}},'outline')
  c:line(hx,hy,kx,ky,near and 'hair_l' or 'hair')
  c:line(kx,ky,tx,ty-1,near and 'brass' or 'leather')
  if near then c:px(kx,ky,'brass_l') end
 end
 for _,x in ipairs({25,35,45}) do leg(x,false,q.phase) end
 p('outline',23,43,29,40,44,40,49,44,46,49,29,50,23,47)
 p('leather',25,44,43,43,46,46,42,49,29,48)
 p('brass',25,44,31,43,35,46,29,47)
 -- Back crescent and dark cup.
 p('outline',31,43,29,39,30,35,33,33,32,38,35,41,43,41,47,38,47,34,50,38,51,43,47,47,37,47)
 p('hair',31,39,31,36,32,36,33,40,38,43,45,42,48,38,48,36,50,40,49,44,45,46,36,45)
 l('brass_l',30,37,33,33);l('brass',48,36,50,40)
 -- Rounded liquid belly and recurved tip, deforming above a fixed cup.
 local function liquid(segments,col,outline)
  local points=curves.contour(segments,16)
  for _,pt in ipairs(points)do
   local height=math.max(0,43-pt[2])/15
   pt[1]=math.floor(pt[1]+tip*height+0.5)+dx
   pt[2]=math.floor(43-(43-pt[2])*(15-flat)/15+0.5)+b
  end
  if outline then c:poly(points,col);c:path(points,'outline',true)
  else c:path(points,col,false) end
 end
 liquid({
  {{35,43},{31,40},{33,36},{37,35}},
  {{37,35},{41,34},{44,31},{42,28}},
  {{42,28},{41,26},{38,27},{39,29}},
  {{39,29},{36,29},{37,25},{40,26}},
  {{40,26},{45,26},{45,31},{45,34}},
  {{45,34},{45,36},{46,37},{46,38}},
  {{46,38},{48,44},{39,46},{35,43}},
 },'coat_d',true)
 -- Curved reflections describe volume without a triangular fill.
 liquid({{{34,39},{34,43},{43,45},{45,39}}},'coat')
 liquid({{{35,40},{36,43},{42,43},{44,40}}},'coat_l')
 liquid({{{37,41},{40,42},{42,40},{41,39}}},'coat')
 liquid({{{35,37},{35,36},{37,35},{37,35}}},'linen_l')
 liquid({{{35,38},{35,38},{35,38},{35,38}}},'rune_l')
 liquid({{{38,27},{41,25},{44,29},{43,32}}},'coat_l')
 liquid({{{43,33},{42,35},{40,36},{39,36}}},'coat')
 p('hair_l',30,42,36,44,43,44,48,41,47,44,43,46,35,46)
 l('brass_l',31,42,37,44);l('brass',38,44,43,44);l('brass_l',44,43,47,41)
 -- Carapace: two broad lit facets and one chip.
 p('outline',22,42,28,40,33,41,39,43,42,46,35,48,29,47,24,48,21,45)
 p('hair_l',23,42,28,41,33,42,38,43,40,45,35,46,29,45,24,46)
 p('skin_d',24,42,28,41,33,42,30,44,24,44)
 l('brass_l',23,43,27,42);l('brass',30,44,35,46)
 r('linen',33,42,2,1);r('skin_l',34,43,1,1)
 for _,x in ipairs({25,35,45}) do leg(x,true,q.phase) end
 p('outline',24,46,27,48,25,51,23,52,24,49,21,50,22,47)
 l('brass',23,47,25,48)
 local ey=q.wince and 2 or 0
 l('outline',23,43,21,38+ey);l('brass',24,42,22,38+ey)
 l('outline',28,42,28,37+ey);l('brass',27,42,27,37+ey)
 for _,e in ipairs({{21,37+ey},{27,36+ey}})do
  c:ellipse(e[1]+dx,e[2]+b,2,2,'outline',true)
  if q.wince then l('brass',e[1]-1,e[2],e[1]+1,e[2])
  else r('brass',e[1],e[2],1,2);r('linen_l',e[1]-1,e[2]-1,1,1) end
 end
 l('hair',22,41,17,37+(q.antenna or 0));l('hair',17,37+(q.antenna or 0),13,37+(q.antenna or 0))
 p('outline',22,44,22,48,18,50,16,47,18,44)
 p('hair_l',21,45,21,47,18,48,18,45)
 -- Open near pincer: transparent mouth, with stepped teeth.
 local oldb=b;b=b+(q.claw or 0)
 p('outline',19,43,16,41,12,41,8,43,6,45,9,44,11,45,12,44,15,45,16,47,15,49,12,50,10,49,9,50,6,49,7,51,11,53,16,53,20,50,21,46)
 p('hair_l',18,43,15,42,11,42,8,44,11,43,14,43,17,45,18,48,15,51,11,51,8,50,11,52,16,52,19,49,20,46)
 p('skin_d',11,42,15,42,17,43,15,44,12,43,8,44)
 l('brass_l',8,44,11,42);l('brass',12,42,15,42)
 l('brass',9,51,13,52);r('linen',17,44,1,2)
 b=oldb
end
local f=0
local function frame(q,ms)f=f+1;draw(f,q);s:duration(f,ms)end
for _,q in ipairs({{},{tip=1},{b=-1,tip=1,antenna=-1},{b=-1,antenna=-1},{b=-1,tip=-1},{tip=-1},{flat=1},{}})do frame(q,150)end
s:tag('Idle',1,f)
for i=0,7 do frame({phase=i,b=(i==2 or i==6) and -1 or 0,tip=({0,1,2,2,1,0,-1,-1})[i+1],antenna=(i%4<2) and 0 or -1},65)end
s:tag('Walk',9,f)
for i,q in ipairs({{wince=true,claw=1,flat=2},{dx=2,b=1,wince=true,claw=1,tip=-2,flat=3},{dx=2,b=1,wince=true,flat=3,tip=2},{dx=1,wince=true,tip=2,flat=1},{tip=1},{}})do frame(q,({50,70,90,90,100,150})[i])end
s:tag('Hurt',17,f)
for i,q in ipairs({{wince=true,flat=2,claw=1},{dx=1,b=1,wince=true,flat=3,tip=2},{b=2,wince=true,flat=4,dead=true},{b=3,claw=-1,wince=true,flat=5,dead=true},{b=3,claw=-1,wince=true,flat=6,dead=true},{b=3,claw=-1,wince=true,flat=6,dead=true}})do frame(q,({60,80,100,140,200,600})[i])end
s:tag('Defeat',23,f)
return s
