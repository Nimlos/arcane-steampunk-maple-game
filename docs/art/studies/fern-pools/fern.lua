-- Bank ferns. Each pinna folds away from the stem and curls down at the tip.
local p={table.unpack((require("palette")))}
for i,hex in ipairs({"#102b3c","#074038","#00614a","#008468","#42a53b",
                     "#83c028","#bcdc19","#e8ed28","#fff85b","#ffffb3"}) do
  p[#p+1]={"blade"..i,hex}
end
local s=px.sprite{w=78,h=54,palette=p,frames=1}
local c=s:cel("Fronds",1)
local function ink(x,y,value)
  c:px(math.floor(x+.5),math.floor(y+.5),"blade"..math.min(10,math.max(1,value)))
end

local function frond(x0,x1,y1,x2,y2,x3,y3,n,w,sun)
  local sign=x3>x0 and 1 or -1
  local function at(t)
    local u=1-t
    return u^3*x0+3*t*u*u*x1+3*t*t*u*x2+t^3*x3,
           u^3*53+3*t*u*u*y1+3*t*t*u*y2+t^3*y3
  end
  -- Paired leaves fan forward off the curled spine.
  for i=n,1,-1 do
    for side=-1,1,2 do
      local t=.14+.81*(i+.1*side)/n
      local x,y=at(t)
      local a,b=at(t+.01)
      local dx,dy=a-x,b-y
      local len=math.sqrt(dx*dx+dy*dy)
      dx,dy=dx/len,dy/len
      local nx,ny=sign*dy,-sign*dx
      local r=w*math.sin(math.pi*t)^.62*(side==1 and .86 or 1)
      local value=math.floor(3+sun+4.4*t)-(side==1 and 0 or 1)
      -- Dark trailing edge followed by a narrow fold of lemon light.
      for pass=1,2 do
        for j=0,18 do
          local u=j/18
          local bend=u*(1.55-.55*u)
          local forward=u*(1.7-.85*u)
          local xx=x+r*(dx*forward+side*nx*bend)
          local yy=y+r*(dy*forward+side*ny*bend+.58*u*u)
          local width=math.sin(math.pi*u)*math.min(1,r*.2)
          if pass==1 then
            ink(xx,yy+1+width,value-4)
            ink(xx,yy+width,value-2)
          else
            ink(xx,yy,value+(u>.42 and 1 or 0))
            if u<.66 then ink(xx,yy-width,value+1) end
          end
        end
      end
    end
  end
  for i=0,110 do
    local t=i/110
    local x,y=at(t)
    local value=math.floor(3+sun+6*t)
    if t>.03 then ink(x,y+1,value-3) end
    ink(x,y,value)
  end
end
frond(39,35,39,47,19,51,25,7,5,-2)
frond(38,40,44,31,34,19,40,6,5,-2)
frond(39,44,22,32,-3,20,6,10,5,2)
frond(39,39,22,50,2,61,11,10,5,1)
frond(38,40,26,17,6,3,20,11,5.8,2)
frond(39,43,32,63,15,75,27,10,6,1)
frond(38,33,38,19,27,8,36,8,5,0)
frond(39,40,42,55,30,67,42,7,5,1)
return s
