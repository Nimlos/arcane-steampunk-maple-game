-- Glasswater station terrain: one static 1280x368 orthographic surface.
-- World origin (0,0), draw at (0,-62), parallax 1. No pipe or supports.
local s=px.sprite{w=1280,h=368,palette=require('palette')}
local curves=require('arcane.curves')
local c=s:cel('terrain',1)
s:tag('Static',1,1)
s:duration(1,1000)
local function hash(x,y) return (x*37+y*71+x*y*3)%97 end
-- Shared irregular stone tile, lit on the upper left. Tiles are assembled
-- here because the scene renderer consumes a complete surface, not an atlas.
local function stone(x,y,w,h,seed)
 local cut=2+seed%3
 local tone=seed%4==0 and 'iron_d' or 'pants'
 c:poly({{x+cut,y},{x+w-4,y},{x+w-1,y+3},{x+w-2,y+h-4},
  {x+w-5,y+h-1},{x+2,y+h-2},{x,y+5}},tone)
 c:poly({{x+2,y+5},{x+cut,y+1},{x+w-5,y+1},{x+w-9,y+3},
  {x+7,y+4},{x+3,y+h-8}},seed%3==0 and 'iron_d' or 'pants_l')
 c:path({{x+3,y+h-3},{x+w-5,y+h-2},{x+w-2,y+h-5}},'pants_d',false)
 if seed%3==0 then
  c:path({{x+w-9,y+4},{x+w-12,y+8},{x+w-10,y+11}},'pants_d',false)
 end
 if seed%4==0 then c:line(x+cut+1,y+1,x+cut+5,y+1,'iron') end
end
local function root(x,y,length,side)
 local path=curves.cubic({x,y},{x-3,y+10},{x+side*12,y+length-8},{x+side*16,y+length},24)
 c:path(path,'leather_d',false)
 c:path(curves.cubic({x-1,y},{x-4,y+10},{x+side*12-1,y+length-8},{x+side*16-1,y+length},24),'leather_l',false)
 c:path({{x+side*3,y+12},{x-side*6,y+20},{x-side*9,y+28}},'brass_d',false)
 c:path({{x+side*10,y+length-12},{x+side*19,y+length-11},{x+side*24,y+length-6}},'leather',false)
end
local function rim(x,y,w,depth)
 c:fill(x,y,w,1,'brass_l')
 c:fill(x,y+1,w,3,'brass')
 c:fill(x,y+4,w,3,'brass_d')
 c:line(x,y+7,x+w-1,y+7,'outline')
 for u=x+2,x+w-4,5 do
  local n=hash(u,y)
  c:line(u,y+1,u+2,y+1,n%3==0 and 'linen_l' or 'brass_l')
  c:line(u+1,y+2,u+1,y+4+n%3,'brass_d')
  if n%4==0 then
   c:path({{u,y+5},{u-1,y+8},{u+1,y+10}},'brass',false)
  end
 end
 -- Small attached moss fans hang into the face; never above the collision top.
 for u=x+9,x+w-12,31 do
  local n=hash(u,y)
  local drop=math.min(depth-3,8+n%9)
  c:path({{u,y+5},{u+2,y+drop},{u-1,y+drop+1}},'brass_d',false)
  for j=7,drop-1,3 do
   c:line(u,j+y,u-3,j+y-1,'brass')
   c:line(u+1,j+y+1,u+4,j+y,'brass_d')
  end
 end
end
local function surface(x,y,w,h,grassy)
 c:fill(x,y,w,h,'outline')
 -- Staggered widths avoid a repeated rectangular brick pattern.
 local row=0
 local v=y+1
 while v<y+h do
  local rh=({17,24,18,23})[row%4+1]
  local u=x-((row%2)*13)
  while u<x+w do
   local n=hash(u,v)
   local tw=23+n%17
   stone(u,v,tw,rh-1,n)
   u=u+tw
  end
  row=row+1
  v=v+rh
 end
 if h>=64 and grassy then
  for u=x+38,x+w-35,91 do root(u,y+5,35+hash(u,y)%24,hash(u,y)%2==0 and 1 or -1) end
 end
 if grassy then rim(x,y,w,h) end
 -- Clip procedural tile overhangs to this rectangle before assembling.
end
-- Each patch is drawn on its own cel so clipping cannot erase other patches.
local function patch(name,x,y,w,h,grassy)
 c=s:cel(name,1)
 surface(x,y,w,h,grassy)
 c:map(function(u,v,color)
  if u<x or u>=x+w or v<y or v>=y+h then return false end
  return color
 end)
 -- Continuous dark vertical boundary on exposed cut faces.
 c:line(x,y+8,x,y+h-1,'outline')
 c:line(x+w-1,y+7,x+w-1,y+h-1,'outline')
end
patch('west-ground',0,288,560,80,true)
patch('east-ground',880,288,400,80,true)
patch('step',352,256,48,32,true)
patch('spring-ledge',1024,192,240,16,true)
patch('west-boundary',0,0,16,368,false)
patch('east-boundary',1264,0,16,368,false)
return s
