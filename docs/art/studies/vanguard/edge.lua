-- Vanguard, right-facing blade and confirmed impacts. 96 × 96 at 60 ticks/s.
-- Arcs share guard.lua's floor at (8,84), thrust at (80,84).
-- Contact and foot cues use (48,48).
-- The three arcs trace the lit points of the slab. The light edge lingers
-- on the outside of the turn, then the darker inner wash drains away.
local palette = require("palette")
for _,swatch in ipairs({
  {"pipe","#682098"}, {"flow","#c153ff"}, {"glass","#f5baff"},
  {"milk","#fff1ce"}, {"sun","#ffdd8a"}, {"gold","#ffb215"},
  {"tide","#357b89"}, {"foam","#72edcf"},
  {"glint","#fff1ff"}, {"pool","#442d9c90"}, {"wash","#7d38ec85"},
  {"glaze","#f5baff88"}, {"air","#a4f8e394"},
}) do palette[#palette+1]=swatch end
local s = px.sprite{w=96,h=96,palette=palette}
local function round(x) return math.floor(x+.5) end
local function pose(frame,age,ticks)
  local c=s:cel("edge",frame)
  s:duration(frame,round((age+1)*ticks*1000/60)-round(age*ticks*1000/60))
  return c
end

-- Sweep a tapered band along a cubic, with the origin eight pixels in.
-- Positive offsets lie inside a clockwise turn.
local function sweep(c,curve)
  local x,y,a,b,h,k,u,v=table.unpack(curve)
  local function at(t,offset)
    local f=1-t
    local xx=f^3*x+3*f*f*t*a+3*f*t*t*h+t^3*u
    local yy=f^3*y+3*f*f*t*b+3*f*t*t*k+t^3*v
    local dx=f*f*(a-x)+2*f*t*(h-a)+t*t*(u-h)
    local dy=f*f*(b-y)+2*f*t*(k-b)+t*t*(v-k)
    local d=offset/math.sqrt(dx*dx+dy*dy)
    return {round(8+xx-dy*d),round(yy+dx*d)}
  end
  return function(col,lo,hi,offset,width)
    local p={}
    local steps=math.ceil((hi-lo)*40)
    for i=0,steps do
      local t=i/steps
      p[#p+1]=at(lo+(hi-lo)*t,offset)
    end
    for i=steps-1,1,-1 do
      local t=i/steps
      p[#p+1]=at(lo+(hi-lo)*t,offset+width*math.sin(math.pi*t)*(.45+t))
    end
    c:poly(p,col)
  end
end

local wind={22,7,44,9,62,32,62,54}
local light={22,7,50,10,66,34,63,65}
local heavy={29,5,56,8,70,38,65,64}
local back={63,41,71,48,72,61,63,72}
local function wake(first,tag,track)
  s:tag(tag,first,first+7)
  for age=0,7 do
    local c=pose(first+age,age,1)
    local early=age<2
    local band=sweep(c,early and track==light and wind or track)
    if early and track~=light then
      -- The second and third strokes load at the raised tip for two ticks.
      local to=age==0 and .12 or .31
      band("pipe",0,to,-1,4)
      band("flow",0,to,0,2)
      band("glint",0,to*.7,0,1)
    else
      local cut=math.max(0,age-2)
      local start=({0,.12,.29,.45,.65,.82})[cut+1]
      local span=1-start
      local size=track==heavy and 15 or track==back and 9 or 8
      local w=size*({.64,.86,1,.92,.75,.48,.28,.14})[age+1]
      local rim=age<4 and -2 or 2-age
      -- Leave a finger of clear air between the bevel and its reflection.
      band("pool",start,1,rim,w)
      band("wash",start+.18*span,1,rim,w*.65)
      band("pipe",start,1,rim,math.min(4,w*.46))
      band("flow",start+.11*span,1,rim+1,math.min(3,w*.32))
      band("glass",start+.35*span,.99,rim+1,1)
      if age<5 then
        band("glint",start+.59*span,.98,rim+1,1)
        band("glaze",start+.24*span,.89,rim+w*.79,1)
      end
      if track~=light and age<=5 then
        band("pipe",start+.32*span,.89,rim-4,2)
        band("sun",start+.49*span,.88,rim-4,1)
      end
      if track~=back and age<5 then
        band("glass",start+.10*span,.55+start*.4,rim-3,1)
      end
    end
  end
end
wake(1,"Cut",light)
wake(9,"Heavy",heavy)
wake(17,"Return",back)

-- Each impact has six two-tick sprays, then four one-tick cores. The
-- smaller core carries confirmed contact on its own with effects hidden.
-- Glints are directional. Leave the space below the collision for the claw.
local function impact(first,tag,shadow,mid,lit,flecks)
  s:tag(tag,first,first+5)
  for age=0,5 do
    local c=pose(first+age,age,2)
    for _,p in ipairs(flecks) do
      local dx,dy,last=table.unpack(p)
      if age<last then
        local reach=({.42,.64,.81,.92,.99,1.04})[age+1]
        local tail=reach-({.32,.29,.2,.13,.09,.055})[age+1]
        local function at(t)
          return round(48+dx*t),round(48+dy*t+age*age*.42)
        end
        local x,y=at(reach)
        local a,b=at(tail)
        c:line(a,b,x,y,mid)
        if age<2 then
          c:line(a,b+1,x,y+1,shadow)
          local i,j=at((tail+reach)/2)
          c:line(i,j,x,y,lit)
        elseif age<4 then
          c:px(x,y,lit)
        end
      end
    end
    c:outline(shadow)
  end
  s:tag(tag.."Core",first+6,first+9)
  for t=0,3 do
    local c=pose(first+6+t,t,1)
    local x,y=48,48
    local a,b=7-2*t,4-t
    c:poly({{x-2,y-2},{x+5,y-a-2},{x+2,y-1},{x+a+2,y-2},
            {x+2,y+2},{x-3,y+b+1},{x-2,y+1},{x-a,y+1}},mid)
    c:outline(shadow)
    c:poly({{x-b,y},{x,y-b},{x+b,y},{x,y+b}},lit)
    c:line(x-1,y+1,x+2,y-3,"glint")
  end
end
impact(25,"Strike","brass_d","gold","milk",{
  {24,-9,4},{13,-23,6},{-9,-15,4},{-19,-4,3},{23,1,3},
})
impact(35,"Crush","pipe","flow","glint",{
  {32,-12,5},{22,-30,6},{9,-19,4},{-6,-24,5},{-21,-9,3},{27,1,3},
})
impact(45,"Catch","tide","foam","rune_l",{
  {8,-24,6},{18,-14,5},{23,-1,4},{15,8,3},{4,15,2},
})

-- A surge passes through each heel on a catch and skims back at the
-- early turn. The two persistent weight diamonds sit over the surge.
s:tag("Ballast",55,60)
for t=0,5 do
  local c=pose(55+t,t,3)
  local x,y=48+t*3,48-t*t*.45
  c:poly({{48+t*2,50},{x+4,y-2},{x+1,y+2}},t<4 and "flow" or "glaze")
  c:line(x+1,y+1,x+4,y-2,"glint")
  if t<4 then c:line(48+t*2,50,53+t*4,50,"glass") end
  c:outline(t<4 and "pipe" or "pool")
end
s:tag("Feather",61,64)
for t=0,3 do
  local c=pose(61+t,t,4)
  local x=48+t*4
  c:poly({{x,47},{x+21-4*t,40},{x+10-t*2,46}},t<2 and "foam" or "air")
  c:line(x+4,45,x+17-3*t,41,"rune_l")
  c:line(x-1,48,x+13-3*t,48,"foam")
  c:outline(t<3 and "tide" or "air")
end

-- Lift Step vents from the trailing heel, away from the contact line.
-- The outer curl separates first, leaving a short tongue at the brake.
s:tag("Thrust",65,70)
for i,shape in ipairs({
  {13, 1, 0},{23, 3, 1},{33, 5, 2},
  {42, 3, 3},{32, 0, 5},{16,-2, 7},
}) do
  local c=pose(64+i,i-1,2)
  local n,bend,gap=table.unpack(shape)
  local x,y=58,75
  local trail=sweep(c,{x-n,y+bend, x-n*.7,y-4, x-n*.4,y-2, x,y})
  trail("pool",0,1,-1,5)
  trail("flow",.18,1,0,3)
  trail("glass",.42,1,0,2)
  trail("glint",.72,1,1,1)
  if i>1 then
    local curl=sweep(c,{x-n-4,y-gap-3, x-n+4,y-gap, x-10,y-5, x,y-3})
    curl("glaze",0,.79,0,1)
    if i<5 then trail("glass",.3,.7,6,0) end
  end
  c:outline("pool")
end
return s
