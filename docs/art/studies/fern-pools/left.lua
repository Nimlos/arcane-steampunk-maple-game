-- Near bank, lower left. Long lemon-lit pinnae reach over the current.
local p={table.unpack((require("palette")))}
for i,hex in ipairs({"#101f37","#083444","#005058","#006857","#00866a",
                     "#37a647","#79be28","#b2da21","#e3ed27","#fff968","#ffffb3"}) do
  p[#p+1]={"blade"..i,hex}
end
local s=px.sprite{w=119,h=83,palette=p,frames=1}
local c=s:cel("Fronds",1)
local function ink(x,y,value)
  x,y=math.floor(x+.5),math.floor(y+.5)
  if x>=0 and x<119 and y>=0 and y<83 then
    c:px(x,y,"blade"..math.min(11,math.max(1,value)))
  end
end

local function frond(x0,x1,y1,x2,y2,x3,y3,n,w,sun)
  local sign=x3>x0 and 1 or -1
  local function at(t)
    local u=1-t
    return u^3*x0+3*t*u*u*x1+3*t*t*u*x2+t^3*x3,
           u^3*85+3*t*u*u*y1+3*t*t*u*y2+t^3*y3
  end
  -- Paired leaves fan forward off the curled spine.
  for i=n,1,-1 do
    for side=-1,1,2 do
      local t=.08+.87*(i+.18*side)/n
      local x,y=at(t)
      local a,b=at(t+.01)
      local dx,dy=a-x,b-y
      local len=math.sqrt(dx*dx+dy*dy)
      dx,dy=dx/len,dy/len
      local nx,ny=sign*dy,-sign*dx
      local r=w*math.sin(math.pi*t)^.64*(side==1 and .76 or 1)
      local value=math.floor(3+sun+6.5*t)-(side==1 and 0 or 1)
      -- Shadow, folded underside, then the narrow rim catching sunlight.
      for pass=1,2 do
        for j=0,32 do
          local u=j/32
          local bend=u*(1.55-.55*u)
          if side==1 then bend=bend*(1-.46*u*t) end
          local forward=u*(1.85-.92*u)
          local xx=x+r*(dx*forward+side*nx*bend+.19*side*u*u)
          local yy=y+r*(dy*forward+side*ny*bend+.66*u*u)
          local width=math.sin(math.pi*u)*math.min(2,r*.31)
          if pass==1 then
            if width>.5 then ink(xx+1,yy,value-3) end
            ink(xx,yy+1+width,value-5)
            ink(xx,yy+width,value-3)
            ink(xx,yy+width*.5,value-2)
          else
            ink(xx,yy,value+(u>.42 and 1 or 0))
            ink(xx,yy-width*.5,value)
            if u<.84 then
              ink(xx,yy-width,value+1)
              if width>.9 then ink(xx-.85,yy-width*.45,value+1) end
            end
          end
        end
      end
    end
  end
  for i=0,220 do
    local t=i/220
    local x,y=at(t)
    local value=math.floor(3+sun+6*t)
    ink(x+1,y+1,value-4)
    ink(x,y+1,value-3)
    ink(x,y,value)
  end
end

-- Short, shadowed growth at the water's edge.
for x=0,76 do
  for y=math.floor(56+x*.35+2*math.cos(x*.4)),82 do ink(x,y,1) end
end
frond(25,34,32,5,9,-14,31,11,10,-2)
frond(8,3,41,38,19,61,41,13,10,-2)
frond(37,48,57,79,42,103,78,11,9,-2)
frond(25,44,37,77,32,84,54,10,9,-1)
-- Three long blades above the flowers, the fourth dipping low over the water.
frond(16,25,48,9,12,-9,9,13,10,0)
frond(14,11,36,34,-8,55,11,14,10,2)
frond(16,21,51,59,-1,82,30,13,11,2)
frond(37,53,60,97,32,115,66,12,11,2)
-- Cropped leaves in deep teal shade close the corner.
frond(17,21,60,2,43,-17,48,9,8,-2)
frond(7,3,61,28,30,44,49,10,8,-1)
frond(9,3,65,-3,58,-14,60,7,7,-2)
frond(13,28,61,50,59,64,78,10,9,-3)
frond(3,14,66,21,68,31,76,6,6,-3)
return s
