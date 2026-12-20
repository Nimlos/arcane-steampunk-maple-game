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

    -- The leading ridge opens at the waist. The upper horn drifts
    -- farther than the lower, which trails off into two drops of light.
    local pose = release[t+1]
    if t<3 then
      local x,h,inner = table.unpack(pose)
      front(x,h,h-5,t)
      front(inner,h-5,h-10,t+1)
      line(55,25,inner-3,25,"body")
      glint(56,25,2-t)
      for _,d in ipairs({-1,1}) do
        glint(53+3*t+(d==1 and 1 or 0),25+d*(15+2*t),t==0 and 1 or 0)
        line(66+2*t,25+d*(11+t),68+2*t,25+d*(10+t),"body")
        if t==2 then line(74,25+d*t,75,25+d*t,"ember") end
      end
    else
      -- Hand-keyed angular intervals of each arc, counted from the
      -- equator. The last pinpoints fall away before the reset.
      local function shard(x,depth,lo,hi,d,level)
        for j=lo,hi do
          local u=x-math.floor(depth*j*j/361+.5)
          local y=25+d*j
          line(u-2,y,u+1,y,"mist")
          line(u-1,y,u,y,level=="body" and "wake" or "mist")
          line(u,y,u,y,level)
        end
      end
      if t==3 then
        shard(76,14,3,18,-1,"body")
        shard(76,14,7,17,1,"body")
        shard(71,16,6,13,-1,"ember")
        shard(71,16,10,13,1,"wake")
        line(61,5,64,5,"body")
        line(62,45,65,46,"ember")
        line(73,24,76,23,"wake")
      elseif t==4 then
        shard(78,14,8,18,-1,"ember")
        shard(78,14,13,17,1,"wake")
        shard(73,16,10,13,-1,"wake")
        line(65,4,67,4,"ember")
        line(66,46,68,46,"wake")
        line(76,21,78,20,"wake")
      elseif t==5 then
        shard(79,13,12,17,-1,"wake")
        shard(79,13,15,16,1,"mist")
        line(68,4,70,4,"wake")
        line(70,46,70,46,"mist")
        line(78,18,79,17,"mist")
      else
        line(71,5,72,5,"mist")
        line(74,10,75,11,"mist")
      end
    end
  end
end
s:tag("PalmWave",1,14)
return s
