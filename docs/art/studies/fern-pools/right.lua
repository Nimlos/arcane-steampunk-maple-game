-- Near bank, lower right. Chartreuse fronds over a dark teal root mass.
local p={table.unpack((require("palette")))}
for i,hex in ipairs({"#101f39","#073442","#04504b","#007160","#14905a",
                     "#54ac36","#92cd20","#cfe723","#fff343","#fffba1"}) do
  p[#p+1]={"brake"..i,hex}
end
local s=px.sprite{w=106,h=89,palette=p,frames=1}
local c=s:cel("Fronds",1)
local function ink(x,y,value)
  x,y=math.floor(x+.5),math.floor(y+.5)
  if x>=0 and x<106 and y>=0 and y<89 then
    c:px(x,y,"brake"..math.min(10,math.max(1,value)))
  end
end
local function frond(x0,x1,y1,x2,y2,x3,y3,n,w,sun)
  local sign=x3>x0 and 1 or -1
  local function at(t)
    local u=1-t
    return u^3*x0+3*t*u*u*x1+3*t*t*u*x2+t^3*x3,
           u^3*93+3*t*u*u*y1+3*t*t*u*y2+t^3*y3
  end
  for i=n,1,-1 do
    for side=-1,1,2 do
      local t=.08+.87*(i+.16*side)/n
      local x,y=at(t)
      local a,b=at(t+.01)
      local dx,dy=a-x,b-y
      local len=math.sqrt(dx*dx+dy*dy)
      dx,dy=dx/len,dy/len
      local nx,ny=sign*dy,-sign*dx
      local r=w*math.sin(math.pi*t)^.68*(side==1 and .78 or 1)
      local value=math.floor(2+sun+5*t)-(side==1 and 0 or 1)
      -- Tapered pinnae. Bend the tips down, fold each blade away from the light.
      for pass=1,2 do
        for j=0,36 do
          local u=j/36
          local bend=u*(1.72-.72*u)
          local forward=u*(1.48-.65*u)
          local xx=x+r*(dx*forward+side*nx*bend)
          local yy=y+r*(dy*forward+side*ny*bend+.51*u*u)
          local width=math.sin(math.pi*u)^.84*math.min(1.7,r*.22)
          if pass==1 then
            ink(xx,yy+1+width,value-4)
            ink(xx,yy+width,value-2)
            ink(xx,yy+width*.5,value-1)
          else
            ink(xx,yy,value+(u>.45 and 1 or 0))
            ink(xx,yy-width*.55,value+1)
            if u<.73 then ink(xx,yy-width,value+2) end
          end
        end
      end
    end
  end
  for i=0,200 do
    local t=i/200
    local x,y=at(t)
    local value=math.floor(2+sun+6*t)
    if t<.8 then ink(x+1,y+1,value-4) end
    ink(x,y+1,value-3)
    ink(x,y,value)
  end
end
-- Overlapping shoots hide the bank in the corner.
for x=25,105 do
  local top=math.floor(88-35*((x-25)/80)^2)
  c:fill(x,top,1,89-top,"brake1")
end
frond(108,105,44,87,27,64,33,12,10,-3)
frond(101,114,52,124,39,128,50,9,10,-3)
frond(99,86,35,102,3,111,3,14,11,0)
frond(102,99,33,77,3,56,14,14,10,1)
frond(103,90,35,38,12,17,36,16,11,2)
frond(103,85,47,51,43,35,52,11,8,-2)
frond(96,81,56,31,34,11,64,14,11,2)
frond(100,111,53,117,41,131,41,10,10,-2)
frond(103,75,74,45,56,23,77,12,9,-3)
frond(89,64,80,30,68,6,86,11,8,-2)
return s
