-- Blue Nave • 640 x 360. Endless blue glacial vault, seen in elevation.
-- The beam, ice floor and survey party travel separately.
local palette = {table.unpack((require("palette")))}
local ice = {}
for i, hex in ipairs({
  "18366a","1c427e","204d95","2457a6","2a61b4","326abd","3973c6",
  "427dcd","4b86d3","548fd9","5d98df","67a1e4","71aaea","7cb3ef",
  "88bbf3","94c4f6","a2cdf8","b2d6fb","c0dffc","cfe8ff","dfedff"
}) do
  ice[i] = "ice"..i
  palette[#palette+1] = {ice[i], "#"..hex}
end
local w,h = 640,360
local s = px.sprite{w=w,h=h,palette=palette}
local c = s:layer("Pressure folds")
local sin,cos,floor,min,max = math.sin,math.cos,math.floor,math.min,math.max
local function mix(a,b,u) return a+(b-a)*u end

-- Work in fractions of a value step until the final pass. Staggered
-- waves of frozen air behind the ribs share a 640 px period.
-- Shallow facets in the haze use a repeating lattice, with the
-- long axis following the slant of the glacial pressure lines.
local lattice = {}
for j=0,math.ceil(h/3.4) do
  local row = {}
  for i=0,w/2-1 do
    local f = sin(i*193.73+j*116.31)*32768
    row[i] = f-floor(f)-.5
  end
  lattice[j] = row
end
local function frost(x,y,size)
  x,y=(x+y*.45)/size,y/(size*1.7)
  local i,j=floor(x),floor(y)
  local left,right = i%(w/size),(i+1)%(w/size)
  return mix(mix(lattice[j][left],lattice[j][right],x-i),
             mix(lattice[j+1][left],lattice[j+1][right],x-i),y-j)
end
local field = {}
for y=0,255 do
  local row = {}
  field[y] = row
  for x=0,w-1 do
    local a = x*math.pi*2/w
    row[x] = 6.7+0.013*y + 0.9*cos(2*a-2.1) +
        0.45*sin(6*a+y*.012)+0.27*sin(11*a+y*.016)+1.55*frost(x,y,16)
  end
end

-- Sections give row, centre and half-width. A tensioned spline eases
-- the long turns between the knots. Split crests shear across the grain.
local function bend(a,b,d,e,t,k)
  local left = (d[k]-a[k])/(d[1]-a[1])
  local right = (e[k]-b[k])/(e[1]-b[1])
  return mix(b[k],d[k],t*t*(3-2*t)) +
    (left*(1-t)-right*t)*t*(1-t)*(d[1]-b[1])
end
local function rib(power,knots)
  local phase = knots[1][2]*.08
  for j=1,#knots-1 do
    local a,b,d,e = knots[max(1,j-1)],knots[j],knots[j+1],knots[min(#knots,j+2)]
    for y=max(0,b[1]),min(255,d[1]-1) do
      local t = (y-b[1])/(d[1]-b[1])
      local centre = bend(a,b,d,e,t,2)+.55*sin(.12*y+phase)
      local r = bend(a,b,d,e,t,3)
      local shift = .48*sin(y*.039+phase)+.16*sin(y*.089)
      local light = power*(.91+.14*cos(.024*y+phase))
      local row = field[y]
      for x=floor(centre-r),floor(centre+r) do
        local u = (x-centre)/r
        local v = u+shift*.38
        local facet = .67-.17*u
        if v<-.63 then facet = .39
        elseif v<-.48 then facet = 1.04
        elseif v<-.14 then facet = .85
        elseif v<.23 then facet = .59
        elseif v<.31 then facet = .42
        elseif v<.63 then facet = .71 end
        if u<-.91 then facet=1.1 elseif u>.91 then facet=.27 end
        local vein = .18*sin(12*u+phase+y*.064)+.13*cos(7*v+y*.043)
        if vein>.16 then facet=facet+.15 elseif vein<-.18 then facet=facet-.12 end
        local k = x%w
        row[k] = mix(row[k],7.7+y*.012,min(.6,power*.042))+light*facet
      end
    end
  end
end

-- Narrow translucent recesses deep in the glacier.
local function hollow(x,y,r,power,lean)
  for side=-1,1,2 do
    local function knot(d,span,width)
      return {y+floor(d*r),x+r*side*span+lean*d*1.7,r*width}
    end
    rib(power,{knot(0,0,.09),knot(.09,.45,.24),knot(.54,.84,.13),
       knot(1.25,1,.12),{215,x+side*r+lean,r*.12},{256,x+side*r*1.35,r*.26}})
  end
end
hollow(397,102,34,1.1,4)
hollow(414,61,57,1.85,-8)
hollow(409,29,76,2.6,-5)
hollow(235,123,20,2.6,-2)
hollow(225,74,37,3,4)
hollow(60,-42,65,3.8,-11)
hollow(563,-39,56,3.1,-13)

-- Upper forks crossing behind the tall flutes.
rib(3,{{0,183,12},{64,193,6},{137,180,4},{221,171,17},{256,152,34}})
rib(3.4,{{0,262,23},{54,275,7},{113,273,6},{203,249,8},{256,211,38}})
rib(3.8,{{0,365,13},{55,322,7},{147,304,6},{220,305,8},{256,323,25}})
rib(3.8,{{0,508,15},{53,531,6},{122,548,4},{212,527,12},{256,522,31}})
rib(3.1,{{0,45,5},{62,28,5},{154,4,6},{243,-10,11},{256,-21,20}})
rib(5.1,{{0,303,9},{56,230,8},{112,201,4},{151,193,0}})
rib(6.6,{{0,354,15},{29,312,9},{63,293,8},{129,275,9},{204,266,10},{235,273,13},{256,292,27}})
rib(6.3,{{0,241,16},{53,221,17},{128,196,10},{209,191,12},{241,199,21},{256,222,39}})

-- The closest turns continue above the crop. Wrap the last sweep
-- through x640, so panning through the join never reveals a cut.
rib(7,{{0,105,19},{83,81,32},{147,92,32},{227,118,22},{256,151,35}})
rib(8,{{0,165,10},{36,112,11},{85,78,10},{163,63,14},{224,48,21},{256,31,37}})
rib(10.3,{{0,167,20},{51,149,14},{136,131,12},{195,140,17},{234,160,29},{256,181,54}})
rib(7.7,{{0,482,14},{48,494,12},{115,495,10},{191,478,16},{228,461,18},{256,436,37}})
rib(9.4,{{0,553,15},{45,561,15},{116,545,14},{183,531,18},{224,503,24},{256,470,55}})
rib(7.6,{{0,603,16},{37,588,11},{80,557,8},{134,546,6},{199,501,2}})
rib(5.4,{{0,692,12},{76,639,8},{162,592,9},{228,560,16},{256,524,41}})

for y=0,h-1 do
  local fog = (y/256)^5
  for x=0,w-1 do
    local value
    if y<256 then
      value = mix(field[y][x],15.7,.79*fog) + .92*frost(x,y,5)+.57*frost(x,y,2)
    else
      value = 5.2-(y-256)*.029 + 1.8*frost(x,y,32) + .72*frost(x,y,8)
    end
    c:px(x,y,ice[min(#ice,max(1,floor(value+.5)))])
  end
end
return s
