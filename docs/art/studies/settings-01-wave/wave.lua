-- Settings 01, side-on palm wave. One 128 x 96 mask per PalmWave pose.
-- The gold body takes the lane tint. The narrow ivory crest stays hot.
local s = px.sprite{w=128, h=96, palette={
  {"body", "#FFDA87"}, {"light", "#FFF1D2"},
  {"mist", "#FFDA8738"}, {"wake", "#FFDA8780"}, {"ember", "#FFDA87BC"}
}}

-- Actor-local coordinates. Compress the sparks into the hand before release.
local charge = {
  {44,28,8}, {43,23,7}, {45,24,6}, {47,25,5}, {47,28,4}, {48,27,3}, {50,25,4}
}
-- Leading edge x, half-height, trailing edge x. The second crest catches up
-- and breaks first. The upper and lower tips continue moving after the push.
local release = {
  {67,15,61}, {72,18,65}, {75,19,69}, {76,19,71}, {77,18,73}
}

for i=0,13 do
  local c = s:cel("wave", i+1)
  s:duration(i+1, 48)
  local function line(x,y,u,v,col)
    c:line(x+24,y+16,u+24,v+16,col)
  end
  local function glint(x,y,r)
    line(x-r,y,x+r,y,"body")
    line(x,y-r-1,x,y+r+1,"body")
    line(x,y,x,y,"light")
  end

  if i < 7 then
    local x,y,r = table.unpack(charge[i+1])
    for _,d in ipairs({-1,1}) do
      line(x+1,y+d*r,x+3,y+d*(r-1),"ember")
    end
    line(x+2,y,x+r,y,"wake")
    glint(x,y,i<4 and 0 or 1)
    if i == 6 then
      line(x+2,y-2,x+4,y,"body")
      line(x+2,y+2,x+4,y,"body")
    end
  else
    local t = i-7
    local function front(x,h,depth,age)
      for j=-h,h do
        -- Thin, drawn-back points and a broad chest. Open cracks outwards
        -- from the equator, leaving two pieces of the curve to drift apart.
        local a = math.abs(j)
        local q = (a/h)^2
        local u = x-math.floor(depth*q+.5)
        local y = 25+j
        local width = math.floor((depth < 9 and 1.8 or 2.5)*(1-q))
        if age<3 or (a>=(age-2)*5 and a<h-1) then
          line(u-width-2,y,u+1,y,"mist")
          line(u-width-1,y,u,y,"wake")
          line(u-width,y,u,y,age<4 and "body" or "ember")
          if a<h-3 and age<3 then line(u,y,u,y,"light") end
        end
      end
    end

    local pose = release[t+1]
    if pose then
      local x,h,inner = table.unpack(pose)
      front(x,h,h-5,t)
      if t<4 then front(inner,h-5,h-10,t+1) end
      if t<3 then
        line(55,25,inner-3,25,"body")
        glint(56,25,2-t)
      end
    end

    -- Travelling sparks peel off both horns, then dwindle to pinpoints.
    for _,d in ipairs({-1,1}) do
      local x = 53+3*t+(d==1 and 1 or 0)
      local y = 25+d*(15+math.min(t*2,7))
      if t<3 then
        glint(x,y,t==0 and 1 or 0)
      else
        line(x-1,y-d,x,y,t<5 and "body" or "wake")
      end
      if t<6 then
        local u = 68+2*t
        local v = 25+d*(10+t)
        line(u-2,v+d,u,v,t<4 and "body" or "ember")
      end
      if t>=2 then
        line(74+t-2,25+d*t,74+t-1,25+d*t,t<5 and "ember" or "mist")
      end
    end
  end
end
s:tag("PalmWave",1,14)
return s
