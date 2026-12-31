-- Trade Places. Two currents on different paths. The press stores the only hit.
-- Each drawing uses the shared 192 × 96 stage, y86 floor and 80 ms exposure.
local palette=require('palette')
for _,swatch in ipairs({
  {'deep','#381254'}, {'plum','#5d1d99'}, {'violet','#942bff'},
  {'iris','#be87ff'}, {'glint','#ffd2ff'}, {'white','#fff8ec'},
  {'wine','#551e30'}, {'red','#b43825'}, {'amber','#ff901a'},
  {'gold','#ffce46'}, {'cream','#fff4a8'}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=192,h=96,palette=palette}
s:layer('behind')
s:layer('front')
local c
local function r(v) return math.floor(v+.5) end
local function line(t,x,y,u,v) c:line(r(x),r(y),r(u),r(v),t) end
local function poly(t,...)
  local p,q={...},{}
  for i=1,#p,2 do q[#q+1]={r(p[i]),r(p[i+1])} end
  c:poly(q,t)
end
local mana={'deep','violet','iris','glint'}
local brass={'wine','amber','gold','cream'}

-- Discrete, curved ribbons. A bright leading edge broadens just before the nose.
local function current(col,x0,x1,curve,rad)
  local step=x1>x0 and 1 or -1
  local function skin(shade,start,w,trim,shift)
    local stop=x1-step*trim
    for x=x0+step*r((x1-x0)*step*start),stop,step do
      local u=(x-x0)/(x1-x0)
      local y=curve(x)+shift
      local h=math.min(w*math.max(0,u)^1.55,math.abs(stop-x)*.8)
      line(shade,x,y-h,x,y+h)
    end
  end
  skin(col[1],0,rad+2,0,0)
  skin(col[2],.06,rad+1,2,0)
  skin(col[3],.22,rad*.66,3,-.25)
  skin(col[4],.42,rad*.35,4,-.5)
  skin('white',.7,rad*.12,5,-.5)
end
local function thread(col,x0,x1,curve,offset)
  local d=x0<x1 and 1 or -1
  for x=x0,x1,d do
    local h=curve(x)+offset
    line(col[1],x,h,x,h+1)
    if x~=x0 and x~=x1 then line(col[3],x,h,x,h) end
  end
end
local function throw(k)
  local wheel={{40,72},{61,103},{80,126},{99,138},{123,143}}
  local a,b=table.unpack(wheel[k-4])
  -- Follow the outer shoes. Brake abruptly as the rim bites the landing.
  local function path(x) return 26+.0093*(x-72)^2 end
  current(brass,a,b,path,k<=7 and 2 or 1)
  if k>=6 and k<=8 then thread(brass,a+6,b-10,path,-6) end
end
local function seal(cx,y,w,col)
  -- Shallow seal under the receiving foot or rim. Open centre for the contact.
  c:ellipse(cx,y,w,3,col[1],false)
  c:ellipse(cx,y-1,w,3,col[2],false)
  line(col[4],cx-w+3,y+1,cx-w+8,y+1)
  line(col[4],cx+w-3,y+1,cx+w-8,y+1)
end
local function exchange(k)
  local function high(x) return 27+.0112*(x-95)^2 end
  local function low(x) return 76-.0039*(x-94)^2 end
  if k==9 then
    seal(143,84,12,brass)
  elseif k==10 then
    seal(143,84,17,brass)
    seal(38,84,11,mana)
    current(mana,50,61,high,1)
    current(brass,138,121,low,1)
  elseif k==11 then
    seal(143,84,18,brass)
    seal(38,84,18,mana)
    current(mana,48,84,high,3)
    current(brass,139,104,low,3)
    thread(mana,63,79,high,-6)
    thread(brass,131,112,low,-6)
  elseif k==12 then
    seal(38,84,19,brass)
    seal(143,84,19,mana)
    current(mana,46,141,high,6)
    thread(mana,68,125,high,-7)
    thread(mana,82,121,high,6)
    current(brass,142,51,low,5)
    thread(brass,122,65,low,-7)
    thread(brass,91,67,low,5)
  elseif k==13 then
    thread(mana,105,126,high,-4)
    thread(mana,118,133,high,1)
    thread(brass,76,58,low,-2)
    thread(brass,63,53,low,2)
  end
end
local function strike(k)
  if k==14 then
    -- A single flattened pressure star, centred on the lowest tooth at y57.
    for d=-1,1,2 do
      local function spark(t,...)
        local p={...}
        for j=1,#p,2 do p[j]=38+p[j]*d end
        poly(t,table.unpack(p))
      end
      spark('wine',0,55,18,49,11,55,32,55,16,59,25,67,5,60,0,64)
      spark('amber',0,56,14,52,9,56,26,56,13,58,20,64,5,59,0,62)
      spark('cream',0,56,21,56,2,59,0,61)
      line('white',38,57,38+17*d,57)
    end
    seal(38,84,19,mana)
  elseif k==15 or k==16 then
    for d=-1,1,2 do
      local age=k-15
      local x=38+d*(19+age*9)
      line('wine',x,54-3*age,x+d*(7-age*4),50-age*2)
      line('gold',x,53-3*age,x+d*(6-age*4),49-age*2)
      line('amber',x+3*d,61+age*3,x+d*(11-age*5),60+age*4)
    end
  end
end
local function wave(k)
  -- A right-moving pressure front skims the floor. A second eddy follows it.
  local x=({54,74,95,113,125,133})[k-13]
  local h=({6,17,22,17,9,3})[k-13]
  local span=math.min(58,x-38)
  local function swept(t,...)
    local p={...}
    for i=1,#p,2 do
      p[i]=x-p[i]*span/58
      p[i+1]=85-p[i+1]*h/22
    end
    poly(t,table.unpack(p))
  end
  -- Roll over the lip and back under it, leaving a hollow of open water.
  swept('deep',0,1,1,7,5,14,10,19,17,22,23,22,30,18,23,18,18,15,16,11,19,8,27,6,42,7,34,4,58,1,47,0,9,0)
  swept('violet',2,2,3,7,6,13,11,18,16,20,23,21,17,17,14,12,16,8,22,6,33,5,43,3,23,2)
  swept('iris',4,3,6,11,11,16,18,19,12,14,11,10,15,6,24,4)
  swept('glint',6,4,8,10,13,15,10,9,14,5,21,4)
  swept('white',7,4,8,7,11,5,16,4)
  if k>=15 and k<=18 then
    swept('deep',20,8,24,14,29,15,36,13,30,12,28,10,37,8,48,8,39,5,26,6)
    swept('violet',22,9,26,13,30,14,26,10,32,8,41,7,30,7)
    swept('iris',23,9,26,12,25,9,29,8)
    swept('glint',11,2,43,2,30,3)
    swept('deep',19,24,12,24,7,21,4,17,13,21)
    swept('iris',15,23,12,23,8,21)
    swept('deep',37,11,41,16,46,16,44,12)
    swept('iris',40,12,42,15,44,15)
  end
end
for k=1,20 do
  c=s:cel('behind',k)
  if k>=5 and k<=9 then throw(k) end
  if k>=9 and k<=13 then exchange(k) end
  if k>=14 and k<=19 then wave(k) end
  c=s:cel('front',k)
  if k>=14 and k<=16 then strike(k) end
  s:duration(k,80)
end
s:tag('TradePlaces',1,20)
return s
