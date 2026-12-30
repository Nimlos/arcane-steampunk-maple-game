-- Rafttail, floating orchard proposal. 108 × 86, floor anchor (54,74).
-- The host owns translation, the splash behind the raft and the wave ahead.
local palette = require("palette")
for _,swatch in ipairs({
  {"bark","#442031"},{"wood","#773337"},{"nut","#ab5133"},{"ginger","#db7335"},
  {"gold","#ffa937"},{"honey","#ffd66b"},{"milk","#fff5bc"},{"shine","#fffef4"},
  {"fern","#123644"},{"deep","#09605c"},{"jade","#0a9270"},{"leaf","#27bf73"},
  {"lime","#9be361"},{"dew","#e4ffb9"},{"pink","#fb6086"},{"petal","#ffb5af"},
  {"rose","#b32c62"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=108,h=86,palette=palette}
local round=function(n) return math.floor(n+.5) end

local function draw(c,k)
  local function at(x,y,w,h,tilt)
    local function points(...)
      local a,t={...},{}
      for i=1,#a,2 do
        t[#t+1]={round(x+a[i]*(w or 1)),round(y+a[i+1]*(h or 1)+a[i]*(tilt or 0))}
      end
      return t
    end
    return function(col,...) c:poly(points(...),col) end,
           function(col,...) c:path(points(...),col) end,
           function(col,u,v,a,b) c:ellipse(u+x,v+y,a,b,col,true) end
  end
  local x,y=54+(k.dx or 0),55+(k.dy or 0)
  local tx,ty,open,tilt=table.unpack(k.pad)
  local p,l,e=at(0,0)
  -- A bowed muscular petiole loads against the haunch.
  for _,band in ipairs({{5,"fern"},{4,"deep"},{2,"jade"},{1,"lime"}}) do
    for i=0,48 do
      local t=i/48
      local a=x-9+(tx-x+9)*t-24*t*(1-t)
      local b=y+3+(ty-y-3)*t+36*t*(1-t)
      local r=band[1]
      c:circle(round(a),round(math.min(67,b))+r-5,r,band[2],true)
    end
  end

  -- Fold the disk almost edge-on as the paddle turns for impact.
  local P,L=at(tx,ty,k.width or 1,open,tilt)
  local rim={-19,-4,-16,-10,-10,-14,-4,-15,2,-14,9,-11,15,-5,18,3,
             16,10,10,14,2,16,-7,15,-14,11,-18,6,-5,1,-19,1}
  P("fern",table.unpack(rim))
  P("jade",-18,-4,-15,-10,-9,-13,-3,-14,4,-12,12,-7,16,0,15,7,
    9,11,0,13,-10,11,-16,6,-3,0,-18,0)
  P("leaf",-18,-4,-15,-10,-9,-13,-3,-14,4,-12,10,-8,-2,-2,-18,-1)
  P("deep",-13,8,-2,2,13,1,16,0,15,7,9,11,0,13)
  L("lime",-18,-5,-15,-10,-9,-13,-3,-14,4,-12)
  L("lime",-17,6,-2,0,14,-4)
  L("lime",-2,0,-5,-9,-3,-13)
  L("jade",-15,-8,-8,-5,-2,0,0,9,4,13)
  L("leaf",-2,0,9,5,13,5)
  L("dew",-14,-10,-10,-12,-7,-12)
  L("lime",-14,8,-9,11,-4,12)
  L("dew",-9,-6,-8,-6)
  L("dew",6,-7,7,-7)
  local B,H=at(tx-4,ty-round(9*open),1,1,k.bud or 0)
  B("rose",-5,-2,-7,-8,-3,-7,0,-13,4,-7,7,-9,6,-3,2,1,-2,1)
  B("pink",-5,-3,-6,-7,-3,-5,0,-12,3,-7,2,-4,6,-8,4,-3,1,0,-2,0)
  B("petal",-3,-6,0,-11,1,-5,0,-2)
  H("milk",-2,-7,0,-10)
  H("petal",-6,-7,-4,-4,-2,-3)
  H("gold",-2,0,2,0,4,-1)

  local function foot(a,b,far)
    local F,D,O=at(a,b)
    F("bark",-7,-1,-5,-6,1,-7,7,-6,10,-4,9,-2,12,-1,10,0,-6,0)
    F(far and "wood" or "nut",-5,-2,-2,-5,1,-5,5,-3,8,-3,5,-2,9,-1,-3,-1)
    D(far and "nut" or "ginger",0,-4,4,-2,7,-2)
    D(far and "nut" or "ginger",2,-5,6,-5,8,-4)
    D("wood",2,-3,5,-1)
    D("gold",8,-4,9,-4)
    D("gold",10,-2,11,-1)
  end
  foot(62+(k.far or 0),72-(k.up or 0),true)
  local function arm(a,b,far)
    local sx=x+(far and 11 or 0)
    local sy=y-4
    p("bark",sx-4,sy,sx+3,sy-2,a+3,b-3,a+2,b+2,a-4,b+2,sx-4,sy+6)
    p(far and "wood" or "nut",sx-3,sy,sx+2,sy-1,a+2,b-2,a-3,b+1,sx-3,sy+5)
    e("bark",a,b,4,3)
    l(far and "nut" or "ginger",a-3,b-1,a,b-2,a+2,b-2)
    l("nut",a+1,b,a+3,b)
  end
  arm(x+21+(k.reach or 0),y+1+(k.paw or 0),true)
  local squash=k.flat or 0
  e("bark",x,y,18+squash,14-squash)
  e("wood",x-1,y-2,17+squash,12-squash)
  e("nut",x-3,y-4,15+squash,10-squash)
  e("ginger",x-5,y-6,12+squash,7-squash)
  e("ginger",x+10,y,8,11-squash)
  e("honey",x+11,y-2,6,9-squash)
  e("milk",x+13,y-4,3,6-squash)
  local F,D=at(x,y)
  F("ginger",-14,-1,-20,-6,-15,-6,-17,-10,-9,-9,-7,-3)
  D("gold",-17,-10,-12,-11,-8,-10)
  D("honey",-13,-7,-10,-8)
  local ax=46+(k.near or 0)
  local ay=72-(k.lift or 0)
  foot(ax,ay,false)
  local hx=round((x-8)*.72+ax*.28)
  local hy=math.min(62,y+4)-round((k.lift or 0)/2)
  e("bark",hx,hy,10,9-squash)
  e("nut",hx-1,hy-2,9,7-squash)
  e("ginger",hx-2,hy-4,7,4-squash)
  l("gold",hx-7,hy-6,hx-4,hy-8+squash,hx-1,hy-8+squash)
  l("gold",hx-5,hy-4,hx-3,hy-5)
  arm(x+10+(k.reach or 0),y+4+(k.paw or 0),false)

  -- Rounded ears, buff mask, dark lacquer nose and a single visible incisor.
  local a,b=x+11+(k.neck or 0),y-17+(k.nod or 0)
  local A,T,O=at(a,b)
  local ear=k.ear or 0
  O("bark",6,-10+ear,4,4)
  O("nut",5,-11+ear,3,3)
  O("bark",0,0,15,12)
  O("nut",-1,-1,14,11)
  O("ginger",-2,-3,13,9)
  A("nut",-10,-4,-18,1,-14,1,-18,5,-10,7,-6,3)
  T("gold",-16,0,-11,-3,-8,-3)
  A("ginger",-8,-9,-10,-14,-4,-12,-4,-16,2,-12,6,-10)
  T("gold",-10,-14,-4,-12,-4,-16,0,-13)
  O("bark",-11,-8+ear,6,6)
  O("ginger",-11,-9+ear,5,5)
  O("wood",-10,-8+ear,4,4)
  O("pink",-10,-7+ear,2,2)
  T("honey",-15,-11+ear,-13,-13+ear,-10,-13+ear)
  O("gold",4,-1,9,9)
  O("honey",3,0,8,7)
  A("honey",-3,0,-11,2,-7,4,-12,5,-3,9,8,8,6,3)
  O("milk",1,5,8,4)
  O("bark",12,5,7,5)
  O("milk",12,4,7,4)
  A("milk",12,8,15,7,15,11,12,11)
  T("bark",7,6,9,8,14,8,16,6)
  O("outline",17,1,4,3)
  T("hair_l",15,0,16,-1,18,-1)
  T("shine",15,0,16,0)
  if k.shut then
    T("bark",2,0,5,-2,8,0)
    T("bark",3,0,6,-1,8,0)
  else
    O("outline",6,-2,3,4)
    O("deep",6,0,2,1)
    T("dew",6,1,7,0)
    O("shine",5,-4,1,1)
  end
  T("wood",1,-9,4,-9,7,k.stern and -6 or -8)
  T("milk",0,-7,2,-8,4,-8)
  T("ginger",1,3,3,3)
  T("nut",0,5,-8,4)
  T("nut",-1,6,-9,8)
  c:outline("outline")
end

-- Planted webbing moves back four pixels per pose. The free foot folds up
-- under the body, while the bud follows the bounce a beat behind the ear.
local function gait(fast)
  local steps={}
  for i=1,8 do
    local j=(i+3)%8+1
    local slide={6,2,-2,-6,-8,-5,0,5}
    local rise={0,0,0,0,2,5,6,3}
    local bounce=({0,2,0,-2})[(i-1)%4+1]
    local swing=({-4,-2,2,5,4,2,-2,-5})[i]
    local lag=({-2,-1,2,3,2,1,-1,-3})[i]
    local h=fast and 2 or 1
    steps[i]={
      pad={23, (fast and 48 or 42)+lag*h, fast and .73 or .95,.34+swing*.02},
      dy=bounce*h,flat=fast and bounce>0 and 1 or 0,near=slide[i],lift=rise[i],far=slide[j]-5,up=rise[j],
      neck=fast and 7 or 2,nod=(fast and 5 or 1)-round(bounce/2),
      stern=fast,ear=lag,reach=swing*h,paw=-lag, bud=swing*.045,
    }
  end
  return steps
end

local clips={
  {"idle",150,{
    {pad={23,39,1,.4}},
    {pad={23,38,1,.37},dy=-1,ear=1},
    {pad={24,36,1,.35},dy=-2,neck=1,paw=-1},
    {pad={25,35,1,.35},dy=-2,neck=2,paw=-2,ear=-1},
    {pad={24,36,1,.36},dy=-1,neck=2,paw=-1},
    {pad={23,39,1,.39},nod=1,shut=true},
    {pad={23,41,.98,.44},dy=1,nod=1,ear=2,paw=1},
    {pad={23,40,.98,.43},dy=1,ear=1},
  }},
  {"patrol",100,gait(false)},
  {"turn",100,{
    {pad={23,39,1,.4}},
    {pad={27,37,1,.47},dy=2,neck=-4,near=3,ear=1},
    {pad={42,33,.93,.58},dy=3,neck=-10,near=5,far=-5,reach=-6,shut=true},
    {pad={48,32,.92,.6},dy=2,neck=-9,near=5,far=-5,reach=-5,shut=true},
    {pad={32,34,.97,.52},dy=-1,neck=-2,near=2,ear=-1},
    {pad={24,37,1,.45},neck=1},
  }},
  {"pursuit",50,gait(true)},
  {"hurt",50,{
    {pad={24,39,.99,.42},dx=-2,neck=-3,shut=true},
    {pad={24,33,.91,.57},dx=-6,dy=-3,neck=-5,nod=-3,reach=4,paw=-4,ear=3,shut=true},
    {pad={25,30,.8,.54},dx=-5,dy=-1,neck=-3,reach=3,ear=2,shut=true},
    {pad={23,36,.94,.46},dx=-3,dy=2,nod=1,ear=-1},
    {pad={23,40,1,.39},dy=1},
  }},
  {"defeat",100,{
    {pad={23,38,1,.38},dx=-4,nod=-4,reach=4},
    {pad={25,33,1,.43},dx=-5,dy=-3,ear=3,shut=true,paw=-4},
    {pad={24,32,.96,.46},dy=2,neck=4,nod=3,shut=true},
    {pad={23,40,.91,.35},dy=5,flat=2,neck=7,nod=9,reach=8,shut=true},
    {pad={23,57,.66,.23},dy=8,flat=5,neck=11,nod=14,reach=14,shut=true},
    {pad={23,68,.24,0},dy=6,flat=3,neck=10,nod=13,reach=13,ear=3,shut=true},
    {pad={23,66,.31,.06},dy=8,flat=5,neck=11,nod=14,reach=14,shut=true},
    {pad={23,68,.25,0},dy=8,flat=5,neck=11,nod=14,reach=14,ear=2,shut=true},
  }},
  {"attack",100,{
    {pad={23,44,.95,.42},dy=2,stern=true},
    {pad={25,37,.92,.45},dy=3,neck=2,nod=1,stern=true},
    {pad={31,28,.76,.35},dy=2,neck=3,nod=3,stern=true},
    {pad={39,22,.55,.13},dy=1,neck=4,nod=4,stern=true,reach=3},
    {pad={46,20,.42,.02},dy=2,neck=4,nod=4,stern=true,reach=6,paw=-3},
    {pad={49,19,.4,-.02},dy=4,neck=5,nod=5,stern=true,reach=8,paw=-4,flat=2},
    {pad={27,38,.68,.5},dy=-2,neck=5,stern=true,reach=7,paw=-3,ear=3,bud=-.3},
    -- The paddle hits the water behind the feet at 700 ms.
    {pad={23,68,.25,0},dy=5,flat=3,neck=6,nod=5,reach=8,shut=true,ear=-2,bud=.3},
    {pad={23,67,.29,.04},dy=3,flat=2,neck=5,nod=4,reach=7,shut=true,ear=2},
    {pad={23,63,.5,.08},dy=-1,nod=2,neck=3,reach=4},
    {pad={23,52,.8,.22},dy=-2,nod=-1,neck=1,ear=1},
    {pad={23,42,.95,.36},dy=-1,nod=-1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local start=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      local c=s:cel("rafttail",frame)
      draw(c,k)
      if (name=="turn" and i>3 and -dir or dir)<0 then
        c:map(function(u,v) return c:get(107-u,v) or false end)
      end
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),start,frame)
  end
end
return s
