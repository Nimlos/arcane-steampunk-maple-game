-- Overshot mill at the east lip of Veyra. 248 × 224 in side elevation.
-- Visual target: veyra-v3
local palette = {table.unpack((require("palette")))}
local function ramp(name,shades)
  local colors = {}
  for i,hex in ipairs(shades) do
    colors[i] = name..i
    palette[#palette+1] = {colors[i],"#"..hex}
  end
  return colors
end
-- The stones and gilt also appear on the two flanking road gates.
local stone = ramp("marble",{
  "241e39","323058","424676","5a6093","777db0","989dc4",
  "b9bbda","d8cdd9","ead6cf","ffe5ce","fff3d4","fffef1"
})
local gold = ramp("gilt",{
  "402039","743639","a85229","d97a24","fba825","ffda58","fff399","ffffdf"
})
local blue = ramp("blue",{
  "1c2753","193769","164b82","0d64a2","0d8cbe","20b6d5","66e1ec","bef9fe","fffef4"
})
local roof = ramp("clay",{
  "421f40","6e2843","952e3c","ba3c36","e85332","ff7948","ffac6f","ffdfa2","fff9df"
})
local leaf = ramp("leaf",{
  "182943","144a55","147152","459a38","95cd28","d4ee27","f7f554","fffdaa"
})
local rose = ramp("petal",{
  "422458","703788","ac50b3","e66dcb","ffb0dd","ffe3f1","fffcf2"
})
local oak = ramp("timber",{
  "24172c","3d2031","5c2832","833630","ad4c2b","d46b2f",
  "e68a40","faae55","ffda82","fff6c1"
})
local water = ramp("water",{
  "21426d","185684","1676a2","0b9cc5","11b7d6","30d4e5",
  "71e6ec","abf7fb","d9ffff","fffffb"
})
local tail = ramp("tail",{
  "46aed9","46c0e7","62d1f0","7fdef7","9eecfc","b9f4fe","d5faff"
})
local s = px.sprite{w=248,h=224,palette=palette}
local sin,cos,pi,sqrt,abs = math.sin,math.cos,math.pi,math.sqrt,math.abs
local floor,min,max = math.floor,math.min,math.max
local function round(x) return floor(x+.5) end
local ink = stone[1]
local c
local function rows(x,y,w,ramp,tones)
  for i,t in ipairs(tones) do c:fill(x,y+i-1,w,1,ramp[t]) end
end
local function columns(x,y,h,ramp,tones)
  for i,t in ipairs(tones) do c:fill(x+i-1,y,1,h,ramp[t]) end
end

local function line(x,y,x2,y2,t)
  c:line(x,y,x2,y2,t)
end

local function peg(x,y,lit)
  c:fill(x-1,y-1,3,3,gold[1])
  c:fill(x-1,y-1,2,2,gold[lit and 6 or 4])
  c:px(x-1,y-1,gold[lit and 8 or 6])
  c:px(x,y,gold[3])
end

local function clamp(x,y,w)
  rows(x,y,w,gold,{1,6,5,4,2,1})
  c:fill(x,y+1,1,4,ink)
  c:fill(x+w-1,y+1,1,4,ink)
  c:fill(x+2,y+1,w//3,1,gold[8])
  c:fill(x+2,y+2,2,2,gold[7])
  c:fill(x+w-4,y+2,2,2,gold[3])
  if w>=10 then peg(x+w//2,y+3,true) end
end

local function cornice(x,y,w)
  rows(x,y,w,stone,{1,12,10,9,7,5,3,1})
  for i=x+1,x+w-9,15 do
    c:fill(i,y+2,1,4,stone[5])
    c:fill(i+1,y+2,1,3,stone[11])
    c:fill(i+2,y+2,5,1,stone[11])
    c:fill(i+5,y+4,3,1,stone[8])
  end
  columns(x+w-4,y+1,6,stone,{7,6,4,1})
  c:fill(x,y+1,1,6,ink)
end

-- Two uneven flower boxes beside the wheel. Small trios of
-- lilac petals catch light above the trailing leaves.
local function balcony()
  local function sprig(x,y,k)
    c:circle(x,y,3.8,leaf[1],true)
    c:ellipse(x+3,y+1,3,2,leaf[2],true)
    c:circle(x-1,y,2.4,leaf[3],true)
    c:ellipse(x-2,y-2,2,1.4,leaf[k],true)
    c:fill(x-3,y-3,2,1,leaf[k+1])
    c:fill(x-1,y-1,2,2,leaf[k-1])
    c:fill(x+2,y,2,2,leaf[k])
    c:px(x+2,y,leaf[k+1])
    c:fill(x,y+3,1,2,leaf[2])
    c:px(x+1,y+2,leaf[4])
  end
  local function bud(x,y,k)
    c:ellipse(x,y+1,2.6,2,rose[1],true)
    c:fill(x-1,y-2,3,5,rose[k])
    c:fill(x-2,y-1,5,3,rose[k+1])
    c:fill(x-1,y-1,2,2,rose[k+2])
    c:px(x+1,y+1,rose[k-1])
    c:px(x,y,gold[8])
  end
  for _,x in ipairs({10,50}) do
    rows(x-2,85,23,oak,{1,8,6,3,1})
    c:fill(x,85,1,4,oak[2])
    c:fill(x+18,85,1,4,oak[2])
    for i=0,3 do sprig(x+i*5,84-(i*7+x)%4,5+i%2) end
  end
  for _,p in ipairs({
    {11,86,5},{16,85,5},{20,87,4},{9,91,5},{8,96,4},
    {53,87,4},{58,86,5},{62,85,4},{58,91,4}
  }) do sprig(table.unpack(p)) end
  for _,p in ipairs({
    {10,83,4},{14,81,4},{16,85,3},{23,84,4},{29,82,3},{7,87,4},
    {11,90,3},{7,94,4},{9,97,3},{54,83,4},{61,81,3},{58,85,4},
    {65,84,3},{57,91,3}
  }) do bud(table.unpack(p)) end
  c:fill(9,100,2,2,rose[4])
  c:px(9,103,rose[5])
  c:px(12,101,leaf[5])
  c:fill(5,99,1,3,leaf[4])
  c:fill(55,94,2,2,rose[4])
  c:px(55,97,rose[5])
end

local function house()
  -- Laid blocks catch sun on the left. Long reaches of cool stone
  -- below the last sill keep the street clear in front of the mill.
  local function courses(x,y,w,h,t)
    c:fill(x,y,w,h,stone[t-3])
    for j=0,h-1,8 do
      for i=-8*(j//8%2),w-1,16 do
        local a,b,v=max(x+1,x+i),min(x+w-2,x+i+14),y+j
        local r=min(h-j-1,7)
        local k=t+((i-j)//8%2)
        if r>0 and b>=a then
          c:fill(a,v,b-a+1,r,stone[k])
          line(a,v,b,v,stone[k+1])
          line(a,v,a,v+r-1,stone[k+1])
          line(b,v,b,v+r-1,stone[k-1])
          if b-a>10 and r>4 then
            line(a+1,v+1,a+5,v+1,stone[k+1])
            line(b-5,v+5,b-2,v+5,stone[k-1])
          end
        end
      end
    end
    c:fill(x,y,1,h,ink)
    c:fill(x+w-1,y,1,h,ink)
  end

  local function pilaster(x,y,h)
    columns(x-5,y,h,stone,{1,7,10,12,10,9,10,8,7,5,1})
    for j=7,h-1,15 do
      rows(x-4,y+j,9,stone,{5,9})
      line(x-4,y+j+1,x-1,y+j+1,stone[12])
      line(x+3,y+j+1,x+4,y+j+1,stone[6])
    end
    cornice(x-7,y,15)
    clamp(x-6,y+7,13)
    clamp(x-6,y+h-10,13)
  end

  local function lancet(x,y,h)
    -- Sunlit amber panes surround a little blue diamond. The radial
    -- leads gather in a brass flower above a pair of tall casements.
    local v=y+12
    c:circle(x,v,16,ink,true)
    c:fill(x-16,v,33,h-12,ink)
    for i,t in ipairs({5,8,10,8,4,2,1}) do
      local r=16-i
      c:circle(x,v,r,stone[t],true)
      c:fill(x-r,v,r*2+1,h-12,stone[t])
    end
    for i=0,6 do
      local a=math.rad(30*i)
      line(x+round(11*cos(a)),v-round(11*sin(a)),
        x+round(15*cos(a)),v-round(15*sin(a)),stone[4])
    end
    c:circle(x,v,9.3,gold[3],true)
    c:circle(x-1,v-1,8,gold[5],true)
    c:circle(x-2,v-1,6,gold[7],true)
    for i=0,6 do
      local a=math.rad(30*i)
      line(x,v,x+round(10*cos(a)),v-round(10*sin(a)),gold[2])
    end
    for k=-1,1,2 do
      local l=x+k*5
      columns(l-4,v,h-12,gold,{1,4,5,6,7,6,5,4,2})
      local t=y+h-v
      c:fill(l-1,v+2,2,t-6,gold[7])
      c:fill(l-1,v+4,1,4,gold[8])
      c:fill(l,v+t-6,1,3,gold[8])
      if h>40 then
        c:path({{l-3,v+13},{l,v+9},{l+3,v+13},{l,v+17}},gold[3],true)
        line(l,v+12,l,v+14,gold[8])
        line(l-3,v+19,l+3,v+19,gold[3])
        line(l-3,v+20,l+3,v+20,gold[6])
      end
      c:path({{l-3,v+t-6},{l,v+t-3},{l+3,v+t-6}},gold[3])
      columns(x+k*13-2,v+1,t-1,stone,{6,11,9,7,4})
      clamp(x+k*13-3,v-2,7)
    end
    columns(x-1,v,h-12,gold,{2,5,2})
    rows(x-9,v,19,gold,{1,4,2})
    c:poly({{x-5,v},{x,v-7},{x+5,v},{x,v+6}},gold[1])
    c:poly({{x-4,v},{x,v-6},{x+4,v},{x,v+5}},gold[6])
    c:poly({{x-3,v},{x,v-4},{x+3,v},{x,v+4}},gold[2])
    c:poly({{x-2,v},{x,v-3},{x+2,v},{x,v+3}},blue[5])
    c:fill(x-1,v-1,2,2,blue[7])
    c:px(x-1,v-1,gold[8])
    cornice(x-18,y+h,37)
  end

  local function gable()
    -- Stepped terracotta drip moulding with a brass finial at the crown.
    c:poly({{3,60},{42,15},{83,60}},ink)
    c:poly({{8,60},{42,24},{77,60}},stone[7])
    c:poly({{13,60},{42,31},{71,60}},stone[10])
    for _,x in ipairs({26,49}) do
      line(x,51,x+8,51,stone[8])
      line(x+4,48,x+4,51,stone[8])
      line(x+2,52,x+7,52,stone[11])
    end
    for x=4,80 do
      local a=abs(x-42)
      local y=15+round(a*1.03)
      local k=x<42 and 1 or 0
      local seam=a%7==4
      local tones={1,7+k,6+k,5+k,5,3+k,2,1,7,4,1}
      for j,t in ipairs(tones) do
        local col=roof[t]
        if seam and j>1 and j<=7 then col=roof[max(t-2,2)] end
        if j==9 or j==10 then col=gold[t] end
        c:px(x,y+j-1,col)
      end
      if a%7==3 then line(x,y+1,x,y+3,roof[8]) end
      if a%7==6 then
        line(x,y+8,x,y+11,gold[2])
        c:px(x,y+9,gold[6])
        c:px(x,y+12,ink)
      end
    end
    for _,x in ipairs({5,79}) do clamp(x-4,56,9) end
    columns(41,4,15,gold,{1,6,1})
    c:circle(42,5,3,ink,true)
    c:circle(42,5,2.1,gold[5],true)
    c:fill(41,4,2,2,gold[7])
    c:px(41,4,gold[8])
    c:poly({{36,22},{42,10},{48,22},{42,26}},ink)
    c:poly({{37,22},{42,12},{47,22},{42,24}},gold[5])
    c:poly({{39,21},{42,15},{45,21}},gold[3])
    line(38,21,42,13,gold[8])
    peg(42,20,true)
    -- A small vent under the ridge.
    c:circle(42,37,8.35,ink,true)
    c:circle(42,37,7.3,stone[6],true)
    c:circle(41.5,36.5,6.8,stone[11],true)
    c:circle(42,37,5.75,gold[3],true)
    c:circle(42,37,4.7,blue[2],true)
    line(38,37,46,37,blue[6])
    line(39,34,45,34,blue[5])
    line(39,40,45,40,blue[4])
    line(42,33,42,41,gold[5])
    peg(42,37,true)
  end

  local function shutters(x,y,h)
    columns(x,y,h,blue,{1,6,3,2,2,2,3,2,1})
    for v=y+3,y+h-4,3 do
      rows(x+2,v,5,blue,{5,4,2})
      c:px(x+2,v,blue[7])
    end
    rows(x,y,9,blue,{1,6,3})
    rows(x,y+h-3,9,blue,{5,3,1})
    peg(x+4,y+h-3,false)
  end

  courses(9,54,67,124,8)
  -- Projecting blocks break up both corners.
  pilaster(14,101,77)
  pilaster(69,101,77)
  lancet(39,117,49)
  columns(56,127,42,stone,{3,7,9,8,6})
  columns(5,108,66,gold,{1,4,7,5,3,2,3,1})
  for _,y in ipairs({112,142,163}) do clamp(4,y,10) end
  gable()
  lancet(42,53,35)
  shutters(16,62,25)
  shutters(60,62,25)
  for _,x in ipairs({12,71}) do
    columns(x-2,63,29,stone,{1,11,9,7,4,1})
    clamp(x-4,61,9)
  end
  cornice(5,89,73)
  rows(7,96,69,gold,{1,6,4,2,1})
  for x=10,70,12 do
    c:poly({{x-3,100},{x+3,100},{x+1,105},{x-1,105}},stone[2])
    line(x-2,100,x,104,stone[7])
    peg(x,98,true)
  end
  courses(10,177,64,47,6)
  cornice(4,173,73)
  for _,x in ipairs({13,68}) do
    columns(x-6,180,40,stone,{1,6,8,7,7,7,7,6,6,6,5,4,1})
    for y=188,216,12 do
      rows(x-5,y,11,stone,{5,7})
    end
  end
  rows(6,217,69,stone,{3,8,7,6,5,4,3})
  -- A cast shadow and three quiet reliefs in the base.
  for x=26,54,14 do
    c:rect(x-4,184,11,30,stone[4])
    c:rect(x-3,185,10,29,stone[8])
    c:fill(x-2,186,8,27,stone[6])
    c:fill(x-2,186,8,5,stone[5])
  end
end

local function sluice()
  -- A short fan vault supports the end of the aqueduct. The cold face
  -- of the stone steps back behind the warm timbers of the wheel.
  c:poly({{38,18},{131,18},{131,37},{112,39},{99,44},{87,53},
    {80,64},{76,82},{70,122},{36,100}},ink)
  c:poly({{48,34},{126,34},{111,37},{98,42},{85,52},{78,64},
    {75,76},{52,76}},stone[5])
  c:poly({{49,34},{107,34},{94,39},{81,48},{74,57},{50,60}},stone[7])
  c:path({{69,64},{78,49},{90,39},{101,35}},stone[9])
  line(84,39,89,47,stone[3])
  line(75,47,81,56,stone[3])
  c:path({{61,35},{91,35},{76,41},{63,52}},stone[4],true)
  for x=75,125,10 do
    c:fill(x,32,5,6,ink)
    c:fill(x+1,33,3,4,gold[3])
    c:fill(x+1,33,1,3,gold[6])
  end
  rows(50,24,94,gold,{1,7,5,3,1,2,4,2,1})
  c:fill(51,19,89,5,blue[4])
  for x=73,135,12 do
    c:fill(x,25,7,1,gold[8])
    c:fill(x,26,4,1,gold[6])
    c:fill(x+2,29,6,1,oak[3])
    peg(x+4,28,true)
  end
  for _,x in ipairs({92,117,137}) do
    columns(x-3,23,11,gold,{1,6,5,3,4,2,1})
    rows(x-3,22,7,gold,{1,7,5})
    line(x-3,34,x+3,34,ink)
    peg(x,28,true)
  end
  -- High reservoir beyond the gable.
  columns(41,17,43,stone,{1,11,8,7,6,4})
  c:fill(46,17,27,42,stone[5])
  columns(72,16,30,stone,{8,7,6,4,3,1})
  columns(65,19,27,blue,{1,2,3,4,2,1})
  cornice(40,11,42)
  clamp(69,18,11)
  rows(44,8,34,gold,{1,6,3,1})
  for x=49,73,11 do peg(x,10,true) end
  -- Cast iron arms feed the axle into the mill wall.
  for j,t in ipairs({1,6,5,2,3,4,4,4,2,1,3,1}) do
    line(60,169+j,121,119+j,stone[t])
  end
  rows(63,118,69,stone,{1,7,5,3,2,3,4,4,3,2,1,5,3,2,1})
  c:fill(66,122,53,1,gold[3])
  for x=70,120,21 do
    columns(x,117,17,gold,{1,5,3,2,1})
    peg(x+2,124,false)
    line(x,116,x+4,116,ink)
    line(x,134,x+4,134,ink)
  end
end

local function fall(f)
  -- A sheet turns over the lip and accelerates downwards. Each highlight
  -- follows one arc. The outside stream outruns the blue water in shadow.
  local function stream(t,u)
    local x=127+u*21+(80+u*35)*t-45*t*t+u*7*t*t
    local y=22-6*u+179*t*t
    return round(x),round(y)
  end
  for x=78,148 do
    local d=x-78
    local y=16+round(sin((d-f*4)*pi/16)*.75)
    c:fill(x,y,1,8-(y-16),water[4])
    c:fill(x,y,1,5,water[6])
    c:fill(x,y,1,2,water[8])
    if (d-4*f)%16<8 then c:px(x,y,water[10]) end
    if (d-6*f)%24<9 then c:px(x,20,water[8]) end
    if (d-2*f)%12<5 then c:px(x,22,water[5]) end
  end
  local tint={4,3,4,5,4,5,6,7,6,5,6,7,8,8}
  for i=1,#tint do
    local u1,u2=(i-1)/#tint,i/#tint
    local path={}
    for j=0,38 do path[#path+1]={stream(j/38,u1)} end
    for j=38,0,-1 do path[#path+1]={stream(j/38,u2)} end
    c:poly(path,water[tint[i]])
  end
  for i=0,47 do
    local u=(((i*25)%47)+.5)/47
    local period=({8,12,12,8})[i%4+1]
    local age=(f/period+(i*29%47)/47)%1
    local t=max(0,age-.025)
    local length=(i%4+1)*.028
    local shade=min(10,floor(5+3*u)+(i%4))
    local x,y=stream(t,u)
    for step=1,5 do
      local v,w=stream(min(.99,t+step*.2*length),u)
      line(x,y,v,w,water[shade])
      if step<=3 and i%2==0 then line(x+1,y,v+1,w,water[min(10,shade+1)]) end
      x,y=v,w
    end
    if i%3==0 then
      c:fill(x,y,2,3,water[min(10,shade+1)])
      c:fill(x-2,y+5,1,3,water[min(10,shade+1)])
    end
  end
  -- Thin airborne jets separate from the far edge of the fall.
  for i=1,11 do
    local t=(f/12+i*7/11)%1
    local x,y=stream(t,1.08+i%3*.065)
    local u,v=stream(max(0,t-.018),1.08+i%3*.065)
    line(x,y,u,v,water[i%3+8])
    if i%3==1 then c:fill(x+2,y+2,1,2,water[9]) end
  end
end

local function wheel(f)
  -- A ten-spoke wheel advances two spokes in one loop. Sample the wood
  -- in rotating coordinates so the hoops stay perfectly round at 1×.
  local cx,cy=128,126
  local angle=math.rad(f*3+9)
  local pitch=math.rad(36)
  for y=-73,73 do
    for x=-73,73 do
      local r=sqrt(x*x+y*y)
      if r<=73 then
        local a=(math.atan(y,x)-angle+pitch/2)%pitch-pitch/2
        local p=(a+pitch/4)%(pitch/2)-pitch/4
        local lit=(-x-1.3*y)/max(1,r)
        local k=lit>1 and 1 or (lit<-.5 and -1 or 0)
        local t
        if r>=59 then
          -- Forward mouths and swept backs. Blue steel shoes cup the
          -- water and the bevel of each stout oak paddle faces the light.
          local u=r*cos(p)
          local v=r*sin(p)+(u-59)*.16
          local d=abs(v+.4)
          if d<6.45 and u<71.5 and d+u<77 then
            local sun=x>y
            if u>70.5 or d>5.35 then t=oak[1]
            elseif u>69.3 then t=lit>.35 and gold[7] or (lit>-.25 and gold[5] or blue[5])
            elseif u>67.2 then t=blue[4+k]
            elseif u>66.1 then t=blue[1]
            elseif u<61.2 then t=oak[2]
            elseif d>4.1 then t=oak[(sun==(v<0)) and 8+k or 3]
            elseif v>2 then t=oak[4+k]
            elseif v<-.4 then t=oak[6+k]
            else t=oak[5+k] end
          end
        elseif r>=48.5 then
          -- Timber rim bound by a narrow bright lip and a dark iron tyre.
          local u=abs(a*r)
          if r>58 then t=oak[1]
          elseif r>56.8 then t=oak[8+k]
          elseif r>55.6 then t=oak[5+k]
          elseif r>54.5 then t=oak[2]
          elseif r<49.5 then t=oak[1]
          elseif r<50.9 then t=oak[4-k]
          elseif u<4.2 then
            t=u>3.1 and oak[2] or gold[5+k]
          elseif u>r*pitch*.5-1.8 then t=oak[2]
          else t=oak[(r<53 and 5 or 6)+k] end
        elseif r>11 then
          local u,v=r*cos(a),r*sin(a)
          local d=abs(v)
          -- The spoke flares into a broad gusset with a hollow on
          -- either side. Narrow ferrules bind the two ends of the arm.
          local w=4.2+max(0,23-u)*.13+max(0,u-39)^2*.078
          local rim=w-d
          if rim>=0 then
            local hot=(x>y)==(v<0)
            if rim<1.2 then t=oak[1]
            elseif u>45.7 then t=oak[3]
            elseif (u>38 and u<41.5) or (u>16 and u<20) then
              local center=u<30 and 18 or 39.75
              if abs(u-center)>1 then t=oak[2]
              else t=gold[(hot and 6 or 4)+k] end
            elseif rim<2.5 then t=oak[hot and 8+k or 3]
            elseif d<.9 and u>22 and u<36 then t=oak[4+k]
            else t=oak[6+k] end
          end
        end
        if t then c:px(cx+x,cy+y,t) end
      end
    end
  end
  -- The brass bolts register the ends of the ten spokes and intermediate joints.
  for i=0,19 do
    local a=angle+i*pitch/2
    local x,y=cx+round(52.5*cos(a)),cy+round(52.5*sin(a))
    c:circle(x,y,1.65,oak[2],true)
    c:fill(x-1,y-1,2,2,gold[5])
    c:px(x-1,y-1,gold[8])
    c:px(x,y,gold[3])
  end
  -- Fixed bearing. Sunlight catches the raised upper-left edge.
  local function ring(r,t,d)
    c:circle(cx-(d or 0),cy-(d or 0),r,t,true)
  end
  ring(16.4,ink)
  ring(15,oak[3])
  ring(14,gold[4],.7)
  ring(13.3,gold[7],.8)
  ring(12,oak[3])
  ring(11,oak[2])
  for i=0,9 do
    local a=math.rad(i*36)
    local x,y=cx+round(10.6*cos(a)),cy+round(10.6*sin(a))
    c:fill(x-1,y-1,3,3,gold[3])
    c:fill(x-1,y-1,2,2,gold[6])
    c:px(x-1,y-1,gold[8])
  end
  ring(8.7,ink)
  ring(7.5,gold[3])
  ring(7,gold[6],.6)
  ring(6,gold[7],.7)
  ring(5.5,blue[1])
  ring(4.5,blue[4])
  ring(3,blue[6],1)
  ring(1.7,blue[8],2)
  c:fill(cx-2,cy-3,3,1,gold[8])
  c:fill(cx+1,cy+3,2,1,blue[7])
end

local function millpond(f)
  -- A six-frame beat as each of the twenty buckets bites the headrace.
  -- Stagger the short ricochets and the longer, heavier arcs.
  local function splash(x,y,n,dir,reach,rise,life)
    for i=0,n-1 do
      local t=(f/life+i*7/n)%1
      local h=rise*(.42+.58*((i*13)%n)/n)
      local d=dir*reach*(.45+.55*((i*3)%n)/n)
      local function bead(age)
        return x+round(d*age)+i%5,y+round(age*(4*h*(age-1)+8))+i%3
      end
      local a,b=bead(t)
      local u,v=bead(max(0,t-.11))
      local col=water[(i%4==0) and 7 or 10]
      if t<.7 and i%2==0 then
        line(a,b+1,u,v+1,water[6])
        line(a,b,u,v,col)
        c:px(a+1,b,col)
      else
        c:px(a,b,col)
        if i%3==0 then c:px(a,b+1,water[8]) end
      end
    end
  end
  splash(174,76,15,1,39,26,6)
  splash(196,128,9,1,25,11,6)
  -- A bright broken jet is thrown clear of the main sheet every time
  -- a bucket enters the water. It separates into drops beyond the rim.
  local function jet(q,x,y,length,height)
    local function arc(t)
      return x+round(t*length),y+round(t*(4*height*(t-1)+21))
    end
    for j=0,1 do
      local t=(f/12+q+j*.5)%1
      local endT=min(1,t+(.15-.1*t))
      local b=1-j%2
      local a,v=arc(t)
      for i=1,5 do
        local u,w=arc(t+(endT-t)*i/5)
        line(a,v+1+b,u,w+1+b,water[6])
        line(a,v+b,u,w+b,water[10])
        a,v=u,w
      end
      c:fill(a+2,v+2,1,2,water[10])
    end
  end
  jet(.08,177,76,51,28)
  jet(.34,184,85,32,14)

  -- Use the blues visible beneath the street where the tailrace
  -- spills over a second lip. Keep the streaks soft behind the boots.
  for x=72,223 do
    local h=round(2*sin(x*.13)+sin((x+f*2)*pi/12))
    local y=201+h
    local glint=sin(.22*x)+cos(x*.37)+sin(x*.83)
    local k=glint>.8 and 1 or (glint<-.8 and -1 or 0)
    c:fill(x,180,1,y-180,tail[6])
    c:fill(x,y,1,224-y,tail[3+k])
    c:fill(x,y,1,4,tail[5+k])
    c:fill(x,y+4,1,6+round(2*sin(x*.23)),tail[4+k])
    local z=(3*f+floor(x/9)*5)%24
    local v=202+z+round(2*sin(.4*x))
    if x%9<3 then
      local len=x%9==1 and 9 or 4
      c:fill(x,v,1,min(len,max(0,224-v)),tail[5+k])
    end
  end
  for i=0,24 do
    local x=79+i*5+round(sin(i)*3)
    local t=i+f*pi/6
    local y=199+round(2*sin(i)+1.4*sin(t))
    local w=9+round(4*cos(t))
    c:ellipse(x,y,w,2,tail[7],true)
    c:ellipse(x+3,y-1,w*.6,1,water[9],true)
    line(x-4,y+6,x-2,y+6,tail[6])
  end

  -- A rolling bank of froth. Near the impact point it reaches higher
  -- up the wheel. Crest and hollow travel west at different speeds.
  for depth=0,2 do
    for i=0,17 do
      local x=77+i*8+depth*2+round(sin(1.7*i+depth)*3)
      local t=f*pi/6+i*1.35+depth
      local crest=max(0,17-abs(x-177)*.43)
      local y=183+depth*6+round(2.4*sin(t)+1.3*cos(2*t)-crest/(1+depth))
      local r=5+((i*3+depth)%5)
      local k=depth==0 and 10 or 9
      c:ellipse(x,y,r+3,r,tail[6-depth],true)
      c:ellipse(x-2,y-2,r+2,r-2,tail[7-depth],true)
      c:circle(x-3,y-4,r-3,water[k],true)
      if i%3==0 then c:circle(x+2,y-r+1,r-4,water[k],true) end
      if depth==2 then
        local u=x+round(2*cos(t))
        line(u-8,y+7,u,y+7,water[9])
        line(u-5,y+5,u+2,y+5,tail[7])
        line(u,y+2,u+4,y+2,water[10])
      end
    end
  end
  splash(174,167,11,1,34,19,6)
  splash(146,177,10,-1,21,11,6)
  splash(91,177,11,-1,22,12,6)

  -- Momentary streams spilling from the lower two laden paddles.
  for i=0,19 do
    local a=(f*3+9+18*i)%360
    if a>=12 and a<=39 then
      local u,v=cos(math.rad(a)),sin(math.rad(a))
      local x,y=128+round(70*u),126+round(70*v)
      local d=round(4+7*sin(pi*(a-12)/27))
      line(x,y,x-2,y+d,water[6])
      line(x+1,y,x-1,y+d-1,water[10])
      c:fill(x-2,y+d+2,1,2,water[9])
    end
  end
end

local function regulator()
  -- The existing Valve cel supplies the handle at (227,187), glass
  -- reflections and a steam elbow above the pressure stand.
  columns(219,156,62,stone,{1,5,7,6,5,5,4,3,4,4,3,4,5,3,3,2,2,2,1})
  columns(222,158,56,gold,{1,5,3,2,1})
  columns(232,154,58,gold,{1,4,3,2,1})
  columns(228,147,33,gold,{1,5,7,5,4,3,2,3,4,2,1,2,1})
  c:fill(220,148,11,3,gold[2])
  c:fill(221,148,9,2,gold[5])
  clamp(217,150,26)
  clamp(216,207,24)
  cornice(214,213,28)
  rows(215,220,26,stone,{2,5,4,3})
  columns(229,156,23,blue,{1,4,7,4,2,1,2,4,6,3,1})
  c:fill(232,159,5,16,"coat")
  c:fill(233,160,1,10,"coat_l")
  c:fill(235,162,1,10,"coat_d")
  c:fill(231,156,1,7,blue[9])
  c:fill(231,166,1,4,blue[8])
  c:fill(238,163,1,5,blue[7])
  clamp(226,171,17)
  columns(230,144,6,gold,{1,6,4,5,3,4,2,2,1})
  rows(230,143,9,gold,{1,7,5})
  c:fill(229,143,1,7,ink)
  c:fill(238,143,1,7,ink)
  c:circle(227,187,15.2,ink,true)
  c:circle(227,187,14,stone[4],true)
  c:circle(226,186,13.3,gold[6],true)
end

for f=0,23 do
  c=s:cel("structures",f+1)
  sluice()
  fall(f)
  house()
  balcony()
  wheel(f)
  millpond(f)
  regulator()
  s:duration(f+1,100)
end
s:tag("Mill",1,24)
return s
