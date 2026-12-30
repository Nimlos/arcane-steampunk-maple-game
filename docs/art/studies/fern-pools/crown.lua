-- Fern Pools, 144 x 64. Backlit canopy seen between the high branches.
local p={table.unpack((require("palette")))}
for i,hex in ipairs({"#101e33","#082f3a","#08413e","#07574b","#087366",
                     "#299171","#61b274","#92cd58","#cfe649","#fff693"}) do
  p[#p+1]={"crown"..i,hex}
end
local s=px.sprite{w=144,h=64,frames=1,palette=p}
local c=s:cel("Crown",1)
local function ink(x,y,k)
  x,y=math.floor(x+.5),math.floor(y+.5)
  if x>=0 and x<144 and y>=0 and y<64 then
    c:px(x,y,"crown"..math.min(10,math.max(1,k)))
  end
end

-- Arching leaf spine with staggered pairs of folded leaflets.
local function spray(x0,y0,bx,by,x1,y1,w,n,light)
  local function at(t)
    local u=1-t
    return u*u*x0+2*t*u*bx+t*t*x1,u*u*y0+2*t*u*by+t*t*y1
  end
  for i=n,1,-1 do
    for side=-1,1,2 do
      local t=.08+.84*(i+.18*side)/n
      local x,y=at(t)
      local a,b=at(t+.02)
      local l=math.sqrt((a-x)^2+(b-y)^2)
      local dx,dy=(a-x)/l,(b-y)/l
      local r=w*(.93+.1*math.sin(5*i+side))*(1-t*t)^.58
      local hue=light+math.floor(1.8*t)+((i+side)%5==0 and 1 or 0)
      if side==1 then hue=hue-1 end
      for j=0,30 do
        local u=j/30
        local forward=r*u*(.64+.5*u)
        local across=side*r*u*(1.75-.86*u)
        local xx=x+forward*dx-across*dy
        local yy=y+forward*dy+across*dx+1.5*u*u
        local width=.28*r*math.sin(math.pi*u)
        local nx,ny=(dy+.65*dx*side),-(dx-.65*dy*side)
        if nx+ny<0 then nx,ny=-nx,-ny end
        for k=math.floor(width*2),0,-1 do
          ink(xx+k*.43*nx,yy+k*.43*ny,hue-2)
          ink(xx-k*.43*nx,yy-k*.43*ny,hue)
        end
        if u>.19 and u<.72 then ink(xx-width*.8*nx,yy-width*.8*ny,hue+1) end
      end
    end
  end
  for i=0,100 do
    local x,y=at(i/100)
    ink(x+1,y,light-2)
    ink(x,y,light+1)
  end
end

-- Indigo core above the opening. Leave sky between the outer sprays.
for x=0,108 do
  local h=27*(1-x/108)^1.25+3*math.sin(x*.17)+2*math.cos(x*.31)
  for y=0,math.floor(h) do ink(x,y,1) end
end
for _,v in ipairs({
  {78,-5,121,-5,138,20,6,11,4},
  {89,-6,111,5,106,23,5,7,6},
  {34,-6,70,2,81,39,7,11,4},
  {75,-5,79,9,65,21,5,6,4},
  {40,-2,32,28,5,49,9,12,2},
  {26,-3,58,8,47,37,8,9,4},
  {-9,2,20,15,21,58,9,11,4},
  {82,-4,120,-2,122,31,7,9,3},
  {70,-3,96,0,97,32,7,9,3},
  {46,-6,69,4,58,27,6,8,7},
  {-6,-2,27,5,35,43,9,11,3},
  {11,-4,32,-1,42,22,6,7,6},
  {-2,0,12,18,0,36,7,8,4},
  {24,-5,7,0,5,20,6,7,2},
  {64,-6,95,-3,87,18,6,7,2},
  {103,-5,132,-2,142,8,4,8,6},
}) do spray(table.unpack(v)) end
return s
