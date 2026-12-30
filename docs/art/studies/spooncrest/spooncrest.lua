-- Spooncrest, shell meadow wader. Ground (54,84). The host supplies
-- horizontal travel and the spray that follows the slap of the bill.
local palette=require("palette")
for _,swatch in ipairs({
  {"ink","#26223d"},{"night","#413763"},{"slate","#716097"},{"blue","#92c5db"},
  {"mulberry","#8f3c64"},{"berry","#c83e60"},{"rose","#f16875"},{"apricot","#ff9c6d"},
  {"shell","#ffc99c"},{"blush","#f4a8aa"},{"lilac","#c87d95"},
  {"pearl","#ffe6cb"},{"snow","#fffde5"},{"gold","#ffc43d"},{"honey","#e87a29"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=108,h=100,palette=palette}
local function round(x) return math.floor(x+.5) end
local function bird(c,face,k)
  local x,y,h,v=table.unpack(k)
  local scale=k.turn or 1
  local function at(a,b,angle)
    local co,si=math.cos(angle or 0),math.sin(angle or 0)
    local function pos(i,j)
      local u=round(54+(a+i*co-j*si-54)*scale)
      return u,round(b+j*co+i*si)
    end
    local function points(...)
      local p,z={},{...}
      for i=1,#z,2 do p[#p+1]={pos(z[i],z[i+1])} end
      return p
    end
    local function poly(col,...) c:poly(points(...),col) end
    local function line(col,...) c:path(points(...),col) end
    local function oval(col,i,j,r,t)
      local u,w=pos(i,j)
      c:ellipse(u,w,round(r*scale),t or r,col,true)
    end
    return poly,line,oval
  end
  local p,l,o=at(0,0)
  local function leg(near,f)
    local a,b,u,w=table.unpack(f)
    local hip=x+(near and -4 or 5)
    local dark,bright=near and "night" or "ink",near and "apricot" or "berry"
    p(dark,hip-3,y+6,hip+3,y+6,u+2,w,u-2,w)
    l(near and "slate" or "night",hip-2,y+7,u-1,w)
    o("ink",u,w,2)
    p("mulberry",u-1,w,u+1,w,a+1,b,a-1,b)
    l(bright,u,w,a,b)
    l("ink",a-3,b+1,a,b-1,a+5,b,a+7,b+1)
    l(bright,a,b-1,a+4,b-1)
    l("ink",a,b,a+4,b+1)
    l(bright,u-1,w-1,u+1,w-1)
  end
  leg(false,k.far or {59,81,56,68})
  leg(true,k.near or {46,81,42,68})
  -- Long rosy train under the folded wing.
  local tp,tl=at(x-9,y-4,k.tail)
  tp("mulberry",7,1,-9,-3,-26,-1,-18,2,-30,6,-17,6,-23,10,-11,9,-16,14,4,8)
  tp("rose",3,1,-10,-2,-23,-1,-13,1,-26,5,-12,4,-20,9,-6,6)
  tl("apricot",-24,4,-9,0,-4,0)
  tl("shell",-16,-1,-8,-2)
  tp("berry",-1,3,-14,12,-2,9,7,5)
  local bp,bl,bo=at(x,y)
  bo("mulberry",0,0,17,12)
  bo("lilac",1,0,16,11)
  bo("blush",1,-1,16,11)
  bo("pearl",2,-2,15,11)
  bp("snow",4,-11,14,-7,15,-1,8,6,9,2,3,7,2,2,-7,5)
  -- A spring-like neck. Bring the back of the bend through before
  -- unwinding the throat toward the water.
  local path={}
  local uncoil=math.max(0,math.min(1,(v-y+16)/20))
  for i=0,32 do
    local t=i/32
    local function bezier(a,b,d,e)
      return a*(1-t)^3+3*b*t*(1-t)^2+3*d*t*t*(1-t)+e*t^3
    end
    path[i]={bezier(x+9,x+27,h-21+uncoil*14,h-2),bezier(y,y-12+uncoil*18,v+7-uncoil*15,v+1),round(4+5*(1-t)^4)}
  end
  for _,coat in ipairs({{"lilac",0,0,0},{"blush",0,-1,1},{"pearl",-1,-1,1},{"snow",-2,-1,2}}) do
    for i=0,32 do
      local a,b,r=table.unpack(path[i])
      o(coat[1],a+coat[2],b+coat[3],r-coat[4])
    end
  end
  bp("blush",9,-11,13,-8,17,-4,12,4,13,0,7,6,9,1,5,3)
  bp("snow",8,-10,15,-7,14,-3,11,0,11,-4,7,1)
  -- The outer primaries and two shorter ranks of scalloped coverts.
  local wp,wl,wo=at(x+5,y-5,k.wing)
  wp("mulberry",2,-2,-6,-8,-17,-6,-26,1,-32,7,-24,7,-25,11,-15,10,-16,13,-7,11,0,7)
  for j=0,3 do
    local a,b=-17-j*5,12-j*2
    wp("berry",-2,1,a+8,b-6,a,b,a+8,b-1,-1,6)
    wp("rose",-5,1,a+6,b-4,a+2,b-1,a+8,b-2,-6,5)
    wl("apricot",a+4,b-2,a+10,b-5)
  end
  wp("apricot",3,-2,-4,-7,-13,-6,-24,2,-18,1,-22,5,-13,4,-15,8,-8,7,-9,10,-3,8,3,4)
  wp("shell",3,-3,-4,-7,-13,-6,-21,0,-14,-2,-19,3,-11,1,-13,6,-5,3,-6,7,2,4)
  wp("snow",3,-2,-3,-7,-12,-6,-17,-2,-10,-3,-13,0,-6,-1,-7,2,-1,0,-1,3,3,1)
  wl("pearl",-17,2,-12,0)
  wl("snow",-10,4,-7,3)
  wl("snow",-4,5,-2,4)
  -- Shell-pink crest with three individual sunlit barbs.
  local cp,cl=at(h-4,v-4,k.crest)
  cp("berry",3,3,-6,-3,-11,-9,-5,-7,-4,-11,0,-7,3,-12,4,-5,3,1)
  cp("apricot",2,1,-9,-8,-4,-5,-3,-9,0,-5,3,-10,2,-3)
  cl("snow",-2,-7,0,-3,1,0)
  cl("gold",-8,-7,-5,-5)
  local hp,hl,ho=at(h,v,k[5])
  ho("blush",0,0,8,7)
  ho("pearl",0,-1,8,6)
  hp("snow",7,-2,4,-6,-3,-7,-10,-4,-6,-4,-12,0,-5,-1,-9,3,-2,2)
  hp("rose",-7,0,2,-2,6,2,1,4,-4,4,-1,2)
  hp("ink",-5,-2,2,-2,6,-2,12,0,18,1,23,-1,27,-1,30,1,30,4,26,6,22,6,17,4,8,4,5,3,0,2)
  hp("night",7,-1,18,2,24,0,28,1,23,4,17,3,9,2)
  hp("honey",22,0,27,-1,30,1,30,4,26,6,22,6,24,3)
  hp("gold",22,0,27,-1,30,1,29,3,25,4)
  hl("snow",24,0,27,0,28,1)
  hl("blue",7,-1,12,1,17,2)
  hl("outline",8,3,19,3,24,5,29,4)
  ho("ink",2,0,4,3)
  if k.shut then
    hl("apricot",-1,0,2,1,4,0)
  else
    ho("gold",2,0,2)
    ho("outline",2,0,1)
    hl("snow",1,-1,2,-1)
  end
  hl("snow",-4,-4,1,-5,4,-4)
  c:outline("outline")
  if face==-1 then
    for j=0,99 do
      for i=0,53 do
        local a,b=c:get(i,j),c:get(107-i,j)
        c:px(i,j,b)
        c:px(107-i,j,a)
      end
    end
  end
end
-- Each stride starts from toe contact. The support foot moves back
-- four pixels per pose while the other folds under the flank.
local gait={
  {60,81,54,67},{56,81,52,68},{52,81,49,67},{48,81,46,66},
  {44,81,42,66},{41,77,41,66},{49,70,43,64},{59,73,50,62}
}
local clips={
  {"idle",150,{
    {51,49,68,21,.14},
    {51,48,68,20,.14,tail=-.04,wing=-.04},
    {51,48,69,19,.1,tail=.03,wing=-.02,crest=-.06},
    {51,48,69,20,.09,tail=.07,wing=.04,crest=-.04},
    {51,49,69,22,.12,tail=.04,wing=.07},
    {51,50,68,24,.21,wing=.04,crest=.08,shut=true},
    {51,50,67,24,.24,tail=-.07,crest=.03},
    {51,49,67,22,.18,tail=-.08,wing=-.05},
  }},
  {"patrol",100,{
    {51,50,72,24,.16,tail=.06},{51,51,71,26,.17,tail=.10,wing=.07},
    {51,49,68,23,.16,tail=-.01,wing=.03},{51,48,69,21,.12,tail=-.08,wing=-.04},
    {51,50,72,24,.16,tail=.03},{51,51,71,26,.19,tail=.08,wing=.06},
    {51,49,68,23,.17,tail=-.02,wing=.03},{51,48,69,21,.14,tail=-.08,wing=-.05},
  }},
  {"turn",100,{
    {51,49,68,21,.14},{52,51,62,24,.23,turn=.87,tail=.12,wing=.13},
    {53,52,55,26,.44,turn=.57,tail=.23,wing=.35},
    {53,51,61,24,.28,turn=.60,tail=.19,wing=.34},
    {52,48,67,20,.12,turn=.85,tail=-.05,wing=.16},{51,49,68,21,.14},
  }},
  {"pursuit",50,{
    {53,51,75,31,.16,wing=.24,tail=.18},{53,53,75,34,.17,wing=.42,tail=.26},
    {53,50,73,31,.15,wing=.31,tail=.19},{53,48,74,28,.10,wing=.14,tail=.06},
    {53,51,75,31,.16,wing=.21,tail=.14},{53,53,75,34,.17,wing=.4,tail=.24},
    {53,50,73,31,.15,wing=.33,tail=.20},{53,48,74,28,.10,wing=.15,tail=.05},
  }},
  {"hurt",50,{
    {49,51,62,26,.24,shut=true,tail=.13},
    {46,49,52,22,-.24,shut=true,wing=.42,crest=.11,tail=-.08},
    {47,48,54,20,-.26,shut=true,wing=.71,crest=.16,tail=-.18},
    {49,49,59,21,-.12,wing=.44,tail=-.14},{51,50,65,23,.09,wing=.15},
  }},
  {"defeat",100,{
    {48,49,56,22,-.22,wing=.36},{47,52,54,24,-.17,wing=.78,tail=-.15},
    {48,56,58,32,.16,wing=.88,tail=.02},
    {49,63,66,42,.49,wing=.6,tail=.24,near={46,81,36,74},far={59,81,49,74}},
    {50,70,73,59,.61,wing=.33,tail=.45,near={46,81,34,77},far={59,81,49,77}},
    {50,68,75,72,.16,wing=.09,tail=.27,crest=-.4},
    {50,70,74,73,.11,wing=-.08,tail=.09,crest=-.65},
    {50,70,74,74,.05,wing=-.13,tail=.02,crest=-.85},
  }},
  -- Draw the bill level, recoil and flare the wing. Pose eight scoops
  -- at 700 ms. Keep the bill low as water runs off the lip.
  {"attack",100,{
    {51,50,68,23,.12},{50,51,64,24,0,wing=.12,tail=.05},
    {49,52,59,25,-.11,wing=.32,tail=.04,crest=.15},
    {48,53,54,27,-.14,wing=.52,tail=-.04,crest=.2},
    {48,54,54,28,-.14,wing=.55,tail=-.1,crest=.22},
    {51,52,68,30,.19,wing=.76,tail=.03,crest=-.21},
    {54,53,80,43,.65,wing=.98,tail=.25,crest=-.28},
    {56,56,82,60,.68,wing=.85,tail=.44,crest=-.16,shut=true},
    {56,57,79,63,.53,wing=.51,tail=.52,crest=.22},
    {55,56,77,60,.44,wing=.26,tail=.41,crest=.12},
    {53,53,75,45,.38,wing=-.02,tail=.2,crest=-.28},
    {51,50,71,29,.28,wing=-.09,tail=-.03,crest=-.16},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      if name=="patrol" or name=="pursuit" then
        k.near,k.far=gait[i],gait[(i+3)%8+1]
        k.crest=(name=="pursuit" and -.34 or -.06)+.09*math.sin(1.57*i)
      elseif name=="defeat" then
        k.shut=true
        if i>=6 then k.near,k.far={46,81,34,77},{59,81,49,77} end
      end
      frame=frame+1
      bird(s:cel("bird",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
