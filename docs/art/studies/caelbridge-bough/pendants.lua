-- Bellfruit Orchard, healthy crown. 128x96 overlay for the three twin
-- clusters. Stem at (57,39); all fruit contours belong to the still.
local s = px.sprite{w=128,h=96,frames=48,palette=require("palette")}
s:tag("Pendants",1,48)
s:layer("Sprig")

-- A breeze lifts the shoot, then the tip overshoots and settles.
-- Delay successive joints, with the loose leaf ends responding last.
local wind = {
  0,0,0,0,0,0,-1,-1,-1,0,1,2,
  3,4,4,4,3,3,2,1,0,-1,-2,-2,
  -2,-1,-1,0,1,2,2,2,1,1,0,0,
  -1,-1,-1,-1,0,0,0,0,0,0,0,0,
}
local function lift(t,amount)
  return math.floor(.5+wind[t%48+1]*amount)
end

-- Folded, pointed leaves in the old crown's cool and young gold ramps.
local cool={"pants_d","iron_d","rune_d","rune"}
local warm={"hair_d","brass_d","brass","brass_l"}
local function blade(c,x,y,dx,dy,w,dye)
  local length=math.sqrt(dx*dx+dy*dy)
  local u,v=dy*w/length,-dx*w/length
  if u+v>0 then u,v=-u,-v end
  local function at(t,k) return {x+t*dx+k*u,y+t*dy+k*v} end
  c:poly({{x,y},at(.28,1),at(.68,.85),at(1,0),at(.56,-1),at(.26,-.8)},dye[1])
  c:path({at(.56,-1),at(1,0),at(.68,.85)},dye[1])
  c:poly({{x,y},at(.28,.92),at(.6,.7),at(1,0),at(.4,-.54)},dye[2])
  c:path({at(.09,0),at(.43,.64),at(.73,.43)},dye[3])
  c:path({at(.26,.9),at(.54,.77)},dye[4])
end

local function sprig(c,t)
  local x,y=40+lift(t,.25),38-lift(t,.55)
  local tx,ty=29+lift(t-2,.4),41-lift(t-2,1)
  local mid={48,37-lift(t,.25)}
  c:path({{57,39},mid,{x,y},{tx+3,ty-3}},"hair_d")
  c:path({{56,38},{48,mid[2]-1},{x,y-1},{tx+3,ty-4}},"leather_l")
  c:grid(tx-5,ty-5,{
    "....ggg..",
    "..gyygggo",
    ".ygdoood.",
    ".go..dd..",
    "go..ygo..",
    "go...do..",
    ".go..o...",
    "..goo....",
  },{g="brass",y="brass_l",d="brass_d",o="hair_d"})
  local sweep=lift(t-3,1)
  blade(c,x,y,-10,-6-lift(t-3,.6),3,cool)
  blade(c,x,y,-11+sweep,10+lift(t-4,.5),4,cool)
  blade(c,x+1,y,-4+lift(t-2,.9),14,4,cool)
  blade(c,x+3,y,4+lift(t-1,.6),9-lift(t-2,.3),3,warm)
end

-- Sun through a gap in the foliage. These few pixels are inside the
-- lit faces at all three stem lengths (18, 22 and 28 pixels).
local function dapple(c,t,x,y)
  if t<0 or t>13 then return end
  local dx=math.floor(t/3)
  local dy=math.max(-2,-dx)
  c:px(x+dx,y+dy,"skin_l")
  if t>=2 and t<=11 then c:px(x+dx+1,y+dy-1,"linen_l") end
  if t>=4 and t<=9 then c:px(x+dx,y+dy-1,"skin_l") end
end

for i=1,48 do
  local c=s:cel("Sprig",i)
  local t=i-1
  sprig(c,t)
  dapple(c,t-10,53,72)
  dapple(c,t-16,68,67)
  s:duration(i,100)
end
return s
