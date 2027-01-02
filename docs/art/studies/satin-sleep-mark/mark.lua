-- Satin Sleep. A side-on lavender sling between two flowering trees, 464 x 194.
local palette = {table.unpack((require("palette")))}
local function ramp(name,colours)
  local r={}
  for hex in colours:gmatch("%x+") do
    r[#r+1]=name..(#r+1)
    palette[#palette+1]={r[#r],"#"..hex}
  end
  return r
end
local silk=ramp("satin","442d61 644185 79559c 926db3 a981c7 bd95d7 d5a9df eebadb ffcfce ffe1d1 fff5e3")
local rose=ramp("peony","a4436c d05b76 ef7f8e ffa6a1 ffbcb3 ffd5c2 ffe9d5")
local violet=ramp("iris","753b8b 9352b6 af6ed6 c584e6 e29ae4 f8b7e5 ffd4e9")
local gold=ramp("clasp","563047 904731 bc6933 e39144 ffc65c ffdf84 fff9cb")
local s=px.sprite{w=464,h=194,palette=palette}
local sin,cos,abs,exp=math.sin,math.cos,math.abs,math.exp
local function round(n) return math.floor(n+.5) end
local function colour(r,n) return r[math.max(1,math.min(#r,round(n)))] end
local function glow(x,width) return exp(-(x/width)^2) end
local function rim(x)
  local u=(x-232)/207
  local h=1-u*u
  return 23+119*h+h*(2*sin(x*.049)+sin(x*.08)),h
end
-- Ends of the silk tucked through the binding and hanging free behind it.
local tails=s:layer("Tucked ends")
for _,dir in ipairs({1,-1}) do
  local length=dir==1 and 74 or 54
  for j=0,length do
    local t=j/length
    local left=25-18*math.sin(1.86*t)+9*t^8
    local right=28+31*t
    for i=round(left),round(right) do
      local v=(i-left)/(right-left)
      local y=22+j
      local tone=4-1.6*cos(v*11)+.24*sin(v*60+j*.14)+3*t^3+1.6*glow(v-.14,.065)*t
      if v<.08 then tone=7 end
      if j<=length-38*(v-.53)^2-17*(1-v)^4 then
        tails:px(232+dir*(i-232),y,colour(silk,tone))
      end
    end
  end
end
tails:outline("outline")
local cloth=s:layer("Far selvedge")
local flowers=s:layer("Flower bed")
local lap=s:layer("Crossing satin folds")
for x=25,439 do
  local front,h=rim(x)
  local rear=23+76*h+h*3*sin(.039*x)
  local base=23+158*h^.54+h*(2*sin(x*.044)+3*cos(x*.021))
  for y=round(rear),round(base) do
    local v=(y-rear)/(front-rear+1)
    local f=v+.28*sin(.024*x)+.021*sin(x*.14)
    local tone=5.8-v+1.1*cos(f*8)+.4*sin(f*19)+.3*sin(x*.35+f*35)
    tone=tone+2.7*glow(x-309,40)+1.9*glow(x-118,16)
    if y==round(rear) then tone=8 end
    cloth:px(x,y,colour(silk,tone))
  end
  -- The lip rolls over the fan of fabric pulled up from below.
  for y=round(front),round(base) do
    local v=(y-front)/(base-front+1)
    local w=.23+.081*cos(x*.036)+.12*sin(x*.018)
    local a=v-w
    local f=a+.15*sin(x*.027)*a+.14*sin(x*.018)*a*a
    local grain=.32*sin(f*49+x*.19)+.2*sin(x*.38+f*81)
    local tone=4.5+1.05*cos(f*18-2.2)+.55*sin(f*39)-.65*v+grain
    if a<=0 then
      local shine=3.8*glow(x-76,20)+4.4*glow(x-203,31)+4*glow(x-390,19)
      tone=6+.7*cos(a*26)+shine*(1+grain*.68)+grain
      if y==round(front) then tone=9.8 end
      tone=tone+glow(x-213,5)*1.5
    elseif y<=round(front+w*(base-front))+1 then tone=2
    else
      local gleam=f-.68+(x-232)*.006
      tone=tone+glow(x-191,54)*(2.1+.63*cos(f*26))+2.6*glow(x-205,19)*glow(f-.13,.15)
      tone=tone+glow(x-123,18)*glow(f-.35,.15)*1.6
      if gleam>0 and gleam<.15 then tone=tone-1.8 end
      tone=tone+glow(gleam+.065,.08)*(1.7+5*glow(x-285,31))
      if abs(gleam)<.014 then tone=tone+3.4 end
    end
    if h<.25 then tone=tone-(.25-h)*12 end
    lap:px(x,y,colour(silk,tone))
  end
end
cloth:outline("outline")
lap:outline(silk[2])

-- Five cupped petals, each with a small notch. Loose flowers spill into the lip.
local function flower(x,y,r,phase,ramp)
  for dy=-r,r do
    for dx=-r,r do
      local u,v=dx/r,dy/(r*.8)
      local d=math.sqrt(u*u+v*v)
      local angle=(math.atan(v,u)+phase)*5
      local width=.8+.23*cos(angle)-.067*cos(2*angle)
      if d<width then
        local tone=3+d*3+.68*sin(angle)-v-u*.55
        if d>width-.085 then tone=1.6-v
        elseif cos(angle)<-.65 then tone=tone-1.6 end
        flowers:px(x+dx,y+dy,colour(ramp,tone))
      end
    end
  end
  flowers:ellipse(x,y,2,1,gold[3],true)
  for k=1,7 do
    flowers:px(x+round(cos(k*2)*k*.5),y+round(sin(k*2)*k*.38)-1,gold[5+k%3])
  end
end
for row=0,2 do
  for i=0,19 do
    local x=101+i*13+round(sin(i*3+row)*3)
    local front,h=rim(x)
    local y=round(front-(24-11*row)*h+3*sin(i*8+row))
    local radius=13+round(2.4*sin(i*2+row*4))
    flower(x,y,radius,x*.43,(i+row*2)%5==1 and violet or rose)
  end
end

-- Two turned collars lock the gathered silk against the brass eyes.
local ties=s:layer("Brass and wrapped ends")
for _,dir in ipairs({1,-1}) do
  local cx=232-dir*220
  for dx=-8,27 do
    for dy=-8,25 do
      local u=(dx+dy)*.707
      local v=(dy-dx)*.707
      local radius=math.sqrt(dx*dx+dy*dy)
      local col
      if radius<8.5 then
        local light=-(dy+dir*dx)*.22
        col=colour(gold,5+light)
        if radius<5.8 then col=colour(silk,6+light*1.6)
        elseif radius<6.9 then col=gold[2] end
        if radius<4 and abs(dx+2*dir)+abs(dy+2)<3 then col=silk[11] end
      elseif u<18 and abs(v)<4.5 then col=colour(gold,4-.5*v*dir) end
      local turn=u+.033*v*v
      if turn>11 and turn<24 and abs(v)<9+.16*(turn-11) then
        local tone=5+1.6*cos((turn-13)*.92)+3.6*glow(v+3*dir,3)-.14*v*dir
        if turn>22.5 then tone=2 end
        col=colour(silk,tone)
      end
      if col then ties:px(cx+dx*dir,10+dy,col) end
    end
  end
end
ties:outline("outline")
return s
