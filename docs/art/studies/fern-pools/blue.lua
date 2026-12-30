-- Fern Pools, 68 x 35 foreground. Cobalt fronds over the coral flowers.
local p={table.unpack((require("palette")))}
for i,hex in ipairs({"#091935","#0b2950","#083f62","#035877","#00777e",
                     "#009388","#0fab96","#25beaa","#47d6be","#8beed3"}) do
  p[#p+1]={"lagoon"..i,hex}
end
local s=px.sprite{w=68,h=35,palette=p,frames=1}
local c=s:cel("Blue",1)
local function ink(x,y,value)
  c:px(math.floor(x+.5),math.floor(y+.5),"lagoon"..math.min(10,math.max(1,value)))
end

-- Follow the cubic spines as in shade.lua, with longer drooping hooks.
local function frond(x0,x1,y1,x2,y2,x3,y3,n,w,sun)
  local sign=x3>x0 and 1 or -1
  local function at(t)
    local u=1-t
    return u^3*x0+3*t*u*u*x1+3*t*t*u*x2+t^3*x3,
           u^3*34+3*t*u*u*y1+3*t*t*u*y2+t^3*y3
  end
  for i=n,1,-1 do
    for side=-1,1,2 do
      local t=.12+.82*(i+.12*side)/n
      local x,y=at(t)
      local a,b=at(t+.01)
      local dx,dy=a-x,b-y
      local len=math.sqrt(dx*dx+dy*dy)
      dx,dy=dx/len,dy/len
      local nx,ny=sign*dy,-sign*dx
      local r=w*math.sin(math.pi*t)^.65*(side==1 and .85 or 1)
      local value=math.floor(2+sun+4*t)-(side==1 and 0 or 1)
      for band=1,2 do
        for j=0,18 do
          local u=j/18
          local bend=u*(1.55-.55*u)
          local forward=u*(1.9-1.08*u)
          local xx=x+r*(dx*forward+side*nx*bend)
          local yy=y+r*(dy*forward+side*ny*bend+.68*u*u)
          local width=math.sin(math.pi*u)*math.min(1,r*.22)
          if band==1 then
            ink(xx,yy+1,value-3)
            ink(xx,yy+width+1,value-4)
          else
            ink(xx,yy+width,value-1)
            ink(xx,yy,value)
            if u<.74 then
              local glint=side==1 and u>.22 and u<.54 and t>.38
              ink(xx,yy-width,value+(glint and 2 or 1))
            end
          end
        end
      end
    end
  end
  for i=0,100 do
    local t=i/100
    local x,y=at(t)
    local value=math.floor(2+sun+6*t)
    if y<33.5 then ink(x,y+1,value-3) end
    ink(x,y,value)
  end
end
frond(33,31,18,35,-2,47,5,8,4,1)
frond(33,30,12,16,0,9,13,9,5,2)
frond(34,40,14,57,4,66,21,10,6,2)
frond(33,28,21,11,8,2,23,9,6,2)
frond(34,41,20,52,16,60,30,7,5,1)
frond(33,27,24,16,22,10,31,6,4,0)
return s
