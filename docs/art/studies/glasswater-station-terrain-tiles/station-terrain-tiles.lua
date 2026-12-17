-- Glasswater station. Static rock, with wind only in trailing plants.
-- Study-local light and vegetation colours, leaving the shared ramps intact.
local palette={table.unpack((require('palette')))}
for _,v in ipairs({
 {'peat','#373125'},{'moss_d','#495227'},{'moss','#77862b'},
 {'blade','#bac83b'},{'sun','#ffed82'},{'glint','#fff6c1'},
 {'shade','#25243b'},{'slate','#37354e'},{'dust','#86748a'},
 {'wet','#22304a'},{'pool','#344868'},{'waterlight','#547390'},
 {'bark','#d38b52'},{'petal','#bb83da'},
}) do palette[#palette+1]=v end
local function sheet() return px.sprite{w=1280,h=368,palette=palette} end
local s=sheet()
local curves=require('arcane.curves')
local motion=require('arcane.motion')
local terrain=s:cel('stone',1)
local c=sheet():cel('scratch',1)
local function hash(x,y)
 local n=(x*374761393+y*668265263+1447)&0xffffffff
 n=((n ~ (n >> 13))*1274126177)&0xffffffff
 return (n ~ (n >> 16))%997
end

-- Local control points let roots run along a seam, then vanish into it.
local function roots(x,y,side,branches)
 for _,b in ipairs(branches) do
  local function p(i) return {x+side*b[i],y+b[i+1]} end
  local path=curves.cubic(p(2),p(4),p(6),p(8),64)
  for i,q in ipairs(path) do
   local r=math.floor(b[1]*(1-(i-1)/#path))
   c:circle(q[1]+1,q[2]+1,r,'outline',true)
  end
  for i,q in ipairs(path) do
   local r=math.floor(b[1]*(1-(i-1)/#path))
   c:circle(q[1],q[2],r,'leather_d',true)
   if r>0 then c:circle(q[1]-1,q[2],r-1,'leather',true) end
   if i<49 then
    local lit=(i<13 or (i>21 and i<30)) and b[1]>1.7
    c:px(q[1]-r,q[2],lit and 'bark' or (i<32 and 'leather_l' or 'leather'))
   end
  end
  -- Secondary feeders pick up narrow streaks of light, tapering into cracks.
  if b[1]>=1.8 then
   local q=path[42]
   local sign=(b[8]>b[2] and -1 or 1)*side
   local u,v=q[1],q[2]
   local dy=9+hash(u,v)%10
   local tip={u+sign*11,v+dy}
   local fine=curves.cubic(q,{u+sign*6,v+3},{u+sign*3,v+dy-2},tip,24)
   c:path(fine,'leather_d',false)
   for j=1,16 do
    local p=fine[j]
    c:px(p[1]-1,p[2],j<7 and 'leather_l' or 'leather')
   end
   local fork=fine[13]
   c:line(fork[1],fork[2],fork[1]-sign*4,fork[2]+6,'leather')
  end
 end
end
local spreading={
 {3.6,0,2,-14,24,15,28,18,59},
 {2.3,-4,14,-13,28,-35,16,-44,36},
 {1.5,-25,23,-28,31,-22,35,-34,44},
 {1.5,-12,21,-4,34,-18,40,-15,51},
 {2.2,0,23,19,30,26,10,39,22},
 {1.6,17,23,22,32,36,29,39,39},
 {1.4,11,39,5,50,-7,43,-5,64},
 {1.3,17,51,25,61,31,53,35,63},
}
local trailing={
 {3,0,2,2,18,-28,11,-27,34},
 {1.8,-12,16,-23,10,-29,24,-39,19},
 {2,-6,12,8,27,6,37,23,42},
 {1.5,6,31,4,42,-5,42,-9,48},
 {1.4,-1,8,12,8,14,18,24,15},
}
local winding={
 {3.4,0,2,8,16,-14,22,-9,34},
 {2.3,-9,31,-6,42,18,40,16,61},
 {1.8,-7,22,-24,24,-33,33,-29,46},
 {1.3,-25,30,-31,30,-39,28,-43,36},
 {1.7,-8,28,2,33,24,17,28,13},
 {1.4,15,22,28,25,30,31,42,27},
 {1.3,1,42,0,55,-13,49,-17,62},
}
local function rim(x,y,w,h)
 local thin=h==16
 for u=x,x+w-1 do
  local n=hash(u,y)
  local tuft=hash(u//7,y)%4==0
  local drop=thin and 3 or 4+hash(u//4,y)%2+(tuft and n%4 or 0)
  c:line(u,y+drop,u,y+drop+1,'outline')
  c:line(u,y,u,y+drop-1,'moss_d')
  c:line(u,y,u,y+drop//2,'moss')
  c:line(u,y,u,y+n%2,'blade')
  c:px(u,y,n%5==0 and 'glint' or 'sun')
  if tuft and not thin then
   c:line(u,y+2,u-1,y+drop-2,n%2==0 and 'moss' or 'blade')
  end
 end
 for u=x+2,x+w-3,2 do
  local n=hash(u,13)
  c:line(u,y+1+n%2,u+1+n%2,y,n%4==0 and 'glint' or 'brass_l')
  if not thin and n%3==0 then c:px(u-1,y+3,'blade') end
 end
end

-- Broken rock faces, fine cracks and reflected light at the wet foot.
local function weather(x,y,w,h)
 for v=y,y+h-1 do
  for u=x,x+w-1 do
   local n=hash(u,v)
   local p=c:get(u,v)
   if v>y+59+hash(u//9,y)%9 then
    if p=='pants_d' then c:px(u,v,'wet')
    elseif p=='iron_d' then c:px(u,v,'pool') end
   elseif p=='pants' and hash(u//4,v//3)%4==0 then
    c:px(u,v,'slate')
   elseif p=='pants_l' and n%5==0 then
    c:px(u,v,'dust')
   elseif p=='pants_d' and n%4==0 then
    c:px(u,v,'shade')
   end
  end
 end
 for i=1,w//8 do
  local u=x+hash(i,x+33)%w
  local v=y+hash(i,y+37)%h
  if c:get(u,v)=='pants_d' or c:get(u,v)=='outline' then
   local sign=i%2==0 and 1 or -1
   c:path({{u,v},{u+4,v-3*sign},{u+6,v-3*sign},{u+10,v-7*sign}},'shade',false)
   c:line(u+1,v,u+3,v-2*sign,'pants_l')
  end
 end
end

-- Lichen blooms around damp fissures and the upper forks of exposed roots.
local function colony(x,y,r,flowers)
 for i=1,r*2 do
  local n=hash(i,x+y)
  local u=x+n%(2*r)-r
  local v=y+hash(x+i,y)%5-2+math.abs(u-x)//4
  c:line(u,v,u+2,v+2,'peat')
  c:line(u,v,u+1,v+1,'moss_d')
  c:px(u,v,n%3==0 and 'blade' or 'moss')
  if flowers and i%9==0 then
   c:line(u,v,u,v-2,'moss')
   c:line(u-1,v-3,u+1,v-3,'coat_l')
   c:px(u,v-4,'petal')
   c:px(u,v-3,'linen_l')
  end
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
   points[#points+1]={math.floor(a[1]+(q[1]-a[1])*0.96),math.floor(a[2]+(q[2]-a[2])*0.96)}
  end
  if #points>=3 then
   local depth=(a[2]-y)/h
   local dark=depth>0.63 or w==16
   local base=dark and 'pants_d' or (a[3]%3==0 and 'iron_d' or 'pants')
   local light=dark and 'iron_d' or 'pants_l'
   c:poly(points,base)
   for k,q in ipairs(points) do
    local r=points[k%#points+1]
    local mx,my=(q[1]+r[1])/2,(q[2]+r[2])/2
    local function inset(p,t)
     return {math.floor(p[1]+(a[1]-p[1])*t),math.floor(p[2]+(a[2]-p[2])*t)}
    end
    if my<a[2]-3 and mx<a[1]+5 then
     local bevel=0.12+hash(q[1],q[2])%20/100
     c:poly({q,r,inset(r,bevel/2),inset(q,bevel)},light)
     if not dark and a[3]%4==0 then
      c:line(q[1],q[2],math.floor(mx),math.floor(my),'iron')
     end
    elseif my>a[2]+3 or mx>a[1]+6 then
     c:poly({q,r,inset(r,0.28),inset(q,0.15)},dark and 'outline' or 'pants_d')
    end
   end
  end
 end
end
local function surface(x,y,w,h,grassy)
 c:fill(x,y,w,h,'pants_d')
 rockfield(x,y,w,h)
 weather(x,y,w,h)
 if not grassy then return end
 if h==80 then
  -- Small chips in the lit rock. Keep the lower face in water shadow.
  for i=1,w do
   local u=x+hash(i,x)%w
   local v=y+hash(i,y)%h
   local col=v<y+43 and 'pants_l' or 'iron_d'
   if i%3==0 then col='pants_d' end
   c:fill(u,v,1+i%3,1,col)
  end
  -- Warm grazes on chipped bevels, violet half-tone under the bank.
  for u=x,x+w-1 do
   for v=y+5,y+55 do
    local p=c:get(u,v)
    local n=hash(u,v)
    if p=='pants_l' and c:get(u,v-1)~='pants_l' and n%3~=0 then
     c:px(u,v,v<y+29 and 'dust' or 'iron')
    elseif p=='pants' and n%19==0 then
     c:line(u,v,u+1,v-1,'pants_l')
    elseif p=='pants_d' and n%7==0 then
     c:px(u,v,'slate')
    end
   end
  end
  -- Short cool facets break up the shadow at the waterline.
  for i=1,w//9 do
   local u=x+hash(i,y+41)%w
   local v=y+h-1-hash(i,x+33)%12
   c:fill(u,v,2+i%4,1,i%5==0 and 'waterlight' or 'pool')
  end
  if x==0 then
   roots(63,y,1,trailing)
   roots(174,y,1,spreading)
   roots(290,y,-1,winding)
   roots(434,y,-1,spreading)
   roots(523,y,1,trailing)
  else
   roots(937,y,-1,trailing)
   roots(1054,y,1,spreading)
   roots(1190,y,1,winding)
  end
 else
  c:fill(x,y+h-3,w,2,'pants_d')
  c:fill(x,y+h-1,w,1,'outline')
 end
 if h==80 then
  for _,p in ipairs({{31,21,7},{83,12,10},{135,32,6},{193,24,7},{256,11,12},{324,35,6},{372,20,10},{464,17,9},{536,37,8},{905,18,8},{987,22,12},{1095,36,6},{1164,14,9},{1247,27,6}}) do
   if p[1]>=x and p[1]<x+w then colony(p[1],y+p[2],p[3],p[3]>=9) end
  end
 elseif h==32 then colony(360,270,5,false) end
 rim(x,y,w,h)
 if x==0 then
  -- The block rests directly on the ground. No exposed grass under it.
  c:fill(352,y,48,9,"pants_d")
  c:poly({{356,y+1},{374,y+1},{367,y+8},{354,y+8}},"iron_d")
  c:poly({{377,y+2},{392,y+2},{399,y+9},{372,y+9}},"pants")
  c:fill(352,y,48,1,"outline")
 end
end
-- Composite only each patch's rectangle. Scratch pixels never enter the pit.
local function patch(x,y,w,h,grassy)
 surface(x,y,w,h,grassy)
 c:line(x,y+8,x,y+h-1,'outline')
 c:line(x+w-1,y+7,x+w-1,y+h-1,'outline')
 for v=y,y+h-1 do
  for u=x,x+w-1 do terrain:px(u,v,c:get(u,v)) end
 end
end
patch(0,288,560,80,true)
patch(880,288,400,80,true)
patch(352,256,48,32,true)
patch(1024,192,240,16,true)
patch(0,0,16,368,false)
patch(1264,0,16,368,false)

local function draw(frame,t)
 local leaves=s:cel('ivy',frame):clear()
 local function vine(x,y,length,lean)
  local breeze=motion.bob(t-x/370,1)
  local last=x
  for j=1,length do
   local u=x+math.floor(0.5+(lean+breeze)*j*j/(length*length)+math.sin(j/4))
   local v=y+j
   leaves:line(last,v-1,u,v,'moss_d')
   if j%3==0 then
    local dir=j%2==0 and -1 or 1
    leaves:line(u,v,u+dir*2,v+2,'peat')
    leaves:line(u,v,u+dir*2,v+1,'moss')
    leaves:px(u+dir,v,j%4==0 and "blade" or "moss")
    if j<length*0.65 then
     leaves:px(u+dir*2,v+2,"moss_d")
     leaves:px(u+dir*3,v+2,"moss")
     leaves:px(u+dir*2,v,"blade")
    end
   end
   last=u
  end
 end
 for _,p in ipairs({{36,28,-5},{43,14,1},{106,18,3},{151,12,-2},{216,34,-5},
  {222,20,0},{247,12,1},{341,23,-4},{406,15,2},{478,30,-5},{485,16,2},
  {548,14,0},{892,23,4},{967,17,-2},{1013,31,-4},{1019,13,2},{1128,20,2},
  {1217,29,4},{1224,12,0}}) do vine(p[1],291,p[2],p[3]) end
 vine(392,259,13,-2)
end
draw(1,0)
motion.loop(s,'BankIvy',12,250,draw)
-- Existing still layouts select the first pose. Animated layouts use BankIvy.
s:tag('Static',1,1)
return s
