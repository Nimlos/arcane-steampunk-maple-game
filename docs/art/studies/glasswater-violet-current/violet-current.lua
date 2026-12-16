-- Glasswater violet current: one transparent 960x260 environmental light study.
-- Side-on water light; origin (0,100), horizontal parallax 0.5.
-- Original vector geometry, never sampled from the concept. Static, fixed willow join.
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
local segments={
  {{365,61},{292,54},{473,50},{452,38}},
  {{452,38},{442,29},{374,30},{398,23}},
  {{398,23},{423,15},{529,21},{559,13}},
  {{559,13},{593,5},{629,8},{652,11}},
  {{652,11},{703,18},{731,7},{774,11}},
  {{774,11},{815,15},{851,14},{896,14}},
}
local path=curves.contour(segments,180)
local halo=s:cel("halo",1)
lighting.glow(halo,path,{{6,"air"},{4,"halo"},{2,"bloom"}})
-- Broad near bloom, with a smaller distant halo to retain the top margin.
local near=curves.contour({segments[1],segments[2]},180)
lighting.glow(halo,near,{{13,"air"},{10,"halo"},{5,"bloom"}})
local wash=s:cel("water-bloom",1)
for _,g in ipairs({{331,64,48},{362,69,39},{379,60,55},
 {403,55,48},{432,47,45},{441,42,38},{404,36,49},
 {375,29,53},{406,26,58},{455,27,45},{501,24,39},
 {557,20,36},{604,17,34},{664,21,42},{725,19,37},
 {786,22,32},{834,24,39},{877,25,32}}) do
 wash:fill(g[1],g[2],g[3],2,"air")
 wash:line(g[1]+4,g[2],g[1]+g[3]-5,g[2],"halo")
end
local reflections=s:cel("reflected-glints",1)
-- Reflections sit on horizontal water ripples rather than scattered airborne dots.
for _,g in ipairs({
  {331,61,17},{352,64,25},{339,68,10},{371,67,18},
  {361,72,13},{389,65,23},{397,69,9},{410,61,22},
  {351,66,13},{376,63,8},{394,58,18},{425,54,20},
  {435,57,13},{449,51,19},{463,47,12},{422,46,16},
  {407,41,12},{429,39,20},{378,33,16},{394,34,8},
  {448,49,6},{466,44,9},{434,35,12},{386,28,8},
  {410,20,7},{449,26,23},{478,24,12},{514,23,21},
  {550,21,5},{579,17,9},{614,16,6},{649,20,11},
  {689,20,7},{724,17,10},{765,18,8},{805,20,10},
  {844,21,6},{872,20,9},{890,23,11},{893,28,6},
}) do
  reflections:line(g[1],g[2],g[1]+g[3],g[2],"echo")
  reflections:line(g[1]+2,g[2]+2,g[1]+math.floor(g[3]/2),g[2]+2,"halo")
  if g[3]>=17 then
    reflections:line(g[1]+3,g[2],g[1]+7,g[2],"crest")
  end
end
local ribbons=s:cel("ribbons",1)
-- Two fine banks widen the near bend; both converge before the distant willow.
for _,offset in ipairs({-4,4}) do
  local bank={}
  for _,p in ipairs(path) do
    local taper=math.max(0,math.min(1,(570-p[1])/160))
    bank[#bank+1]={p[1]+offset*taper,p[2]+offset*taper*.6}
  end
  -- Break side ripples so the core remains the only continuous filament.
  for i=2,#bank do
    if i%43<18 and bank[i][1]<565 then
      ribbons:line(bank[i-1][1],bank[i-1][2],bank[i][1],bank[i][2],"far")
    end
  end
end
local core=s:cel("current-core",1)
core:path(path,"violet",false)
-- Intermittent upper-left crests leave violet visible between luminous glints.
for i=1,3 do
  local q=segments[i]
  local points=curves.cubic(q[1],q[2],q[3],q[4],180)
  for j=12,#points-12 do
    if j%49<27 then core:px(points[j][1],points[j][2],"crest") end
  end
end
for _,g in ipairs({{353,56,7},{405,49,8},{452,38,4},{400,23,5},{529,18,4},{895,14,2}}) do
  core:line(g[1],g[2],g[1]+g[3],g[2],"spark")
end
s:duration(1000)
s:tag("static",1,1)
return s
