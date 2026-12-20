-- Glasswater Tough Dewclaw, 64x64. Review drawings after the approved original.
-- Facing-specific light, anchor (32,56). Host clocks in build.py.
local s = px.sprite{w=64,h=64,palette=require('palette')}
local function draw(c,right,m,i)
  local patrol=m=='patrol' or m=='pursuit'
  local forward=m=='pursuit'
  local turn=m=='turn'
  local hurt=m=='hurt'
  local down=m=='defeat'
  local closed=down or hurt and i<3
  -- Shell height, curl tip, claw height, eye height, rearward lean of stalks.
  local dy,top,claw,eye,lean=0,26,0,0,0
  local tip=0
  if m=='idle' then
    dy=({0,-1,-1,0,0,0})[i]
    top=({26,26,25,25,27,26})[i]
    claw=({0,0,-2,-1,1,1})[i]
    eye=dy
  elseif turn then
    dy=({1,1,0,0})[i]
    top=({26,29,27,25})[i]
    claw=({0,1,1,-1})[i]
    eye=({2,3,1,0})[i]
    lean=({2,1,0,-1})[i]
    tip=({2,1,0,-1})[i]
  elseif patrol then
    -- First tripod takes the weight. Let the claw lead on the second.
    dy=({0,1,1,0,0,0,0,0})[i]
    top=({25,25,26,26,26,25,25,25})[i]
    claw=({-1,-1,0,0,0,-1,-2,-2})[i]
    eye=dy
    if forward then
      top=top+1
      tip=2
      lean=-2
      eye=dy+2
      claw=({0,0,0,0,0,-1,-1,-1})[i]
    end
  elseif hurt then
    dy=({1,2,-1})[i]
    top=({28,31,26})[i]
    claw=({-2,1,0})[i]
    eye=({1,4,0})[i]
    lean=({2,2,0})[i]
    tip=({3,2,-1})[i]
  elseif down then
    dy=({1,3,4})[i]
    top=({30,34,38})[i]
    claw=1
    eye=({3,6,9})[i]
    lean=({-1,-2,-3})[i]
    tip=-2
  end
  local fold=down and i>1
  local brace=hurt and i<3
  local function belly(y)
    -- Compress the underside above the feet as the back sinks.
    if fold and y>=49 then return math.min(y+3,53)-dy end
    return patrol and y-math.max(0,math.min(3,y-45)) or y
  end
  local function X(x) return right and 63-x or x end
  local function poly(p,col)
    local q={} for _,v in ipairs(p) do q[#q+1]={X(v[1]),v[2]} end c:poly(q,col)
  end
  local function line(x,y,a,b,col) c:line(X(x),y,X(a),b,col) end
  local function dot(x,y,col) c:px(X(x),y,col) end
  -- Alternating tripods behind the shell and tucked pincer.
  for group=0,1 do
    local k=((i-1)+group*4)%8
    local stance=k<4
    local shift=patrol and (stance and math.floor(k*1.5+0.5)-2 or math.floor((7-k)*1.5+0.5)-2) or 0
    local lift=patrol and not stance and ((k==4 or k==7) and 2 or 4) or 0
    for n=0,2 do
      local root=27+n*9
      local toe=26+n*9+shift+(group==1 and -2 or 0)
      if turn or down then toe=toe+(n-1)*(down and i or 1) end
      local y=55-lift
      -- Exposed knee and angled shin; preserve the original contact samples.
      local knee=toe+(group==0 and (patrol and 3 or 2) or -3)
      if n==0 and group==1 then knee=math.max(knee,23) end
      local ky=patrol and (stance and 50 or y-3) or (52+math.min(2,dy))
      -- Tuck each knee over its own toe when the shell bears down.
      if brace or fold then
        knee=toe+(group==0 and 1 or -1)
        ky=brace and 50+i or 52
      end
      poly({{root-1,46},{root+1,47},{knee+1,ky},{toe+1,y-1},
            {toe+1,y},{toe-1,y},{knee-1,ky+1},{knee-1,ky-1}},'outline')
      line(root,48,knee,ky,group==0 and 'brass' or 'leather')
      line(knee,ky,toe,y-1,down and 'leather_d' or group==0 and 'brass_l' or 'leather_l')
    end
  end
  poly({{23,41+dy},{29,38+dy},{36,40+dy},{45,38+dy},{49,36+dy},{50,41+dy},{51,43+dy},{51,belly(46)+dy},{47,belly(49)+dy},{39,belly(51)+dy},{28,belly(50)+dy},{23,belly(47)+dy}},'outline')
  poly({{25,42+dy},{30,40+dy},{37,43+dy},{45,41+dy},{49,39+dy},{49,44+dy},{46,belly(47)+dy},{38,belly(49)+dy},{29,belly(48)+dy},{25,belly(46)+dy}},'leather')
  poly({{25,42+dy},{31,41+dy},{38,44+dy},{45,43+dy},{49,40+dy},{48,44+dy},{44,belly(46)+dy},{35,belly(46)+dy},{29,44+dy}},'leather_l')
  line(29,41+dy,36,43+dy,'brass'); line(37,belly(46)+dy,44,45+dy,'brass')
  line(30,belly(48)+dy,35,belly(49)+dy,'leather_d')
  line(28,45+dy,31,belly(46)+dy,'brass')
  line(39,belly(48)+dy,43,belly(47)+dy,'leather_d')
  -- An exhausted curl lies on the shell. Its last glint goes out on key 3.
  if down and i>1 then
    local h=top
    local x=i==2 and 32 or 30
    poly({{x,h+3},{x+1,h+1},{x+4,h},{x+8,h},{42,h+2},{46,40+dy},{46,43+dy},
          {43,45+dy},{37,45+dy},{33,43+dy},{33,40+dy},{37,38+dy},{39,h+4},
          {37,h+3},{x+3,h+3},{x+3,h+5},{x,h+5}},'outline')
    poly({{x+1,h+3},{x+3,h+1},{x+7,h+1},{41,h+3},{44,40+dy},{44,43+dy},
          {42,44+dy},{37,44+dy},{34,42+dy},{35,40+dy},{39,38+dy},{40,h+4},
          {38,h+2},{x+3,h+2}},'coat_d')
    line(36,41+dy,39,39+dy,'coat')
    line(39,44+dy,42,44+dy,'coat')
    if right then
      line(41,h+3,44,40+dy,'coat')
      if i==2 then line(39,h+1,41,h+3,'coat_l') end
    else
      line(x+1,h+2,x+4,h+1,'coat')
      if i==2 then line(x+3,h+1,x+6,h+1,'coat_l') end
    end
  else
    -- The tip tilts around the narrow part of the neck.
    poly({{34+tip,top+1},{36+tip,top},{39+tip,top},{41+tip,top+2},{42+tip,top+6},{44,top+9},{46,39+dy},{46,42+dy},{43,45+dy},{37,45+dy},{33,43+dy},{33,40+dy},{35,38+dy},{38+tip,top+7},{39+tip,top+4},{38+tip,top+2},{36+tip,top+2},{36+tip,top+4},{34+tip,top+3}},'outline')
    poly({{35+tip,top+1},{38+tip,top+1},{40+tip,top+3},{40+tip,top+6},{42,top+10},{44,39+dy},{44,42+dy},{41,44+dy},{37,43+dy},{35,41+dy},{36,39+dy},{39+tip,top+7},{40+tip,top+4},{38+tip,top+1}},'coat')
    poly({{35,40+dy},{37,42+dy},{41,43+dy},{44,41+dy},{43,44+dy},{38,44+dy},{35,42+dy}},'coat_d')
    line(36,42+dy,38,43+dy,'coat_l')
    line(39,44+dy,42,44+dy,'coat')
    if right then
      line(41+tip,top+4,42+tip,top+7,'coat_l')
      line(43,37+dy,44,40+dy,'coat_l'); line(42,42+dy,44,41+dy,'coat_l')
      line(39+tip,top+2,40+tip,top+4,'linen'); line(47,44+dy,49,42+dy,'brass_l')
    else
      line(38+tip,top+7,36,38+dy,'coat_l')
      line(35,39+dy,37,37+dy,'coat_l'); line(35,40+dy,36,42+dy,'coat_l')
      line(35+tip,top+1,38+tip,top+1,'linen'); dot(35+tip,top+2,'coat_l'); line(26,42+dy,30,42+dy,'brass_l')
    end
  end
  for _,x in ipairs({21,28}) do
    local u=x+lean
    poly({{x,43+dy},{u-1,38+eye},{u-2,37+eye},{u-2,34+eye},{u+1,33+eye},{u+3,35+eye},{u+2,38+eye},{x+3,41+dy}},'outline')
    line(u,38+eye,x+1,41+dy,'brass')
    if not closed then
      dot(right and u+1 or u-1,35+eye,'linen_l'); dot(right and u+1 or u-1,36+eye,'brass_l')
    else line(u-1,36+eye,u+1,36+eye,'leather_l') end
  end
  line(29,40+dy,32+lean,34+eye,'outline'); line(30,39+dy,32+lean,35+eye,'brass_l')
  if down then
    -- Both fingers lose their arch. Keep the elbow attached to the belly.
    local u=({0,2,3})[i]
    poly({{26,44+dy},{21,42+u},{16,43+u},{12,46+u},{12,48+u},{15,48+u},{18,46+u},{21,47+u},{21,51},{16,52},{12,51},{12,54},{15,55},{25,55},{29,52},{29,47+dy}},'outline')
    poly({{25,46+dy},{20,44+u},{17,44+u},{14,46+u},{19,45+u},{23,48+u},{22,53},{15,53},{18,54},{24,54},{27,51}},'leather')
    line(16,45+u,20,45+u,right and 'leather_l' or 'brass')
    line(24,48+u,25,51,right and 'brass' or 'leather_l')
  else
    poly({{25,44+dy},{23,42+claw},{18,41+claw},{14,43+claw},{12,46+claw},{16,46+claw},{18,44+claw},{21,45+claw},{22,48+claw},{20,51+claw},{16,51+claw},{15,49+claw},{12,49+claw},{13,52+claw},{17,54+claw},{22,54+claw},{26,51+claw},{27,47+dy}},'outline')
    poly({{24,45+claw},{21,43+claw},{17,43+claw},{15,44+claw},{18,44+claw},{21,46+claw},{23,48+claw},{21,52+claw},{17,52+claw},{14,50+claw},{15,52+claw},{18,53+claw},{22,52+claw},{25,49+claw}},'leather_l')
    line(16,43+claw,20,43+claw,right and 'brass' or 'brass_l')
    line(24,46+claw,25,48+claw,right and 'brass_l' or 'leather')
  end
end
local f=0
for _,right in ipairs({false,true}) do
  for _,clip in ipairs({{'idle',6},{'turn',4},{'patrol',8},{'pursuit',8},{'hurt',3},{'defeat',3}}) do
    for i=1,clip[2] do
      f=f+1
      draw(s:cel('creature',f),right,clip[1],i)
    end
  end
end
return s
