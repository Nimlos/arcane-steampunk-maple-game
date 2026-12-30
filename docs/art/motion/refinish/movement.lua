-- Append to the approved Traveller study. Reuse its drawing layers and
-- joint interpolation for the remaining Smooth F and Spring G clips.
-- Smooth F: jump in place. The host moves the body through the arc.
local vertical={
 {{ 2,1, 0,23,27,17,34},{35,26,38,31},{33,26,29,31},{35,52,39,42,'flat'}, {28,51,32,41,'toe1'}},
 {{ 0,1, 1,23,29,17,36},{37,26,41,27},{32,26,27,31},{35,51,38,40,'air'},  {28,49,31,40,'trail'}},
 {{-1,1, 2,23,31,18,38},{38,25,43,23},{31,26,26,31},{35,49,38,38,'trail'},{27,49,30,39,'trail'}},
 {{-1,1, 3,23,32,19,40},{39,24,44,19},{30,26,25,30},{36,47,40,37,'trail'},{26,48,30,38,'trail'}},
 {{-1,1, 3,23,32,19,41},{40,22,44,15},{29,25,23,28},{37,43,42,34,'trail'},{24,45,31,38,'hang'}},
 {{-1,1, 3,23,31,19,40},{40,21,44,12},{28,24,22,26},{38,40,43,32,'trail'},{23,42,32,38,'hang'}},
 {{ 0,1, 2,22,29,17,39},{40,20,45,12},{28,23,21,25},{38,39,43,31,'trail'},{23,40,33,38,'hang'}},
 {{ 0,1, 1,21,27,16,36},{41,20,46,13},{28,22,21,23},{38,39,43,31,'trail'},{24,39,34,38,'hang'}},
 {{ 0,1, 1,21,26,15,35},{41,21,47,15},{28,22,21,23},{38,40,43,32,'trail'},{24,39,34,38,'hang'}},
 {{ 0,1, 0,20,24,13,33},{41,22,47,18},{28,23,22,26},{38,42,43,33,'trail'},{24,40,34,38,'hang'}},
 {{ 0,1,-1,18,21,11,29},{41,23,48,21},{28,24,21,28},{38,45,42,35,'skim'}, {24,42,33,39,'hang'}},
 {{ 0,1,-2,17,18,10,23},{40,24,47,24},{28,25,21,29},{37,48,40,37,'skim'}, {25,43,33,39,'trail'}},
 {{ 0,1,-3,17,15,10,17},{39,25,46,27},{28,25,21,29},{36,50,38,39,'air'},  {26,45,32,39,'trail'}},
 {{ 0,1,-3,16,14,11,12},{38,26,44,29},{28,25,22,29},{35,51,36,40,'air'},  {27,47,32,40,'trail'}},
 {{ 4,3,-3,19,14,11,12},{38,26,44,30},{29,25,23,29},{35,52,41,42,'flat'}, {28,50,34,43,'toe2'}},
 {{ 7,4,-3,24,18,11,13},{39,26,45,28},{30,25,23,28},{35,52,43,43,'flat'}, {28,52,36,45,'flat'}},
 {{ 3,2, 0,25,26,12,23},{37,26,42,30},{30,26,25,30},{35,52,40,42,'flat'}, {28,52,34,43,'flat'}},
 {{ 0,0, 2,22,29,17,37},{33,26,37,31},{33,26,31,31},{35,52,36,41,'flat'}, {28,52,31,41,'flat'}},
}

clip("REFJump",40,1000/60,function(t)
  local q
  if t<3 then q=t
  elseif t<18 then q=3+(t-3)/3
  elseif t<20 then q=8+(t-18)/2
  else q=9+(t-20)*4/19 end
  local row = airPose(vertical,q)
  if t>=30 then
    row[4][2] = math.min(51,48+t-30)
    row[4][5] = t<32 and "skim" or "air"
  end
  if t>0 then
    for i=4,5 do
      local key = row[i]
      if key[5]=="trail" or key[5]=="hang" then key[2]=math.min(48,key[2]) end
      if key[5]=="skim" then key[2]=math.min(49,key[2]) end
    end
  end
  return table.unpack(row)
end)

local rest = {{0,0,0,22,27,17,34},{32,26,35,31},{35,26,36,31},
              {35,52,35,41,"flat"},{28,52,31,40,"flat"}}
local landing = {vertical[15],vertical[16],vertical[17],vertical[18],rest}
clip("REFLand",15,1000/60,function(t)
  return table.unpack(airPose(landing,t<3 and t/3 or 1+(t-3)/4))
end)

-- Come to rest from a run, a wall or a short push on the stick.
local function stop(keys)
  return function(t)
    return table.unpack(airPose(keys,t/2.5))
  end
end
local settle={{1,0,1,23,27,18,35},{32,26,35,31},{35,26,37,31},
 {35,52,36,41,'flat'},{28,52,32,41,'flat'}}
