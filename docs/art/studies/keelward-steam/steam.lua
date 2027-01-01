-- Keelward, leeward steam from a passenger vessel in the suspended dry dock.
-- Side elevation. The copper rim hides the foot at (8,55) in an 80 × 56 frame.
-- Visual target: keelward-v1
local palette = {table.unpack((require("palette")))}
local ease = require("arcane.motion").ease
local floor,sin,min,max = math.floor,math.sin,math.min,math.max
local function round(x) return floor(x+.5) end

-- Cool sky in the hollows, a little reflected pink, sunlight on the crests.
local colours = {"b9addd","d7bfe2","e7d2ef","f9e3ed","fff2ed","fffff6"}
local ramp = {}
for i,hex in ipairs(colours) do
  ramp[i] = {}
  for a=1,20 do
    local name = "pearl"..i.."_"..a
    palette[#palette+1] = {name, "#"..hex..string.format("%02x",round(12.7*a))}
    ramp[i][a] = name
  end
end
local s = px.sprite{w=80,h=56,frames=48,palette=palette}
s:duration(100)
s:tag("Steam",1,48)

-- Birth frame, fullness, drift across the stream and roll of the crown.
local breaths = {
  { 0,1.10,-1, 1}, { 4,.90, 2,-1}, { 9,1.04,-2, 1}, {15,1.13, 1, 1},
  {20,.82, 3,-1}, {25,1.05,-1,-1}, {30,.98, 1, 1}, {34,.88,-1,-1},
  {39,1.12,-2, 1}, {43,.96, 2,-1},
}

local function cloud(volume,age,size,drift,roll)
  local t = age/40
  if t >= 1 then return end
  -- The jet rises almost vertically before the wind takes over.
  local bend = ease(t*3)
  local u = 8+64*t*(.24+.76*t*(2-t))+drift*bend*.32+2*ease((t-.21)/.35)
  local v = 55-37*t*(1.22-.22*t)+drift*bend*.85
  local r = (4.1+4.4*t)*size
  local opacity = ease(age/3)*(1-ease((t-.5)/.5))
  if opacity<.02 then return end

  -- Let the nearer folds own the light where two lobes meet. A partial
  -- pixel at the edges softens the transition into the cold blue air.
  local function fold(x,y,rx,ry,z,tone)
    local cx,cy = u+x*r,v+y*r
    local w,h = r*rx,r*ry
    for j=max(1,floor(cy-h)),min(55,math.ceil(cy+h)) do
      for i=max(1,floor(cx-w-2)),min(78,math.ceil(cx+w+2)) do
        local ny = (j-cy)/h
        local nx = (i-cx+.25*(j-cy))/w
        local d = 1-nx*nx-ny*ny
        if d>0 then
          local side = .17*sin(1.18*(i-u)+.65*(j-v))+.22*sin(1.5*(j-v)-.45*(i-u))
          local light = min(6,max(1,round(4.43-1.9*nx-2.83*ny+tone+side)))
          local density = opacity*min(1,.18+d*h*.64)*(.73+.045*light)
          local depth = z+d*.71+density-.28*t
          local k = j*80+i
          local p = volume[k]
          if not p or p.depth<depth then
            volume[k] = {depth=depth,light=light,alpha=max(density,p and p.alpha or 0)}
          elseif density>p.alpha then
            p.alpha = density
          end
        end
      end
    end
  end
  local twist = roll*(.2+.49*t)
  fold(0,0,1.05+.19*t,1,0,0)
  fold(-.65,-.4+twist,.57,.53,.04,.22)
  fold(.72,-.31-twist,.65,.57,-.04,.05)
  fold(.26,.64,.59,.52,-.03,-.83)
  fold(-.16+twist,-.78,.53,.54,.07,.28)
  fold(-.12-.52*twist,.22,.59,.56,.42,.14)
  -- A thin leading curl unravels away from the crown as the vapour cools.
  if roll>0 then
    fold(-.66-.18*t,-.29-.65*t,.43+.14*t,.36,.13,.28)
    fold(-.93-.21*t,-.21-.56*t,.31,.23,.09,.13)
  else
    fold(.62+.29*t,.42+.19*t,.41,.32,.11,-.72)
  end
end

for f=0,47 do
  local c=s:cel("Condensation",f+1)
  local volume = {}
  for _,q in ipairs(breaths) do
    cloud(volume,(f-q[1])%48,q[2],q[3],q[4])
  end
  -- Carry the jet into each rising billow, with steady pressure at the lip.
  for h=0,11 do
    local x0 = 8+.42*h+.025*h*h
    local weight = 1-ease((h-3)/8)
    for x=3,21 do
      local dx = x-x0
      local alpha = weight*min(1,max(0,(6-math.abs(dx))*.58))
      local k = (55-h)*80+x
      local p = volume[k]
      if alpha>0 then
        local light = min(6,max(1,5.1-.48*dx-.05*h))
        if p then
          p.light = round(light+(p.light-light)*p.alpha)
          p.alpha = p.alpha+alpha*(1-p.alpha)
        else
          volume[k] = {light=round(light),alpha=alpha}
        end
      end
    end
  end
  for k,p in pairs(volume) do
    local x,y = k%80,k//80
    local edge = ease((79-x)/10)*ease((y-5)/10)
    if y>=53 and (x<3 or x>13) then edge=0 end
    local a = round(p.alpha*20*edge)
    if a>0 then c:px(x,y,ramp[p.light][a]) end
  end
end
return s
