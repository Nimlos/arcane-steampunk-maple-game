-- Shaded fern. Blue-green folds catch jade on the raised edges.
local p={table.unpack((require("palette")))}
for i,hex in ipairs({"#0c2136","#092f40","#044542","#006056","#027466",
                     "#078875","#2e9c79","#5bb786","#7bce92","#a5dea1"}) do
  p[#p+1]={"jade"..i,hex}
end
local s=px.sprite{w=66,h=44,palette=p,frames=1}
local c=s:cel("Shade",1)
local function ink(x,y,value)
  c:px(math.floor(x+.5),math.floor(y+.5),"jade"..math.min(10,math.max(1,value)))
end

-- As in fern.lua, each blade curls along its own cubic spine.
local function frond(x0,x1,y1,x2,y2,x3,y3,n,w,sun)
  local sign=x3>x0 and 1 or -1
  local function at(t)
    local u=1-t
    return u^3*x0+3*t*u*u*x1+3*t*t*u*x2+t^3*x3,
           u^3*43+3*t*u*u*y1+3*t*t*u*y2+t^3*y3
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
      -- Render the low edge before the raised fold.
      for band=1,2 do
        for j=0,18 do
          local u=j/18
          local bend=u*(1.55-.55*u)
          local forward=u*(1.5-.55*u)
          local xx=x+r*(dx*forward+side*nx*bend)
          local yy=y+r*(dy*forward+side*ny*bend+.45*u*u)
          local width=math.sin(math.pi*u)*math.min(1,r*.22)
          if band==1 then
            ink(xx,yy+1,value-3)
            ink(xx,yy+width+1,value-4)
          else
            ink(xx,yy+width,value-1)
            ink(xx,yy,value)
            if u<.74 then ink(xx,yy-width,value+1) end
          end
        end
      end
    end
  end
  for i=0,100 do
    local t=i/100
    local x,y=at(t)
    local value=math.floor(2+sun+5*t)
    if y<42.5 then ink(x,y+1,value-3) end
    ink(x,y,value)
  end
end
frond(32,26,18,36,-4,45,5,10,5,1)
frond(32,32,14,15,0,8,11,10,5,2)
frond(33,39,23,55,7,64,21,9,6,1)
frond(32,26,29,13,12,1,24,9,6,2)
frond(33,38,27,51,23,59,33,7,5,0)
frond(32,26,29,16,30,11,37,6,4,0)
return s
