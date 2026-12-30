-- Old Waterline turnaround. 254 x 240 side elevation, willow in sunset light.
local palette={table.unpack((require("palette")))}
local function ramp(name,colours)
  for i,rgb in ipairs(colours) do palette[#palette+1]={name..i,"#"..rgb} end
end
-- Same local bark and leaf ramps as the opposite bank's framing bough.
ramp("bark",{"191831","28213d","352c49","4b3b51","65505a","8c655d","b58463","e8aa64","ffdb80","fff5b4"})
ramp("leaf",{"172535","20343a","304534","4f5c2e","788033","ac9f35","d7bb42","f7d564","ffef9b"})
local s=px.sprite{w=254,h=240,palette=palette}
local c=s:cel("structures",1)
local sin,cos,floor=math.sin,math.cos,math.floor
local function noise(x,y)
  local v=(x*0x38deed13+y*0x65fe5671+0x798bb09a)&0xffffffff
  v=((v~(v>>16))*0x5bd1e995)&0xffffffff
  return ((v~(v>>14))%173)/173
end
local function tone(k,v) return k..math.max(1,math.min(9,floor(v+.5))) end

-- Run the grain between irregular edges. A scar bends the grain outward.
local function wood(side,stations,light)
  for i=2,#stations do
    local a,b=stations[i-1],stations[i]
    for y=a[1],b[1]-1 do
      local t=(y-a[1])/(b[1]-a[1])
      local left=a[2]*(1-t)+b[2]*t
      local right=a[3]*(1-t)+b[3]*t
      for x=floor(left+noise(y//2,13)),floor(right+noise(y//3,6)) do
        local d=(x-left)/(right-left+1)
        local u=side and 1-d or d
        local chip=noise(x,y//4)+.34*noise(x,y)
        local g=(x-left)*.52+d*15+1.6*sin(.08*y+7*d)+sin(.19*y+3*d)
        local ridge=sin(g*1.6)+.6*sin(g*2.7+.13*y)
        local v=1.5+u*2.7+ridge+chip
        if u>.74 then v=v+light*(.65+.42*sin(y*.13+g*.3)) end
        if u<.05 then v=1 end
        if side then c:px(y,x,tone("bark",v))
        else c:px(x,y,tone("bark",v)) end
      end
    end
  end
end
-- Narrow, folded leaves on a bowed switch.
local function switch(x,y,bend,length,light)
  local function at(j)
    local t=j/length
    return floor(x+bend*(1-(1-t)^4)+2.5*sin(6*t+x)+1.4*sin(j*.14+y)),y+j
  end
  local a,b=at(0)
  for j=1,length do
    local h,k=at(j)
    c:line(a,b,h,k,tone("leaf",light-1))
    a,b=h,k
  end
  for j=0,length,3 do
    local h,k=at(j)
    local dir=j%2==0 and 1 or -1
    local r=noise(x+j,y)
    local n=floor(6+6*r)
    local lum=light+1.9*noise(y,j+x)+.6*dir+sin(j*.14+x)*.65
    for m=0,n do
      local t=m/n
      local w=floor(1.95*sin(t*3.1)*(1-.35*j/length))
      local l=floor(h+dir*(2+r*4)*sin(t*1.9)-t*t*2)
      for z=-w,w do
        c:px(l+z,k+m,tone("leaf",lum+t*.85+z*.55))
      end
    end
  end
end
-- Clusters share one arch and break into separate trails near the tips.
local function curtain(groups)
  for _,p in ipairs(groups) do
    local x,y,w,l,light=table.unpack(p)
    for i=-w,w,4 do
      local r=noise(i+x,y)
      switch(x+i//2,y+floor(i*i/w*.62),i//2-6,
        floor(l*(.47+.5*r)-.25*math.abs(i)),light+i/w*.9+r-.6)
    end
  end
end
curtain{{49,31,16,92,1.8},{77,15,20,78,1.3},{120,-1,24,57,1.4},
  {166,0,26,56,1.1},{211,7,18,119,1.6},{250,30,17,141,1.3}}
wood(true,{{184,83,98},{201,65,88},{228,61,72},{243,47,59},{259,45,50}},1)
wood(false,{{-5,226,240},{34,205,217},{65,205,220},{83,184,215},{110,182,201}},1)
wood(true,{{21,58,59},{39,41,46},{57,34,41},{88,35,43},{118,52,61},
  {142,58,75},{162,71,87},{190,85,121}},2)
wood(true,{{65,41,42},{77,52,55},{97,60,65},{124,57,65},{145,58,71}},1)
wood(false,{{-8,114,124},{24,130,148},{39,135,156},{59,142,171},
  {82,156,195},{99,170,208},{110,178,209},{137,187,218},{153,190,228},
  {170,195,229},{188,194,225},{205,201,232},{220,195,237},{231,178,245},{240,161,256}},3.5)
wood(false,{{147,212,214},{161,202,214},{179,198,207},{199,205,215},
  {214,204,217},{233,190,211},{240,184,205}},1)
wood(true,{{159,226,228},{180,223,236},{192,214,238},{206,210,239}},1)
-- Heartwood at the broken fork.
for i=0,6 do
  c:ellipse(204-i//2,143-i,8-i,15-i*2,"bark"..({3,5,4,3,2,1,1})[i+1],true)
end
curtain{{46,25,11,101,2.7},{79,40,9,65,2.5},{151,6,9,47,1.9},
  {180,2,24,51,2.3},{241,14,20,109,2.4}}
curtain{{31,43,12,83,3.8},{61,19,17,128,3.6},{90,14,15,57,4.2},
  {102,5,10,99,2.8},{140,-8,18,44,3.7},{195,-8,13,70,3.1},
  {240,-10,21,99,3.9},{252,63,10,87,3.3}}
curtain{{71,10,9,73,4.2},{110,-13,15,54,4.4},{172,-17,18,52,4.5},
  {221,-7,9,59,4.2},{248,21,11,64,5.1}}
switch(125,56,-8,58,1.9)
switch(130,53,-5,35,3.2)
switch(136,55,-4,19,4)
switch(170,69,-7,26,2.4)
switch(175,70,-5,14,3.4)
-- Short leafy shoots rise from the scar and follow the foot of the tree.
for _,p in ipairs{{195,151,3},{199,154,3},{202,155,4},{193,148,2},{191,145,3},
    {199,149,2},{184,225,2},{189,222,2},{197,219,3},{195,212,2},{200,207,3},
    {203,211,4},{207,217,3},{222,227,3},{228,221,4},{232,217,5}} do
  for i=1,7 do
    local a=i*2.4
    local x,y=p[1]+4*cos(a),p[2]+4*sin(a)
    c:line(p[1],p[2],x,y,tone("leaf",p[3]-1))
    c:ellipse(x,y,1,2,tone("leaf",p[3]+cos(a)-sin(a)),true)
  end
end
return s
