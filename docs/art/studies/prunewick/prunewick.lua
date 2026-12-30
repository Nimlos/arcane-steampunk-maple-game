-- Prunewick, Lamp boughs. A kingfisher-shaped biped with pruning shears for a bill.
-- Side view, teal enamel and gilded edges. Host moves the ground anchor (58,82).
local palette=require("palette")
for _,sw in ipairs({
  {"night","#18243a"},{"sea","#124458"},{"teal","#087b80"},{"jade","#1ab89c"},
  {"foam","#83f3c3"},{"rust","#742937"},{"cu","#c65722"},{"gold","#ffa431"},
  {"sun","#ffe574"},{"white","#fffde5"},{"steel","#7091b4"},{"edge","#cfeef4"},
  {"amber","#ff7200"},{"fire","#ffcc08"},{"plum","#391058"},{"wine","#6815a8"},
  {"wave","#c352fb"},{"shine","#ffc7ff"},
}) do palette[#palette+1]=sw end
local s=px.sprite{w=116,h=92,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,key)
  local lean,bob,pitch,gape,extension,crest=table.unpack(key)
  local span=key.span or 1
  local baseX,baseY=58,0
  local function at(x,y) return 58+round((baseX+x-58)*span),round(baseY+y) end
  local function points(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]={at(a[i],a[i+1])} end
    return b
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,y,r,h)
    local u,v=at(x,y)
    c:ellipse(u,v,math.max(1,round(span*r)),h or r,col,true)
  end
  local function pivot(x,y)
    e("outline",x,y,4)
    e("cu",x,y,3)
    e("sun",x-1,y-1,2)
    e("night",x,y,1)
  end
  local function leg(near,foot)
    baseX,baseY=58,0
    local x,y=foot[1],76-foot[2]
    local hip,h=lean+(near and -7 or 4),56+bob
    local k,t=(x+hip)/2-6-(key.fold or 0),(y+h)/2-2
    local rim,plate=near and "gold" or "cu",near and "teal" or "sea"
    p("outline",hip-4,h-1,hip+4,h,k+3,t,x+3,y,x-3,y,k-4,t+1)
    p("cu",hip-3,h,hip+2,h,k+1,t,k-2,t)
    l("steel",k,t,x,y)
    l(rim,k-2,t,k-2,t+2,x-2,y)
    e("night",k,t,4)
    e(plate,k-1,t-1,3)
    l(rim,k-2,t-2,k+1,t-2,k+2,t)
    e("outline",k,t,1)
    p("outline",x-6,y+4,x-2,y-3,x+3,y-3,x+5,y,x+8,y+1,x+10,y+4)
    p(plate,x-4,y+3,x-1,y-2,x+2,y-2,x+5,y+2)
    l(rim,x-2,y,x+3,y,x+7,y+2,x+8,y+3)
    l("cu",x,y+1,x+2,y+3)
  end
  leg(false,key.far or {9,0})
  leg(true,key.near or {-8,0})
  baseX,baseY=58+lean,46+bob
  -- Enamel tail vanes counterbalance the cutting stroke.
  local r=crest+math.max(0,bob*.3)
  p("night",-11,-6,-41,-13+r,-36,-3+r,-26,4+r,-37,6+r,-27,11+r,-8,9)
  p("teal",-16,-4,-39,-11+r,-33,-2+r,-24,2+r,-14,2)
  l("foam",-38,-10+r,-29,-7+r,-24,-5+r)
  l("gold",-33,-2+r,-29,-7+r)
  p("jade",-14,2,-33,7+r,-26,9+r,-13,7)
  l("sun",-31,7+r,-23,5+r)
  -- Rounded pressure vessel and ribbed copper belly.
  e("night",-3,0,20,15)
  e("rust",-2,0,18,14)
  e("cu",-3,0,17,12)
  e("sea",-6,-3,16,13)
  e("teal",-7,-5,14,10)
  l("jade",-20,-8,-16,-13,-10,-15,-4,-15)
  for i=0,2 do
    l("rust",3+i*4,2,2+i*4,8,-2+i*4,12-i)
    l("gold",2+i*4,2,1+i*4,8,-2+i*4,11-i)
  end
  -- Glass port with a sloshing meniscus below a reflected sky.
  e("night",-10,0,11,10)
  e("cu",-10,0,10,9)
  e("gold",-11,-1,9,8)
  l("white",-18,-5,-15,-8,-11,-9)
  e("night",-10,0,8,7)
  e("plum",-10,0,7,6)
  local a=key.slosh or 0
  p("wine",-17,-2+a,-10,0,-4,-2-a,-5,3,-10,5,-15,3)
  l("wave",-17,-2+a,-11,0,-8,0,-4,-2-a)
  l("edge",-16,-2,-15,-4,-12,-5)
  l("shine",-15,0,-14,2,-13,2)
  e("wave",-8,3,1)
  -- Swept crest shelters the amber signal lantern.
  baseX,baseY=63+lean,35+bob+pitch
  p("night",-5,-5,-29,-17+crest,-21,-17+crest,-33,-24+crest,-16,-22+crest,-4,-17,2,-10)
  p("jade",-6,-9,-18,-17+crest,-29,-23+crest,-16,-21+crest,-6,-16)
  l("foam",-26,-22+crest,-15,-20+crest,-8,-17)
  p("teal",-6,-8,-26,-16+crest,-18,-16+crest,-7,-13)
  l("gold",-17,-17+crest,-14,-21+crest)
  e("night",0,0,15,14)
  e("teal",-1,-1,13,12)
  e("jade",-3,-3,11,9)
  l("foam",-13,-6,-9,-10,-5,-12,1,-12)
  l("white",-9,-10,-7,-11)
  e("night",4,1,11,11)
  e("cu",4,1,10)
  e("sun",3,0,9)
  e("rust",4,1,8)
  if key.off then
    e("night",4,1,7)
    l("steel",-1,-2,2,-4,4,-4)
  else
    e("amber",4,1,7)
    e("fire",4,1,6)
    e("sun",5,0,5)
    e("white",6,0,key.flash and 5 or 3,key.flash and 5 or 4)
    if key.shut then
      p("night",-4,-4,8,-7,11,1,-3,2)
      l("gold",-3,1,10,0)
    end
  end
  l("night",-13,-1,-9,-4,-5,-4)
  l("sun",-13,-2,-9,-5,-5,-5)
  pivot(-9,6)
  -- Twin shear arms rotate around the forward bearing.
  baseX,baseY=76+lean+extension,44+bob+pitch
  local d=-extension
  p("night",d-12,0,0,-4,2,4,d-14,9)
  l("gold",d-10,4,0,0)
  l("cu",d-11,6,0,2)
  for _,side in ipairs({1,-1}) do
    local rad=math.rad(side*gape+(key.dip or 0))
    local u,v=math.cos(rad),math.sin(rad)
    local function blade(...)
      local a={...}
      for i=1,#a,2 do
        local x,y=a[i],side*a[i+1]
        a[i],a[i+1]=x*u-y*v,x*v+y*u
      end
      return table.unpack(a)
    end
    p("night",blade(-3,0,29,0,23,4,11,6,3,5))
    p("cu",blade(1,1,26,1,22,3,10,5,4,4))
    p("gold",blade(2,1,25,1,12,4,5,4))
    l("sun",blade(4,4,12,4,22,2))
    l(side==-1 and "white" or "edge",blade(5,1,25,1))
    l("steel",blade(6,2,14,2))
  end
  pivot(0,0)
  c:outline("outline")
