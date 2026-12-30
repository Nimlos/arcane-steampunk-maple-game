-- Dune Podskip. N06 dry wash study, 80×72. Ground anchor (40,62).
-- Sand Fan kicks up a host-driven dust burst at 700 ms.
local palette=require("palette")
for _,swatch in ipairs({
  {"bark","#592638"},{"nut","#bc502e"},{"fur","#eca839"},
  {"cider","#ffdb63"},{"sun","#fff491"},{"silk","#fff8d6"},
  {"cream","#ffe8ad"},{"toast","#d59259"},{"rose","#ff8670"},
  {"night","#153949"},{"pine","#096466"},{"jade","#19ab97"},
  {"clay","#e57035"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=80,h=72,palette=palette}
local tone={
  k="outline",b="bark",n="nut",f="fur",a="cider",s="sun",w="silk",
  c="cream",t="toast",r="rose",d="night",p="pine",j="jade",e="clay"
}
local function round(x) return math.floor(x+.5) end
local function draw(c,k,dir)
  local function at(x,y) return 40+dir*round(x),62+round(y) end
  local function grid(x,y,rows)
    for j,row in ipairs(rows) do
      for i=1,#row do
        local col=tone[row:sub(i,i)]
        if col then
          local X,Y=at(x+i-1,y+j-1)
          c:px(X,Y,col)
        end
      end
    end
  end
  local function ellipse(col,x,y,w,h)
    local X,Y=at(x,y)
    c:ellipse(X,Y,w,h,tone[col],true)
  end
  local function stroke(col,...)
    local a,points={...},{}
    for i=1,#a,2 do points[#points+1]={at(a[i],a[i+1])} end
    c:path(points,tone[col])
  end
  local hip,back=k.hip or -3,k.back or -8
  local x,y=k[1],k[2]
  local tx,ty=k[3],k[4]

  -- Five locks on a whip tail. Spread changes independently of the sweep.
  local function fan()
    local rootX,rootY=tx+3,ty+3
    local angle=math.rad(k.angle or (-126+(k.tip or 0)*6+(ty+11)*3))
    local spread=k.spread or 1
    local dx,dy=math.cos(angle),math.sin(angle)
    local function lock(col,...)
      local a,points={...},{}
      for i=1,#a,2 do
        local u,v=a[i],a[i+1]*spread
        points[#points+1]={at(rootX+dx*u-dy*v,rootY+dy*u+dx*v)}
      end
      c:poly(points,tone[col])
    end
    local bend=k.bend or hip-5
    local dip=k.dip or back+2
    for i=2,0,-1 do
      stroke(({"s","f","b"})[i+1],hip-1,back+i,bend,dip+i,rootX,rootY+i)
    end
    lock("b",0,-1,10,-10,11,-7,15,-7,15,-4,18,0,15,2,16,6,12,6,11,10,3,5,-1,1)
    for i=-2,2 do
      local v=i*4
      local u=16-math.abs(i)^2*1.6
      lock("n",0,0,u-4,v-2,u,v,u-2,v+2,3,v*.5+1)
      lock("e",1,0,u-4,v-2,u,v,u-4,v+1)
      lock("a",2,0,u-4,v-1,u-2,v,u-5,v)
      lock(i<0 and "c" or "w",u-4,v-2,u,v,u-1,v+1,u-4,v)
    end
    lock("f",0,0,5,-4,4,-2,9,-2,6,0,9,2,4,2,6,4,0,2)
    lock("s",0,0,7,0,4,1,6,3,2,2)
  end
  if not k.wrap then fan() end

  -- Long hind shoes and a compact sprung haunch.
  local function foot(ax,ay,far)
    stroke("b",hip,back,ax-2,ay-1,ax+4,ay)
    stroke(far and "n" or "f",hip,back,ax-1,ay)
    grid(ax-2,ay-2,far and {
      "..bnb...",".bnnttn.","bnnnnnnn"
    } or {
      ".bb.....","bfftwwcb","nnaaattn"
    })
  end
  foot(k.far or 5,k.fy or -2,true)
  if k.far then
    stroke("b",hip+3,back-2,x+3,math.min(y+6,-4),x+5,math.min(y+6,-4))
    stroke("t",x+3,math.min(y+5,-5),x+5,math.min(y+5,-5))
  end
  ellipse("b",hip+3,back,8,5)
  ellipse("n",hip+2,back-1,7,5)
  ellipse("c",hip+5,back,5,4)
  ellipse("w",hip+5,back-1,4,3)
  foot(k.near or -5,k.ny or -2,false)
  grid(hip-5,back-5,{
    "....aasssaa.",
    "..sscaaafffn",
    ".awsaafffnnb",
    ".saafffnnnb.",
    "aaffffffnb..",
    "afffnaffnb..",
    "ffnaaafnnb..",
    "nffafnnnb...",
    ".nnffnnb....",
    "..bbnnb....."
  })
  if k.near and k.near<=-7 and k.ny then
    -- Push the free hock out beyond the haunch on the spring.
    local u,v=k.near-3,k.ny
    stroke("b",hip-2,back+1,u,v-1,u+4,v)
    stroke("a",hip-1,back+1,u+1,v-1,u+4,v-1)
    stroke("c",u,v-1,u+2,v-1)
  end
  if k.wrap then fan() end
  if k.dig then
    -- The far paw reaches ahead as the near wrist rakes back.
    local u,v=k.dig,k.depth or -2
    stroke("b",x-1,back,u,v-1)
    stroke("n",x,back-1,u,v-2)
    grid(u-1,v-2,{"nnnt.","nfttc","bbnbb"})
  end
  local handX,handY=k.hand or x+1,k.hy or y+8
  stroke("b",hip+3,back,handX,handY,handX+1,handY)
  stroke("f",hip+3,back-1,handX,handY-1)
  grid(handX-2,handY-2,k.dig and {"faaac.","nacwwt","bntbtb"} or {"anc.","actt","nbbb"})

  local function ear(bx,by,lean,far)
    local height=math.sqrt(100-lean*lean)
    for layer=1,3 do
      for i=0,11 do
        local t=i/11
        local u,v=bx+t*lean,by-t*height
        local r=(i<2 or i>9) and 1 or 2
        if layer==1 then
          ellipse(far and "n" or "e",u,v,r+1,r)
        elseif layer==2 then
          ellipse(far and "e" or "n",u,v-1,r,1)
        elseif i>1 and i<10 then
          ellipse(far and "b" or "n",u+.5,v,r-1,1)
        end
      end
    end
    stroke(far and "n" or "r",bx+lean*.2,by-height*.2,bx+lean*.85,by-height*.85)
    if not far then
      stroke("s",bx+lean*.56-2,by-height*.56-1,bx+lean-1,by-height-1,bx+lean,by-height-1)
    end
  end
  ear(x+(k.front and 4 or 1),y-3,k.farEar or 2,true)
  ear(x-4,y-4,k[5],false)
  grid(x-7,y-6,{
    ".....asaa....",
    "...sscaaaaa..",
    "..saafffscaf.",
    ".aafffaaffffn",
    "safffffnfffaf",
    ".ffnaafnfffafc",
    "naawwwcaffnccrk",
    ".wcwwwwccwwwckk",
    "wwwwwwwcccbkb..",
    ".wccccccttwc...",
    "..cccttttttn...",
    "...tttnnnb....."
  })
  if k.shut then
    grid(x,y-2,{"b....",".kkk.","....k"})
  else
    grid(x-3,y-3,{"k...kkk.","bkkkkkkk",".bkkkkdk","...kdpjk","....kkk."})
    stroke("w",x+2-dir,y-2,x+2,y-2)
  end
  if k.front then
    -- Both cheeks and eyes appear as the head crosses the planted feet.
    grid(x-8,y-6,{
      ".....asasaa......",
      "...sccaaaaaaf....",
      "..saaffaaaffaf...",
      ".aafaaaafaafaaa..",
      ".afkkkfffffkkkf..",
      "afkwdkkaafkkwdkf.",
      "ffkkpjkccckkpjkff",
      "wwwkkkcrrrckkkwww",
      "wwwwwwwkkkwwwwwcc",
      ".wwwwccckcccwwct.",
      "..ccccbbtbbccct..",
      "....ttttttttt...."
    })
  end
  c:outline("outline")
end

-- Keys place the head, the brush, then the near ear tip's horizontal reach.
-- Hind toes stay on sand for two frames at 4 px of host travel per cel.
-- Poses 1 and 5 alternate the leading foot. The ears sweep back in pursuit.
local function scamper(chase)
  local reach=chase and 2 or 0
  local h=chase and 1 or 0
  local run={}
  for i,key in ipairs({
    {8,-12,-14,-13,-6,back=-8,hand=8,hy=-5},
    {8,-11,-15,-11,-5,back=-7,hand=6,hy=-4,tip=-1},
    {9,-13,-15,-10,-7,back=-9,hand=10,hy=-6,tip=-1},
    {9,-14,-14,-12,-8,back=-10,hand=11,hy=-7,tip=1},
    {8,-12,-13,-14,-7,back=-8,hand=9,hy=-5,tip=1},
    {8,-11,-14,-12,-6,back=-7,hand=7,hy=-4},
    {8,-12,-15,-10,-7,back=-9,hand=9,hy=-6,tip=-1},
    {9,-14,-15,-11,-8,back=-10,hand=11,hy=-7}
  }) do
    local stride=(i-1)%4+1
    local lead=({2,-2,-7-reach,-8-reach})[stride]
    local trail=({-8-reach,-7,-3,1})[stride]
    local lift=({-2,-2,-3,-5})[stride]
    local curl=({-4,-5,-5,-3})[stride]
    if i<=4 then
      key.near,key.ny,key.far,key.fy=lead,lift,trail,curl
    else
      key.near,key.ny,key.far,key.fy=trail,curl,lead,lift
    end
    key[1],key[2],key[3]=key[1]+reach,key[2]+h,key[3]-reach
    key[5]=math.max(-9,key[5]-reach)
    key.farEar=key[5]+6-reach
    key.hand=key.hand+reach
    run[i]=key
  end
  return run
end

local rest={7,-13,-13,-11,-6}
local clips={
  {"idle",150,{
    rest,{7,-14,-13,-11,-6,hand=7},
    {7,-14,-13,-12,-5,farEar=3,hand=7},
    {8,-14,-14,-12,-6,farEar=4,hand=8,tip=-1},
    {8,-13,-14,-12,-7,farEar=3,tip=-1},
    {7,-12,-13,-11,-7,shut=true},
    {7,-12,-13,-10,-6,farEar=1},
    {7,-13,-13,-10,-5,tip=-1}
  }},
  {"patrol",100,scamper(false)},
  {"turn",100,{
    rest,{4,-12,-11,-12,-4,hip=-2,near=-4,far=3,hand=6,farEar=5},
    {1,-13,-6,-14,-6,front=true,angle=-107,spread=.66,hip=-2,farEar=6,near=-6,far=1},
    {0,-14,-3,-15,-5,front=true,angle=-100,spread=.45,hip=-2,farEar=5,near=-6,far=1},
    {5,-12,-10,-14,-7,hip=-2,near=-4,far=3,farEar=2,tip=1},rest
  }},
  {"pursuit",50,scamper(true)},
  {"hurt",50,{
    {5,-13,-13,-11,-8,shut=true},
    {3,-16,-13,-10,-9,shut=true,back=-9,hand=8,hy=-8},
    {3,-17,-14,-12,-6,shut=true,back=-9,hand=8,hy=-9,tip=1},
    {5,-14,-14,-14,-4,farEar=4,tip=1},
    {7,-12,-13,-12,-5,farEar=3}
  }},
  {"defeat",100,{
    {4,-16,-13,-11,-8,hand=9,hy=-9},
    {4,-17,-14,-12,-7,back=-9,hand=8,hy=-10},
    {6,-14,-15,-15,-5,hand=10,hy=-7},
    {9,-10,-15,-14,-7,back=-7,near=-6,hand=12,hy=-3},
    {10,-7,-15,-12,-9,angle=-149,farEar=-4,back=-7,near=-7,hand=13,hy=-2},
    {10,-8,-15,-10,-9,angle=-167,spread=.66,farEar=-7,back=-7,near=-7,hand=13,hy=-2,tip=1},
    {10,-7,-15,-11,-10,angle=-161,spread=.64,farEar=-9,back=-7,near=-7,hand=13,hy=-2},
    {10,-7,-15,-9,-10,angle=-176,spread=.43,farEar=-9,back=-7,near=-7,hand=13,hy=-2,tip=1}
  }},
  -- Sand Fan. Curl across the feet, dig twice, then snap the brush
  -- out from the flank. The ears flatten until the grit has cleared.
  {"attack",100,{
    rest,
    {8,-12,-14,-13,-5,angle=-104,hand=10,hy=-5,dig=13,depth=-4},
    {9,-11,-15,-12,-6,angle=-66,spread=.76,hand=11,hy=-2,dig=15},
    {8,-10,-18,-11,-7,angle=-25,spread=.63,wrap=true,hand=8,hy=-2,dig=12},
    {9,-11,-18,-9,-8,angle=-5,spread=.45,wrap=true,hand=12,hy=-3,dig=15,depth=-3},
    {8,-10,-16,-8,-9,angle=-3,spread=.36,wrap=true,hand=9,hy=-2,dig=13,farEar=-2},
    {6,-10,-14,-9,-10,angle=0,spread=.42,wrap=true,hand=7,hy=-2,dig=11,farEar=-5,shut=true},
    {10,-9,-15,-13,-10,angle=-178,spread=.81,hand=13,hy=-2,dig=16,farEar=-9,shut=true},
    {10,-10,-16,-14,-10,angle=-145,spread=1.16,hand=13,hy=-2,dig=16,farEar=-8,shut=true},
    {9,-11,-15,-15,-9,angle=-114,hand=12,hy=-3,dig=14,depth=-3,farEar=-6,shut=true},
    {8,-12,-14,-12,-7,angle=-118,hand=10,hy=-4,farEar=1},
    rest
  }}
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      if name=="defeat" then k.shut=true end
      draw(s:cel("Dune Podskip",frame),k,name=="turn" and i>3 and -dir or dir)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
