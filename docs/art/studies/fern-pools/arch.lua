-- Pools in the ferns, (0,0). The side roots braid around a hollow trunk.
-- A continuous lower shoulder carries the shelter cup at (121,211).
local palette={table.unpack((require("palette")))}
local function ramp(name,colours)
  for i,rgb in ipairs(colours) do palette[#palette+1]={name..i,"#"..rgb} end
end
ramp("bark",{"191831","28213d","352c49","4b3b51","65505a","8c655d","b58463","e8aa64","ffdb80","fff5b4"})
ramp("lichen",{"253233","394224","576520","939523","c2c728","f1ec46","fff99a"})
local s=px.sprite{w=395,h=260,palette=palette}
local c=s:cel("trunk",1)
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
      for yy=math.max(0,math.ceil(y-r-1)),math.min(259,floor(y+r+1)) do
        for xx=math.max(0,math.ceil(x-r-1)),math.min(394,floor(x+r+1)) do
          local dx,dy=xx-x,yy-y
          local dst=(dx*dx+dy*dy)/(r*r)
          local key=yy*395+xx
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
    local x,y=key%395,key//395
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

-- Rear buttresses, split wood along the valley-facing edge.
limb({{-13,301,82},{24,253,59},{78,232,36},{123,228,20},{164,248,14},{214,270,5}},-1.1,2)
limb({{4,111,34},{29,134,18},{47,173,10},{92,211,4},{119,246,1}},-.7)
limb({{55,70,23},{97,57,14},{161,10,9},{185,-13,4}},-.2,3)
limb({{70,54,23},{85,13,16},{113,-17,13}},-.45,3)
limb({{-26,95,34},{6,67,26},{39,42,19},{86,16,12},{107,-10,7}},-.2,3)
-- Fine forks under the crown.
limb({{174,27,6},{210,23,5},{231,15,4},{243,-6,2}},.1,2)
limb({{246,21,5},{274,11,4},{293,11,3},{320,-6,2}},0,1)
limb({{270,32,5},{292,44,3},{309,37,2},{318,18,1}},-.1)
limb({{259,33,5},{315,28,5},{346,16,4},{376,-3,1}},-.4,1)
limb({{21,133,26},{45,100,23},{97,58,18},{151,40,19},{191,23,13},{224,29,9},
      {249,23,7},{277,34,6},{306,30,5},{334,9,4},{351,-9,2}},-.1,3)
limb({{45,62,20},{107,22,17},{148,2,9},{162,-13,6}},.25,4)
-- The great S-bend. Copper fissures cross the grain where sunlight
-- reaches under the arch. The broad upper shelf shades the rain strings.
limb({{89,256,43},{29,194,41},{7,121,37},{39,82,28},{88,51,25},{129,40,19},
      {162,25,15},{189,22,12},{204,23,8},{225,16,4},{241,-4,2}},.1,4)
limb({{6,162,20},{22,112,13},{46,95,10},{68,74,7},{101,57,4},{146,52,1}},.5)
limb({{-14,95,13},{15,82,10},{42,68,9},{65,48,7},{97,37,4},{134,33,1}},-.8,2)
limb({{24,100,4},{33,89,6},{45,89,5},{48,96,4},{43,102,3},{39,99,2}},.5)
limb({{-8,206,27},{7,166,19},{24,147,10},{36,120,7},{50,105,4},{57,93,1}},-.2)
-- Fold the trunk around the base, then taper several toes across the bank.
limb({{8,129,9},{19,153,16},{44,174,16},{67,210,14},{100,234,11},{115,263,7}},-.1,3)
limb({{-8,99,8},{6,130,10},{20,154,8},{38,188,12},{87,209,13},{113,216,10},
      {135,221,10},{154,239,6},{188,253,3},{205,263,1}},.25,3)
limb({{-9,138,7},{14,164,9},{16,199,15},{56,230,18},{69,262,11}},-.6)
limb({{6,126,5},{11,155,7},{39,169,6},{69,196,8},{88,204,7},{119,212,5},{139,223,2}},.2,2)
limb({{74,206,8},{89,222,6},{118,232,7},{140,258,5},{171,269,2}},-.65)
limb({{110,211,4},{128,214,5},{151,226,5},{166,235,3},{180,239,2},{208,262,1}},-.2,2)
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
scar({{26,123},{33,108},{49,108},{63,86}})
scar({{39,119},{44,109},{56,107},{70,83}})
scar({{32,131},{34,141},{34,151},{41,155}})
scar({{14,141},{23,158},{60,167},{63,184}})
scar({{10,165},{17,185},{38,188},{47,205}})
scar({{83,69},{94,56},{102,53},{126,46}})
scar({{152,50},{165,40},{174,32},{182,29}})
scar({{124,224},{148,227},{149,242},{171,248}})
scar({{81,217},{107,219},{112,236},{130,237}})
-- Flecks of lichen follow the rim, clear of the separate trailing moss.
for _,p in ipairs({{45,160},{58,170},{69,190},{109,203},{128,209},{137,214},
                    {152,224},{170,235},{39,62},{62,46},{100,21},{145,18},
                    {156,10},{187,10},{199,13},{275,27},{297,28}}) do
  for i=-6,6 do
    local x=p[1]+i
    local y=p[2]+floor(hash(x,p[2])*4)
    if hash(x,y)>.3 then
      local top=y-floor(hash(y,x)*4)
      c:line(x,top,x,y,"lichen4")
      c:px(x,top,hash(top,x)>.45 and "lichen7" or "lichen6")
    end
  end
end
return s
