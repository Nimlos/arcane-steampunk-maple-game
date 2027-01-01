-- Reef strand. A continuous side-on coral limestone path with clear arches.
-- 640 x 118, offset (0,248). Repeat on x. Sun catches the dry bone-white cap.
local palette={table.unpack((require("palette")))}
local function ramp(name,shades)
  local r={}
  for i,hex in ipairs(shades) do
    r[i]=name..i
    palette[#palette+1]={r[i],hex}
  end
  return r
end
local bone=ramp("limestone",{"#573f52","#875759","#b47c73","#d49c90","#e3bba4",
                             "#f6d2b5","#ffe8c7","#fff6db","#fffdeb"})
local tide=ramp("tide",{"#273957","#315264","#437173","#62887a","#92a688","#c4c49b","#f1dfae"})
local pink=ramp("fan",{"#823850","#c44457","#f36768","#ff9782","#ffceab","#fff6db"})
local w,h=640,118
local s=px.sprite{w=w,h=h,palette=palette}
local c=s:layer("Reef strand")
local floor,sin,abs,sqrt,min,max=math.floor,math.sin,math.abs,math.sqrt,math.min,math.max
local pixels={}
local function draw(x,y,r,t)
  if y>=0 and y<h then pixels[y*w+x%w]=r[max(1,min(#r,floor(t+.5)))] end
end
local function hash(x,y)
  return (sin(x*14.37+y*78.23)*7382.3)%1
end
-- Stone grain on grids that divide the repeat exactly.
local function grain(x,y,k)
  local u,v=x/k,y/k
  local i,j=floor(u),floor(v)
  u,v=u-i,v-j
  local a,b=i%(w/k),(i+1)%(w/k)
  return (hash(a,j)*(1-u)+hash(b,j)*u)*(1-v)
       + (hash(a,j+1)*(1-u)+hash(b,j+1)*u)*v-.5
end
-- Openings worn through the near and far sides of one shelf.
local arches={{6,58,47,34},{151,79,86,55},{320,65,56,35},{473,86,83,62},{598,59,32,28}}
local function opening(x,y)
  local d=-200
  for _,a in ipairs(arches) do
    local u=((x-a[1]+320)%640-320)/a[3]
    local v=(y-a[2])/a[4]
    d=max(d,(1-sqrt(u*u+v*v))*a[4])
  end
  return d
end
for x=0,w-1 do
  local lip=13+grain(x,99,16)*5+grain(x,25,4)*2
  for y=8,h-1 do
    local large=grain(x,y,16)
    local facet=grain(x,y,5)
    local grit=grain(x,y,2)
    local u=x+large*16+facet*6+grit*2
    local v=y+grain(x,111+y,20)*22+grain(x,71+y,8)*9+grit*3
    local d=opening(u,v)
    local t=5.8+large*2.7+facet*2+grit*1.6
    if y<=lip then
      t=8.5+large*2+grit
      if y==8 then t=9
      elseif lip-y<1.1 then t=4.2+facet*3
      elseif grain(x,y*4,8)<-.23 then t=t-1.6 end
      draw(x,y,bone,t)
    elseif d<0 or y<18 then
      local rel=opening(u-1,v-1)-d
      if d>-1.2 then t=2.2+rel
      elseif d>-4 then t=t+rel*1.9
      elseif d>-8 then t=t+rel*.8 end
      if y-lip<2 then t=t-2.2 end
      if y-lip<5 then t=t-.7 end
      -- Pitted chalk. Tiny cavities catch light along the lower rim.
      local pit=grain(u,v+30,8)*.8+facet*.5+grit*.28
      if d<-2 and pit<-.19 then
        local low=grain(u,v+28,8)*.8+facet*.5+grit*.28
        if low<pit and pit>-.25 then t=t+1.6
        else t=t-2.3+(pit+.23)*10 end
      end
      draw(x,y,bone,t)
    elseif opening(u+7,v-9)<1 or opening(u*2+67,v-8)<-11 then
      draw(x,y,tide,t-3.1+min(2,d/7)+min(0,(y-55)/15))
    end
  end
end

-- Small staghorn colonies on the broken shoulders of the arches. Each
-- branch has a shadow side and a blanched growing tip.
local function fan(x,y,k,lean,shade)
  local function branch(points,radius,tip)
    for i=1,#points-2,2 do
      local a,b=points[i],points[i+1]
      local dx,dy=points[i+2]-a,points[i+3]-b
      local steps=math.ceil(max(abs(dx),abs(dy))*k*1.6)
      for j=0,steps do
        local f=j/steps
        local rise=(b+dy*f)*k
        local xx=floor(x+(a+dx*f)*k+rise*lean+.5)
        local yy=floor(y-rise+.5)
        local size=radius*k*(1-.5*(i-1+2*f)/(#points-2))
        local r=max(1,floor(size+.4))
        for v=-r,r do for u=-r,r do
          if u*u+v*v<=r*r+.5 then
            local light=2.8+shade-(u+v*.45)*1.6/r
            if tip and i==#points-3 and f>.72 then light=light+1.6 end
            if u==r then light=1+shade end
            if v==r and not tip then light=1+shade end
            draw(xx+u,yy+v,pink,light)
          end
        end end
      end
    end
  end
  branch({0,0,-6,9,-14,13,-16,20},3,true)
  branch({-12,12,-19,14,-22,17},2,true)
  branch({-6,9,-8,17,-7,22,-9,25},2.4,true)
  branch({0,0,6,9,13,12,16,19,15,23},3.4,true)
  branch({12,12,20,14,23,19},2.5,true)
  branch({6,9,8,16,6,21,8,26},2.3,true)
  branch({0,-1,-1,7,2,15,-1,22,1,29},3.6,true)
  branch({1,14,-5,19,-6,23},2,true)
  branch({0,22,4,26,4,30},1.6,true)
end
for _,a in ipairs({
  {4,87,.66,-.12,-.45},{34,93,1.04,-.24,.2},{67,106,.81,.33,.15},
  {101,114,.62,-.13,-.45},{190,118,.86,.27,-.55},{216,112,1.1,.4,.15},
  {280,88,.71,.18,-.3},{340,102,.6,-.3,-.6},{357,101,.93,-.16,.2},
  {427,118,.65,-.33,-.45},{520,114,.94,.13,.1},{570,84,.63,.36,-.4},
  {600,80,1.19,.02,.15}
}) do fan(table.unpack(a)) end

-- Low shelves occlude the roots. A few dark overhangs face the water.
for _,a in ipairs({
  {12,88,41},{63,105,24},{99,114,18},{206,111,33},{287,88,19},
  {347,101,32},{431,116,22},{527,114,31},{597,81,39}
}) do
  for i=-a[3],a[3] do
    local x=a[1]+i
    local edge=sqrt(1-(i/a[3])^2)
    local top=floor(a[2]+(1-edge)*11+grain(x,26,8)*6+grain(x,7,2)*2)
    for y=top,h-1 do
      local d=y-top
      local t=grain(x,y,5)*2+grain(x,y,2)*1.5-i/a[3]
      if d<edge*3 then draw(x,y,bone,7.8+t)
      elseif d<edge*9 then draw(x,y,bone,5.3+t)
      elseif d<edge*14 then draw(x,y,bone,3.8+t)
      elseif d<edge*24 then draw(x,y,tide,2.4+t) end
    end
  end
end

-- Keep the eroded edges attached to the cap or the foot of the reef.
local queue={}
local function visit(x,y)
  local i=y*w+x%w
  if pixels[i] then
    c:px(x%w,y,pixels[i])
    pixels[i]=nil
    queue[#queue+1]=i
  end
end
for x=0,w-1 do visit(x,8) visit(x,h-1) end
for _,i in ipairs(queue) do
  local x,y=i%w,floor(i/w)
  visit(x-1,y) visit(x+1,y) visit(x,y-1) visit(x,y+1)
end
return s
