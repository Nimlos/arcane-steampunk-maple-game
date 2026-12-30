-- Old Waterline loading stage, 144 x 98 elevation. Late sunlight on worn oak.
local p={table.unpack((require("palette")))}
for _,pair in ipairs({
  {"bark","#352c49"},{"grey","#4b3b51"},{"oak","#65505a"},{"warm","#8c655d"},
  {"cut","#b58463"},{"sun","#e8aa64"},{"spark","#fff5b4"},
  {"damp","#253233"},{"root","#394224"},{"shade","#576520"},{"green","#939523"},
  {"tip","#c2c728"}
}) do p[#p+1]=pair end
local s=px.sprite{w=144,h=98,palette=p}
local c=s:layer("structures")
local sin=math.sin
local function round(x) return math.floor(x+.5) end
local ramp={"outline","pants_d","bark","grey","oak","warm","cut","sun","skin_l","spark"}
local function wood(n)
  return ramp[math.min(10,math.max(1,round(n)))]
end

-- Two sawn knees. The leading bevel takes the reflection from the lake.
for _,side in ipairs({1,-1}) do
  for y=13,55 do
    local start=57-y
    for i=0,15 do
      local x=start+i
      if x>=20 then
        local v=({1,3,3,4,3,2,4,5,4,4,3,2,4,5,6,1})[i+1]
        local chip=.65*sin(y*.43+i*.4)+.43*sin(y*.9+i)
        local shadow=math.max(0,23-y)*.4
        if side<0 then x=143-x end
        c:px(x,y,wood(v+chip-shadow))
      end
    end
  end
end

local function rivet(x,y)
  c:circle(x,y,2,"outline",true)
  c:circle(x,y,1,"brass",true)
  c:px(x+1,y,"brass_l")
  c:px(x,y-1,"spark")
end
for _,x in ipairs({22,121}) do
  for y=11,97 do
    local flare=math.max(0,round((y-68)/13))
    for k=-10-flare,10+flare do
      local t=k+round(.52*sin(y*.19+x)+.31*sin(y*.33+k*.5))
      local q=t%5
      local v=({1.8,4.6,4.1,3.8,3.2})[q+1]+.15*k
      if k>=9+flare then v=6.9 end
      if y<26 then v=v-(26-y)*.32 end
      if y>65 then v=v-(y-65)*.08 end
      c:px(x+k,y,wood(v+.76*sin(y*.32+t)+.36*sin(y*.78-x)))
    end
  end
  c:path({{x+4,18},{x+4,27},{x+2,30},{x+2,40},{x+3,45}},"outline")
  c:path({{x+5,23},{x+5,28},{x+3,30},{x+3,36}},"cut")
  c:path({{x+9,28},{x+9,38},{x+8,39},{x+8,42}},"sun")
  -- Bronze straps bind the joints at the foot of the knees.
  for i=-11,11 do
    local edge=round((i/11)^2)
    for j,col in ipairs({"outline","brass","brass_d","iron_d","iron_d","brass_d","outline"}) do
      if j==2 and i>1 then col=i>=6 and "brass_l" or "brass" end
      if j==4 and (i+3)%8<3 then col="rune_d" end
      if j>2 and j<6 and i>6 then col="brass" end
      c:px(x+i,42+j+edge,col)
    end
  end
  rivet(x-5,46)
  rivet(x+5,46)
  for i=1,19 do
    local a=x+round(8*sin(i*2.7+x))
    local b=57+round(14*math.abs(sin(x+i*1.73)))+i//3
    local r=1+i%3
    c:circle(a,b+1,r,"damp",true)
    c:circle(a,b,r,"root",true)
    c:circle(a+1,b-1,r-1,"shade",true)
    c:px(a+1,b-r,a>x and "tip" or "green")
  end
end

-- A checked beam and two scallop-shaped fishplates.
for x=5,138 do
  for i,v in ipairs({1,2,3,5,4,3,4,3,2,1}) do
    c:px(x,i+6,wood(v+.58*sin(x*.13+i*2)+.32*sin(x*.49+i)))
  end
end
c:path({{47,11},{57,11},{60,12},{66,12}},"pants_d")
c:path({{79,13},{86,13},{89,12},{100,12}},"outline")
for _,x in ipairs({22,121}) do
  c:grid(x-9,7,{
    "###################",
    "#gggggggggggggyyyg#",
    "#bbbttbbbygbbbgggb#",
    "#bbgybb#gyg#bgyybb#",
    "#btgygg#gyb#gygbtg#",
    "#tbggygbgbbgygbbgg#",
    "#ggbbggggbggbbtggb#",
    "#bbgtbbgggbbbtggbb#",
    "##bbggbbgbbtgggbb##",
    "..##bbgyyyggbbb##..",
    "....###ggggb###....",
    ".......#####......."
  },{["#"]="outline",b="brass_d",t="rune_d",g="brass",y="brass_l"})
  rivet(x-7,12)
  rivet(x+7,12)
end
c:outline("outline")

-- Keep the walking edge continuous even across seams and both end caps.
local d=s:layer("terrain")
for x=0,143 do
  for j,v in ipairs({9.6,8.5,7.8,6.6,5.8,5.3,4.5,1}) do
    local nick=.42*sin(.17*x+j*2)+.32*sin(x*.42+j)+.21*sin(x*.86)
    d:px(x,j-1,wood(v+nick))
  end
end
for _,x in ipairs({28,53,85,110}) do
  d:line(x,1,x,6,"leather_d")
  d:line(x+1,1,x+1,5,"sun")
  d:px(x,0,"sun")
  d:px(x-3,3,"hair_d")
  d:px(x+4,3,"hair_d")
end
for _,x in ipairs({0,134}) do
  d:grid(x,0,{
    "y*******yy",
    "byyyggyyyg",
    "bgtbbtggyb",
    "btgb#byygb",
    "bgb#yg#ggb",
    "bgbb#bbtyb",
    "bgggbggggb",
    "##########"
  },{["#"]="outline",b="brass_d",g="brass",y="brass_l",["*"]="spark",t="rune_d"})
end
return s
