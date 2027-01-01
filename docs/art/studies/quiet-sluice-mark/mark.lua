-- Quiet Sluice. The open gate hangs on the left jamb.
local palette={table.unpack((require("palette")))}
local function ramp(prefix, list)
  local r={}
  for hex in list:gmatch("%x+") do
    local name=prefix..(#r+1)
    palette[#palette+1]={name,"#"..hex}
    r[#r+1]=name
  end
  return r
end
local lime=ramp("lime","42393c 61544d 847266 9b8973 bba27e d9be90 f7dda3 fff1bd")
local oak=ramp("oak","392531 583333 774436 995835 b67546 d99455 f4b96c ffd890")
local brass=ramp("pin","41262a 733829 9f502e c67537 e69344 f8be67 ffde90 fff7ce")
local ivy=ramp("ivy","343533 475035 656b31 828c32 a5af3e c8ce57 f3e681")
local s=px.sprite{w=480,h=260,palette=palette}
local c=s:layer("Bubble gate")
local abs, sin, cos, sqrt=math.abs,math.sin,math.cos,math.sqrt
local function round(x) return math.floor(x+.5) end
local function shade(r,t) return r[math.max(1, math.min(#r,round(t)))] end

-- Broken sunlight and chisel marks across the limestone.
local function grain(x,y)
  return .41*sin(x*.25+y*.34)+.24*cos(x*.61-y*.54)+.21*sin(x*.95+y)
end
for y=0,259 do
  for x=53,476 do
    local u,v=x-298,y-151
    local d=sqrt(u*u+v*v)
    local row=math.floor((y+11)/29)
    local left=69-row*2+round(sin(row*4)*4)
    local right=464+row+round(cos(row*2)*3)
    if d>=132 and x>=left and x<=right then
      local a=math.atan(v,u)
      local chip=grain(x,y)
      local light=4.8+.74*sin((x+y)*.057)+.56*sin(x*.064-y*.033)+chip
      local col
      if d<143 then
        local t=3.4+1.4*(u+v)/132+chip+sin(a*25)
        if d<133 then t=1.6 elseif d>141 then t=t-1 end
        col=shade(ivy,t)
      else
        local w,h,bx,by
        if d<168 then
          w,h=math.pi*310/32,25
          bx,by=(155*a+w*.5)%w,d-143
          light=light+.85+.59*cos(round(a*16/math.pi)*5)
        else
          w,h=48,29
          bx,by=(x+row*23+round(4*sin(row*2)))%w,(y+11)%h
          light=light+.48*sin(row+math.floor((x+row*23)/48)*2.1)
          if d<172 then light=light-2 end
        end
        local edge=math.min(bx,by,w-bx,h-by)
        if x<160 then light=light-1.6 end
        if y>215 then light=light-(y-215)*.042 end
        if x>right-5 or x<left+3 then light=light-1.8 end
        if edge<.83+chip*.5 or math.min(bx,w-bx)+math.min(by,h-by)<4+chip then
          light=1.7+chip
        elseif edge<2.8+chip then
          if bx<3.6 or by<3.6 then light=light+1.65 else light=light-1.4 end
        elseif edge<5+chip then light=light-.7 end
        col=shade(lime,light)
      end
      c:px(x,y,col)
    end
  end
end

-- Oak planks and two bands bowed around the face. The near edge
-- shows the thickness of the door behind the brass hoop.
local function band(x,i)
  local t=(x-78)/66
  return i==1 and 86+17*t+6*t*t or 175+12*t-9*t*t
end
for y=2,258 do
  for x=4,144 do
    local u,v=(x-78)/66,(y-130)/128
    local d=sqrt(u*u+v*v)
    if d<=1 then
      local t=x+1.8*sin(y*.044+x*.29)+.6*sin(y*.16+x*.31)
      local seam=(x+3)%14
      local level=4.9+cos(math.floor((x+3)/14)*2.1)*.68
        +.56*sin(t*1.6)+.28*sin(t*2.83)+.39*sin(y*.14+x*.08)
        -2*u*u-.8*v
      if seam==0 then level=1 elseif seam==1 then level=level+1.4
      elseif seam>11 then level=level-1 end
      if d>.84 then level=level-1.3 end
      local col=shade(oak,level)
      for i=1,2 do
        local z=y-band(x,i)
        if z>8 and z<12 then col=oak[2]
        elseif abs(z)<=8 then
          local b=4.9+sin(x*.14)+grain(x,y)*.64-u*u
          if z< -6 then b=7 elseif z>5 then b=b-1.5 end
          if abs(z)>7 then b=1 end
          col=shade(brass,b)
        end
      end
      if d>.89 then
        local b=4.4-1.6*v+sin(u*9-v*5)+grain(x,y)*.55
        if d>.978 then b=b+2.2 elseif d<.923 then b=b-1.5 end
        if d>.99 or d<.904 then b=1 end
        col=shade(brass,b)
      end
      c:px(x,y,col)
    elseif ((x-70)/66)^2+v*v<=1 then
      c:px(x,y,shade(oak,2.4-v+sin(d*175)*.75))
    end
  end
end
local function stud(x,y)
  c:circle(x,y+1,3,brass[1],true)
  c:circle(x,y,2,brass[3],true)
  c:circle(x-1,y-1,1,brass[6],true)
  c:px(x-1,y-2,brass[8])
end
for i=1,2 do
  for x=29,129,20 do stud(x,round(band(x,i))) end
end
for _,a in ipairs({-2.29,-1.89,-1.48,-1.07,-.63,.65,1.08,1.54,2.03,2.61}) do
  stud(78+round(62*cos(a)),130+round(120*sin(a)))
end
-- Rolled hinge pin and water line on the right pier.
local function cylinder(x,y,h,r)
  for j=0,h-1 do
    for i=-r,r do
      local t=i/r
      local b=4.3+1.3*cos(4*t+1)+.33*sin(j*.26+i*.5)
      if abs(t+.32)<.17 then b=b+2.25 end
      if t>.7 then b=5 end
      if j==1 then b=7 elseif j>=h-3 then b=b-1.8 end
      if j==0 or j==h-1 or abs(i)==r then b=1 end
      c:px(x+i,y+j,shade(brass,b))
    end
  end
end
cylinder(456,0,260,5)
for _,y in ipairs({32,89,181,235}) do cylinder(456,y,11,8) end
for _,y in ipairs({61,164}) do
  for i=0,20 do
    c:line(128,y+i,169-round(i*.23),y+i,shade(brass,i==0 and 7 or i>17 and 2 or 4+.7*sin(i*.36)))
  end
  stud(134,y+8)
  stud(161,y+8)
end
cylinder(147,42,164,6)
for _,y in ipairs({48,101,154}) do
  cylinder(147,y,46,9)
  cylinder(147,y,8,11)
  cylinder(147,y+37,8,11)
end

-- Wet fringes below the crown and two patches caught on the straps.
local function moss(x,y,w,h,tilt)
  for i=0,w do
    local top=y+round(i*tilt+1.6*sin(i*.5))
    local tail=round(h*(.16+.4*abs(sin(i*.23))+.47*cos(i*.49)^6))
    for j=0,tail do
      local b=4.2+sin(i*1.6)+.5*sin(i*.39)-j/h*2.7
      if j<2 then b=b+1.6 elseif j==tail then b=2 end
      c:px(x+i,top+j,shade(ivy,b))
    end
  end
end
moss(238,20,20,13,-.33)
moss(309,8,31,16,.21)
moss(30,80,40,26,.17)
moss(87,180,22,17,.11)
moss(115,0,20,26,.1)
moss(385,14,43,35,.12)
moss(159,29,25,20,-.26)

-- Heart-shaped climbing leaves with a folded midrib.
local function leaf(x,y,r,side,light)
  for j=0,2*r do
    local t=j/(2*r)
    local half=round(r*math.min(1.75*(1-t),.48+1.75*t))
    for i=-half,half do

      local b=light+(i<0 and .9 or -.4)-1.2*t+.2*sin(i+j*.9)
      if i==0 and t<.69 then b=light+.8-t end
      if abs(i)==half then b=i<0 and light-.65 or light-2.6 end
      c:px(x+i+round(t*t*side*r*.68),y+j+(j<2 and i==0 and 1 or 0),shade(ivy,b))
    end
  end
end
local function vine(x,y,n,slope,r)
  for i=0,n do
    local xx=x+round(i*slope+sin(i*.79)*4)
    local yy=y+7*i
    local side=i%2==0 and 1 or -1
    if i<n then c:line(xx,yy,xx+round(slope),yy+8,ivy[2]) end
    leaf(xx+side*3,yy,r+round(sin(i*1.65)),side,4.15+.68*sin(i*2.4)-i/n*.6)
  end
end
vine(52,1,7,-4,7)
vine(55,2,4,1,5)
vine(33,94,5,2,5)
vine(45,172,10,3.8,6)
vine(191,0,7,-4,5)
vine(405,1,11,3.6,7)
vine(440,0,6,-1,6)
vine(467,66,8,-.4,4)
for _,x in ipairs({105,130,149,164,188,393,419,443,462}) do
  vine(x,226+round(12*cos(x)),3,.2,6)
end
return s
