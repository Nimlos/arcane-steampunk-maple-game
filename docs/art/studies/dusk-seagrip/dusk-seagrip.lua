-- Dusk Seagrip, N15. Four rays brace on the shelf as the striped one rakes.
-- Adapted from the Seagrip mantle and scuttle. Ground stays at (54,74).
local palette = require("palette")
for _,swatch in ipairs({
  {"deep","#291e50"},{"band","#493479"},{"reef","#6051ad"},
  {"pool","#9487df"},{"mint","#e2cbff"},{"milk","#fffbd9"},
  {"wine","#482069"},{"rust","#74349c"},{"orchid","#ad50cc"},
  {"lilac","#ee95ec"},{"pearl","#ffdcf4"},{"foam","#fe858c"},
  {"ochre","#ba512a"},{"gold","#ffa528"},{"butter","#ffe57a"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=108,h=84,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,face,k)
  local bob,curl,bunch,lean=table.unpack(k)
  local y,x=-13+math.min(0,bob),lean
  local function oval(col,u,v,a,b)
    local U,V=54+face*round(u),74+round(v)
    if a==0 or b==0 then c:line(U-a,V,U+a,V,col)
    else c:ellipse(U,V,a,b or a,col,true) end
  end
  local function line(col,...)
    local xy,points={...},{}
    for i=1,#xy,2 do
      points[#points+1]={54+face*round(xy[i]),74+round(xy[i+1])}
    end
    c:path(points,col)
  end

  -- A ray tapers from a broad shoulder to a small star-shaped pad.
  local function ray(root,bend,arch,tx,ty,far)
    local function point(t)
      local a,b=(1-t)^2,2*t*(1-t)
      return a*(x+root)+b*bend+t*t*tx,a*(y+4)+b*arch+t*t*ty
    end
    for pass=1,2 do
      for j=0,28 do
        local t=j/28
        local u,v=point(t)
        local r=round(5-3*t)
        if pass==1 then
          oval("deep",u,v,r+1)
        else
          local stripe=(j>=10 and j<=13) or (j>=20 and j<=22)
          oval(stripe and "deep" or "band",u,v,r)
          oval(stripe and "band" or "pool",u,v-1,r)
          if not stripe then
            oval(far and "mint" or "milk",u,v-r+1,1,0)
          end
        end
      end
    end
    for _,t in ipairs({.53,.81}) do
      local u,v=point(t)
      oval("milk",u,v-2,0)
    end
    oval("wine",tx,ty,2)
    oval("foam",tx,ty-1,1,0)
    line("foam",tx,ty-2,tx,ty)
    oval("milk",tx,ty-1,0)
  end
  -- The raking arm bears gold rings and a row of soft sucker pads.
  -- Each key sets the first bend, wrist, second bend and tip.
  local function rake(ax,ay,bx,by,cx,cy,dx,dy)
    local function point(t)
      local u,v=x+7,y+3
      local a,b,p,q=ax,ay,bx,by
      if t>.6 then
        u,v,a,b,p,q=bx,by,cx,cy,dx,dy
        t=(t-.6)/.4
      else t=t/.6 end
      return (1-t)^2*u+2*t*(1-t)*a+t*t*p,(1-t)^2*v+2*t*(1-t)*b+t*t*q
    end
    -- Colour each ring across the arm, even as the curve doubles back.
    local skin={}
    for i=0,48 do
      local u,v=point(i/48)
      local r=5-3*i/48
      oval("deep",u,v,round(r)+1)
      for q=math.ceil(v-r),math.floor(v+r) do
        skin[q]=skin[q] or {}
        for p=math.ceil(u-r),math.floor(u+r) do
          local d=((p-u)^2+(q-v)^2)/(r*r)
          local last=skin[q][p]
          if d<=1 and (not last or last.d>d) then
            local light=(u-p+v-q)/r
            local ring=(i>=8 and i<=13) or (i>=22 and i<=27) or (i>=36 and i<=40)
            local col
            if ring then
              col=light>.5 and "butter" or light>-.45 and "gold" or "ochre"
            else
              col=light>.6 and "lilac" or light>-.35 and "orchid" or "wine"
            end
            skin[q][p]={d=d,col=col}
          end
        end
      end
    end
    for q,row in pairs(skin) do
      for p,pixel in pairs(row) do oval(pixel.col,p,q,0) end
    end
    for _,i in ipairs({13,20,28,37,44}) do
      local u,v=point(i/48)
      local a,b=point((i+1)/48)
      local angle=math.atan(b-v,a-u)
      local r=round(5-3*i/48)
      u,v=u-r*math.sin(angle),v+r*math.cos(angle)
      oval("wine",u,v,2,1)
      oval("foam",u,v-1,1)
      oval("milk",u,v-1,0)
    end
    oval("gold",dx,dy,2)
    oval("butter",dx-1,dy-1,1)
    oval("milk",dx-1,dy-2,0)
  end
  rake(table.unpack(k.rake or {28,-6,27,-20-curl,26,-30-curl,19,-23-curl}))
  ray(-6,-19,-9,-24-(k.fan or 0),math.min(-6,-18+curl+(k.drop or 0)),true)
  local function foot(side,shift,lift)
    local tx=side*(18-12*bunch+(k.fan or 0))+shift
    ray(side*5,side*(13-7*bunch)+shift/2,-10-lift,tx,-5-lift,false)
  end
  foot(-1,k.rear or 0,k.upRear or 0)
  foot(1,k.front or 0,k.upFront or 0)
  oval("deep",x,y+3,13,7)
  oval("reef",x,y+2,13,7)
  oval("pool",x+1,y+1,12,7)
  oval("mint",x+4,y+2,8,5)
  ray(-3,x-7,-9,(k.toe or 0)-3,-5-(k.upToe or 0),false)

  -- The violet mantle has radial ribs and a crown of rounded spines.
  local h=(k.h or 0)-math.max(0,bob)
  local function dot(col,u,v,a,b) oval(col,x+u,y+v,a,b) end
  dot("wine",-1,-5,13,7+h)
  dot("rust",-1,-6,13,7+h)
  dot("orchid",-2,-7,11,6+h)
  dot("lilac",-4,-9-h,7,3)
  for _,p in ipairs({{-11,-10},{-5,-13},{3,-12},{9,-9}}) do
    local u,v=p[1],p[2]-h
    dot("ochre",u,v,2,2)
    dot("gold",u,v-1,2,1)
    dot("butter",u-1,v-1,1)
    dot("milk",u-1,v-2,0)
  end
  for _,u in ipairs({-10,-5,1,7}) do
    local v=math.abs(u)<7 and -6 or -5
    dot("rust",u,v,3,2)
    dot("orchid",u-1,v-1,3,2)
    dot("lilac",u-1,v-1,2,1)
    dot("pearl",u-2,v-2,1,0)
  end
  dot("milk",-6,-10-h,2,0)
  dot("butter",-9,-1,1)
  dot("milk",-6,0,0)
  dot("milk",-11,1,0)
  dot("milk",-9,-9-h,1,0)
  -- Dark glossy eyes, coral freckles and a tiny puckering mouth.
  local gaze=k.gaze or 0
  for _,u in ipairs({2-gaze,10-gaze}) do
    if k.shut then
      line("outline",x+u-1,y+2,x+u,y+1,x+u+1,y+2)
    else
      dot("deep",u,1,2,3)
      dot("outline",u,1,2,2)
      dot("pool",u,3,1,0)
      dot("milk",u-1,0,0)
    end
  end
  dot("foam",-2-gaze,3,1,0)
  dot("milk",-4-gaze,2,0)
  if k.gasp then dot("wine",6-gaze,4,1)
  else line("deep",x+5-gaze,y+3,x+6-gaze,y+4,x+7-gaze,y+3) end
  c:outline("outline")
end
-- Two outer supports and the middle pad trade the load every four poses.
-- Stance toes retreat 4 px per pose, matching the host's horizontal travel.
local function scuttle(chasing)
  local keys={}
  local offsets={6,2,-2,-6,-8,-4,2,7}
  local rise={0,0,0,0,2,4,5,3}
  for i=1,8 do
    local j=(i+3)%8+1
    local wave=({0,2,3,2,0,-2,-3,-2})[i]
    local stride=({0,-1,-2,-1})[(i-1)%4+1]
    local high=chasing and 2 or 0
    keys[i]={stride-high,wave,chasing and -.14 or 0,chasing and 3 or 0,
      rear=offsets[i],front=offsets[i],toe=offsets[j],
      upFront=rise[i],upRear=rise[i],upToe=rise[j],
      drop=chasing and -5 or 0,gasp=chasing}
  end
  return keys
end
-- Keys describe mantle bounce, free ray curl, tuck fraction, body lean.
local clips={
  {"idle",150,{
    {0,0,0,0},{-1,2,0,0},{-2,3,0,0},{-2,2,0,1},
    {-1,0,0,1},{0,-2,0,1},{1,-3,0,0,shut=true},{0,-2,0,0},
  }},
  {"patrol",100,scuttle(false)},
  {"turn",100,{
    {0,0,0,0},{-1,2,.15,-1,gaze=3,upFront=2,rake={19,-8,20,-21,18,-30,14,-26}},
    {-3,3,.28,0,gaze=6,upToe=3,rake={9,-10,8,-22,5,-29,1,-29}},
    {-3,1,.28,0,gaze=6,upToe=2,rake={9,-10,8,-22,5,-29,1,-29}},
    {-1,-2,.15,0,gaze=3,upRear=2,rake={19,-8,20,-17,18,-28,14,-24}},{0,0,0,0},
  }},
  {"pursuit",50,scuttle(true)},
  {"hurt",50,{
    {-1,-1,.1,-2,shut=true},{-4,-3,.03,-5,drop=-5,shut=true,gasp=true},
    {-3,-2,.07,-4,drop=-7,shut=true},{1,2,.2,-2},{0,1,0,0},
  }},
  {"defeat",100,{
    {-2,0,0,-3,gasp=true},
    {-5,3,-.15,-4,drop=-6,gasp=true,shut=true,rake={21,-9,20,-21,19,-34,11,-32}},
    {-3,4,-.2,-4,drop=-8,shut=true,rake={20,-8,24,-19,25,-30,19,-36}},
    {0,2,-.25,-3,drop=-3,shut=true,rake={26,-6,29,-15,34,-23,32,-30}},
    {4,0,-.3,-2,drop=8,shut=true,rake={24,-8,31,-8,38,-8,41,-14}},
    {2,-1,-.38,-2,drop=10,shut=true,rake={22,-8,30,-6,36,-6,41,-5}},
    {4,1,-.45,-2,drop=12,shut=true,rake={24,-8,30,-8,35,-8,39,-8}},
    {5,0,-.5,-2,drop=14,shut=true,rake={23,-8,29,-6,34,-6,38,-5}},
  }},
  -- Sucker Sweep. Hold the rear tips down. Tension passes from the shoulder
  -- to the tip, then the pads peel free in reverse order after contact.
  {"attack",100,{
    {0,0,0,0,rake={28,-6,27,-20,26,-30,19,-23}},
    {1,3,-.08,-1,drop=1,rake={27,-7,26,-24,24,-33,17,-29}},
    {2,5,-.14,-2,drop=3,rake={25,-8,24,-27,20,-37,13,-34}},
    {3,6,-.2,-3,drop=4,gasp=true,rake={22,-9,21,-28,17,-39,8,-37}},
    {4,6,-.2,-3,drop=5,gasp=true,rake={21,-10,20,-28,15,-40,6,-38}},
    {4,6,-.2,-2,drop=5,gasp=true,rake={24,-10,25,-25,24,-36,18,-40}},
    {3,6,-.2,1,drop=5,shut=true,rake={26,-9,31,-16,37,-25,35,-32}},
    {3,6,-.2,3,drop=5,shut=true,rake={23,-11,32,-8,40,-5,45,-6}},
    {2,6,-.2,2,drop=5,rake={22,-10,31,-7,38,-6,44,-5}},
    {1,5,-.14,0,drop=3,rake={23,-8,30,-7,36,-6,39,-11}},
    {-2,3,-.08,-1,rake={25,-7,29,-14,33,-21,28,-24}},
    {0,0,0,0,rake={28,-6,27,-20,26,-30,19,-23}},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      draw(s:cel("star",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
