-- Central Station lift. Overlay the concourse at (424,160), behind the mechanic.
-- The two pulls advance the eight-spoke wheel by a quarter turn in six seconds.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"edge","#4A2636"},{"bronze","#813F2B"},{"copper","#B66330"},
  {"honey","#EA923D"},{"gold","#FFC45A"},{"cream","#FFE493"},{"sun","#FFFFDE"},
  {"violet1","#381750"},{"violet4","#D06AFF"},{"violet5","#F4ABFF"},{"violet6","#FFE1FF"},
}) do p[#p+1]=v end
for i=1,10 do
  p[#p+1]={"light"..i,string.format("#FFFFE2%02X",25*i)}
  p[#p+1]={"steam"..i,string.format("#FFE9B9%02X",15*i)}
  p[#p+1]={"shade"..i,string.format("#FFB3A1%02X",12*i)}
end
local s=px.sprite{w=80,h=96,palette=p}
local function round(x) return math.floor(x+.5) end

local function wheel(c,angle)
  local x,y=28,75
  c:circle(x,y,13,"edge",true)
  c:circle(x,y,12,"gold",true)
  c:circle(x,y,11,"bronze",true)
  c:circle(x,y,9,"violet1",true)
  for j=0,7 do
    local a=math.rad(j*45-angle)
    local dx,dy=math.cos(a),math.sin(a)
    c:line(x,y,x+round(10*dx),y+round(10*dy),"honey")
    -- Four identical brass lugs register both half-steps and the loop seam.
    if j%2==0 then
      local u,v=x+round(11*dx),y+round(11*dy)
      c:fill(u-1,v-1,3,3,"honey")
      c:fill(u-1,v-1,2,2,"cream")
      c:px(u-1,v-1,"sun")
      c:px(u+1,v+1,"copper")
    end
  end
  c:circle(x,y,4,"edge",true)
  c:circle(x,y,3,"honey",true)
  c:circle(x,y,2,"gold",true)
  c:px(x,y-3,"sun")
end

local function vent(c,age)
  -- A short elbow seated in the existing brass collar at (458,196).
  c:grid(21,31,{
    "#######....",
    "#*===+#....",
    "##---##....",
    ".#*+b#.....",
    ".#*+b######",
    ".#*=+++++++",
    ".##--bbb---",
    "..#########",
  },{["#"]="edge",["*"]="cream",["="]="gold",["+"]="honey",["-"]="copper",b="bronze"})
  -- A reflected glint runs up the liquid under the fitting after each pull.
  for i=0,5 do
    local y=54-2*age+i
    if y>=44 and y<=54 then
      c:px(35,y,i<2 and "violet5" or "violet4")
      if i==1 then c:fill(34,y,3,1,"violet6") end
    end
  end
end

-- Two rolls peel away from the jet in opposite directions. A lit curl
-- winds into each cloud as the sun catches its upper edge.
local function roll(c,t,dir,size)
  if t<0 or t>13 then return end
  local x=24+dir*round(t*.85)
  local y=28-math.min(2*t,7)-t
  local r=round(size*math.min(7,2+t*.9))
  local k=math.min(10,14-t)
  local function puff(u,v,b)
    c:circle(u,v+1,b,"shade"..k,true)
    c:circle(u,v,b,"steam"..k,true)
  end
  puff(x,y,r)
  puff(x+dir*round(.8*r),y+round(.3*r),round(.6*r))
  puff(x-dir*round(.55*r),y+round(.65*r),round(.65*r))
  local u,v=x+dir*r,y
  for i=1,20 do
    local a=math.min(1,t/7+.25)*i*.38
    local b=r*(1-.038*i)
    local h,j=x+dir*round(b*math.cos(a)),y-round(b*math.sin(a))
    c:line(u,v,h,j,"light"..k)
    u,v=h,j
  end
end

local pull={5,13,23,34,41,45}
for f=0,59 do
  local c=s:cel("valve",f+1)
  local first=f<28
  local t=f-(first and 10 or 28)
  wheel(c,(first and 0 or 45)+(t<0 and 0 or pull[math.min(6,t+1)]))
  vent(c,t-4)
  local age=f-34
  if age>=0 and age<17 then
    if age<6 then
      c:fill(23,28,3,3,"steam"..(10-age))
      c:fill(22,27,5,3,"steam"..(10-age))
      c:line(23,30,22,25,"light"..(10-age))
    end
    roll(c,age,-1,1)
    roll(c,age-3,1,.75)
  end
  s:duration(f+1,100)
end
s:tag("Valve",1,60)
return s
