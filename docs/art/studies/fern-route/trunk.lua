-- Fern Pools, 218 × 262 side elevation. Join the arch to this tree behind
-- the winding heartwood at x=90–118. Gold moss over violet, wet bark.
-- Keep the grain and lichen treatment of fern-pools/arch.lua.
local palette={table.unpack((require("palette")))}
local function ramp(name,colours)
  for i,rgb in ipairs(colours) do palette[#palette+1]={name..i,"#"..rgb} end
end
ramp("bark",{"191831","28213d","352c49","4b3b51","65505a","8c655d","b58463","e8aa64","ffdb80","fff5b4"})
ramp("lichen",{"253233","394224","576520","939523","c2c728","f1ec46","fff99a"})
local s=px.sprite{w=218,h=262,palette=palette}
local c=s:cel("structures",1)
local floor,sin,sqrt=math.floor,math.sin,math.sqrt
local function hash(x,y)
  local v=(x*0x38deed13+y*0x65fe5671+0x798bb09a)&0xffffffff
  v=((v~(v>>16))*0x5bd1e995)&0xffffffff
  return ((v~(v>>14))%173)/173
end

-- Interpolate the x,y,radius controls before carving the growth rings.
local function sweep(a,b,c,d,t)
  return b+t*.5*((c-a)+t*((2*a-5*b+4*c-d)+t*(3*(b-c)+d-a)))
end
local function limb(points,brightness,moss)
  local field={}
  local u=0
  for i=1,#points-1 do
    local a,b,d,e=points[math.max(i-1,1)],points[i],points[i+1],points[math.min(#points,i+2)]
    local length=sqrt((b[1]-d[1])^2+(b[2]-d[2])^2)
    local steps=math.ceil(length*1.6)
    for j=0,steps-1 do
      local function p(axis,t) return sweep(a[axis],b[axis],d[axis],e[axis],t) end
      local t=j/steps
      local x,y,r=p(1,t),p(2,t),math.max(.6,p(3,t))
      local vx,vy=p(1,t+.002)-x,p(2,t+.002)-y
      for yy=math.max(0,math.ceil(y-r-1)),math.min(261,floor(y+r+1)) do
        for xx=math.max(0,math.ceil(x-r-1)),math.min(217,floor(x+r+1)) do
          local dx,dy=xx-x,yy-y
          local dst=(dx*dx+dy*dy)/(r*r)
          local key=yy*218+xx
          local old=field[key]
          if dst<1+2/r+1/(r*r) and (not old or old[1]>dst) then
            field[key]={dst,dx/r,dy/r,u,r,(vx*dy-vy*dx>=0 and 1 or -1)}
          end
        end
      end
      u=u+length/steps
    end
  end
  for key,f in pairs(field) do
    local x,y=key%218,key//218
    local rr,dx,dy,l,r,side=table.unpack(f)
    local v=sqrt(rr)
    local n=hash(x,y)
    local islands=hash(x//3,y//3)
    local edge=r*(1-v)+.8*(islands-.4)+.48*(n-.5)
    if edge>-.38 then
      local light=-dx*.66-dy*.74
      local grain=v*side*(.6*r+4)+.73*sin(l*.118+v*3)+1.4*sin(l*.057)+.21*sin(l*.39)
      local ridges=sin(grain*1.23)+.55*sin(grain*2.7+.23*sin(l*.2))
      local chips=sin(2.15*grain+l*.07)+.65*islands+n*.5
      local glint=math.max(0,light-.4)*2+math.max(0,dx-.68)*1.6
      local tone=3.6+light*2+brightness+1.12*ridges+1.3*(n-.55)+.65*(islands-.5)
      if chips<-.28 then tone=tone-1.6 end
      if chips>1.5 then tone=tone+glint*1.9 end
      -- Exposed cambium catches reflected light from the stream.
      if edge<3 and dx>.4 and y>70 then
        tone=tone+2*dx+(n>.73 and 2 or 0)
      end
      if chips>1.1 and ridges>1 and y<198 then tone=tone+1.65 end
      if edge<.65 then tone=1 end
      if edge>.4 and edge<1.6 and light>.45 then tone=6+2*light+n*1.6 end
      local name="bark"..math.max(1,math.min(10,floor(tone+.5)))
      if moss and dy<-.22 and edge<moss+1.65*sin(l*.22)+.9*sin(l*.65)+2.5*islands then
        local m=3.2-.53*edge+2*islands+3.1*(n-.3)+light+1.1*sin(l*.3)
        name="lichen"..math.min(7,math.max(1,floor(m)))
      end
      c:px(x,y,name)
    end
  end
end

-- Back roots and two outward forks. The far fork has a dead spur with
-- a fan of wood split away under the weight of the moss.
limb({{46,279,29},{75,250,27},{106,239,31},{154,257,19},{184,273,6}},-1.25,2)
limb({{110,184,30},{144,214,21},{160,238,12},{196,250,6},{213,265,1}},-.7,3)
limb({{93,99,19},{61,71,16},{42,34,12},{18,14,9},{12,-13,7}},-.5,3)
limb({{44,35,7},{50,19,4},{47,8,2},{51,-4,1}},-.5)
limb({{43,49,6},{27,45,4},{16,49,2},{5,44,1}},-.7,1)
limb({{25,46,3},{21,40,2},{12,37,1}},.1,1)
limb({{112,113,21},{138,77,19},{165,60,14},{183,38,10},{187,3,7},{199,-11,6}},-.3,3)
limb({{175,46,8},{193,40,5},{203,28,4},{214,24,1}},-.4,2)
limb({{182,31,5},{173,21,3},{170,3,2},{161,-8,1}},-.2,1)

-- Keep the heart solid through both bends of the trunk.
limb({{119,290,51},{109,249,43},{86,199,39},{92,159,36},{119,106,38},
      {115,67,35},{100,30,34},{109,-25,33}},-.5,2)
limb({{123,110,4},{136,79,13},{131,45,16},{143,18,14},{144,-16,11}},-.75)
limb({{110,92,3},{95,64,11},{68,47,10},{56,23,7},{65,-10,5}},.2,2)
limb({{89,191,12},{110,146,15},{125,131,12},{143,93,13},{171,60,9},
      {185,37,4},{181,22,1}},-.35,2)
limb({{81,184,4},{90,134,18},{106,94,15},{98,60,12},{84,34,10},{95,-17,9}},.35,3)
limb({{84,131,5},{85,110,9},{73,82,10},{42,62,7},{34,40,4},{14,11,1}},.25,3)
limb({{112,89,2},{115,62,7},{107,29,9},{124,-12,6}},-.4)

-- Flared toes and the fold that wraps over the hollow.
limb({{13,271,8},{41,241,16},{70,218,14},{75,180,16},{94,141,11},{95,115,2}},-.2,3)
limb({{2,259,1},{16,247,6},{37,241,9},{67,219,8},{72,196,3}},.2,4)
limb({{35,269,5},{59,246,10},{66,233,6},{79,216,2}},-.35,2)
limb({{181,273,6},{165,251,13},{131,229,15},{93,184,21},{98,148,17},
      {119,126,13},{131,98,8},{123,61,1}},-.15,2)
limb({{102,118,2},{87,137,9},{76,174,11},{93,218,17},{88,247,13},{68,275,7}},-.3,3)
limb({{75,134,3},{70,163,9},{81,195,9},{109,213,10},{124,242,14},{151,272,5}},.25,3)
limb({{89,180,1},{105,200,7},{125,209,8},{145,233,6},{173,244,5},{198,266,3}},0,3)
limb({{69,160,1},{62,180,5},{63,201,4},{53,216,1}},-.15)
limb({{106,210,1},{112,227,6},{105,250,7},{112,269,4}},-.6)
limb({{117,138,1},{101,149,5},{95,166,5},{105,182,4},{115,180,3},
      {119,171,3},{111,165,3},{106,167,2},{109,173,1}},.2,1)
-- Draw broken scars where the layers of bark have parted.
local function scar(path)
  local route=require("arcane.curves").cubic(path[1],path[2],path[3],path[4],60)
  for _,q in ipairs(route) do
    local x,y=q[1],q[2]
    local n=hash(x,y)
    if n>.1 then c:px(x,y+1,"bark2") end
    if n>.3 then c:px(x,y,n>.82 and "bark9" or "bark7") end
  end
end
scar({{85,46},{92,67},{102,64},{104,95}})
scar({{89,121},{94,98},{85,82},{70,74}})
scar({{70,176},{68,142},{94,134},{98,102}})
scar({{98,152},{105,140},{130,121},{132,94}})
scar({{80,179},{90,205},{119,205},{120,227}})
scar({{64,212},{61,225},{39,235},{25,241}})
scar({{123,206},{146,217},{127,226},{168,241}})

-- Strands of moss spill over the lip of each fork.
local function tuft(x,y,r,slope,drop)
  for i=-r,r do
    local u=x+i
    local v=y+floor(i*slope+1.6*hash(i,x))
    if hash(u,y)>.12 then
      local n=hash(u,x)
      local depth=floor(2+drop*(1-math.abs(i/r))*n)
      for j=depth,-2,-1 do
        local a=u+floor(sin(j*.33)+.5)
        local k=math.min(6,floor(4+hash(a,j)*2-1.6*j/depth))
        c:px(a+1,v+j+1,"lichen1")
        c:px(a,v+j,"lichen"..k)
        if j%3==1 then c:px(a-1,v+j-1,"lichen"..(k+1)) end
      end
      c:px(u-1,v-2,n>.4 and "lichen7" or "lichen6")
    end
  end
end
tuft(23,44,9,-.15,15)
tuft(52,63,8,.35,6)
tuft(163,48,9,-.55,9)
tuft(192,35,7,-.56,14)
tuft(71,125,6,-1.2,12)
tuft(113,113,6,-.9,8)
tuft(55,159,5,-1.5,23)
tuft(96,190,6,.86,6)
tuft(31,230,8,-.81,10)
tuft(149,232,7,.54,8)
tuft(179,238,6,.4,4)
return s
