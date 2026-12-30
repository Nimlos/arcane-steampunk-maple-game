-- Silver Saddles. A timber wheel shod in brass, seen broadside at 176 x 176.
local s = px.sprite{w=176,h=176,palette=require("palette")}
local ink,shade,oak,wood,cut = "outline","hair_d","leather_d","leather","leather_l"
local bronze,brass,gold,flash = "brass_d","brass","brass_l","linen_l"
local step = math.pi/6

-- Two curved planks behind the spokes. The lower inner lip catches the sun.
local function rim(r,t,light)
  if r<63 then return nil end
  if r<64.2 or r>75.6 or math.abs(t-5.7)<1 then return ink end
  if r<65.4 then return light<-.22 and cut or shade end
  if r<67 then return light<.3 and wood or oak end
  if r<68 and t>8 and t<15 then return wood end
  if r<69.4 then return oak end
  if r<70.6 then return shade end
  if r<71.5 and t<12 then return wood end
  if r>73.5 and light>.1 then return shade end
  return oak
end

-- Radial coordinates u along the beam and v across it, positive toward the light.
local function beam(u,v,offset)
  local w = math.abs(v)
  if u<16 or w>=5 then return nil end
  if w>3.9 or u<17 then return ink end
  if u<28 or u>=70 then
    if u>26.7 and u<28 or u>=70 and u<71.2 then return ink end
    if v>2.6 or u>=71.2 and u<72.3 then return gold end
    if v< -2.3 or u<25 then return oak end
    return v>.6 and brass or bronze
  end
  if v< -2.3 or u<31 or u>68.5 then return shade end
  local grain = u + offset
  if v>2.65 then return grain>44 and grain<50 and wood or cut end
  if v< -1.25 or v<.2 and grain>35 and grain<50 then return oak end
  if v>1 and grain>52 and grain<63 then return cut end
  if grain>65 and grain<70 and math.abs(v-.8)<.55 then return oak end
  if grain>39 and grain<43 and v>1.3 then return cut end
  return wood
end

-- A raised plate locks each spoke to the tyre. Wide reflections cross the
-- rolled face, interrupted by the shadow cast by each plate.
local function tyre(r,t,light,side)
  local edge = math.abs(t)
  if r>85.9 or r<76.6 then return ink end
  if edge<7.7 then
    if edge>6.6 or r<77.7 then return oak end
    if r>84.9 then return light>0 and flash or brass end
    if side>5.5 or r<78.8 and light<0 then return gold end
    if side< -5.3 or r<79 then return bronze end
    return light>.83 and t<1 and gold or brass
  end
  if r>84.5 then return light>.66 and flash or light>-.4 and gold or bronze end
  if r<78 then return light<-.5 and gold or light<.4 and brass or bronze end
  if side< -7 and side> -10 then return oak end
  if r<79.3 then return light>.5 and bronze or oak end
  if r>83.2 and light<-.25 then return bronze end
  local gleam = t + (r-82)*.62
  if light>.97 and gleam>10 and gleam<14 then return flash end
  if light>.86 and gleam> -15 or light>.76 and r+t*.21>83 then return gold end
  if light<-.6 and gleam>11 and gleam<17 then return brass end
  if light<-.35 or light<.14 and r<81.2 then return bronze end
  return brass
end

local function stud(c,angle,r,pattern)
  local x = math.floor(88+r*math.cos(angle))
  local y = math.floor(88+r*math.sin(angle))
  local h = #pattern//2
  c:grid(x-h,y-h,pattern,{["#"]=oak,o=bronze,b=brass,g=gold,f=flash})
end

-- Advance by one spoke, leaving the endpoint for frame one of the next cycle.
for f=1,12 do
  if f>1 then s:dup_frame(1) end
  local c=s:cel("wheel",f):clear()
  s:duration(f,200)
  local fraction=(f-1)/12
  local phase=step*fraction
  local cos,sin,grain={},{},{}
  for i=0,11 do
    local angle=i*step+phase
    cos[i],sin[i]=math.cos(angle),math.sin(angle)
    -- Ease each grain highlight into the next spoke's original position.
    local start,finish=(i*7)%13,(((i+1)%12)*7)%13
    grain[i]=start+(finish-start)*fraction
  end
  for y=1,174 do
    for x=1,174 do
      local dx,dy = x-87.5,y-87.5
      local r = math.sqrt(dx*dx+dy*dy)
      if r>=16 and r<87 then
        local i = math.floor((math.atan(dy,dx)-phase)/step+.5)%12
        local a,b = cos[i],sin[i]
        local u,t = dx*a+dy*b,dy*a-dx*b
        local v = b>a and t or -t
        local light = (-dx*.6-dy*.8)/r
        local color
        if r>=76.6 then color=tyre(r,t,light,v)
        else color=beam(u,v,grain[i]) or rim(r,v,light) end
        if color then c:px(x,y,color) end
      end
    end
  end

  for i=0,11 do
    local a=i*step+phase
    stud(c,a,81.4,{".oo#.","ofgb#","ogbo#","#bo##",".###."})
    stud(c,a+step/2,81.4,{".o.","gf#",".##"})
    stud(c,a,74,{".o.","fg#",".##"})
  end
end
s:tag("Loop",1,12)
return s
