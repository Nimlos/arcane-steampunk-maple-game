-- Use the study's variable-radius Catmull-Rom sweep, in continuous coordinates.
-- Bark is a set of tapered ribbons following the local normal.
local function branch(nodes)
  local samples={}
  sweep(nodes,function(x,y,r,i)
    if i%5==0 then samples[#samples+1]={x,y,r} end
  end)
  local function at(i) return samples[math.max(1,math.min(i,#samples))] end
  local function edge(i,v)
    local p,a,b=at(i),at(i-1),at(i+1)
    local dx,dy=b[1]-a[1],b[2]-a[2]
    local k=v*p[3]/math.max(.001,math.sqrt(dx*dx+dy*dy))
    return {p[1]+dy*k,p[2]-dx*k}
  end
  local function band(u,v,color,wave)
    local path={}
    for i=1,#samples do
      path[#path+1]=edge(i,u+wave*sin(.16*i+u*5))
    end
    for i=#samples,1,-1 do
      path[#path+1]=edge(i,v+wave*sin(.19*i+v*5))
    end
    c:poly(path,color)
  end
  for _,p in ipairs({samples[1],samples[#samples]}) do
    c:circle(p[1],p[2],p[3],ink,true)
    c:circle(p[1],p[2],p[3]*.87,shadow,true)
  end
  band(-1,1,ink,0)
  band(-.89,.9,shadow,0)
  band(-.42,.84,"leather_d",.07)
  band(.32,.78,bark,.09)
  band(.62,.73,oak,.05)
  for j=-2,3 do
    for i=1,#samples-2,14 do
      local a=i+noise(i,j)%6
      local b=math.min(#samples,a+3+noise(j,i)%9)
      if b>a then
        local v=j*.21+.08*sin(.13*i)
        local m=(a+b)//2
        c:poly({edge(a,v),edge(m,v+.07),edge(b,v-.08),edge(m,v-.03)},
               j==3 and honey or j>0 and oak or shadow)
      end
    end
  end
end
local function vein(nodes)
  local pts={}
  sweep(nodes,function(x,y,_,i)
    if i%6==0 then pts[#pts+1]={x,y} end
  end)
  local d={}
  for i,p in ipairs(pts) do d[i]=string.format("%.2f %.2f",p[1],p[2]) end
  local path="M"..table.concat(d," ")
  c:draw(path,violet,4)
  c:draw(path,iris,2.4)
  c:draw(path,lav,.95)
  for i=4,#pts,12 do
    local x,y=table.unpack(pts[i])
    c:poly({{x-1.6,y},{x,y-2},{x+1.6,y},{x,y+2}},pale)
  end
end
