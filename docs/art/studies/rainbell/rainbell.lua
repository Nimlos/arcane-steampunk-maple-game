-- Rainbell · N11 Fog gardens. The root bulb bears the face. The stalk
-- flexes independently so the crown can swing past its planted toes.
local palette = require("palette")
for _,sw in ipairs({
  {"night","#242039"},{"plum","#512556"},{"fold","#783b8a"},{"violet","#9956ca"},
  {"lilac","#c286ff"},{"rose","#f6b6f4"},{"rim","#fff1d2"},
  {"pine","#123941"},{"bay","#146558"},{"leaf","#45ab62"},{"bud","#97d745"},
  {"lime","#e3fa76"},{"resin","#b34e28"},{"honey","#ff9c28"},{"gold","#ffe266"}
}) do palette[#palette+1]=sw end
local s=px.sprite{w=100,h=90,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,face,k)
  local x,y,bx,by,swing,tail=table.unpack(k)
  local ox,oy,w,h,lean
  local function at(a,b,width,height,shear)
    ox,oy,w,h,lean=a,b,width or 1,height or 1,shear or 0
  end
  local function pt(a,b)
    return 50+face*round(ox+a*w+b*lean),80+round(oy+b*h)
  end
  local function pts(...)
    local v,t={...},{}
    for i=1,#v,2 do t[#t+1]={pt(v[i],v[i+1])} end
    return t
  end
  local function p(col,...) c:poly(pts(...),col) end
  local function l(col,...) c:path(pts(...),col) end
  local function oval(col,a,b,rx,ry)
    local u,v=pt(a,b)
    c:ellipse(u,v,rx,ry or rx,col,true)
  end

  -- A recurved scape. Sample a pair of cubic rails around the bend.
  local arch=k.arch or -19
  local function stem(t)
    local q=1-t
    return q^3*(x-3)+3*q*q*t*arch+3*q*t*t*(bx-19)+t^3*bx,
      q^3*(y-4)+3*q*q*t*(by+6)+3*q*t*t*(by-9)+t^3*by
  end
  at(0,0)
  for j,col in ipairs({"pine","leaf","bud"}) do
    for i=0,48 do
      local a,b=stem(i/48)
      oval(col,a-(j-1)*.52,b-(j-1)*.65,3-j)
    end
  end

  -- The trailing leaves catch up with the bulb on each bounce.
  at(x-4,y-4,1,1,-.05)
  p("pine",0,3,-14,0,-23,-10+tail,-23,-17+tail,-12,-14+tail,-4,-8)
  p("leaf",-2,-3,-9,-5,-16,-7+tail,-22,-16+tail,-11,-13+tail)
  p("bud",-4,-4,-13,-10+tail,-21,-15+tail,-13,-14+tail)
  l("lime",-21,-16+tail,-14,-14+tail,-11,-12+tail)
  p("pine",-2,6,-14,10,-22,8,-28,3+tail,-17,-2+tail,-9,-2)
  p("bay",-4,5,-12,8,-19,7,-26,3+tail,-15,-1+tail)
  p("leaf",-5,4,-15,2+tail,-26,4+tail,-19,0+tail,-14,-1+tail)
  l("bud",-25,3+tail,-16,3+tail,-10,5)
  l("lime",-20,0+tail,-15,-1+tail,-12,-1)
  at(x+6,y-4,-.66,1)
  p("pine",0,6,-16,2,-23,-8-tail,-9,-7,-3,-5)
  p("leaf",-5,0,-14,-1,-21,-7-tail,-10,-6)

  local function foot(key,near)
    local a,b=key[1],key[2]
    at(0,0)
    local hip=x+(near and -4 or 4)
    p("pine",hip-3,y+1,hip+3,y+2,a+3,b-4,a-3,b-3)
    at(a,b)
    p("pine",-5,-1,-4,-5,0,-7,4,-5,6,-1)
    p(near and "leaf" or "bay",-4,-2,-3,-5,0,-6,4,-4,4,-2)
    l(near and "bud" or "leaf",-3,-4,-1,-5,1,-5)
    l("honey",3,-3,4,-2,5,-2)
  end
  foot(k.far or {8,-1},false)
  foot(k.near or {-7,-1},true)
  at(x,y)
  oval("pine",0,0,13,10)
  oval("bay",-1,0,11,9)
  p("leaf",-12,-3,-9,4,-3,8,-10,5,-12,2)
  oval("night",3,0,10,7)
  p("pine",-11,-6,-2,-10,11,-7,10,-4,4,-1,1,-4,-7,1)
  p("leaf",-12,-5,-9,-10,-3,-12,4,-11,11,-6,5,-4,0,-7,-6,-4,-11,-1)
  p("bud",-11,-6,-8,-10,-4,-11,3,-10,-4,-8,-7,-5,-11,-3)
  l("lime",-10,-8,-7,-10,-3,-10)
  l("bud",1,-9,5,-6,8,-6)
  l("rune_l",-10,1,-9,2)
  at(x+(k.front and -4 or 0),y)
  for _,u in ipairs({1,10}) do
    if k.shut then l("gold",u-2,1,u,2,u+1,1)
    else
      oval("honey",u,1,1,2)
      l("gold",u,0,u,2)
      l("rim",u-1,0,u,0)
    end
  end
  l("leaf",3,5,5,6,7,5)
  -- Pendant, shaded back petals, and three fluted front petals.
  local height=k.height or 1
  local width=k.width or 1
  local slant=k.slant or .11
  at(bx,by,width,height,slant)
  p("plum",-16,19,-9,10,10,10,16,19,10,24,4,21,-4,24,-10,22)
  p("fold",-13,20,-7,16,11,18,8,22,3,20,-5,22)
  l("rose",7,22,10,23,13,21)
  local r=k.bead or 3
  local drop=k.drop or 28
  l("resin",1,17,1+swing,drop)
  l("gold",0,17,swing,drop)
  oval("resin",swing,drop,r,r+1)
  oval("honey",swing,drop,r-1,r)
  oval("gold",swing-1,drop-1,r-2,r-2)
  l("rim",swing-1,drop-2,swing,drop-2)
  -- A recurved lip on each side.
  for _,side in ipairs({-1,1}) do
    at(bx,by,width*side,height,slant)
    p("plum",0,1,7,2,11,6,13,14,17,17,14,21,9,22,1,17)
    p("violet",2,3,8,4,10,7,12,15,16,17,13,20,8,20)
    p(side<0 and "rose" or "lilac",5,3,9,6,11,13,14,17,10,16,8,12)
    l("rim",10,17,13,18,16,17)
    l("rose",10,18,13,19)
  end
  at(bx,by,width,height,slant)
  p("fold",-5,2,3,2,7,9,8,16,11,19,8,21,4,22,0,21,-6,23,-12,19,-8,14,-8,7)
  p("lilac",-5,3,2,3,6,8,7,15,10,19,5,21,-1,19,-6,22,-11,19,-7,14,-7,8)
  p("violet",1,5,5,8,7,16,9,19,5,18,3,16)
  p("rose",-5,5,-2,6,-3,14,-7,19,-9,18,-6,13)
  l("rim",-6,11,-5,7,-3,6)
  l("rose",-1,11,0,15,3,18)
  l("rim",-11,18,-7,20,-2,18,1,18,5,20,9,19)
  l("gold",-5,16,-4,15)
  l("rim",2,13,2,14)
  l("rose",9,10,10,12)
  p("pine",-8,6,-7,0,-2,-3,3,-2,8,4,3,3,0,6,-3,3)
  p("leaf",-7,4,-6,0,-2,-2,2,-1,6,2,2,1,0,4,-3,1)
  l("lime",-6,1,-2,-1,0,0)
  c:outline("outline")
end
-- Bulb x/y, calyx x/y, pendant swing, trailing leaf deflection.
local clips={
  {"idle",150,{
    {0,-14,9,-59,1,0},{0,-14,10,-58,0,-1},
    {0,-13,11,-57,-1,-1},{0,-13,11,-56,-2,0},
    {0,-14,10,-57,-1,1,shut=true},{0,-15,9,-59,1,1},
    {0,-15,8,-61,2,1},{0,-14,8,-60,2,0},
  }},
  {"patrol",100,{
    {0,-14,10,-59,-2,1},{1,-13,12,-56,-3,-1},
    {1,-15,11,-57,-2,-2},{0,-17,9,-60,1,0},
    {0,-14,8,-60,3,2},{1,-13,10,-57,2,-1},
    {1,-15,11,-56,1,-2},{0,-17,10,-58,0,0},
  }},
  {"turn",100,{
    {0,-14,10,-59,0,0},{1,-13,7,-56,2,2,arch=-11},
    {0,-14,2,-57,3,3,front=true,arch=-1,slant=0},
    {0,-15,-1,-60,-3,3,front=true,arch=-3,slant=0},
    {1,-14,5,-60,-4,1,arch=-13},{0,-14,9,-59,-2,0},
  }},
  {"pursuit",50,{
    {2,-14,15,-55,-5,-2},{3,-13,17,-52,-6,-4},
    {3,-16,16,-53,-4,-1},{2,-18,14,-56,0,2},
    {2,-14,13,-57,3,0},{3,-13,14,-53,1,-3},
    {3,-16,17,-51,-1,-2},{2,-18,16,-54,-4,1},
  }},
  {"hurt",50,{
    {-3,-13,6,-57,5,2,shut=true},{-5,-14,-4,-61,9,4,shut=true},
    {-4,-15,-9,-62,8,3,shut=true},{-2,-14,-5,-59,4,-1},
    {0,-13,4,-56,-1,-2},
  }},
  {"defeat",100,{
    {-3,-14,4,-60,4,1},{-5,-15,-8,-60,8,-2},
    {-4,-14,-19,-54,8,-3},{-1,-13,-24,-42,6,-3},
    {1,-12,-25,-30,2,-5,height=.87,slant=-.09},
    {1,-12,-24,-20,-3,-4,height=.7,slant=-.1,drop=20},
    {1,-12,-24,-20,0,-1,height=.7,slant=-.1,drop=20},
    {1,-12,-24,-20,0,-1,height=.7,slant=-.1,drop=20},
  }},
  -- Bell Bow. Straighten the stem, gather dew, let the pendant swing
  -- out ahead of the lip. The petal skirt spreads at ground contact.
  {"attack",100,{
    {-1,-13,9,-56,2,1},{-2,-13,6,-59,4,2,bead=4},
    {-2,-14,3,-65,5,3,bead=4,arch=-14},
    {-1,-15,1,-70,3,3,bead=5,arch=-10,slant=0},
    {-1,-15,0,-71,0,2,bead=5,arch=-8,slant=0},
    {0,-14,13,-65,-5,0,bead=5,arch=-5,slant=-.1},
    {2,-13,26,-46,-6,-2,bead=5,arch=0,slant=-.12},
    {3,-12,25,-20,4,-5,width=1.24,height=.75,arch=7,slant=0,drop=18,shut=true},
    {2,-12,25,-24,8,-4,width=1.1,height=.87,arch=6,slant=.12,drop=21,shut=true},
    {1,-13,23,-32,7,-2,arch=0,slant=.2,drop=25},
    {0,-15,18,-50,5,2,arch=-11,slant=.18},
    {0,-14,11,-59,3,2},
  }},
}
-- Host moves four pixels per pose. Each support root rolls back the
-- same distance while the other curls up and swings through.
local stride={{8,-1},{4,-1},{0,-1},{-4,-1},{-8,-1},{-6,-4},{0,-6},{6,-4}}
local run={{10,-1},{4,-1},{-2,-1},{-8,-1},{-10,-3},{-5,-6},{2,-8},{8,-5}}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      if name=="patrol" or name=="pursuit" then
        local gait=name=="patrol" and stride or run
        k.near,k.far=gait[i],gait[(i+3)%8+1]
      elseif name=="defeat" then k.shut=true end
      frame=frame+1
      draw(s:cel("plant",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
