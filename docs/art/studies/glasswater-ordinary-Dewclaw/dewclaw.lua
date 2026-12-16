-- Ordinary Dewclaw: original native geometry, organic wildlife.
-- Transparent 64x64; anchor (32,56). Host owns translation.
local s = px.sprite{w=64,h=64,palette=require('palette')}
local frame = 0
local function draw(facing, kind, phase)
  frame = frame + 1
  local c = s:cel('creature', frame)
  local right = facing == 'right'
  local function X(x) return right and 41-x or 22+x end
  local function dot(x,y,col) c:px(X(x),40+y,col) end
  local function line(x,y,xx,yy,col) c:line(X(x),40+y,X(xx),40+yy,col) end
  local function poly(points,col)
    local p={}; for _,v in ipairs(points) do p[#p+1]={X(v[1]),40+v[2]} end
    c:poly(p,col)
  end
  local hurt = kind == 'hurt' or kind == 'defeat'
  local step = kind == 'patrol'
  local low = hurt and 2 or 0
  -- Alternating tripods; stance shifts one pixel per two-tick pose.
  for i=0,2 do
    local root=step and (phase<4 and 4 or 6)+i*5 or 5+i*5
    local toe=step and 4+i*5+(phase%4) or root
    line(root,12,toe,14,'outline'); dot(toe,15,'outline')
    dot(toe,14,hurt and 'outline' or (phase>=4 and 'leather' or 'brass_d'))
    if hurt then dot(toe-1,15,'outline') end
    if step then
      local swing=7+i*5-(phase%4)
      local swingRoot=(phase<4 and 6 or 4)+i*5
      line(swingRoot,12,swing,13,'leather_d')
      dot(swing,14,phase>=4 and 'brass_d' or 'brass')
    end
  end
  -- Warm crescent and shaded underside.
  -- Recoil compresses the belly, leaving rows 54–55 for separate dark legs.
  -- The claw keeps its lower brace; the bead and closed eyes keep their height.
  if hurt then
    poly({{4,11},{8,10},{12,11},{17,10},{18,10},
          {18,12},{15,13},{8,13},{4,12}},'outline')
    line(5,11,9,11,'brass')
    line(8,12,15,12,'brass_d')
    line(10,11,16,11,'brass')
    if right then line(15,11,17,11,'brass_l')
    else line(5,11,8,11,'brass_l') end
  else
  poly({{4,9+low},{8,8+low},{12,10+low},{17,9+low},{18,8+low},
        {18,11+low},{15,13+low},{8,13+low},{4,11+low}},'outline')
  poly({{5,9+low},{9,9+low},{12,11+low},{16,10+low},{17,9+low},
        {17,11+low},{14,12+low},{8,12+low},{5,11+low}},'brass')
  line(8,12+low,14,12+low,'brass_d')
  if right then line(13,11+low,16,10+low,'brass_l')
  else line(5,9+low,9,10+low,'brass_l') end
  end
  -- Transparent claw mouth between the two fingers.
  line(1,9+low,4,9+low,'outline'); line(0,10+low,1,9+low,'outline')
  line(4,9+low,5,12+low,'outline'); line(1,13+low,4,13+low,'outline')
  dot(0,12+low,'outline'); line(2,10+low,3,10+low,'brass_l')
  line(2,12+low,3,12+low,'brass'); dot(4,11+low,'brass_d')
  if not hurt then
    -- Two eye heads separated by one transparent column.
    for _,x in ipairs({4,7}) do
      line(x+1,7,x+1,8,'brass_d')
      line(x,6,x+1,6,'outline'); line(x,7,x+1,7,'outline')
      dot(right and x+1 or x,6,'linen_l')
    end
  else
    line(4,9,5,9,'outline'); line(7,9,8,9,'outline')
  end
  -- One pale glint stays on screen upper-left in either facing.
  if not hurt then
    local tip=step and 0 or 1
    poly({{15,tip},{16,tip+1},{16,3},{18,5},{18,8},{16,10},
          {12,10},{10,8},{11,5},{13,4},{14,3},{14,tip+1}},'outline')
    poly({{15,3},{16,4},{17,5},{17,8},{15,9},{12,9},{11,7},
          {12,5},{14,5}},'coat')
    line(13,9,16,8,'coat_d')
    if right then line(16,5,17,7,'coat_l'); dot(16,4,'linen')
    else line(12,5,12,7,'coat_l'); dot(13,4,'linen') end
  else
    poly({{12,5},{16,5},{17,6},{17,8},{15,9},{11,9},{10,8},{10,7}},'outline')
    line(12,6,16,6,kind=='defeat' and 'coat' or 'coat_l')
    line(11,7,16,7,kind=='defeat' and 'coat_d' or 'coat')
    line(12,8,15,8,'coat_d'); dot(right and 16 or 12,6,'linen')
  end
  return frame
end
local function clip(name,facing,poses)
  local first=frame+1
  local ticks, elapsedMs = 0, 0
  for _,p in ipairs(poses) do
    local f=draw(facing,p[1],p[2] or 0)
    ticks = ticks + p[3]
    -- Gallery durations are integer ms; round boundaries, not each pose.
    local endMs = math.floor(ticks * 1000 / 60 + 0.5)
    s:duration(f, endMs - elapsedMs)
    elapsedMs = endMs
  end
  s:tag(name..'_'..facing,first,frame)
end
for _,facing in ipairs({'left','right'}) do
  clip('idle',facing,{{'idle',0,24}})
  local walk={}; for p=0,7 do walk[#walk+1]={'patrol',p,2} end
  clip('patrol',facing,walk)
  clip('turn',facing,{{'idle',0,30}})
  clip('hurt',facing,{{'hurt',0,4},{'hurt',1,4},{'idle',0,4}})
  clip('defeat',facing,{{'hurt',0,4},{'defeat',1,8},{'defeat',2,30}})
end
return s
