-- Reedbank Trail, 2560 x 360. Upper left sun, grass rim at y272.
-- Adapt the station's fractured stone, root and rim brushes. The deck
-- inherits the cleats from the landing across the mouth of the inlet.
local palette={table.unpack((require('palette')))}
for _,v in ipairs({
 {'peat','#373125'},{'moss_d','#495227'},{'moss','#77862b'},
 {'blade','#bac83b'},{'sun','#ffed82'},{'glint','#fff6c1'},
 {'shade','#25243b'},{'slate','#37354e'},{'dust','#86748a'},
 {'wet','#22304a'},{'pool','#344868'},{'waterlight','#547390'},
 {'bark','#d38b52'},{'petal','#bb83da'},

 {'tar','#24213b'},{'oak','#683a44'},{'cedar','#91503e'},{'rust','#b86b46'},
 {'apricot','#ec9958'},{'honey','#ffd273'},{'shine','#fffdee'},
 {'blade_l','#e7e84a'},{'green','#4f782f'},{'stalk','#294446'},{'rush','#86a732'},
 {'shadow','#462c6c'},{'amethyst','#8033c5'},{'stream','#c476ff'},
 {'rose','#ff88be'},{'fuchsia','#ffb3fb'},{'pink','#ffdeff'},{'sky','#87d9f9'},
 {'wake','#539cca'},{'mirror','#243c6c'},{'aqua','#c2fbfa'}
}) do palette[#palette+1]=v end
local function sheet() return px.sprite{w=2560,h=360,palette=palette} end
local s=sheet()
local curves=require('arcane.curves')
local bank=s:layer('terrain')
local c=sheet():cel('stone',1)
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
local function band(x,y,w)
  c:fill(x,y,w,6,"tar")
  for i,v in ipairs({"honey","apricot","rust","cedar"}) do c:fill(x+1,y+i,w-2,1,v) end
  c:fill(x+3,y+1,2,3,"glint")
  c:px(x+w-4,y+2,"honey")
end
local function post(x,y,w,h)
  c:fill(x-w,y,2*w+1,h,"tar")
  for i=1,2*w-1 do
    local col=({"apricot","cedar","rust","oak","shade"})[1+i*5//(2*w)]
    c:fill(x-w+i,y,1,h,col)
    for j=0,h//6 do
      local b=hash(i+j,x)%(h-3)
      c:fill(x-w+i,y+b,1,3,"oak")
    end
  end
  band(x-w-2,y-2,2*w+5)
end
local function round(x) return math.floor(x+.5) end
local function line(x,y,w,k) c:fill(x,y,w,1,k) end
local function star(x,y)
 c:grid(x-2,y-2,{"..f..","..s..","psbsp","..p..","..p.."},
        {p="linen_l",s="shine",f="glint",b="honey"})
end
-- Narrow grass fans bow out from each seed head. Keep taller plants
-- outside the contact lanes and clear of the two ends of each shelf.
local function sedge(x,y,r,plumes)
 for i=-6,6 do
  local n=hash(x+i,y)
  local h=math.max(3,r*(9-math.abs(i))//10-n%5)
  local a=x+i
  local dx=round(i*r/10)
  local b=y-h
  local path=curves.cubic({a,y},{a+i,b+h//3},{a+dx,b-4},{a+dx+i,b+3},26)
  c:path(path,'stalk')
  for j,q in ipairs(path) do
   local u,v=q[1],q[2]
   c:px(u-1,v,j>19 and 'blade_l' or j<10 and 'green' or 'rush')
   if h>8 and j<18 then c:px(u+1,v,j>10 and 'moss' or 'moss_d') end
   if j>=20 then c:px(u,v-1,'sun') end
  end
 end
 if not plumes then return end
 for i=-2,2 do
  local n=hash(x,i)
  local a=x+4*i
  local b=y-r-7+2*math.abs(i)-n%8
  local dx=round(i*r/4)+3
  local path=curves.cubic({a,y},{a,y-9},{a+dx//3,b-6},{a+dx,b},40)
  c:path(path,'moss_d')
  for j,q in ipairs(path) do
   local u,v=q[1],q[2]
   c:px(u-1,v,j>14 and 'blade_l' or 'rush')
   if j>24 then
    c:line(u-1,v+2,u+1,v-1,'apricot')
    c:line(u-1,v,u,v-2,j%2==0 and 'glint' or 'honey')
    if j%3==0 then c:px(u-2,v-2,'shine') end
   end
  end
 end
end
local function wildflowers(x,y)
 for i=-3,3 do
  local a=x+i*4
  local h=9+hash(a,y)%14
  c:line(a,y,a+i,y-h,'stalk')
  c:line(a-1,y,a+i-1,y-h,'rush')
  if i%3==0 then star(a+i,y-h) else
   for j=0,3 do
    local u,v=a+i+(j%2)*2-1,y-h+3*j
    line(u-1,v,3,'shadow')
    line(u-1,v-1,3,i%2==0 and 'rose' or 'stream')
    c:px(u,v-2,'pink')
   end
  end
 end
end
local function glimmer(x,y)
 c:grid(x-2,y,{'..v..','.ava.','awfva','awfva','.ava.'},
  {v='stream',a='amethyst',w='shine',f='pink'})
end
-- The two converging branches split again under the shelf and end in
-- droplets. The short tendrils over the low path leave headroom.
local function channel(a,b,d,e)
 local points=curves.cubic(a,b,d,e,54)
 for _,z in ipairs({{2,'shadow'},{1,'amethyst'}}) do
  for _,q in ipairs(points) do c:circle(q[1],q[2],z[1],z[2],true) end
 end
 for i,q in ipairs(points) do
  c:px(q[1]-1,q[2],'stream')
  c:px(q[1],q[2],i%21<6 and 'shine' or 'fuchsia')
 end
end
local function stream(x,y,r,h,tail)
 for d=-1,1,2 do
  channel({x+d*r,y+3},{x+d*(r-5),y+h},{x+9*d,y+8},{x,y+h})
  c:line(x+d*(r-4),y+9,x+d*(r-13),y+4,'stream')
 end
 local b=y+h+tail
 channel({x,y+h},{x+10,y+h+tail//3},{x-8,b-tail//3},{x,b})
 glimmer(x,b+3)
 glimmer(x-16,y+h+1)
end
-- Clip the station rock field to a clean horizontal edge and a tapered
-- underside. Floor and jump lips use exactly the same light direction.
local function outcrop(l,r,y,h,isBank)
 local w=r-l
 c:fill(l,y,w,h,'pants_d')
 rockfield(l,y,w,h)
 weather(l,y,w,h)
 if isBank then
  for x=l+40,r-22,88 do
   local a=x+hash(x,y)%29
   roots(a,y,hash(a,y)%2==0 and 1 or -1,spreading)
   colony(a-18,y+28,7,true)
  end
 end
 for x=l,r-1 do
  local t=(2*x-l-r+1)/w
  local drop=isBank and h or round(h*(1-.83*t*t))
  drop=drop+hash(x//4,y)%3
  for j=0,drop do
   local k=c:get(x,y+j)
   if j>=drop-1 then k='shade' end
   bank:px(x,y+j,k or 'pants_d')
  end
 end
end
outcrop(116,1332,272,46,true)
outcrop(1452,2560,272,46,true)
local shelves={{736,864,224},{896,1024,176},{1056,1280,128},{1312,1472,176},{1504,1616,224}}
for _,a in ipairs(shelves) do
 outcrop(a[1],a[2],a[3],a[3]==224 and 16 or 24,false)
end
c=bank
local function moss(l,r,y,h)
 for x=l+4,r-3 do
  local n=hash(x,y+13)
  if n%9==0 then
   local b=7+n%h
   c:line(x,y+2,x,y+b,'peat')
   for j=3,b,3 do
    local u=x+((j%2)*2-1)
    c:line(x,y+j,u,y+j+2,'moss_d')
    c:px(u,y+j,j<b//2 and 'blade' or 'green')
   end
  end
  if n%5==1 then c:line(x,y+1,x+1,y-2-n%3,'blade_l') end
 end
 rim(l,y,r-l,24)
end
local function shelf(l,r,y)
 local x=(l+r)//2
 local high=y==128
 local low=y==224
 if not high then stream(x,y,low and 22 or 36,low and 14 or 21,low and 7 or 20) end
 sedge(x-(r-l)//4,y,low and 9 or 15,not low)
 if not low then wildflowers(x+26,y) else star(x+27,y-5) end
 if high then
  sedge(l+29,y,12,false)
  wildflowers(l+34,y)
  sedge(r-31,y,17,true)
 end
 moss(l,r,y,low and 14 or 23)
end
for _,a in ipairs(shelves) do shelf(table.unpack(a)) end
-- Two roped walks. The timber on the right bridges the spillway.
local function walk(l,r,count)
 local step=(r-l-12)//count
 for i=0,count do
  local x=l+6+step*i
  if i==0 or i==count or l==0 then
   post(x,282,5,39)
   band(x-6,295,13)
   for j=0,3 do c:line(x,300-j,x+(i==count and -16 or 16),278-j,j==3 and 'rust' or 'tar') end
  end
  post(x,251,3,22)
  band(x-4,267,9)
  c:ellipse(x,248,4,2,'honey',true)
  line(x-2,247,4,'glint')
  if i<count then
   for j=4,step-4 do
    local y=252+round(5*math.sin(math.pi*j/step))
    c:fill(x+j,y,1,3,'oak')
    c:px(x+j,y,j%3==1 and 'apricot' or 'honey')
   end
  end
 end
 c:fill(l,272,r-l,11,'tar')
 for x=l,r-10,12 do
  for j,k in ipairs({'honey','apricot','rust','oak','cedar','oak'}) do line(x,272+j,11,k) end
  c:px(x+2,275,'tar'); c:px(x+3,274,'glint')
 end
 line(l,272,r-l,'glint')
 line(l,280,r-l,'cedar')
 line(l,281,r-l,'oak')
end
walk(0,120,2)
walk(1332,1452,3)
for _,x in ipairs({210,655,840,1072,1292,1518,1622,1948,2108,2240,2395,2535}) do
 channel({x,275},{x-3,292},{x+22,283},{x+26,301})
 glimmer(x+26,301)
end
-- Keep the three patrol lanes and the rest at x416–448 low and open.
for _,x in ipairs({135,210,657,718,855,925,1031,1266,1305,1481,1516,1621,1911,2015,2208,2292,2355,2462,2545}) do
 sedge(x,272,17+hash(x,4)%12,true)
end
for _,x in ipairs({191,668,765,901,1090,1244,1312,1468,1580,1932,1982,2076,2178,2251,2332,2401,2551}) do
 wildflowers(x,272)
end
for x=116,2545,17 do
 if (x<226 or x>641 and x<1322 or x>1460 and x<1644 or x>1905) and hash(x,2)%3~=0 then
  sedge(x,272,5+hash(x,1)%10,false)
 end
end
moss(116,1332,272,17)
moss(1452,2560,272,16)
s:tag('Reedbank',1,1)
s:duration(1,1000)
return s
