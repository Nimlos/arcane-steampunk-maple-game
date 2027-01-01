-- Black Fingers, final headland. Tide bell and basalt cradle.
local palette={table.unpack((require("palette")))}
local function ramp(hex)
  local r={"outline"}
  for h in hex:gmatch("%x+") do
    r[#r+1]="c"..h
    palette[#palette+1]={r[#r],"#"..h}
  end
  return r
end
local basalt=ramp("272036 362b43 493952 614961 815a68 b55d56 f58050 ffb96b")
local bronze=ramp("38212a 582f30 803f2d b45c32 d97e3c f6a54e ffce7a fff1be")
local aged=ramp("302631 403436 59483e 815b41 a57249 c99357 ecb972 ffe4a2")
local salt=ramp("28303a 354449 485956 647064 929070 bbb582")
local s=px.sprite{w=326,h=245,palette=palette}
local c=s:layer("Tide bell")
local sin,sqrt,abs,floor=math.sin,math.sqrt,math.abs,math.floor
local function round(x) return floor(x+.5) end
local function tone(r,t) return r[math.max(1,math.min(#r,round(t)))] end
local function fleck(x,y)
  return .37*sin(x*.32+y*.23)+.28*sin(x*.88-y*.62)+.27*sin(floor(x/3)*8+floor(y/2)*15)
end
local function stud(x,y,r)
  c:circle(x,y,r,"outline",true)
  c:circle(x,y,r-1,bronze[4],true)
  c:circle(x-1,y-1,r-2,bronze[6],true)
  c:line(x-1,y-2,x,y-2,bronze[8])
end

-- Irregular columns lean outwards, with a split face along each shaft.
local function spire(x,top,w,drift,light)
  for y=top,242 do
    local h=y-top
    local left=x+round(drift*h/200)
    local cut=round(w*.31+1.6*sin(.072*y+x))
    for k=0,w do
      local cap=round(abs(k-w*.62)*.35)
      local d=h-cap
      local fracture=round(8*sin(x+y*.012)+k*.47)
      if d>=0 then
        local t=light+fleck(k*.8,y*.4)+.48*sin(k*.65+y*.05)
        if k<cut then t=t+.85 elseif k>w*.78 then t=t-1 end
        if d<3 then t=t+1 end
        if k==1 or (k==cut and d<35) then t=t+math.max(0,3-d*.09) end
        if (h-fracture)%59==0 and k<cut+3 then t=t-1.6 end
        if d==0 then t=k<w*.67 and 8 or 5 end
        if k==0 or k==w then t=1 end
        c:px(left+k,y,tone(basalt,t))
      end
    end
  end
end
for _,a in ipairs({
  {70,7,30,-32,2.4},{225,8,30,30,2.4},
  {42,47,19,-34,3},{261,46,19,32,3},
  {56,13,22,-35,3.8},{244,2,23,35,3.1},
  {73,4,21,-33,3.5},{231,15,19,31,2.8},
  {28,128,22,-26,3.4},{281,134,25,30,3.6},
  {43,144,31,-16,3.6},{250,151,35,18,3},
  {65,181,20,-8,2.8},{240,198,16,13,3.2},
  {14,188,28,-19,3.5},{294,200,22,18,3},
  {4,218,16,-7,3},{310,214,11,9,3}
}) do spire(table.unpack(a)) end

local function band(x,y,w,h,level)
  for k=0,w do
    local light=level+1.6*sin(k*.19)*sin(k*.057)-k/w
    for j=0,h do
      local t=light+fleck(k,j)
      if j==1 or k==1 then t=t+2 elseif j>=h-2 then t=t-2 end
      if k==0 or k==w or j==0 or j==h then t=1 end
      c:px(x+k,y+j,tone(bronze,t))
    end
  end
  stud(x+7,y+6,3)
  stud(x+w-7,y+6,3)
end
for x=82,243 do
  for y=10,38 do
    local t=3.1+fleck(x,y)+.42*sin(y*1.3+x*.03)
    if y==10 or y>=36 then t=1 elseif y==11 then t=6 end
    c:px(x,y,tone(basalt,t))
  end
end
band(75,22,176,12,5.1)
band(51,19,45,13,5.3)
band(230,19,44,13,4.6)
band(39,70,50,13,5.6)
band(236,70,49,13,4.7)
for _,x in ipairs({151,175}) do
  c:ellipse(x,44,9,12,"outline",false)
  for i=0,5 do c:ellipse(x,44,9-i,12-i,aged[({1,6,5,4,3,1})[i+1]],false) end
end
band(155,15,16,32,4.5)

-- The crown, waist and flared sound bow share a curved lower lip.
local function radius(y)
  if y<65 then return round(42*sqrt(1-((65-y)/18)^2)) end
  local h=(y-65)/79
  return round(42+7*h+25*h^3)
end
for y=47,144 do
  local r=radius(y)
  for k=-r,r do
    local u=k/math.max(1,r)
    local v=sqrt(1-u*u)
    local Y=y-round(v*r*.19)
    local glint=math.max(0,1-abs(u+.56)*6)
    local shine=4.5-1.75*u+1.5*glint+.4*sin(16*u)+.2*sin(39*u)
    local t=shine+fleck(u*61,y)
    local metal=aged
    if y>76 and y<132 and sin(u*23+y*.09)+sin(u*37-y*.042)+.45*sin(k*2)>.86 then
      metal=salt
      t=t-.65
    end
    if y>=91 and y<131 and y>124-16*abs(sin(u*5.2)) then
      metal=salt
      t=t-1.6
    end
    if y==65 or y==76 or y>=133 then
      metal=bronze
      if y==133 or y==65 or y==76 then t=t+1.65 end
      if y>=133 and u<-.35 then t=t+.85 end
      if y>=142 then t=t-1.4 end
    elseif y==66 or y==77 or y==132 then t=2.2
    elseif y==64 or y==75 or y==131 then t=t-.95
    elseif y>=68 and y<=73 then
      t=t-.6
      if round(math.asin(u)*39)%9<=1 then t=t+1.6 end
    end
    c:line(163+k,Y,163+k,y,tone(metal,t))
  end
end
-- Raised curling surf cast around the skirt.
local curves=require("arcane.curves")
local function surf(x,y,scale,light)
  local function line(t,coords)
    local p={}
    for i=1,8,2 do
      p[#p+1]={x+round(coords[i]*scale),y+round(coords[i+1]*abs(scale))}
    end
    c:path(curves.cubic(table.unpack(p)),tone(bronze,t+light))
  end
  for j=0,19 do
    line(2,{-41,29+j*.11,-17,18+j*.46,-12,-12+j*.93,9,4+j*.44})
    line(2,{-40,28,-18,18,-6,27-j,16,28})
  end
  for i=0,10 do
    line(5-i*.17,{-41,28,-17,18+i*.3,-11,-11+i,9,5+i*.38})
    line(3+i*.14,{8,8,-7,4-i*.4,-6-i*2.7,30,14,26})
  end
  line(7,{-39,27,-16,18,-11,-12,9,4})
  line(6,{-30,25,-17,19,-7,-5,9,6})
  line(6,{-38,29,-17,20,-15,14,-1,8})
  line(6,{6,8,-8,5,-11,28,15,26})
  line(5,{2,8,-1,11,0,24,12,22})
  line(6,{-16,16,-24,24,-12,17,-8,13})
  line(6,{-9,13,-17,24,-10,21,-7,25})
  line(7,{1,2,6,0,11,6,10,9})
  line(7,{0,4,2,3,5,4,7,7})
  c:circle(x+round(scale*11),y+round(abs(scale)*11),1,tone(bronze,light+6),true)
end
surf(135,99,.64,.65)
surf(194,99,-.65,-1)
surf(164,86,1,1.3)
for i=-4,3 do
  local x=163+i*13
  local y=115+round((x-156)^2*.0018)
  for j=0,2 do
    c:path(curves.cubic({x,y+j},{x+5,y-7+j},{x+8,y+7+j},{x+13,y+j}),
           tone(bronze,6-i*.42-2*j))
  end
  c:px(x+4,y+2,tone(bronze,5-i*.45))
end
for j=0,2 do
  c:path(curves.cubic({171,111+j},{184,110+j},{187,97+j},{197,106+j}),
         tone(bronze,6-j*1.6))
end
for _,a in ipairs({{153,87},{161,84},{169,86},{175,88},{177,93},{178,96},{142,96}}) do
  c:line(a[1],a[2],a[1]+1,a[2],bronze[8])
end

-- Hollow mouth, clapper and alternating face-on and edge-on chain links.
for i=-74,74 do
  local h=round(14*sqrt(1-(i/74)^2))
  for j=-h,h do
    local t=3.2+j*.14+fleck(i,j)
    if j==-h then t=6-i*.027 elseif j==h then t=4.5-i*.017 end
    c:px(163+i,144+j,tone(bronze,t))
  end
end
c:fill(158,131,11,16,"outline")
c:fill(159,132,5,15,bronze[3])
c:line(160,136,160,144,bronze[5])
for j=-9,9 do
  for i=-9,9 do
    if i*i+j*j<=81 then
      local t=3.5-i*.15-j*.09+.6*sin(i+j*.3)
      if i*i+j*j>65 then t=1 end
      c:px(163+i,148+j,tone(bronze,t))
    end
  end
end
c:line(158,144,160,143,bronze[7])
for y=162,227,16 do
  for _,i in ipairs({-1,1}) do
    local x=163+i*3
    c:fill(x-1,y-5,3,11,"outline")
    c:line(x,y-4,x,y+4,aged[i==-1 and 6 or 4])
    c:line(x,y-4,x,y-2,bronze[i==-1 and 8 or 5])
    c:fill(160,y+i*5-1,7,3,"outline")
    c:line(161,y+i*5,165,y+i*5,aged[4])
  end
  c:fill(162,y+3,3,11,"outline")
  c:line(163,y+4,163,y+11,bronze[4])
end
c:outline("outline")
return s
