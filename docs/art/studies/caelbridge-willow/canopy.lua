-- Caelbridge spring willow, 144x128. Root socket (96,114), 2x at Landing
-- and Reedbank. Geometry and resting pose from glasswater-spring-willow.
local frames=40
local s=px.sprite{w=144,h=128,frames=frames,palette=require('palette')}
local curves=require('arcane.curves')
local function curve(c,a,b,d,e,col,width)
 for _,p in ipairs(curves.cubic(a,b,d,e,64)) do
  if width and width>1 then c:circle(p[1],p[2],width/2,col,true)
  else c:px(p[1],p[2],col) end
 end
end
local strands={
 {9,20,45,-4},{16,12,53,-5},{23,9,24,-3},{30,5,15,-3},
 {38,4,13,-2},{46,5,13,-4},{54,8,26,-2},{62,4,12,-2},
 {70,3,10,1},{77,5,25,-1},{85,7,17,3},{96,7,26,2},
 {105,11,11,3},{114,16,24,4},{123,22,44,3},{133,29,30,2},
 {35,29,40,-8},{49,29,29,-5},{65,37,29,-3},{108,34,36,4},
 {121,34,43,3}}

-- The gust crosses the crown left to right. Lower leaves respond later
-- and travel further. The outermost left frond has no room to recoil.
local function pulse(t,duration)
 if t<=0 or t>=duration then return 0 end
 return math.sin(math.pi*t/duration)^2
end

local function curtain(c,v,i,rear,frame)
 local x,y,len,bend=table.unpack(v)
 local arrival=x/26+(i%3)*.35
 local function sway(depth)
  local t=frame+3-arrival-depth/21
  local wind=4.2*pulse(t,21)-math.min(1.7,(x-9)*.2)*pulse(t-21,15)
  return math.floor(.5+wind*depth/50)
 end
 if rear then x,y,len=x+2,y+2,len+3 end
 local stem=curves.cubic({x,y},{x+bend,y+len*.28},{x+bend-2,y+len*.78},{x+bend,y+len},32)
 for _,p in ipairs(stem) do p[1]=p[1]+sway(p[2]-y) end
 c:path(stem,'brass_d',false)
 for j=0,math.floor((len-4)/6) do
  local t=(j*6+2)/len
  local cx=math.floor(x+bend*t-1.6*math.sin(t*math.pi))
  local cy=y+j*6+2+((i+j*2)%3-1)
  cx=cx+sway(cy+2-y)
  local side=((j+i)%2==0) and -1 or 1
  local shade=rear and 'brass_d' or ((i+j)%3==0 and 'brass' or 'brass_l')
  local reach=((i+j)%3==0) and 3 or 2
  c:poly({{cx,cy},{cx+side*reach,cy-2},{cx+side*reach,cy+2},{cx+side,cy+6}},shade)
  c:line(cx+side,cy+1,cx+side,cy+4,rear and 'leather' or 'brass')
  if not rear and (i+j)%4==0 then c:px(cx+side*3,cy-1,'linen_l') end
 end
end

local function tree(wood,root)
 wood:poly({{87,110},{90,94},{87,80},{82,64},{78,48},{67,35},{52,28},{32,29},{18,34},{24,27},{43,21},{60,23},{70,27},{66,17},{54,10},{47,8},{54,6},{68,12},{78,25},{87,37},{99,29},{111,26},{125,29},{116,30},{104,34},{91,46},{91,62},{95,79},{94,95},{99,108},{109,117},{100,119},{95,115},{89,119},{76,120},{83,115}},'outline')
 wood:poly({{86,109},{92,96},{89,79},{84,62},{80,47},{68,32},{52,26},{34,27},{45,23},{61,25},{73,31},{69,19},{57,10},{66,14},{78,29},{86,41},{99,32},{111,29},{103,33},{89,46},{89,64},{93,80},{92,97},{97,110},{103,116},{96,112},{87,116},{81,118}},'leather_d')
 wood:poly({{87,108},{89,97},{87,81},{82,64},{78,47},{68,35},{55,29},{69,32},{81,44},{86,62},{89,80},{91,96}},'leather')
 wood:path({{85,106},{87,96},{85,81},{81,68}},'leather_l',false)
 wood:path({{79,47},{70,37},{60,32},{49,29}},'leather_l',false)
 wood:path({{77,29},{70,21},{67,17}},'leather_l',false)
 wood:path({{91,44},{101,35},{110,32}},'leather',false)
 -- Connected dark boughs remain visible between irregular leaf curtains.
 curve(wood,{68,29},{54,12},{28,12},{12,24},'outline',4)
 curve(wood,{68,28},{54,11},{28,11},{12,23},'leather_d',2)
 curve(wood,{81,36},{88,16},{113,14},{133,29},'outline',4)
 curve(wood,{81,35},{88,15},{113,13},{133,28},'leather_d',2)
 curve(wood,{73,25},{79,9},{86,8},{96,9},'leather_d',2)
 curve(wood,{36,23},{34,16},{38,8},{44,5},'leather',2)
 curve(root,{88,83},{95,97},{87,104},{96,114},'coat_d',3)
 curve(root,{88,86},{94,99},{90,106},{96,114},'coat_l',1)
 curve(root,{91,104},{86,111},{83,115},{77,119},'coat',2)
 curve(root,{95,110},{102,110},{103,115},{109,117},'coat',2)
 root:px(95,113,'linen_l')
 root:px(96,114,'coat_l')
end

s:tag('Canopy',1,frames)
for f=1,frames do
 local back=s:cel('rear-leaves',f)
 local wood=s:cel('branching-trunk',f)
 local leaf=s:cel('sunlit-leaves',f)
 local root=s:cel('violet-root-veins',f)
 tree(wood,root)
 for i,v in ipairs(strands) do
  curtain(back,v,i,true,f-1)
  curtain(leaf,v,i,false,f-1)
 end
 s:duration(f,100)
end
return s
