-- Glasswater station terrain: one static 1280x368 orthographic surface.
-- World origin (0,0), draw at (0,-62), parallax 1. No pipe or supports.
local s=px.sprite{w=1280,h=368,palette=require('palette')}
local curves=require('arcane.curves')
local c=s:cel('terrain',1)
s:tag('Static',1,1)
s:duration(1,1000)
local function hash(x,y) return (x*37+y*71+x*y*3)%97 end
-- Rounded tapered root trunks with unequal curved forks.
local function root(x,y,length,side)
 local function limb(points,width)
  local path=curves.cubic(points[1],points[2],points[3],points[4],40)
  for i,q in ipairs(path) do
   local r=math.max(0,math.floor(width*(1-(i-1)/#path)))
   c:circle(q[1],q[2],r,'leather_d',true)
   if r>0 then c:circle(q[1]-1,q[2]-1,math.max(0,r-1),'leather',true) end
  end
  for i=1,#path-7 do
   local q=path[i]
   c:px(q[1]-1,q[2]-1,'leather_l')
  end
 end
 local function P(dx,dy) return {x+side*dx,y+dy} end
 limb({P(0,0),P(-8,14),P(4,23),P(19,length)},3.8)
 limb({P(-2,12),P(-13,19),P(-20,17),P(-32,34)},2.5)
 limb({P(-16,22),P(-26,24),P(-33,23),P(-41,29)},1.5)
 limb({P(-23,27),P(-20,35),P(-28,40),P(-29,46)},1.3)
 limb({P(2,25),P(19,24),P(24,16),P(36,21)},2.2)
 limb({P(20,23),P(25,28),P(32,27),P(40,34)},1.4)
 limb({P(9,length-16),P(2,length-7),P(-6,length-6),P(-10,length+5)},1.8)
 limb({P(15,length-7),P(25,length-4),P(23,length+3),P(30,length+9)},1.3)
end
local function rim(x,y,w,depth)
 -- Level collision edge, broken colour and broad leaf lobes below.
 for u=x,x+w-1 do
  local n=hash(math.floor(u/7),y)
  c:px(u,y,n%5==0 and 'brass_d' or (n%3==0 and 'brass_l' or 'brass'))
 end
 local u=x+2
 while u<x+w do
  local n=hash(u,y)
  local span=8+n%17
  local drop=math.min(depth-3,4+n%14)
  local lean=n%11-5
  c:poly({{u,y},{u+span,y},{u+span-2,y+3},
   {u+span+lean-5,y+drop-2},{u+span/2+lean,y+drop},
   {u+span/2-3,y+5},{u-2,y+3}},'brass_d')
  for j=0,span-2,3 do
   local k=hash(u+j,y+3)
   local v=y+1+k%math.max(2,drop-2)
   local lx=u+j+math.floor(lean*(v-y)/drop)
   c:poly({{lx-2,v},{lx+1,v-1},{lx+3,v},{lx+1,v+2},{lx-1,v+2}},
    v<y+4 and 'brass' or 'brass_d')
   if k%3~=0 then c:line(lx-1,v,lx+1,v,'brass') end
   if v<y+4 and k%2==0 then c:line(lx-1,v,lx,v,'brass_l') end
  end
  c:line(u+1,y,u+math.floor(span/3),y,'brass_l')
  u=u+span+3+n%9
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
  local u=x+65
  while u<x+w-30 do
   local n=hash(u,y)
   root(u,y+3,44+n%16,n%2==0 and 1 or -1)
   u=u+155+n%55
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