end
-- Each stride starts with a plant. The support foot moves back four pixels
-- per pose, the unloaded ankle curls up and through the opposite knee.
local function stride(chase)
  local keys={}
  local ankles={{8,0},{4,0},{0,0},{-4,0},{-8,0},{-7,5},{-1,8},{6,5}}
  for i=1,8 do
    local j=(i-1)%4+1
    local lean=chase and 3 or 0
    local bounce=({0,2,0,-2})[j]
    local k={lean,bounce,({-1,0,1,0})[j],chase and 12 or 5,-1,({2,-1,-2,0})[j],
      dip=chase and 1 or 7,slosh=({1,1,-1,-1})[j]}
    k.near,k.far=ankles[i],ankles[(i+3)%8+1]
    keys[i]=k
  end
  return keys
end
-- Keys give body lean and compression, lamp drop, half opening angle,
-- extension of the shears and trailing height of the vanes.
local clips={
  {"idle",150,{
    {0,0,0,7,0,0,dip=8},{0,-1,0,6,0,1,dip=6},
    {0,-1,-1,5,0,0,dip=3,slosh=1},{0,0,-2,4,0,-2,dip=0},
    {0,1,-1,5,0,-1,dip=3},{0,2,1,3,0,-1,dip=10,shut=true},
    {0,1,1,5,0,1,dip=11,slosh=-1},{0,0,1,6,0,1,dip=9},
  }},
  {"patrol",100,stride(false)},
  {"turn",100,{
    {0,1,0,6,0,0,dip=7},{-1,2,-1,4,0,-1,span=.8,near={-6,4}},
    {-1,-1,-1,2,0,2,span=.46,near={-5,2}},
    {0,-1,0,3,0,2,span=.46,far={5,2}},
    {0,1,1,5,0,-1,span=.8,far={6,4},dip=6},{0,0,0,7,0,0,dip=8},
  }},
  {"pursuit",50,stride(true)},
  {"hurt",50,{
    {-3,2,-1,1,-1,-3,dip=-6,shut=true},{-7,0,-3,14,-2,2,dip=-15,shut=true,slosh=-2},
    {-6,-1,-2,17,-2,5,dip=-9,shut=true,slosh=-1},{-3,2,1,5,-1,2,dip=4,slosh=2},
    {-1,1,1,4,0,-1,dip=9,slosh=1},
  }},
  {"defeat",100,{
    {-2,0,-1,12,-2,-2,dip=-9},{-4,-2,-2,17,-2,3,dip=-12,shut=true},
    {-4,3,0,10,-2,3,dip=6,off=true,fold=4},{-3,10,3,4,-2,-4,dip=17,off=true,fold=6},
    {0,18,5,0,-2,-6,dip=24,off=true,fold=10,slosh=2},
    {0,17,4,3,-2,-4,dip=21,off=true,fold=9,slosh=-1},
    {0,18,5,0,-2,-3,dip=24,off=true,fold=10},
    {0,18,5,0,-2,-3,dip=24,off=true,fold=10},
  }},
  -- Branch Shear. Pump retracts, signal brightens, then the bill snaps
  -- to 53 px forward and 38 px above the path at 700 ms.
  {"attack",100,{
    {-1,2,0,3,-1,0,dip=6},{-2,2,-1,13,-1,0,dip=2,slosh=1},
    {-3,1,-2,27,-1,0,flash=true},{-4,0,-2,37,0,-2,flash=true},
    {-4,-1,-2,40,0,-2,flash=true},{-2,-2,-1,41,1,1,flash=true},
    {1,-1,0,28,2,3,slosh=-1,flash=true},{4,0,0,0,1,4,slosh=-2,flash=true},
    {3,2,1,0,1,1,dip=4,slosh=-1},{2,2,0,1,0,-2,dip=9,slosh=2,shut=true},
    {0,1,-1,4,0,-1,dip=4,slosh=1},{0,0,0,7,0,0,dip=8},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      local c=s:cel("trimmer",frame)
      draw(c,k)
      local face=name=="turn" and i>3 and -dir or dir
      if face<0 then c:map(function(x,y) return c:get(115-x,y) or false end) end
      s:duration(frame,hold)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
