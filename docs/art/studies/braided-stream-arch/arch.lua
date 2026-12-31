-- Braided Stream, 460 x 224. Water-worn limestone, seen from the gravel bars.
-- The two arches, their common spine and the wave crest share one silhouette.
local palette = {table.unpack((require("palette")))}
local function ramp(name, colours)
  for i, colour in ipairs(colours) do
    palette[#palette+1] = {name..i, "#"..colour}
  end
end
ramp("slate", {"273b4d","324e60","436276","54788a","72939e","91acae","b3c5bf","dbdaca","f8ecd0","fff7ce"})
ramp("ochre", {"3c444b","575757","756757","927655","b08756","cba066","e5bb79","f4d395","fff1b7","fff9df"})
ramp("moss", {"1c4340","295544","426434","63812f","8da32e","b7c938","d9df45","fcf385","fffdbc"})
ramp("bloom", {"503f79","8074bd","c0a3ef","ffcef5"})
local s = px.sprite{w=460, h=224, palette=palette}
local c = s:layer("Stone")
local sin, floor, min, max = math.sin, math.floor, math.min, math.max
local function round(n) return floor(n+.5) end
local function tone(k) return min(10,max(1,round(k))) end
local function hash(x,y)
  local v = (x*0x38deed13+y*0x65fe5671+0x798bb09a)&0xffffffff
  v = ((v~(v>>16))*0x5bd1e995)&0xffffffff
  return ((v~(v>>14))%173)/173
end
-- Control points are in the painting's coordinate system.
local function X(x) return (x-240)*.37 end
local function Y(y) return (y-29)*.37 end
local function curve(a,b,d,e,t)
  return b+t*.5*((d-a)+t*((2*a-5*b+4*d-e)+t*(3*(b-d)+e-a)))
end

-- Sweep between the outside and inside contours of each fold. A row gives
-- both points, then five light levels running across the exposed face.
local function fold(rows, seed)
  local field = {}
  local distance = seed
  for i=1,#rows-1 do
    local a,b,d,e = rows[max(i-1,1)],rows[i],rows[i+1],rows[min(i+2,#rows)]
    local function length(j) return .37*math.sqrt((b[j]-d[j])^2+(b[j+1]-d[j+1])^2) end
    local steps = math.ceil(max(length(1),length(3))*3)
    for j=0,steps-1 do
      local function p(k) return curve(a[k],b[k],d[k],e[k],j/steps) end
      local x,y = X(p(1)),Y(p(2))
      local dx,dy = X(p(3))-x,Y(p(4))-y
      local w = math.sqrt(dx*dx+dy*dy)
      local size = math.ceil(2*w)
      local levels = {p(5),p(6),p(7),p(8),p(9)}
      for k=0,size do
        local v = k/size
        local index = round(y+dy*v)*460+round(x+dx*v)
        field[index] = {v,w,distance,levels}
      end
      distance = distance + (length(1)+length(3))*.5/steps
    end
  end
  for index,point in pairs(field) do
    local x,y = index%460,index//460
    local v,w,u,levels = table.unpack(point)
    local cluster = hash(x//3,y//2)-.5
    local grit = hash(x,y)-.5
    local warp = sin(u*.082+6*v)+.54*sin(.26*u-9*v)+.21*sin(.44*u+10*v)
    local bed = v*(w*.14+18)+warp+.36*cluster+.18*grit
    local vein = sin(1.34*bed)+.45*sin(3.35*bed+.2*sin(u*.4))
    local chips = sin(u*.32+bed*1.1)+sin(u*.52-bed*.75)+cluster
    local z = max(0,min(3.999,4*v+warp*.18))
    local j = 1+floor(z)
    local l = levels[j]+(levels[j+1]-levels[j])*(z-j+1)
    local light = l + .52*vein + .4*cluster + .3*grit
    if vein<-.97 then light=light-.75 end
    if chips>1.38 then light=light+.85 elseif chips< -1.36 then light=light-.6 end
    if (v*w<.85 and l>6) or ((1-v)*w<1 and l>7) then light=light+1 end
    local mineral = sin(.59*bed+1.5*sin(u*.057))+.42*vein
    local gold = (v>.78 and l>3.7) or (mineral>.65 and l>5.5) or l>8.6
    c:px(x,y,(gold and "ochre" or "slate")..tone(light))
  end
end

-- Town window. Warm reflected light catches its far inner wall.
fold({
  {323,560,657,547, 3,5,4,4,4},
  {402,456,617,452, 3,6,4,6,8},
  {465,345,606,383, 5,6,4,7,10},
  {541,302,638,336, 6,5,4,5,8},
  {632,250,689,306, 6,6,5,3,5},
  {718,237,736,307, 7,7,5,2,4},
  {801,202,758,330, 6,6,4,2,3},
  {882,255,721,375, 6,5,4,3,2},
  {832,398,633,427, 5,5,3,2,3}
},12)

-- Recess below the crest. Its lowest edge disappears behind the near arch.
fold({
  {758,478,1230,399, 2,4,3,5,9},
  {875,325,1165,317, 2,2,4,6,10},
  {1008,231,1168,253, 2,2,3,5,9},
  {1108,161,1210,210, 3,2,3,4,6},
  {1194,102,1261,202, 3,3,3,4,5},
  {1308,115,1290,215, 3,2,3,4,5},
  {1332,206,1297,238, 2,3,4,4,4}
},72)

-- Main rib winds clockwise and then hooks back under itself.
fold({
  {257,564,760,583, 4,5,4,3,4},
  {340,475,737,516, 5,6,5,3,3},
  {566,432,803,453, 4,5,6,4,2},
  {675,406,924,343, 4,6,7,6,3},
  {758,352,1001,297, 5,7,8,7,7},
  {797,289,1050,229, 5,7,7,7,6},
  {787,220,1122,190, 6,6,7,8,4},
  {884,136,1199,162, 6,7,8,7,3},
  {1059,65,1239,151, 6,8,7,6,2},
  {1200,54,1271,161, 6,8,8,6,2},
  {1307,85,1291,187, 9,8,7,4,2},
  {1364,147,1298,217, 10,9,6,3,3},
  {1376,213,1296,239, 9,8,5,3,4},
  {1351,257,1294,247, 9,7,5,3,4},
  {1318,275,1295,241, 7,6,4,4,5},
  {1291,266,1290,240, 6,5,5,5,5},
  {1284,249,1286,243, 4,5,5,5,6}
},130)

-- Lower span, chiselled into the same strata. Sun grazes the crown.
fold({
  {569,569,972,575, 3,5,7,5,8},
  {750,491,962,526, 4,7,7,5,9},
  {842,428,994,472, 4,7,7,5,7},
  {952,372,1047,436, 6,8,7,4,4},
  {1056,351,1100,437, 7,8,6,4,4},
  {1174,380,1139,474, 9,6,5,4,3},
  {1256,406,1141,515, 8,6,5,6,3},
  {1301,464,1100,551, 9,7,4,5,3},
  {1434,567,1050,568, 6,5,4,3,3}
},18)

-- The wet lips of individual beds pick up sharp, broken seams of light.
local function seam(colour,points)
  local path = {}
  for i=1,#points,2 do path[#path+1]={points[i],points[i+1]} end
  c:path(path,colour)
end
seam("ochre9",{185,132,205,118,227,108,239,105,254,98,263,91})
seam("slate3",{166,151,179,143,189,136,208,126,217,119,229,114})
seam("ochre10",{229,102,243,95,250,89,255,81})
seam("ochre9",{261,76,275,65,283,61,299,55})
seam("slate4",{208,120,216,114,221,113,232,108})
seam("slate4",{263,94,274,81,277,73})
seam("ochre9",{217,168,224,159,230,154,245,145,258,139,269,133})
seam("ochre9",{279,131,295,126,314,125,325,128})
seam("slate3",{260,155,268,149,276,147,293,138})
seam("ochre9",{373,26,386,30,397,37,405,46})
seam("ochre10",{409,45,413,52,416,61,416,71,414,76})
seam("ochre8",{390,85,395,88,402,88,408,85})
seam("slate2",{330,63,341,56,356,51,369,50})
seam("slate3",{78,150,99,145,116,143,138,143})

local function moss(k) return "moss"..min(9,max(1,round(k))) end
-- The trailing fronds sit in the shade cast by the cushion above them.
local function fringe(x,y,length,light)
  for t=0,length do
    local u = x+round(sin(t*.31+x)*.75)
    if t<length-3 then c:px(u+2,y+t,"moss1") end
    c:px(u,y+t,moss(light-2+hash(x,t)))
    if t%3==0 and t<length-1 then
      c:line(u-1,y+t-1,u,y+t+1,moss(light+.5))
      c:px(u+1,y+t-1,moss(light-1))
    end
  end
end
local function cushion(x,y,r,light)
  local h = max(2,round(r*.6))
  for j=-h,h do
    for i=-r,r do
      local u,v = x+i,y+j
      local grain = hash(u,v)
      local d = (i/r)^2+(j/h)^2
      if d < 1+(grain-.5)*.49 then
        local blade = hash((u+v//3)//2,v//2)
        local k = light-.7*i/r-1.6*j/h+1.1*(blade-.6)+1.4*(grain-.5)-d
        if j<=1-h and i<=1 then k=k+1.3 end
        c:px(u,v,moss(k))
      end
    end
  end
end
local function carpet(points)
  for i=1,#points-1 do
    local a,b = points[i],points[i+1]
    local n = math.ceil(math.sqrt((a[1]-b[1])^2+(a[2]-b[2])^2)/3)
    for j=0,n-1 do
      local function p(k) return a[k]+(b[k]-a[k])*j/n end
      local x = round(p(1))
      local y = round(p(2)+1.6*sin(x*.32)+hash(x,4))
      local r = round(p(3)+2*hash(x,1)-1)
      local light = p(4)+sin(.24*x)*.6
      if hash(x,2)>.65 then fringe(x,y,round(r*(1+hash(x,8))),light-1) end
      cushion(x,y+2,r,light-1.5)
      cushion(x-1,y-1,r-1,light)
    end
  end
end

-- Crown divided into front and back ridges with a few long curtains.
for _,frond in ipairs({{104,112,23,4},{122,103,16,5},{201,71,29,4},
    {224,68,31,4},{228,62,18,4},{250,52,24,4},{293,38,25,5},
    {296,36,17,5},{324,24,18,5},{344,22,12,5}}) do
  fringe(table.unpack(frond))
end
carpet({{69,135,3,3},{84,115,6,4},{108,101,7,5},{138,88,6,5},
    {154,82,6,5},{180,79,5,5},{205,69,6,5},{237,44,7,4},
    {260,32,8,5},{291,21,8,5},{315,14,7,6},{342,11,6,6},
    {366,13,6,6},{391,23,3,6}})
carpet({{183,86,3,3},{207,73,6,3},{242,54,10,4},{277,32,10,4},
    {303,26,7,5},{329,18,5,5},{354,19,4,5},{373,21,2,6}})
carpet({{227,66,5,3},{242,57,6,3},{259,45,7,4},{281,38,7,4},
    {291,34,8,5},{310,29,3,6}})
carpet({{331,133,2,3},{353,134,4,5},{376,140,3,5}})
carpet({{16,185,4,2},{40,163,9,3},{82,154,8,3},{115,145,8,4},
    {137,145,6,3},{169,139,5,4},{204,127,3,4}})

-- Faceted stones interrupt the long, curved seams near the water.
local function rock(x,y,r,h,light,cap)
  local lean = .26*sin(x)
  for j=0,h do
    for i=-r,r do
      local u,v = x+i,y-j
      local dx,dy = i/r+lean*j/h,j/h
      local grain = hash(u,v)
      local band = i+j*.92*sin(x*.13)+sin(j*.32+x)+grain*1.3
      local plane = sin(band*.35)+.55*sin(band*.68)+.6*hash(u//4,v//3)
      if dx*dx+dy*dy<1+.06*plane+.08*grain and dy+.25*dx<1.01 then
        local k = light+2*dy-.8*dx+floor(plane)+grain*.7
        if dy>.7+.24*dx and plane>.2 then k=k+1 end
        if j<2 then k=k-1.5 end
        if dy<.5+.2*dx+.15*sin(i*.27) then k=k-1 end
        if dy>.68-.16*dx and dx>.21 then k=k+1.6 end
        if dx>.56 and dy<.42 then k=k-1 end
        c:px(u,v,(k>7 and "ochre" or "slate")..tone(k))
      end
    end
  end
  if cap then
    for i=-round(r*.55),round(r*.55),3 do
      local dx = i/r
      cushion(x+i-round(lean*r),y-h+round(h*dx*dx*.61)+2,
        round(3+hash(x+i,y)*2),cap-dx*1.5+sin(i*.33)*.5)
    end
  end
end
for _,b in ipairs({
    {429,199,24,29,4,4},{443,201,15,12,4},{391,202,29,33,3,5},
    {335,203,26,18,2,3},{367,205,28,21,3,4},{393,205,14,9,4},
    {409,204,13,6,4},{247,204,24,24,3,4},{267,209,18,11,4,4},
    {234,213,24,17,3},{76,206,43,41,3,4},{178,208,28,28,4,5},
    {33,213,31,24,2,3},{64,216,21,21,3},{110,217,39,39,3,4},
    {160,216,27,24,4,5},{203,218,35,13,4,5},{230,218,16,7,4},
    {141,221,37,24,3,5},{93,220,15,10,3},{177,221,19,11,3},
    {75,220,7,5,4},{254,213,10,6,3}
}) do rock(table.unpack(b)) end

-- Small violet sprays break up the shaded ledge on the town side.
for _,spray in ipairs({{75,170,7},{82,169,6},{96,177,7},{109,175,8},
    {114,175,12},{122,177,6},{136,181,9},{143,182,6},{151,185,10}}) do
  local x,y,h = table.unpack(spray)
  local lean = round(sin(x)*3)
  c:line(x,y,x+lean,y-h,"moss2")
  c:line(x,y,x-3,y-3,"moss4")
  for j=0,h-4,2 do
    local u,v=x+round(lean*(h-j)/h)+(j%4-1),y-h+j
    c:fill(u-1,v+1,3,2,"bloom1")
    c:fill(u-1,v,2,2,"bloom2")
    c:px(u-1,v,j==0 and "bloom4" or "bloom3")
  end
end
return s
