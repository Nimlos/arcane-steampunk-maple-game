-- Veyra. The ivory market street over the falls, 416 × 104 side elevation.
-- Visual target: veyra-v3
local palette = {table.unpack((require("palette")))}
local function ramp(name,shades)
  local colors = {}
  for i,hex in ipairs(shades) do
    colors[i] = name..i
    palette[#palette+1] = {colors[i],"#"..hex}
  end
  return colors
end
local stone = ramp("marble",{
  "241e39","323058","424676","5a6093","777db0","989dc4",
  "b9bbda","d8cdd9","ead6cf","ffe5ce","fff3d4","fffef1"
})
local brass = ramp("gilt",{
  "402039","743639","a85229","d97a24","fba825","ffda58","fff399","ffffdf"
})
local green = ramp("leaf",{
  "182943","144a55","147152","459a38","95cd28","d4ee27","f7f554","fffdaa"
})
local bloom = ramp("petal",{
  "422458","703788","ac50b3","e66dcb","ffb0dd","ffe3f1","fffcf2"
})
local W,H = 416,104
local s = px.sprite{w=W,h=H,palette=palette}
local c = s:layer("terrain")
local metal = require("arcane.materials")
local ink = stone[1]
local floor,max,sin = math.floor,math.max,math.sin
local function rows(x,y,w,...)
  for i,k in ipairs({...}) do c:fill(x,y+i-1,w,1,k) end
end
local function round(x) return floor(x+.5) end
local function dice(seed)
  return function(n)
    seed=seed*48271%2147483647
    return seed%n
  end
end

-- Courses behind the arch stones. A broken streak through the bed of
-- each block picks up the lavender colour of the neighbouring spray.
local function spandrels()
  local die = dice(352)
  for row=0,5 do
    local x,y=-(row%2)*8,10+row*8
    while x<W do
      local w,k=14+die(7),6+die(2)
      c:fill(x,y,w,8,stone[4])
      c:fill(x+1,y+1,w-1,7,stone[k])
      c:fill(x+1,y+1,w-2,1,stone[k+1])
      c:fill(x+1,y+2,1,4,stone[k+1])
      c:fill(x+w-1,y+2,1,6,stone[5])
      c:fill(x+w-5,y+7,4,1,stone[5])
      local v=die(5)
      c:fill(x+2+v,y+4,3+die(4),1,stone[k+1])
      c:fill(x+1+v,y+5,3,1,stone[k+1])
      x=x+w
    end
  end
end

-- Follow the stone joints around the ellipse. The recessed underside
-- takes a blue reflection below the cut lip of each wedge.
local spring = 60
local function arch(a,b,top,wedges)
  local center=(a+b)/2
  local rx,ry=(b-a)/2-11,spring-top
  local step=math.pi/wedges
  for x=a,b-1 do
    local u=x+.5-center
    for y=10,spring-1 do
      local v=spring-y-.5
      local n=0
      while n<16 and (u/(rx+n))^2+(v/(ry+n))^2 >= 1 do n=n+1 end
      if n==0 then
        c:px(x,y,nil)
      elseif n<16 then
        local angle=math.atan(u/(rx+n),v/(ry+n))
        local t=angle/step+.5
        local block=floor(t)
        local d=(t-block)*step*(rx+n)
        local glint=block%3==2 and 1 or 0
        local vein=sin(.48*u+.72*v)+.45*sin(.67*v-.21*u)
        local light=(u<0 and 9 or 8)+glint
        if vein>.86 then light=light+1
        elseif vein<-.95 then light=light-1 end
        local k
        if n==1 then k=1
        elseif n<5 then
          k=(n==2 and 4 or 3)+(u>rx*.65 and 1 or 0)
          if n==2 and u>rx*.78 then k=6 end
          if d<1.6 or n==4 then k=2 end
        elseif n==5 then k=3
        elseif n==6 then k=6
        elseif n==7 then k=light-2
        elseif n<=12 then k=light
        elseif n==13 then k=u<0 and 11 or 10
        elseif n==14 then k=7
        else k=4 end
        if n>=5 and n<=14 then
          if d<1.2 then k=4
          elseif d<2.6 and n>=7 then k=11 end
          if y<14 then k=max(3,k-(14-y)) end
        end
        c:px(x,y,stone[k])
      end
    end
  end
end

-- A cut sandstone capital runs around the fluted shafts. Half of the
-- end pier is drawn at each edge, including the stepped moulding.
local function pier(x)
  local flute={4,9,10,8,6,9,10,10,10,9,9,9,8,7,5,7,7,6,5,3}
  for y=60,H-1 do
    local course=(y-60)%16
    local k=course==1 and 1 or course==0 and -2 or 0
    if y<75 then k=-2 end
    for i=-10,9 do
      local face=flute[i+11]
      if i>-5 and i<4 then
        local vein=sin(.48*i+.52*y+.27*(x%W))
        if vein>.6 and course>2 then face=face+1 end
        if vein<-.72 or course>=14 then face=face-1 end
      end
      if i>=4 and course>1 and course<14 then face=face-1 end
      if i==8 and course>6 then face=face+1 end
      c:px(x+i,y,stone[max(2,face+k)])
    end
    c:px(x-11,y,ink)
    c:px(x+10,y,ink)
  end
  rows(x-13,61,26,ink,stone[8],stone[6],stone[5],stone[3],stone[2])
  rows(x-12,62,7,stone[10],stone[9],stone[7])
  rows(x-8,63,10,stone[8],stone[6])
  rows(x-15,56,30,ink,stone[10],stone[8],stone[7],stone[5],stone[2])
  c:fill(x-14,57,9,2,stone[11])
  c:fill(x-15,57,1,4,ink)
  c:fill(x+14,57,1,4,ink)
  c:fill(x+9,57,5,4,stone[5])
  c:fill(x+9,57,4,2,stone[7])
  rows(x-11,69,22,ink,brass[5],brass[3],brass[2],ink)
  rows(x-9,70,7,brass[7],brass[5])
  rows(x+3,70,6,brass[4],brass[2])
  metal.rivet(c,x-7,70,brass,true)
  metal.rivet(c,x+5,70,brass,false)
end

-- One short brass key per crown, with the point of a leaf in relief.
local function key(x,y)
  c:grid(x-7,y,{
    "iiiiiiiiiiiiii",
    "ibbbbbbbbbbbbi",
    "iwwyyyyyyggabi",
    "iyggaaaaaccabi",
    ".igabyybbccbi.",
    ".igbywwgbacbi.",
    ".igbyygabacbi.",
    "..igbyacbabi..",
    "..igabbaacbi..",
    "..iyggyggcbi..",
    "...ibaaacbi...",
    "...iicccbii...",
    "....iiiiii...."
  },{i=ink,b=brass[2],c=brass[3],a=brass[4],g=brass[5],y=brass[6],w=brass[7]})
end

-- Paving spans the entire tile. The joint is still warm on the tread,
-- then turns blue across the cut face. A dark return shades the vault.
local function pavement()
  local die=dice(38641)
  local cuts={0,17,34,48,68,85,101,117,131,150,166,183,199,
              218,230,246,264,282,296,312,328,347,365,381,399,416}
  for i=1,#cuts-1 do
    local x,w=cuts[i],cuts[i+1]-cuts[i]
    local r=x+w-1
    local k=die(3)+7
    rows(x,0,w,stone[12],stone[11],stone[10],stone[k+1],stone[k],stone[k],
      stone[k],stone[k-1],stone[6],stone[4],stone[2])
    c:fill(x+1,0,4+die(w-6),2,stone[12])
    c:fill(x+1,1,1,5,stone[11])
    c:fill(x+2,2,1,4,stone[10])
    c:fill(x+2,3,w//3,2,stone[k+1])
    c:fill(x+2,3,w//4,1,stone[11])
    c:fill(x+1,8,3+die(w//2),1,stone[7])
    c:fill(x+1,9,1,1,stone[5])
    c:fill(x+1,10,w//2,1,stone[3])
    local j=3+die(w-7)
    c:fill(x+j,5,3,1,stone[k+1])
    c:fill(x+j-2,6,4,1,stone[k+1])
    c:fill(x+j-2,7,2,1,stone[k])
    c:fill(r-2,7,3,1,stone[6])
    c:fill(r-1,2,2,1,stone[8])
    c:fill(r,3,1,5,stone[6])
    c:px(r-1,6,stone[7])
    c:px(r,8,stone[5])
    rows(x,0,1,stone[9],stone[7],stone[6],stone[4],stone[4],
      stone[4],stone[4],stone[3],stone[3],stone[2],stone[1])
    if i%4==0 or i%7==0 then
      c:fill(r-4,2,4,1,stone[8])
      c:fill(r-2,3,2,1,stone[7])
      c:fill(r-3,4,1,1,stone[10])
    elseif i%3==0 then
      c:fill(x+3,6,2,1,stone[7])
      c:fill(x+3,5,3,1,stone[10])
      c:fill(r-4,9,4,1,stone[3])
    end
  end
end

-- The two halves of the collar meet at the repeat. At the freight deck
-- the stationary half accepts the nose of the slide on rows 24 to 28.
local function collar(x)
  -- The clamp is sunk into a projecting rib of the pier.
  c:fill(x-7,11,14,9,stone[3])
  rows(x-6,11,12,stone[3],stone[4],stone[6],stone[7],stone[7],stone[7],
    stone[6],stone[5],stone[4])
  c:fill(x-6,13,2,5,stone[9])
  c:fill(x+4,13,2,5,stone[5])
  c:fill(x-1,11,1,9,stone[3])
  rows(x-7,33,14,stone[2],stone[4],stone[5])
  rows(x-6,36,12,stone[6],stone[7],stone[8],stone[5],stone[3])
  c:fill(x-6,36,3,3,stone[9])
  c:fill(x+3,36,3,3,stone[6])
  c:fill(x-1,33,1,8,stone[3])
  rows(x-11,20,22,ink,brass[5],brass[3],brass[2],ink,stone[4],stone[3],
    stone[2],ink,brass[5],brass[3],brass[2],ink)
  c:fill(x-12,22,1,9,ink)
  c:fill(x+11,22,1,9,ink)
  c:fill(x-11,23,4,8,brass[2])
  c:fill(x+7,23,4,8,brass[2])
  for _,u in ipairs({-10,6}) do
    c:fill(x+u,22,4,9,brass[4])
    c:fill(x+u,22,1,8,brass[6])
    c:fill(x+u+3,22,1,8,brass[3])
    c:fill(x+u,25,4,3,brass[2])
    metal.rivet(c,x+u+1,25,brass,u<0)
  end
  c:fill(x-10,21,6,1,brass[7])
  c:fill(x-5,23,10,1,brass[3])
  c:fill(x-6,29,4,1,brass[6])
  c:fill(x-6,24,1,5,ink)
  c:fill(x+5,24,1,5,ink)
end

-- Two sizes of leaf and a smaller folded tip. On the lit side a chartreuse
-- ridge folds over the blade. Behind it the colour runs through deep teal.
local curves = require("arcane.curves")
local function leaf(x,y,dir,size,k)
  local base=green[max(1,k-2)]
  local face=green[k]
  local edge=green[k+1]
  if size==3 then
    c:line(x,y,x+dir*4,y+2,base)
    c:line(x+dir,y+1,x+dir*4,y+3,base)
    c:line(x,y,x+dir*3,y+1,face)
    c:line(x+dir,y,x+dir*3,y+2,face)
    c:line(x,y,x+dir*2,y,edge)
    c:px(x+dir*3,y+1,edge)
  elseif size==2 then
    c:line(x,y+1,x+dir*2,y+2,base)
    c:line(x,y,x+dir*2,y+1,face)
    c:px(x+dir,y,edge)
    c:px(x,y,dir<0 and edge or face)
  else
    c:px(x,y,edge)
    c:px(x+dir,y+1,face)
    c:px(x+dir,y+2,base)
  end
end

-- A small raceme, rich purple lower bracts and a bright centre on top.
local function florets(x,y,light)
  c:grid(x-2,y-1,{
    ".tt..",
    "ptaps",
    "lppds",
    ".lds.",
    "..s..",
  },{s=bloom[1],d=bloom[2],l=bloom[light-1],p=bloom[light],
     t=bloom[light+1],a=light==5 and brass[7] or bloom[light+1]})
end

-- The long stems bow into the spray. Fewer leaves at each tip let the
-- falls show through between the last little forks of the plant.
local function vine(x,y,dx,h,bend,light,flower)
  local die=dice(x*71+h*7)
  local path=curves.cubic({x,y},{x+bend,y+h*.16},
    {x+dx-bend*.42,y+h*.58},{x+dx,y+h},h*2)
  c:path(path,green[1])
  local dir=dx>0 and 1 or -1
  local t=1
  while t<#path-2 do
    local u,v=table.unpack(path[t])
    local endleaf=t>#path-10
    local k=light+die(2)
    if t>#path*.72 then k=k-1 end
    if flower and t<#path-8 and die(3)~=0 then
      florets(u+dir,v,t<#path*.45 and 5 or 4)
      t=t+2
    else
      local size=endleaf and 1 or t<#path*.55 and 3 or 2
      leaf(u,v,dir,size,k)
      if not endleaf and die(3)==0 then leaf(u,v-1,-dir,2,k-1) end
    end
    dir=-dir
    t=t+4+die(4)
  end
  leaf(x+dx,y+h,dir,1,light-1)
end

-- One tuft, shaded under the cornice. The crowns overlap but the trails
-- split into individual shoots, with occasional tiny cream flowers.
local function tuft(x,y,r,light,pink)
  local die=dice(x*3+y*67)
  c:ellipse(x+1,y+2,r+1,r-1,green[1],true)
  c:ellipse(x,y+1,r,r-1,green[2],true)
  for v=r-1,-r+1,-2 do
    local width=round(math.sqrt(r*r-v*v))
    local u=-width
    while u<width do
      local a,b=x+u,y+v+die(2)
      local k=light+die(2)-(v>0 and 1 or 0)-(u>1 and 1 or 0)
      local dir=u<0 and -1 or 1
      leaf(a,b,dir,2+die(2),max(2,k))
      if pink and (v<2 or u<0) and die(3)>0 then
        florets(a,b+1,(v>1 or u>1) and 4 or 5)
      end
      u=u+3+die(2)
    end
  end
end

local function creepers()
  -- The left cheek of the joint carries just a few scattered leaves.
  vine(393,11,-11,15,-9,4,false)
  vine(397,11,0,22,-4,4,false)
  tuft(399,11,3,5,false)
  tuft(392,12,4,5,false)
  tuft(387,13,3,6,false)
  vine(10,12,7,23,10,5,false)
  vine(22,12,6,31,9,5,true)
  vine(19,12,2,18,-2,4,true)
  vine(24,12,14,9,10,5,false)
  tuft(10,11,3,5,false)
  tuft(16,12,5,5,true)
  tuft(23,13,4,6,true)
  tuft(29,12,3,5,false)

  -- Bougainvillea over the shoulder of the shorter arch.
  vine(115,11,-13,15,-8,4,false)
  vine(117,11,-11,28,-7,4,false)
  vine(126,12,-7,34,-8,5,false)
  vine(138,16,-5,35,-1,5,true)
  vine(145,15,9,21,5,4,false)
  vine(151,12,9,13,6,5,false)
  tuft(150,13,5,5,false)
  tuft(137,19,6,4,false)
  tuft(129,16,6,5,false)
  tuft(118,13,5,5,false)
  tuft(109,12,3,6,false)
  vine(126,13,1,18,-5,4,true)
  vine(140,12,6,26,10,5,true)
  vine(120,12,-6,26,-7,4,true)
  tuft(143,14,5,5,true)
  tuft(136,13,6,6,true)
  tuft(128,12,4,6,true)
  tuft(120,12,3,6,true)
  florets(130,20,5)
  florets(134,22,4)
  florets(137,20,5)
  florets(146,17,5)
  florets(111,13,5)

  -- A longer green cascade beside the wide view of the cataract.
  vine(233,13,-13,15,-11,4,false)
  vine(233,14,-4,24,-6,5,false)
  vine(241,13,-13,44,-4,5,false)
  vine(242,13,-3,28,-8,5,false)
  vine(247,14,5,18,3,4,false)
  vine(261,13,7,33,8,5,false)
  vine(269,11,11,23,9,4,false)
  vine(270,12,14,9,10,5,false)
  tuft(261,15,6,4,false)
  tuft(242,20,7,4,false)
  tuft(237,23,4,6,false)
  vine(250,18,-6,14,-4,5,false)
  tuft(248,15,6,4,false)
  tuft(232,14,4,5,false)
  tuft(224,12,3,5,false)
  tuft(271,11,3,6,false)
  tuft(265,13,4,5,false)
  tuft(258,12,4,6,false)
  tuft(246,11,5,6,false)
  tuft(237,12,4,6,false)
  leaf(252,14,1,3,6)
  leaf(252,17,-1,3,5)
  leaf(257,16,1,2,6)
  leaf(241,18,1,3,6)
  leaf(241,20,-1,2,6)
  leaf(232,19,-1,3,5)
  leaf(234,20,1,2,6)
  leaf(267,41,-1,2,4)
  for _,p in ipairs({{228,12},{232,15},{237,19},{242,16},{258,10},{261,11},{264,15}}) do
    local x,y=table.unpack(p)
    c:fill(x-1,y,3,1,stone[12])
    c:fill(x,y-1,1,3,stone[11])
    c:px(x,y,brass[6])
  end
end

spandrels()
arch(0,138,21,13)
arch(138,248,22,11)
arch(248,416,20,15)
for _,x in ipairs({0,138,248,416}) do pier(x) end
pavement()
key(69,10)
key(193,11)
key(332,9)
collar(0)
collar(416)

-- Only masonry catches the shadows of the leaves. Leave the openings
-- completely clear for the spray moving behind the street.
local wall=c
c=s:layer("creepers")
creepers()
local shade={}
for n,k in ipairs(stone) do shade[k]=stone[max(1,n-3)] end
for y=3,H-1 do
  for x=2,W-1 do
    local tone=shade[wall:get(x,y)]
    if tone and c:get(x-2,y-3) then wall:px(x,y,tone) end
  end
end
return s
