-- Fern Pools • H3. A sunlit curtain behind the bridge, 206 × 252 side view.
-- The head is above the camera. The foot meets the stream on local row 239.
local motion = require("arcane.motion")
local palette = {table.unpack((require("palette")))}
local ramp = {
  "#71ccff19", "#66daff35", "#76ecff59", "#46c7ee9b",
  "#187fbcc4", "#1c9bd4ef", "#2ccde9", "#45e4ef",
  "#79efff", "#a0faff", "#c9ffff", "#fbffff",
}
for i, hex in ipairs(ramp) do palette[#palette+1] = {"jet"..i, hex} end
local s = px.sprite{w=206, h=252, palette=palette}
local tau = 2*math.pi
local sin, abs = math.sin, math.abs
local function round(x) return math.floor(x+.5) end
local function ink(v) return "jet"..math.min(12,math.max(1,round(v))) end

-- Each run has its own centreline (head, waist, foot), width at the
-- head and foot, then the light caught by its folds from left to right.
local runs = {
  {103,102,105,166,178,{1,2,3,4,5,4,4,4,3,2,1}},
  {36,29,13,5,7,{3,7,4,2}},
  {169,176,191,5,6,{3,8,4,2}},
  {51,52,37,21,20,{3,4,7,8,6,5,4}},
  {148,155,169,36,22,{4,5,6,7,8,5,6,4}},
  {93,98,93,94,109,{5,6,7,7,6,5,6,7,8,6,7,8,7,6,5}},
  {46,41,26,6,9,{7,10,8,5}},
  {61,65,41,28,13,{7,9,10,8,7,8,8,6,5}},
  {139,143,156,25,23,{8,9,7,8,10,9,7,6}},
  {163,167,186,7,6,{7,10,8,6}},
  {114,117,129,30,24,{7,9,8,7,8,9,7,6}},
  {81,84,66,33,31,{7,9,9,10,11,10,8,9,8,7}},
  {102,100,99,10,17,{9,11,10,8}},
}
local function sheet(c,t)
  for i,run in ipairs(runs) do
    local a,b,d,w,h,folds = table.unpack(run)
    for y=0,237 do
      local v=y/239
      -- Accelerating ripples travel down the same paths as the water.
      local u=tau*(1.35*v-.45*v*v-t)+i*4.6
      local x=b+(a-b)*math.max(0,1-2*v)^2+(d-b)*math.max(0,2*v-1)^2
      x=x+1.5*sin(u)+.5*sin(3*u+i)
      local width=w*(1-v)+h*v-math.min(11,.31*w)*sin(v*math.pi)
      width=width+1.5*sin(2*u+i)+.9*sin(4*u)
      local left=round(x-width/2)
      local light=.62*sin(u)+.47*sin(2*u+i)+1.6*v^7
      for j=1,#folds do
        local right=round(x+width*(j/#folds-.5)+.78*sin(3*u+j*2))
        if right>left then
          local ripple=.64*sin(u+j*2)+.32*sin(4*u+j*.7)
          local level=folds[j]+light+ripple
          if i==1 then level=folds[j]+.45*ripple end
          c:fill(left,y,right-left,1,ink(level))
          if i>1 and sin(u+4*j)>.28 then c:px(left,y,ink(level+1.25)) end
          left=right
        end
      end
    end
  end
  -- Flecks and split ends in the sun, with smaller trailing beads.
  for i=1,147 do
    local p=(i*.618034+t)%1
    local y=round(-18+214*p+69*p*p)
    local side=(i*67%149-74)/74
    local x=round(103+side*(85-10*sin(y*.015)+6*(y/239)^3)+2*sin(p*6+i))
    local len=round((3+i*37%16)*(1+p*.8))
    local k=i%4==0 and 12 or i%3==0 and 9 or 11
    local step=round(side*len/12*(y/130-1))
    c:line(x,y-len,x+step,y,ink(k))
    c:fill(x,y-len-5,1,2,ink(k-1))
    if i%4==0 then c:fill(x+step-1,y-3,1,4,ink(k-1)) end
  end
end

local function foot(c,t)
  local function puff(x,y,r,h,shade)
    c:ellipse(x,y,r,h,ink(shade),true)
    c:ellipse(x-1,y-1,r-1,h-1,ink(shade+1),true)
    c:ellipse(x-2,y-2,r-2,h-2,ink(shade+2),true)
  end
  -- Rolling plumes give way to a low shelf of bubbles on the surface.
  c:ellipse(102,240,97,5,ink(3),true)
  c:ellipse(102,239,88,4,ink(8),true)
  for i=1,29 do
    local p=tau*t+i*2.7
    local r=6+i*13%9
    local x=13+6*i+round(2*sin(p))
    local y=232-round(3*sin(p)+5*sin(i*1.1)+3*sin(i*.46))
    puff(x,y,r,r-2,7)
    puff(x-r//2,y-r//3,r//2,r//2,8)
    if i%2==1 then puff(x-3,y-r+2,5,4,9) end
  end
  for i=1,48 do
    local p=tau*t+i*2.3
    local x=5+4*i+round(2*sin(p))
    local r=5+i*7%5
    local y=236-round(2*sin(p)+2*sin(i*.7))
    puff(x,y,r,r-2,9+i%2)
    c:fill(x-3,y-r+1,r,1,ink(12))
  end
  for i=1,115 do
    local p=(t+i*.382)%1
    local x=round(14+i*37%175+(-1)^i*p*14)
    local y=round(238-(14+i*13%25)*4*p*(1-p))
    local r=i%5==1 and 1 or 0
    c:fill(x,y,1+r,1+r,ink(12))
    if r>0 then c:px(x,y+2,ink(9)) end
  end
  for i=1,56 do
    local p=(t+i*.381)%1
    local x=round(13+i*31%174+(-1)^i*p*10)
    local y=round(239+p*11)
    local r=round((3+i*11%9)*motion.pulse(p))
    c:fill(x-r,y,r*2,1,ink(12-6*p))
  end
end

local function draw(f,t)
  local c=s:cel("Cascade",f):clear()
  sheet(c,t)
  foot(c,t)
end
draw(1,0)
motion.loop(s,"Cascade",12,100,draw)
return s
