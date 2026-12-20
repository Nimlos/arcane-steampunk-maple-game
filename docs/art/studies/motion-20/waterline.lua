-- Glasswater Yard, side view. Cool wet stone and reflected sky at the
-- foot of Living Bank. 1280x64 overlay, world origin (0,274).
local motion = require('arcane.motion')
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'crevice','#151933'}, {'wet','#202743'}, {'pool','#2b3958'},
  {'slate','#404963'}, {'rim','#626f89'}, {'dusk','#171f40'},
  {'deep','#102948'}, {'lake','#112e50'}, {'blue','#143b62'},
  {'wake','#19527a'}, {'lap','#27789b'}, {'spark','#54b1ca'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=1280,h=64,palette=palette}

-- x, water contact, span, exposed height. Small fragments sit forward
-- of the larger stones. Leave open stretches between the outcrops.
local stones = {
  {2,27,19,7},{14,29,30,14},{39,29,13,5},{51,31,9,4},
  {92,26,12,4},{125,31,18,8},{139,30,13,4},
  {202,28,21,6},{216,30,33,16},{240,31,14,7},{257,29,8,3},
  {310,25,11,4},{345,28,20,10},{361,30,12,6},{377,31,6,3},
  {421,27,12,4},{452,31,31,12},{476,32,14,6},
  {526,27,10,5},{534,29,21,9},
  {883,26,15,7},{893,30,22,12},{911,30,11,4},
  {950,29,14,5},{967,31,9,4},{1010,27,13,7},{1020,28,28,11},
  {1041,30,16,6},{1098,28,13,5},
  {1134,29,19,9},{1147,31,29,15},{1172,31,13,7},{1187,30,7,3},
  {1231,27,14,5},{1259,30,20,9},
}

local function rock(c,x,y,w,h)
  local left = x + w//5
  local crest = x + w*(3+x%3)//8
  local top = y-h
  local side = x+w-w//6
  c:poly({{x,y},{left,top+h//3},{crest,top},{side,top+2},{x+w,y}},'crevice')
  c:poly({{x+2,y-1},{left+1,top+h//3},{crest,top+1},{side-1,top+3},
          {x+w-2,y-1}},'wet')
  c:poly({{x+2,y-1},{left,top+h//3},{crest,top+1},{side-1,top+2},
          {crest+1,y-2}},'pool')
  c:poly({{left,top+h//3},{crest,top+1},{side-1,top+2},
          {crest-2,top+h//3}},'slate')
  if h>=7 then
    c:line(left,top+h//3,crest-1,top+1,'rim')
    c:line(left,top+h//3+1,left-2,top+h//3+3,'slate')
    c:line(crest+1,y-2,side-1,top+3,'wet')
    c:fill(crest+1,top+1,2,1,'rim')
    if h>=10 then
      local seam = crest-2+x%4
      c:line(seam,top+3,seam-3,top+6,'wet')
      c:line(seam-3,top+6,seam-3,top+7,'wet')
      c:fill(seam-5,top+6,2,1,'slate')
      c:fill(left,top+h//3,3,1,'rim')
      c:fill(side-1,y-3,2,1,'pool')
    end
  end
end

local function draw(frame,t)
  local c = s:cel('shore',frame)
  if frame>1 then c:fill(0,0,1280,64,nil) end
  local function bank(first,last)
    local function streak(x,y,w,col)
      local a,b = math.max(first,x), math.min(last,x+w-1)
      if b>=a then c:fill(a,y,b-a+1,1,col) end
    end
    -- Sheltered pockets against the wall, then the reflected cliff.
    for x=first,last do
      local y = 22 + math.floor(2*math.sin(x/29)+1.4*math.cos(x/9)+.6*math.sin(x/4))
      c:fill(x,y,1,33-y,'lake')
      c:fill(x,y,1,5,'dusk')
      c:fill(x,y+5,1,4,'deep')
    end
    for i=0,(last-first)//6 do
      local x = first + (i*73)%(last-first)
      local y = 24 + (i*17)%15
      streak(x+motion.bob(t+i/13,2),y,6+i%17,y%3==0 and 'blue' or 'deep')
    end
    for _,v in ipairs(stones) do
      local x,y,w,h = table.unpack(v)
      if x>=first and x<=last then
        rock(c,x,y,w,h)
        -- A pulse reaches the stone two keys after the open water.
        -- Its return widens in the lee of the larger stones.
        local phase = t - (x-first)/214 - 2/16
        local lap = motion.pulse(phase+.5)
        local ebb = motion.pulse(phase+.5-3/16)
        local dx = motion.bob(phase,2)
        streak(x-2+dx,y,w+5,'crevice')
        streak(x+3-dx,y+2,w-3,'dusk')
        streak(x+dx,y+4,w//2,'blue')
        streak(x-4+dx,y,3+math.floor((w//2)*lap),'lap')
        streak(x+w-4-dx,y,4+math.floor(5*lap),'wake')
        if h>=7 then
          if lap>.5 then streak(x+dx,y,math.ceil(8*(lap-.5)),'spark') end
          streak(x+w//2-dx,y+2,w//3+math.floor(5*ebb),'wake')
          streak(x+dx+2,y+5,2+math.floor((w//3)*ebb),'lap')
        end
      end
    end
    -- Small wavelets in the bays. Stagger the gleams along the shore.
    for _,x in ipairs({68,111,170,192,277,328,394,438,502,558,
                       881,932,988,1065,1118,1205,1250}) do
      if x>=first and x<=last then
        local phase = t - (x-first)/214 - 2/16
        local dx = motion.bob(phase,2)
        local crest=motion.pulse(phase+.5)
        local ebb=motion.pulse(phase+.5-3/16)
        local y = 24+x%5
        local w=math.floor(6*crest)
        streak(x-8+dx-w,y,9+2*w,'wake')
        streak(x-5+dx-w//2,y,2+w,'lap')
        streak(x+6+dx+w,y,2+w//2,'lap')
        streak(x-3-dx,y+2,8+math.floor(7*ebb),'wake')
        if ebb>.45 then streak(x+5-dx,y+2,math.ceil(7*(ebb-.45)),'spark') end
        streak(x-8+dx,y+5,3+math.floor(6*ebb),'wake')
      end
    end
  end
  bank(0,559)
  bank(880,1279)
end

draw(1,0)
motion.loop(s,'Waterline',16,125,draw)
return s
