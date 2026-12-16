-- Glasswater station terrain: one static 1280x368 orthographic surface.
-- World origin (0,0), draw at (0,-62), parallax 1. No pipe or supports.
local s=px.sprite{w=1280,h=368,palette=require('palette')}
local curves=require('arcane.curves')
local c=s:cel('terrain',1)
s:tag('Static',1,1)
s:duration(1,1000)
local function hash(x,y) return (x*37+y*71+x*y*3)%97 end
local function root(x,y,length,side)
 local path=curves.cubic({x,y},{x-3,y+10},{x+side*12,y+length-8},{x+side*16,y+length},24)
 c:path(path,'leather_d',false)
 c:path(curves.cubic({x-1,y},{x-4,y+10},{x+side*12-1,y+length-8},{x+side*16-1,y+length},24),'leather_l',false)
  c:path({{x+side*3,y+12},{x-side*6,y+20},{x-side*(9+length%13),y+28+length%9}},'leather_l',false)
 c:path({{x+side*10,y+length-12},{x+side*19,y+length-11},{x+side*24,y+length-6}},'leather',false)
 c:path({{x-side*6,y+20},{x-side*14,y+23},{x-side*19,y+33}},'leather_l',false)
 c:path({{x+side*12,y+length-8},{x+side*6,y+length+1},{x+side*8,y+length+8}},'leather',false)
 c:path({{x+side*19,y+length-11},{x+side*23,y+length-19},{x+side*30,y+length-23}},'leather_l',false)
end
local function rim(x,y,w,depth)
 for u=x,x+w-1 do
  local n=hash(math.floor(u/3),y)
  local drop=2+n%6
  c:line(u,y,u,y+drop,'brass_d')
  c:line(u,y,u,y+math.max(0,drop-3),n%3==0 and 'brass' or 'brass_l')
 end
 for u=x+2,x+w-4,5 do
  local n=hash(u,y)
  c:line(u,y+1,u+2,y+1,n%3==0 and 'linen_l' or 'brass_l')
  c:line(u+1,y+2,u+1,y+4+n%3,'brass_d')
  if n%4==0 then
   c:path({{u,y+5},{u-1,y+8},{u+1,y+10}},'brass',false)
  end
 end
 -- Small attached moss fans hang into the face; never above the collision top.
 local u=x+9
 while u<x+w-6 do
  local n=hash(u,y)
  local drop=math.min(depth-3,8+n%20)
  c:poly({{u-4,y+3},{u+5,y+2},{u+3,y+drop-4},{u,y+drop},{u-2,y+9}},'brass_d')
  c:path({{u,y+5},{u+2,y+drop},{u-1,y+drop+1}},'brass_d',false)
  for j=7,drop-1,3 do
   c:line(u,j+y,u-3,j+y-1,'brass')
   c:line(u+1,j+y+1,u+4,j+y,'brass_d')
  end
  u=u+12+n%23
 end
end
-- Jittered Voronoi fractures replace horizontal masonry courses.
local function rockfield(x,y,w,h)
 local seeds={}
 for v=y-16,y+h+24,22 do
  for u=x-20,x+w+24,26 do
   seeds[#seeds+1]={u+hash(u+13,v)%23,v+hash(u,v)%21,hash(u,v)}
  end
 end
 for i,a in ipairs(seeds) do
  local poly={{a[1]-45,a[2]-40},{a[1]+45,a[2]-40},{a[1]+45,a[2]+40},{a[1]-45,a[2]+40}}
  for j,b in ipairs(seeds) do
   local dx,dy=b[1]-a[1],b[2]-a[2]
   if i~=j and dx*dx+dy*dy<7500 then
    local limit=(b[1]^2+b[2]^2-a[1]^2-a[2]^2)/2
    local out={}
    for k,q in ipairs(poly) do
     local r=poly[k%#poly+1]
     local dq=q[1]*dx+q[2]*dy-limit
     local dr=r[1]*dx+r[2]*dy-limit
     if dq<=0 then out[#out+1]=q end
     if (dq<=0)~=(dr<=0) then
      local t=dq/(dq-dr)
      out[#out+1]={q[1]+t*(r[1]-q[1]),q[2]+t*(r[2]-q[2])}
     end
    end
    poly=out
   end
  end
  local points={}
  for _,q in ipairs(poly) do
   points[#points+1]={math.floor(a[1]+(q[1]-a[1])*0.9),math.floor(a[2]+(q[2]-a[2])*0.9)}
  end
  if #points>=3 then
   c:poly(points,a[3]%3==0 and 'iron_d' or 'pants')
   for k,q in ipairs(points) do
    local r=points[k%#points+1]
    local mx,my=(q[1]+r[1])/2,(q[2]+r[2])/2
    if my<a[2]-3 and mx<a[1]+5 then
     c:poly({q,r,{math.floor(mx+(a[1]-mx)*0.60),math.floor(my+(a[2]-my)*0.60)}},a[3]%4==0 and 'iron' or 'pants_l')
    elseif my>a[2]+4 then c:line(q[1],q[2],r[1],r[2],'pants_d') end
   end
  end
 end
end
local function surface(x,y,w,h,grassy)
 c:fill(x,y,w,h,'outline')
 rockfield(x,y,w,h)
 if h>=64 and grassy then
  local u=x+43
  while u<x+w-30 do
   local n=hash(u,y)
   root(u,y+3,25+n%35,n%2==0 and 1 or -1)
   u=u+49+n%45
  end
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
