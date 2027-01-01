-- An abandoned conch. The last whorl breaks open into a fluted porch.
local palette = {table.unpack((require("palette")))}
local function ramp(name, hexes)
  local colors = {}
  for hex in hexes:gmatch("%x+") do
    local id = name..(#colors+1)
    palette[#palette+1] = {id, "#"..hex}
    colors[#colors+1] = id
  end
  return colors
end
local pearl=ramp("shell","593549 80454b aa5f51 cc8060 e49a6c f4b67f ffce99 ffdcae ffebc9 fff8e1")
local nacre=ramp("lustre","644656 885864 a47578 c49087 d9aba0 eac3ad f5d8c0 fbe6ce fff3dd fffaea")
local opal=ramp("opal","573854 80566a 996b7a aa868b bba19e c6b8af cfd5ce e2e6d9 f4f5df fffaf0")
local recess=ramp("hollow","2c283e 3d3547 52414b 6b5051 875e54 9f7461 b78a72 cd9f7d e9c599 ffe0b0")
local grass=ramp("grass","303437 384635 556035 7d8333 a4a937 cac93c e8df5c fff19b")
local metal=ramp("lamp","30202d 693933 a65e27 da8b32 f6bb4e ffe390 fff5c2")
local blue=ramp("blue","25213c 28365c 334e80 476da6 669bd1 a3ddef e8fff9")
local plum=ramp("violet","2a203c 422750 67366c 91519b c680d5 f1bcfa fff2fb")
local s = px.sprite{w=420,h=238,palette=palette}
local c=s:layer("conch")
local sin,cos,abs,min,max,floor=math.sin,math.cos,math.abs,math.min,math.max,math.floor
local function col(r,t) return r[min(#r,max(1,floor(t+.5)))] end
local function height(x,p)
  for i=3,#p,2 do
    if x<=p[i] then return p[i-1]+(x-p[i-2])*(p[i+1]-p[i-1])/(p[i]-p[i-2]) end
  end
  return p[#p]
end
local roof={14,235,30,199,49,169,68,124,87,97,102,79,119,70,152,53,161,51,
  185,35,206,23,217,14,230,8,247,11,260,8,279,9,294,6,308,8,325,15,
  348,22,362,31,379,45,395,61,407,83,410,96,415,111,415,138}
local foot={14,236,117,236,205,235,293,235,335,231,369,217,387,199,401,179,411,157,415,138}
local arch={14,282,95,239,108,211,124,192,154,176,178,160,197,156,214,161,242,186,273,211,311,219,358,244}
local fold={14,245,39,212,59,182,76,138,88,124,104,121,112,108,130,100,
  142,102,165,86,170,70,187,57,197,55,215,44,220,24,230,14,242,10,250,0}
for x=14,415 do
  local top=height(x,roof)+1.2*sin(x*.13)+.6*sin(x*.43)
  local edge=height(x,fold)+1.5*sin(x*.29)
  local vault=height(x,arch)+1.5*sin(x*.19)
  for y=math.ceil(top),min(236,floor(height(x,foot))) do
    local dx,dy=x-282,(y-122)/(y<122 and .74 or 1)
    local a=math.atan(dy,dx)
    local r=max(.1,math.sqrt(dx*dx+dy*dy))
    -- One logarithmic turn per growth chamber. Bend the coral stripes
    -- over the shoulder and carry the sheen along the growth direction.
    local u=(math.log(125/r)/.151-a)/(2*math.pi)
    local v=u%1
    local arc=sin(v*math.pi)
    local band=9*a/math.pi-.48*arc+.16*sin(a*7)+.035*sin(r*.22)
    local rib=band%1
    local glint=sin(21*v+sin(a*15))*.3+sin(r*.65+a*4)*.20
    local chip=sin(floor((x+y*.6)/6)*13.4+floor(y/2)*8.2)*.34
    local t=4.2+3.1*arc-1.6*cos(a-.64)+glint+chip
    local mat=pearl
    if rib<.2 then t=t-1.6+.6*sin(rib*39)
    elseif rib<.24 then t=t+1
    elseif rib>.63 and rib<.89 then mat=opal
    elseif rib>.48 then mat=nacre end
    if v<.013 or v>.975 then t=2.2+chip
    elseif v>.88 then t=t-1.6
    elseif v<.042 then t=t+.9 end
    if abs(v-.32)<.03 and cos(a-.64)<-.4 then t=t+1.9 end
    if r<15 then
      mat=pearl
      t=3.3+4.4*arc-1.4*cos(a-.64)+chip
      if r<4 then t=4 end
    end
    local mouth=222+(y-155)*.78
    if (y<122 and x<260 or y>=122 and x<mouth) and r>125*math.exp(-.151*(a<0 and a+2*math.pi or a)) then
      local inset=y-edge
      local line=vault-y
      local grain=sin((x+y*.68+6*sin(y*.053))*.34)*.48+chip
      if line<0 then
        mat=recess
        t=2.1+min(2,-line/28)+grain+.6*sin(x*.07+y*.04)
      else
        local fade=min(1,max(0,(246-x)/94))
        t=t*(1-fade)+(3.8+grain+1.1*sin(x*.05+y*.07))*fade
        if x<190 then mat=nacre end
        if line<7 then mat=pearl t=7-line*.35+grain
        elseif line<15 then t=t+1 end
      end
      if inset<0 then
        mat=sin(x*.09+y*.13)>.15 and opal or nacre
        t=8.5+grain+sin(inset*.45)
        if inset> -3 then mat=pearl t=6+grain end
      elseif inset<6 then t=t-1.8 end
    end
    if y-top<2 then t=9+chip end
    c:px(x,y,col(mat,t))
  end
end
-- Eroded flanges, following the slope of the shell rather than the path.
local function lip(x0,x1,profile,depth)
  for x=x0,x1 do
    local h=height(x,profile)
    local f=(x-x0)/(x1-x0)
    local wide=depth*sin(math.pi*f)^.52
    for j=0,floor(wide) do
      local light=6+sin(j*.48+x*.13)+sin(x*.35+j*.21)
      if j<4 then light=4 elseif j<8 then light=8 end
      if wide-j<3 then light=4 elseif wide-j<5 then light=8 end
      c:px(x,floor(h)+j,col(j>9 and nacre or pearl,light))
    end
  end
end
local high={130,142,146,136,170,133,190,126,207,129,214,138}
local low={7,182,28,173,54,170,85,162,100,161,123,166}
lip(130,214,high,18)
lip(7,123,low,24)

local function turf(a,b,profile,light)
  for x=a,b do
    local y=floor(height(x,profile)+sin(x*.49)*1.3)
    local n=floor(4+3*sin(x*.72)+2*cos(x*.21))
    local bent=floor(3*sin(x*2.7))
    c:line(x,y-1,x+bent,y+5+n//2,col(grass,light-3+cos(x*.57)))
    c:line(x,y+3,x+bent,y-n,col(grass,light+sin(x*.95)))
    c:line(x+bent,y-n,x+bent-1,y-n-1,col(grass,light+2))
    if x%13==3 and x<b-4 then
      local length=floor(15+12*sin(x*.27))
      for j=0,length do
        local u=x+floor(1.7*sin(j*.36))
        c:fill(u,y+2+j,2,1,grass[2])
        if j%4==0 then c:ellipse(u-1,y+2+j,1,2,col(grass,light-1),true) end
      end
    end
  end
end
local function bloom(x,y)
  c:line(x,y,x-5,y+14,grass[2])
  c:line(x-3,y+9,x-10,y+5,grass[3])
  c:line(x-2,y+7,x+4,y+3,grass[4])
  for i=1,5 do
    local u,v=x+floor(3*cos(1.257*i)),y+floor(3*sin(1.257*i))
    c:circle(u,v,2,pearl[4],true)
    c:circle(u-1,v-1,1,pearl[8],true)
  end
  c:fill(x-2,y-2,3,3,metal[5])
end
turf(91,192,roof,4)
turf(131,210,high,5)
turf(10,115,low,5)
for _,xy in ipairs{{33,163},{45,158},{104,148},{182,115},{195,119},{138,47},{158,40},{174,32}} do
  bloom(xy[1],xy[2])
end
-- Plinth with the blue ceramic and the narrower brass cage.
c:poly({{128,236},{133,225},{152,220},{210,220},{222,225},{230,236}},recess[4])
c:poly({{133,225},{152,220},{210,220},{222,225},{189,228},{150,228}},recess[8])
c:line(140,224,172,226,recess[9])
local function lamp(x,round)
  local w=round and 12 or 8
  local glass=round and blue or plum
  c:ellipse(x,222,w+2,2,recess[1],true)
  c:circle(x,184,4,metal[1],false)
  c:circle(x,184,3,metal[5],false)
  c:line(x-2,181,x,181,metal[7])
  c:ellipse(x,195,w-2,6,metal[1],true)
  c:ellipse(x,195,w-3,5,round and blue[3] or metal[4],true)
  c:line(x-3,191,x-6,195,metal[6])
  c:fill(x-2,187,5,3,metal[2])
  c:fill(x-1,187,2,2,metal[5])
  for y=197,219 do
    local r=round and floor(w-.036*(208-y)^2) or w
    for i=-r,r do
      local t=4.5-abs(i+r*.26)/r*2.9+sin(y*.43)*.45
      local m=glass
      if not round and y<207 then m=recess t=t+2 end
      if abs(i)==r then m=metal t=1 end
      if abs(i)==r-3 then m=metal t=i<0 and 5 or 3 end
      if abs(i)==r-2 then m=metal t=1 end
      c:px(x+i,y,col(m,t))
    end
  end
  for _,y in ipairs({196,219}) do
    local r=w-(y==219 and 2 or 0)
    c:fill(x-r,y-1,r*2+1,4,metal[1])
    c:fill(x-r+1,y,r*2-1,2,metal[3])
    c:fill(x-r+1,y,r+3,1,metal[5])
    c:fill(x-4,y,4,1,metal[7])
  end
  c:fill(x-3,201,2,5,blue[6])
  c:fill(x-3,201,1,3,blue[7])
  c:fill(x+1,208,2,2,glass[6])
  c:px(x-3,213,glass[6])
end
lamp(161,true)
lamp(198,false)

-- Salt meadow flowers caught along the lower rim.
local rim={210,235,241,222,266,229,291,226,311,217,333,216,360,196,379,190,396,163}
for x=211,389 do
  local h=floor(height(x,rim))
  local d=min(236,floor(height(x,foot)))
  for y=h,d do
    local tone=2.6+sin(x*.25+y*.37)+.5*sin(y+x*.71)+(d-y)*.04
    c:px(x,y,col(grass,tone))
  end
end
turf(218,383,rim,4)
for _,xy in ipairs{{237,211},{253,213},{308,204},{325,206},{355,188},{372,176},{383,158}} do
  bloom(xy[1],xy[2])
end
for _,xy in ipairs{{269,236},{324,229},{370,207}} do
  local x,y=xy[1],xy[2]
  c:poly({{x,y},{x+10,y-13},{x+27,y-20},{x+17,y-4}},pearl[7])
  c:poly({{x,y},{x+11,y-11},{x+25,y-18},{x+14,y-5}},opal[7])
  c:line(x+10,y-13,x+27,y-20,pearl[10])
  c:line(x+11,y-10,x+16,y-13,nacre[5])
end
c:fill(0,237,420,1,nil)
return s