clip('REFCatch',11,1000/60,stop({
 {{1,1,-1,20,22,11,27},{28,24,30,26},{38,26,43,26},{35,52,39,41,'flat'},{23,47,30,40,'trail'}},
 {{3,2,-1,22,23,12,28},{31,26,36,30},{37,27,42,27},{35,52,40,43,'flat'},{25,49,33,42,'push'}},
 {{2,1,0,24,26,15,32},{31,27,35,32},{36,26,39,30},{35,52,38,42,'flat'},{27,50,33,41,'toe2'}},
 settle,rest}))
clip('REFBlock',11,1000/60,stop({
 {{2,2,-1,22,23,10,28},{34,27,41,25},{31,25,34,30},{34,51,40,41,'air'},{28,51,35,41,'toe1'}},
 {{3,1,-1,23,24,12,30},{33,26,39,27},{32,25,35,31},{35,52,40,43,'flat'},{28,52,35,42,'flat'}},
 {{2,0,0,24,26,15,33},{32,27,37,30},{34,25,36,31},{35,52,39,42,'flat'},{28,52,33,41,'flat'}},
 settle,rest}))
clip("REFTap",8,1000/60,function(t)
 local keys={
  {{2,3,0,23,26,13,32},{32,27,37,29},{37,27,42,25},{30,49,39,41,'hang'},{28,52,30,42,'flat'}},
  {{2,3,0,23,26,13,32},{32,27,37,29},{37,27,42,25},{33,47,39,41,'hang'},{28,52,30,42,'flat'}},
  {{2,2,0,24,26,15,34},{33,27,37,30},{36,27,40,29},{34,48,40,41,'skim'},{28,52,31,42,'flat'}},
  settle,rest}
  return table.unpack(airPose(keys,t<2 and t or 2+(t-2)*0.4))
end)

-- Spring G. Ease from a low trailing boot into the high heel of Run.
local function launchLeg(t,start)
  local kx,ky,ax,ay = track(legs,t)
  local roll = start>0.6 and "push" or runningLeg(t)[5]
  return {round(mix(ax,27,start)),round(math.min(mix(ay,49,start),54-#boots[roll])),
          round(mix(kx,32,start)),round(mix(ky,41,start)),roll}
end

local function launchArm(t,sx,start)
  if start==0 then return runningArm(t,sx) end
  local ex,ey,wx,wy = track(arms,t+3)
  return {sx+round(mix(ex,-1,start)),20+round(mix(ey,7,start)),
          sx+round(mix(wx,2,start)),20+round(mix(wy,11,start))}
end

local function transition(name,count,turn)
  local shoulders = {}
  clip(name,count,1000/150,function(t)
    local start = name=="REFLaunch" and (1-t/18)^2 or 0
    local land = name=="REFRecover" and (1-t/18) or 0
    local hip,sy,top,lean = track(body,t*2)
    local drop = turn and 1 or 2*land
    hip,sy,top = round(hip+drop),round(sy+drop),round(top+drop)
    lean = round(mix(lean,1,start)-(turn and 4-turn or 0))
    local sx = 32+lean
    local twist = round(math.cos((t+4)*math.pi/36))
    local function wave(delay) return math.sin((t-delay)*math.pi/18) end
    local timing = {twist=twist,hip=hip,top=top,bag=round(29.5+1.6*wave(3))}
    local pose = {sy-20,lean,8+round(2.2*wave(11))-top,
      19+round(1.6*wave(4)+2*start-2*land),22+round(2.3*wave(10)+4*start-9*land),
      9+round(1.4*wave(20)+8*start+3*land),
      25+round(3*wave(19)+math.sin(t*math.pi/36)+8*start-17*land),round(1.5*wave(24))}
    if turn==1 then
      shoulders[t+1] = sx
      pose = {sy-20,lean,3,sy+1,sy+3,2*sx-50,sy+5,1}
    elseif turn==2 then
      pose = {sy-20,lean,2,sy+1,sy+4,22,sy+12,1}
    elseif turn==3 then
      pose = {sy-20,lean,1,sy,sy+3,14,sy+9,1}
    end
    local rear = (t+36)%72
    return pose,launchArm(t,sx-2-twist,start),launchArm(t+36,sx+1+twist,start),
      runningLeg(t),start>0 and launchLeg(rear,start) or runningLeg(rear),0,timing
  end)
  -- A reversal changes facing at once, but the mantle is still travelling
  -- in the old direction. Reflect just that layer around its attachment.
  for i,sx in ipairs(shoulders) do
    local c = s:cel("mantle",frame-count+i)
    for y=0,63 do
      for x=sx+1,63 do
        local left = 2*sx-x
        local colour = c:get(x,y)
        c:px(x,y,c:get(left,y))
        c:px(left,y,colour)
      end
    end
  end
end

transition("REFLaunch",18)
transition("REFRecover",18)
for stage=1,3 do transition("REFTurn"..stage,72,stage) end
