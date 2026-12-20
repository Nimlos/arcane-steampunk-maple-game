-- Glasswater violet current: one transparent 960x260 environmental light study.
-- Side-on water light; origin (0,100), horizontal parallax 0.5.
-- Study-local RGBA light, following the shared lighting helper's study convention.
-- Extend a copy; the shared master palette remains unchanged.
local palette={}
for _,v in ipairs(require("palette")) do palette[#palette+1]={v[1],v[2]} end
for _,v in ipairs({
  {"air", "#984BFF18"}, {"halo", "#A560FF38"},
  {"bloom", "#B45FFF68"}, {"violet", "#CB82F5B0"},
  {"crest", "#E5A8FFCC"}, {"spark", "#FFF0FFE0"},
  {"echo", "#D79BFF90"}, {"far", "#CB82F578"},
}) do palette[#palette+1]=v end
local s = px.sprite{w=960,h=260,palette=palette}
local curves=require("arcane.curves")
local lighting=require("arcane.lighting")
local motion=require("arcane.motion")
-- Trace from the near eddy to the willow. Measure distance in pixels so
-- the crests keep their speed through tight turns and long straights.
local path=curves.contour({
  {{367,43},{293,38},{480,39},{452,31}},
  {{452,31},{426,24},{366,26},{398,19}},
  {{398,19},{423,13},{529,21},{559,13}},
  {{559,13},{593,5},{629,8},{652,11}},
  {{652,11},{703,18},{731,7},{774,11}},
  {{774,11},{815,15},{851,14},{896,14}},
},180)
local distance={0}
for i=2,#path do
  local p,q=path[i],path[i-1]
  distance[i]=distance[i-1]+math.sqrt((p[1]-q[1])^2+(p[2]-q[2])^2)
end

-- Keep the surrounding light steady while finer filaments move within it.
local halo=s:cel("halo",1)
lighting.glow(halo,path,{{6,"air"},{4,"halo"},{2,"bloom"}})
local near={}
for _,p in ipairs(path) do
  if p[1]<480 then near[#near+1]=p end
end
lighting.glow(halo,near,{{9,"air"},{6,"halo"},{3,"bloom"}})

local ripples={
  {332,44,15},{354,46,24},{341,48,10},{378,48,13},{390,43,20},
  {411,40,17},{436,39,12},{449,35,19},{463,32,12},{419,32,16},
  {406,29,12},{429,27,19},{378,25,16},{394,29,8},{385,16,8},
  {410,21,7},{449,24,23},{478,22,12},{514,23,21},{550,21,5},
  {579,17,9},{614,16,6},{649,20,11},{689,20,7},{724,17,10},
  {765,18,8},{805,20,10},{844,21,6},{872,20,9},{890,23,11},
}
-- Tie the scattered reflections to the passing front on their own bend.
-- A reflected filament opens just after the core glints nearest its centre.
for _,g in ipairs(ripples) do
  local best=math.huge
  for i,q in ipairs(path) do
    local d=(q[1]-g[1]-g[3]/2)^2+(q[2]-g[2])^2
    if d<best then
      g.phase=distance[i]/76
      g.delay=(1+math.min(2,math.abs(q[2]-g[2])/4))/16
      best=d
    end
  end
end
local function draw(frame,t)
  local water=s:cel("reflections",frame):clear()
  for i,g in ipairs(ripples) do
    local phase=t+g.phase-g.delay
    local glint=motion.pulse(phase+.5)
    local length=math.floor(g[3]*(0.32+0.68*glint))
    local x=g[1]+(g[3]-length)//2-motion.bob(phase,2)
    local y=g[2]
    water:fill(x-3,y,length+6,1,"halo")
    water:fill(x,y,length,1,"echo")
    water:fill(x+2,y+2,length//2,1,"halo")
    if length>=14 and glint>.8 then
      water:fill(x+3,y,math.floor(4*(glint-.75)*length/4),1,"crest")
    end
  end

  local core=s:cel("current",frame):clear()
  local prevX,prevY
  for i,p in ipairs(path) do
    -- Increasing phase carries the light from the root towards the viewer.
    local phase=distance[i]/76+t
    local swell=math.sin(2*math.pi*phase)
    local taper=math.min(1,(896-p[1])/50)
    local y=p[2]+math.floor(0.5+taper*swell)
    local x=p[1]
    if x<565 then
      local gap=math.floor(0.5+(3+swell)*math.min(1,(565-x)/90))
      if gap>1 then
        if phase%1<0.44 then core:px(x-gap,y-gap,"echo") end
        if (phase+0.4)%1<0.38 then core:px(x+gap,y+gap,"far") end
      end
    end
    local light=phase%1
    local col="violet"
    if light<0.30 and x<884 then col="crest" end
    if light<(x<480 and .094 or .045) and x<884 then col="spark" end
    -- A short moving shoulder makes the direction legible at native scale.
    if light<0.155 and x<884 then
      water:px(x,y-1,"crest")
      water:px(x,y+1,"violet")
    end
    if prevX then core:line(prevX,prevY,x,y,col) else core:px(x,y,col) end
    prevX,prevY=x,y
  end
  core:line(894,14,896,14,"spark")
end
draw(1,0)
motion.loop(s,"VioletCurrent",16,125,draw)
return s
