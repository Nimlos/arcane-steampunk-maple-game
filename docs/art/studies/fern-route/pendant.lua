-- Fern Pools, 184 x 162, side view. A sunlit hanging fern below the canopy.
local palette={table.unpack((require("palette")))}
for i,hex in ipairs({"#201d46","#0c334b","#004941","#006b54","#009677",
                     "#44ae36","#86c522","#bce018","#e4f32a","#fff763","#ffffb3"}) do
  palette[#palette+1]={"fern"..i,hex}
end
local s=px.sprite{w=184,h=162,palette=palette}
local round=function(n) return math.floor(n+.5) end
local function color(v) return "fern"..math.max(1,math.min(11,math.floor(v))) end

local function frond(c,angle,lag,x1,y1,x2,y2,x3,y3,pairs,span,sun,curl)
  -- A delayed ripple travels from the fixed crown to each free end.
  local function at(t)
    local u=1-t
    local x=92*u^3+3*x1*t*u*u+3*x2*t*t*u+x3*t^3
    local y=3*y1*t*u*u+3*y2*t*t*u+y3*t^3
    return x+4*t*t*math.sin(angle-lag-1.6*t), y
  end
  for i=pairs,1,-1 do
    for side=-1,1,2 do
      local t=.08+.88*(i-.5+.17*side)/pairs
      local x,y=at(t)
      local u=1-t
      local dx=(x1-92)*u*u+2*(x2-x1)*t*u+(x3-x2)*t*t
      local dy=y1*u*u+2*(y2-y1)*t*u+(y3-y2)*t*t
      local len=math.sqrt(dx*dx+dy*dy)
      dx,dy=dx/len,dy/len
      local r=span*math.sin(math.pi*t)^.68*(.96+.1*math.sin(5*i+side))
      local light=sun+math.floor(4*t+.45*math.sin(i+side))-(side==1 and 1 or 0)
      -- A leaflet flares sideways, then its sharp tip bows under gravity.
      for pass=1,3 do
        for j=0,48 do
          local v=j/48
          local wing=side*v*(1.64-.68*v)
          local forward=v*(.23+.46*v)
          local xx=round(x+r*(dx*forward+dy*wing))
          local yy=round(y+r*(dy*forward-dx*wing+.47*v*v))
          local w=round(math.min(2.6,.18*r)*math.sin(math.pi*v^.8))
          if pass==1 then
            c:fill(xx-w+1,yy-w+1,w*2+1,w*2+1,color(light-4))
          elseif pass==2 then
            c:fill(xx-w,yy-w,w*2+1,w*2+1,color(light-2))
          else
            local value=light+(v>.45 and 1 or 0)
            c:fill(xx-w,yy-w,w+1,w+1,color(value))
            if v>.2 and v<.65 then c:px(xx-w,yy-w,color(value+1)) end
          end
        end
      end
    end
  end
  -- The central rib continues into an unfurling spiral on the longest frond.
  local path={}
  for i=0,240 do
    local x,y=at(i/240)
    path[#path+1]={round(x),round(y),sun+4*i/240+math.max(0,i-205)/18}
  end
  if curl then
    local x,y=at(1)
    for i=1,140 do
      local a=i*math.pi/62
      local r=12-10*i/140
      path[#path+1]={round(x-12+r*math.cos(a)),round(y+r*math.sin(a)),8+math.cos(a+2.3)}
    end
  end
  for pass=1,3 do
    for j,point in ipairs(path) do
      local x,y,v=table.unpack(point)
      if not curl and j>223 then
        if pass==1 then c:fill(x,y,2,2,color(v-4))
        elseif pass==3 then c:px(x,y,color(v)) end
      elseif pass==1 then c:fill(x-1,y-1,4,4,color(v-5))
      elseif pass==2 then c:fill(x-1,y-1,3,3,color(v-2))
      else c:px(x-1,y-1,color(v+2)) end
    end
  end
end

for i=1,12 do
  if i>1 then s:dup_frame(1) end
  s:duration(i,200)
  local c=s:cel("Fronds",i):clear()
  local angle=(i-1)*math.pi/6
  frond(c,angle, .4,119,50, 93,65,112, 93,11,11,1)
  frond(c,angle,-.7, 68,16, 15,21, 11, 67,12,14,4)
  frond(c,angle, .7,134, 5,176,27,171, 83,14,14,3)
  frond(c,angle,-.2, 50,35, 29,72, 43,103,13,16,5)
  frond(c,angle, .3,105,38,151,78,129,119,15,16,4)
  frond(c,angle,  0, 62,57, 91,97, 91,147,17,18,5,true)
end
return s
