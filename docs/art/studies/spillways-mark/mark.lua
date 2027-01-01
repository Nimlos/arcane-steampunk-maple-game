-- Three fluted catchments on cast canyon brackets. Positions relative to the upper rim.
local palette={table.unpack((require("palette")))}
local function ramp(prefix, list)
  local r={}
  for i,v in ipairs(list) do
    r[i]=prefix..i
    palette[#palette+1]={r[i],"#"..v}
  end
  return r
end
local brass=ramp("casting",{"38202a","60302a","874332","aa5e2e","d38a35","f5b445","ffda76","fff6b8"})
local ivory=ramp("shell",{"5e3334","91514b","b97865","d39a7d","e5b093","f5cca1","ffe1b5","fff0d4","fffbe6"})
local jade=ramp("foam",{"276457","378673","56a77c","80c795","a2dfab","ccf4cc","f3ffe5"})
local glass=ramp("tube",{"34183c","56166c","81349e","c464db","f8c5ef"})
local s=px.sprite{w=460,h=238,palette=palette}
local c=s:layer("cascade")
local abs,sin,cos,floor=math.abs,math.sin,math.cos,math.floor
local function round(x) return floor(x+.5) end
local function dot(x,y,r,i)
  if y<238 then c:px(round(x),round(y),r[math.max(1,math.min(#r,round(i)))]) end
end
local function stud(x,y)
  for j=-2,2 do for i=-2,2 do
    if i*i+j*j<=4 then dot(x+i,y+j,brass,i*i+j*j>=3 and 2 or 5-2*i-2*j) end
  end end
end

-- Arch and wall flange in one casting. Leave the web open to the canyon.
local function mount(x,y,w,h)
  local left=round(w*.25)
  local right=w-6
  for i=left,right do
    local u=(i-left)/(right-left)
    local upper=h*(.98-.51*u)+5*cos(u*math.pi*2)
    local lower=h*(1.49-.55*u)-10*sin(math.pi*u)
    for j=round(upper),round(lower) do
      local a,b=j-round(upper),round(lower)-j
      local t=(a-5)/(b+a-10)
      local hole=((u*3.7+.22)%1-.5)^2/.16+(t-.5)^2/.21
      if hole>1 or u>.89 or u<.12 then
        local tone=3.7+.6*sin(i*.27+j*.16)+.3*cos(i-j*.32)
        if hole<1.38 and u<=.89 and u>=.12 then tone=t>.5 and 6 or 2 end
        if a<7 then tone=5.1+sin(u*8)+.6*sin(i*.5) end
        if a==1 or b==1 then tone=7 end
        if a==0 or b==0 or a==6 then tone=1 end
        dot(x+i,y+j,brass,tone)
      end
    end
  end
  for i=-4,4 do for j=-19,19 do
    dot(x+right+i,y+h*.68+j,brass,(abs(i)==4 or abs(j)==19) and 1 or 4-i*.49)
  end end
  stud(x+right,y+h*.68+14)
  stud(x+right,y+h*.68-14)
end

-- Fan the ribs from the narrow heel, turning farther away on the right.
local function bowl(x,y,w,h)
  local function lip(u) return 22*(1-u)^3+6*u^7 end
  for j=0,3*h do
    local t=j/(3*h)
    local l=.33*t^1.2+.035*sin(6.283*t-3.14159)
    local r=1-.60*t^2.7
    for i=0,2*w do
      local u=i/(2*w)
      local rib=(u*6.5+u*u*1.5)%1
      local flute=math.sqrt(math.max(0,1-(2*rib-1)^2))
      local edge=lip(u)+3*(1-flute)
      local yy=(h-edge)*t
      local tone=8.4-2.7*u-2.3*t+1.3*sin(5*rib)-3.4*(1-flute)
      tone=tone+.28*sin(u*96+t*16)+.16*cos(t*43-u*54)
      if yy<10 then tone=tone-(10-yy)*.6 end
      if yy<8 then
        tone=5.8-2.3*u+sin(u*32)+.28*sin(i*.18+j*.24)
        if yy<1.6 then tone=8 elseif yy>6 then tone=2 elseif yy>5 then tone=tone+1 end
        if rib<.08 and yy>1.6 then tone=tone-1 end
      elseif rib<.06 then tone=tone-1 end
      if i<4 or i>2*w-3 or j>3*h-3 then tone=1 end
      dot(x+w*(l+(r-l)*u),y+edge+yy,yy<8 and brass or ivory,tone)
    end
  end
  for i=1,7 do
    local u=(i-.6)/7
    stud(round(x+w*u),round(y+lip(u)+4))
  end
end

local function gauge(x,y)
  for j=-21,21 do for i=-8,8 do
    local a,b=abs(i),abs(j)
    if a<=6 and b<=12 then
      local r,v=ivory,5-i*.32
      if j>=0 then r,v=glass,1.8+.65*cos(i*.6)
        if j==0 or (a>2 and j==1) then v=4 end
        if j>8 then v=v+.7*sin(i*.88) end
      end
      if i==-4 or i==4 then v=#r-(i==4 and 2 or 0) end
      if j==-12 or j==12 then v=2 end
      if a==6 then r,v=brass,1 end
      if (i==-3 and j<4 and j> -8) or (i==2 and j>=7 and j<9) then r,v=ivory,9 end
      dot(x+i,y+j,r,v)
    elseif (b<=16 and b>=13) or (b>16 and a<=21-b) then
      dot(x+i,y+j,brass,(b==16 or a==8 or b==13 or (b>16 and a==21-b)) and 1 or 5+2*cos(i*.73+2)-.23*i)
    end
  end end
  stud(x,y-21)
  for i=-6,6 do dot(x+i,y-15,brass,i<0 and 8 or 5) end
  for i=0,7 do
    dot(x-floor(i*i/12),y+19+i,brass,2)
    dot(x-floor(i*i/12)-1,y+19+i,brass,7)
  end
end

local function water(x,y,base)
  for j=0,base-y do
    local bend=27*math.exp(-j*.112)
    local left=x-25+bend-j*.064
    local size=15+bend*.64+math.max(0,j-base+y+8)*.9
    for i=0,round(size) do
      local u=i/size
      local v=4.1+sin(u*14)+1.2*sin(u*41+j*.15)+.43*sin(j*.47+u*5)+bend*.08
      if i<2 or i>size-2 or j>base-y-5 then v=v+2 end
      dot(left+i,y+j,jade,v)
    end
  end
  if base<237 then
    for i=-21,21 do
      local h=round((1-abs(i)/22)*(5+4*sin(i*1.23)))
      for j=0,h do dot(x-21+i,base-j,jade,5+2*j/math.max(h,1)) end
    end
  end
end

local function cup(x,y,w,h)
  mount(x,y,w,h)
  bowl(x,y,w,h)
  gauge(round(x+w*.84),y+29)
end
cup(310,3,145,73)
cup(186,77,166,75)
cup(62,153,177,76)
water(310,16,79)
water(186,90,155)
water(62,166,237)
return s
