-- Bobbin Bank, first screen. A sunlit copper reed shuttle on its oak trestle.
-- 300 x 190, top left (115,48). The free end of the silk belongs to the rack.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"pitch", "#30202a"}, {"ash", "#45313a"}, {"bark", "#5a3733"},
  {"oak", "#c28a57"}, {"cut", "#e7b373"}, {"sap", "#ffdd9c"},
  {"oxide", "#68312c"}, {"russet", "#93402c"}, {"copper", "#bf572d"},
  {"fire", "#e5783b"}, {"peach", "#ffa55b"}, {"flare", "#ffd68b"},
  {"sun", "#fff4c2"}, {"amber", "#b86418"}, {"honey", "#e68c14"},
  {"silk", "#ffb526"}, {"gold", "#ffdb54"}, {"lemon", "#ffec84"},
  {"verdigris", "#315253"}, {"moss", "#477268"}, {"leaf", "#71a283"},
  {"mint", "#b4d5a5"}, {"purple", "#643687"}, {"lilac", "#c279ff"},
  {"frost", "#f7deff"}
}) do palette[#palette+1] = colour end
local s = px.sprite{w=300, h=190, palette=palette}
local materials = require("arcane.materials")
local curves = require("arcane.curves")
local round = function(n) return math.floor(n+.5) end
local abs, sqrt, sin = math.abs, math.sqrt, math.sin
local function shade(ramp,t)
  return ramp[math.min(#ramp,math.max(1,round(t)))]
end
local oak = {"outline","pitch","ash","bark","leather","leather_l","oak","cut","sap"}
local metal = {"pitch","oxide","russet","copper","fire","peach","flare","sun"}
local thread = {"oxide","amber","honey","silk","gold","lemon","sun"}
local strap = {"pitch","verdigris","moss","leaf","mint"}
local brass = {"pitch","amber","honey","gold","lemon","sun"}

-- Hewn trestle. The far legs are in shade below the boat.
local function beam(c,x,y,u,v,r,light)
  local length=math.max(abs(u-x),abs(v-y))
  local upright=abs(v-y)>abs(u-x)
  for i=0,length do
    local xx,yy=round(x+(u-x)*i/length),round(y+(v-y)*i/length)
    for k=-r,r do
      local grain=k+.45*sin(i*.21+k)+.65*sin(i*.072+k*.43)
      local t=light+.22+sin(grain*2.7)*.65+sin(grain*1.1)*.52
      if k<1-r or k==r or i==0 or i==length then t=1
      elseif i==1 then t=light+2
      elseif k==1-r then t=light+1.5+.55*sin(i*.36)
      elseif k>r*.4 then t=t-2
      elseif k==0 or k==1 then t=t-.7 end
      if i>length-7 and upright then t=t-1 end
      c:px(xx+(upright and k or 0),yy+(upright and 0 or k),shade(oak,t))
    end
  end
end
local back=s:layer("far legs")
beam(back,45,144,34,188,6,4)
beam(back,68,142,40,188,6,4)
beam(back,61,140,96,188,6,4)
beam(back,185,101,154,188,7,4)
beam(back,182,106,108,188,6,4)
beam(back,95,129,111,188,5,4)
beam(back,183,105,201,188,6,4)

-- Coordinates u along the keel and v across it. Each end tapers to a point.
-- The hollow and spindle pitch up less steeply than the outer hull.
local shell=s:layer("planished copper")
local well=s:layer("recess")
local spool=s:layer("silk and spindle")
local function copper(u,v,r)
  local a=abs(u)
  local d=r-abs(v)
  local t
  if v<0 then
    local reflection=abs(v+.67*r+sin(u*.064)*1.6)
    t=4.4+.68*sin(u*.108)+.36*sin(u*.24)
    if reflection<.9 and (u+7)%33<14 then t=t+2.6 elseif reflection<2 then t=t+1.6 elseif reflection<5 then t=t+.7 end
    if d<1.3 then t=6.9 elseif d<2.6 then t=t-.8 end
    if a>79 and v> -2 then t=3 end
  else
    t=2.9+.38*sin(u*.28)+.32*sin(u*.12+v*.45)
    if v<2 then t=2 elseif d<1.7 then t=2.1
    elseif d<3 then t=3.9 end
  end
  -- Interrupted hammer facets, stretched along the polished edge.
  local band=math.floor(v+sin(u*.09)*2.1)
  local chip=sin(math.floor((u+band*2)/4)*5.51+band*1.23)
  if chip>.82 and d>2 then t=t+.84
  elseif chip<-.9 and d>3 then t=t-.75 end
  -- A green metal strap wraps each shoulder. A tongue runs to the eye.
  local rib=abs(a-97+v*v*.012+v*.16)
  local tongue=abs(v+(u<0 and 1.7 or -1.5))
  if rib<3.4 or (a>79 and a<126 and tongue<2.8) then
    local b=math.min(rib,a>79 and a<126 and tongue or 99)
    if b>2.25 then return "pitch" end
    if b>1.3 then return v<0 and "mint" or "moss" end
    return shade(strap,3.2-v*.04+.65*sin(v*.43+u*.36))
  end
  return shade(metal,t)
end

-- Turned end discs. Their near faces bow out towards the lower eye.
local function flange(u,v,x)
  if abs(v)>23.5 then return end
  local q=sqrt(1-(v/23.5)^2)
  local dx=u-x
  local rim=dx+8*q
  if rim<0 or dx>8*q+7 then return end
  if rim<1 or dx>8*q+6 or abs(v)>22.8 then return "pitch" end
  if rim<16*q then
    local radius=sqrt((dx/8)^2+(v/23.5)^2)
    if radius<.3 then return "pitch" end
    if radius>.90 then return "leather_d" end
    return shade(oak,4.6-.055*v+.6*sin(27*radius))
  end
  local i=round(dx-8*q)
  local t=({2,5,6,5,4,5,4,3})[i+1] or 2
  return shade(metal,t-v*.096)
end
local function winding(u,v)
  local cap=flange(u,v,-62)
  if cap then return cap end
  if abs(v)<19.8 then
    local bow=sqrt(1-(v/19.8)^2)
    local x=u-7*bow
    if x>=-57 and x<41 then
      -- Bundles wind over the crown. The white reflection breaks along the twist.
      local fibre=x+.4*sin(x*.49)+v*.06+sin(x*.3)*v*.03
      local shine=abs(v+7+1.7*sin(x*.12)+.75*sin(x*.33))
      local t=4-.075*v
      if shine<2.4 then t=t+1.95 elseif shine<6 then t=t+.72 end
      if v< -16 then t=t-2 elseif v>15 then t=t-1 end
      if x< -52 or x>37 then t=t-1 end
      if fibre%4.6<1 then t=t-1.15
      elseif fibre%4.6<2 then t=t+.6 end
      if (fibre+v*.14)%14<1.3 then t=t-1 end
      return shade(thread,t)
    end
  end
  local far=flange(u,v,40)
  if far then return far end
  if abs(v)<4 then return shade(oak,4-v*.5) end
end
for y=2,158 do
  for x=3,297 do
    local u=.883*(x-150)-.469*(y-80)
    local v=.469*(x-150)+.883*(y-80)
    local taper=1-(abs(u)/167)^1.84
    local r=35.5*taper
    if abs(v-.065*u*taper)<r then
      shell:px(x,y,copper(u,v-.065*u*taper,r))
      local h=v-3-u*.065
      local distance=((abs(u)/82)^2.35+(abs(h)/24.5)^2.35)^(1/2.35)
      local lip=(distance-1)*(24.5+35*(abs(u)/82)^6)
      if lip<0 then
        local t=2.6+h*.055+.42*sin(u*.23+h*1.4+sin(u*.22))
        well:px(x,y,shade(oak,t))
        local colour=winding(u,v-11-u*.071)
        if colour then spool:px(x,y,colour) end
      elseif lip<1.1 then shell:px(x,y,"oxide")
      elseif lip<2.2 then shell:px(x,y,h>0 and "sun" or "flare")
      elseif lip<3.4 then shell:px(x,y,h>0 and "fire" or "peach") end
    end
  end
end
shell:outline("outline")

local fittings=s:layer("eyes and studs")
local function eye(x,y)
  for dy=-10,10 do
    for dx=-10,10 do
      local radius=sqrt(dx*dx+dy*dy)
      local sun=dx+dy<0
      local col
      if radius<4 then
        shell:px(x+dx,y+dy,nil)
      elseif radius<4.8 then col="pitch"
      elseif radius<6.2 then col=sun and "oxide" or "amber"
      elseif radius<7.2 then col=sun and "honey" or "sun"
      elseif radius<8.5 then col=sun and "lemon" or "honey"
      elseif radius<9.3 then col=sun and "sun" or "oxide"
      elseif radius<10.1 then col="pitch" end
      if col then fittings:px(x+dx,y+dy,col) end
    end
  end
end
eye(35,133)
eye(262,23)
local function stud(x,y)
  fittings:circle(x,y,1,"oxide",true)
  materials.rivet(fittings,x,y,brass,true)
  fittings:px(x+1,y,"honey")
end
for _,side in ipairs({-1,1}) do
  for _,v in ipairs({-15,-7,0,9,16}) do
    local u=side*(97-v*v*.012-v*.16)
    local height=v+.065*u*(1-(abs(u)/167)^1.84)
    stud(round(150+u*.883+height*.469),round(80-u*.469+height*.883))
  end
end

local rune=s:layer("winding mark")
local curl=curves.contour({
  {{191,42},{190,39},{186,40},{188,43}},
  {{188,43},{190,44},{194,48},{197,45}},
  {{197,45},{202,40},{204,49},{198,47}}
})
require("arcane.lighting").glow(rune,curl,{{2,"coat_d"},{1,"purple"}})
rune:path(curl,"lilac",false)
rune:line(187,41,188,42,"frost")
rune:line(199,44,201,44,"frost")
rune:px(194,43,"lilac")
rune:px(204,49,"lilac")

local front=s:layer("trestle and lashings")
beam(front,69,150,219,154,6,6)
beam(front,124,188,201,110,8,6)
beam(front,94,130,86,188,6,5)
beam(front,96,129,103,188,8,6)
beam(front,198,88,213,188,8,6)
beam(front,187,110,213,109,4,5)
-- Exposed growth rings in the two cut ends.
for _,p in ipairs({{96,130},{198,89}}) do
  local x,y=table.unpack(p)
  front:line(x-6,y+1,x+6,y+1,"oak")
  front:line(x-4,y,x-1,y,"cut")
  front:line(x+1,y+1,x+3,y+1,"leather_l")
  front:line(x-7,y,x-7,y+3,"sap")
  front:line(x-4,y+2,x-3,y+7,"leather")
  front:line(x+4,y+1,x+4,y+4,"bark")
end
local function hitch(x,y,r)
  for j=-1,1 do
    for i=-r,r do
      local xx=x+i
      local yy=y+3*j-round(i*.08)+round((i/r)^2)
      front:line(xx,yy-2,xx,yy+1,"pitch")
      front:px(xx,yy-1,shade(oak,(i+j)%4==0 and 5 or 9-abs(i//5)))
      front:px(xx,yy,shade(oak,(i+j)%4==1 and 4 or 7))
    end
  end
  for i=-1,1 do
    front:line(x-r+4,y+5+i,x+r-4,y-5+i,({"leather","sun","leather"})[i+2])
  end
end
hitch(98,150,10)
hitch(201,109,10)
hitch(208,155,9)
for i=0,2 do
  local x=117+i*3
  front:path({{x-2,144},{x,148},{x,154},{x-2,158}},"pitch",false)
  front:path({{x-1,144},{x+1,148},{x+1,154},{x-1,158}},"cut",false)
end
for _,p in ipairs({{76,150},{139,151},{173,139},{102,137},{200,95}}) do
  materials.rivet(front,p[1],p[2],brass,true)
end
return s
