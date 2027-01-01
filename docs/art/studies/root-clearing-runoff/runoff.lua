-- N08/B/H2. Crown water at 1x in the middle view, above the root at (64,0).
-- Keep the dark hollow clear. The inlet and vertical curtains are separate.
local motion = require("arcane.motion")
local palette = {table.unpack((require("palette")))}
for i,hex in ipairs({"#4db9e341","#67e5fd82","#2097bfaf","#39bad5dd",
                     "#52d2e6","#79e9f2","#a4f5f8","#d2ffff","#fcffff"}) do
  palette[#palette+1] = {"wash"..i,hex}
end
local s = px.sprite{w=640,h=180,palette=palette}
local sin, min, max = math.sin, math.min, math.max
local function round(x) return math.floor(x+.5) end
local function ink(v) return "wash"..min(9,max(1,round(v))) end

-- Middle-view x, exposed crest y, contact with bark y. The left stream
-- leaves the fork in the sun. The right stream fans over the far knee.
local left = {
  {342,33,52},{330,32,42},{316,31,34},{301,32,37},{288,34,41},
  {273,34,37},{261,35,38},{245,37,43},{225,46,50},{210,49,55},
  {197,55,60},{179,65,72},{163,71,82},{150,76,87},{134,80,92},
  {118,86,100},{107,92,108},{99,97,117},{92,103,127},{86,110,141},
  {80,118,149},{74,128,154},{70,137,156},{65,152,159}
}
local right = {
  {342,33,52},{354,35,49},{365,34,47},{378,35,42},{396,36,39},
  {410,37,41},{424,41,46},{442,44,48},{461,49,54},{477,55,63},
  {490,60,74},{503,63,84},{516,66,91},{530,71,96},{542,78,100},
  {553,87,104},{563,97,109},{576,108,112}
}
local function draw(frame,t)
  local c = s:cel("runoff",frame):clear()
  local a = t*2*math.pi
  local function spill(points,dir)
    local wet = {}
    local function step(x,crest,bed)
      local d = math.abs(x-342)
      local exit = dir<0 and (98-x)/33 or (x-537)/39
      local surge = sin(.182*d-a*2)+.55*sin(.41*d-3*a+dir)
      local lip = round(crest-.74*surge-.32*sin(x*1.6-a))
      wet[x] = lip
      local foot = round(bed+.5*sin(.28*d-2*a))
      local width = max(1,foot-lip)
      -- Long folds catch light along the current. Stretch their spacing
      -- over the drop and tear openings between them just beyond the lip.
      for y=lip,foot do
        local v = (y-lip)/width
        local fold = sin(21*v+.064*d+1.3*sin(.11*d+v*5-a))
        local glint = sin(.17*d+6*v-2*a)+.52*sin(.39*d-3*a-8*v)
        local shade = 6.1-.48*dir-1.6*v+fold+glint
        if y==lip then shade = 8.3+surge end
        if y==foot then shade = 3.2+glint end
        if v<.6 and glint>.7 and fold>.42 then shade = 9 end
        if d<25 then shade = shade+(1-d/25)*(1.55+sin(25*v+d*.28-2*a)) end
        if exit>0 then shade = shade-4*exit end
        if exit<.25 or .55+.38*fold+.19*glint>exit then
          c:px(x,y,ink(shade))
        end
      end
      if surge>.87 and exit<.55 then
        c:px(x,lip-1,ink(6.6+surge))
        if surge>1.3 then c:px(x,lip-2,ink(8)) end
      end
    end
    for i=1,#points-1 do
      local p,q = points[i],points[i+1]
      for x=p[1],q[1]-dir,dir do
        local u = (x-p[1])/(q[1]-p[1])
        step(x,p[2]+(q[2]-p[2])*u,p[3]+(q[3]-p[3])*u)
      end
    end
    -- Short arcs from the impact, eddies and two ragged ends.
    local stations = dir<0 and {332,323,314,285,238,188,155,116,100,89,82,77}
                            or {351,360,374,409,463,488,521,543,555,562}
    for i,x in ipairs(stations) do
      for j=1,(i<4 or i>#stations-3) and 8 or 5 do
        local u = (t*(j%2+1)+.38*j+.21*i)%1
        local dx = 7+(i*3+j*5)%11
        local rise = (i<4 and 7 or 2)+(i*j+3*j)%5
        local fall = i>#stations-3 and 21 or 3
        local xx = x+dir*round(dx*u)
        local yy = round(wet[x]-4*rise*u*(1-u)+fall*u*u)
        c:px(xx,yy,ink(3+6*motion.pulse(u)))
        if j==2 and u>.24 and u<.73 then c:px(xx-dir,yy+1,ink(7)) end
      end
    end
  end
  spill(left,-1)
  spill(right,1)
end
draw(1,0)
motion.loop(s,"Loop",12,200,draw)
return s
