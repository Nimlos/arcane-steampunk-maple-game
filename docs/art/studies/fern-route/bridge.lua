-- Fern Pools waterfall crossing, 384 x 96 in side elevation. Row 26 is
-- the walk surface. The two rooted ends lap 24 pixels over each bank.
local curves = require("arcane.curves")
local p = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#181430"},{"wet","#272043"},{"pool","#41406b"},
  {"knot","#4f2c42"},{"split","#834044"},{"sap","#bd6544"},
  {"oak","#df9451"},{"amber","#ffcc62"},{"sun","#fff496"},
  {"leaf1","#103f3d"},{"leaf2","#297533"},{"leaf3","#88b418"},
  {"leaf4","#d8e926"},{"leaf5","#fffc70"}
}) do p[#p+1] = colour end
local s = px.sprite{w=384,h=96,palette=p}
local c = s:layer("terrain")

local function stud(x,y)
  c:grid(x-2,y-2, {".iii.","isagi","iagdi","iddki",".iii."},
    {i="ink",s="sun",a="amber",g="brass",d="brass_d",k="knot"})
end

-- Counterbraces sit behind a pair of twisting roots. Thin strips of
-- reflected blue mark the damp lower edge where the roots turn out.
for _,side in ipairs({1,-1}) do
  local function at(u) return side == 1 and u or 383-u end
  local function stroke(a,b,d,e,r,t)
    local path = curves.cubic(a,b,d,e,200)
    local colours = {"ink","wet","pool","knot","split","sap","oak"}
    for i,pt in ipairs(path) do
      local x,y = at(pt[1]),pt[2]
      local radius = math.floor(r+(t-r)*(i-1)/200+.5)
      if a[1]<20 then radius=math.min(radius,pt[1]-a[1]+1) end
      local groove = math.floor(math.sin(i/15)+math.cos(i/11)+.5)
      for j=-radius,radius do
        local level = 1
        if math.abs(j)<radius then
          level = 4
          if j>=radius-2 then level = i%47<31 and 3 or 2
          elseif j>=radius-4 then level = 2
          elseif j < groove then level = 5 end
          if j==-radius+1 then level = i%67<43 and 6 or 5 end
          if j==-radius+2 and groove>0 then level=6 end
          if j==groove-2 and i%73<39 then level=6 end
          if j==-radius+1 and i%67<17 then level=7 end
          if y<45 or y>74 then level=math.max(2,level-2) end
        end
        c:px(x,y+j,colours[level])
      end
    end
  end
  for k=0,8 do
    c:line(at(23),68+k,at(78),35+k,({"ink","split","knot","knot",
      "knot","wet","wet","pool","ink"})[k+1])
  end
  stroke({1,59},{42,52},{58,44},{125,36},10,4)
  stroke({10,76},{47,65},{41,47},{103,39},5,2)
  stroke({3,72},{45,75},{62,37},{141,38},9,4)
  stroke({19,56},{43,57},{49,67},{80,51},5,1)
  stroke({42,62},{53,62},{60,73},{78,65},3,0)
  stroke({57,65},{68,75},{65,74},{74,77},1,0)
  stroke({18,65},{31,70},{28,79},{46,82},4,0)
  stroke({17,32},{19,55},{51,59},{78,39},5,2)
  -- Posts and lashings on the banks.
  local x = at(28)
  c:fill(x-6,9,13,71,"ink")
  for i,tone in ipairs({"sap","oak","sap","split","sap","split","split",
                         "knot","knot","wet","pool"}) do
    c:fill(x-6+i,10,1,69,tone)
  end
  c:line(x-4,10,x-4,21,"amber")
  c:line(x,47,x-1,62,"knot")
  c:line(x-3,60,x-4,69,"oak")
  c:fill(x-5,73,11,6,"wet")
  c:fill(x-5,76,3,3,"pool")
  c:grid(x-7,5,{
    "..iiiiiiiiiii..",".issaaaaaaggi.","isaggggggggdddi",
    "iaagdddddddddki","ikiiiiiiiiiiiki",".ii.........ii."
  },{i="ink",s="sun",a="amber",g="brass",d="brass_d",k="knot"})
  for _,top in ipairs({14,42,67}) do
    c:fill(x-7,top,15,7,"ink")
    for j=0,1 do
      local y = top+1+j*3
      c:fill(x-6,y,13,2,"split")
      c:fill(x-6,y,10,1,"oak")
      c:fill(x-5,y,3,1,"amber")
      for k=-4,5,3 do c:px(x+k,y+1,"leather_l") end
    end
    c:line(x+1,top+6,x+6,top,"knot")
    c:line(x,top+6,x+5,top,"oak")
  end
  stud(x,56)
end

-- Hewn stringer with short, broken streaks in the grain.
c:fill(0,32,384,10,"ink")
c:fill(0,34,384,6,"knot")
for x=0,383 do
  local grain = math.sin(x*.13)+math.sin(x*.051)
  c:px(x,37+math.floor(grain*.65),"split")
  c:px(x,39,x%23<14 and "wet" or "pool")
  if grain>-.6 then c:px(x,35,"split") end
  if grain>1 then c:px(x,36,"sap") end
end

-- Hemp swags hung below the beam, each tied over a projecting peg.
local pegs = {28,95,159,230,294,355}
for i=2,#pegs do
  local a,b = pegs[i-1],pegs[i]
  for x=a,b do
    local u = (x-a)/(b-a)
    local y = 38+math.floor(4*u*(1-u)*({0,21,17,21,16,19})[i]+.5)
    c:fill(x,y-2,1,5,"ink")
    c:px(x,y-1,x%4==0 and "split" or "oak")
    c:px(x,y,x%4==3 and "split" or "leather_l")
    c:px(x,y+1,"knot")
  end
end
for _,x in ipairs(pegs) do
  c:fill(x-5,32,11,13,"ink")
  c:fill(x-4,34,9,9,"split")
  c:fill(x-3,34,6,8,"sap")
  c:fill(x-4,34,2,7,"oak")
  c:fill(x-4,34,9,2,"knot")
  c:fill(x-4,42,7,1,"knot")
  stud(x,39)
end

-- Narrow saw cuts interrupt the lit lip without leaving gaps.
c:fill(0,26,384,8,"ink")
local x,i = 0,1
while x<384 do
  local w = math.min(384-x,({16,20,13,17,19,15,17,16,14})[i%9+1])
  c:fill(x,26,w,1,"oak")
  c:fill(x,26,w-1,1,"sun")
  c:fill(x,27,w-1,5,"split")
  c:fill(x,27,w-2,1,"amber")
  c:fill(x,28,w-3,2,i%4==0 and "sap" or "oak")
  c:fill(x,30,w-4,2,"sap")
  c:fill(x,27,1,4,"amber")
  c:fill(x+2,29+i%2,w//2,1,"sap")
  c:fill(x+w//2,31,w//2-2,1,"split")
  c:fill(x+1,32,w-2,1,"knot")
  c:fill(x+w-2,29,1,3,"knot")
  c:fill(x+3,29,2,2,"knot")
  c:px(x+3,29,"sun")
  c:px(x+4,29,"brass")
  x,i=x+w,i+1
end

-- Small clusters of paired leaves trail down from damp joints.
local function vine(x,y,h,lean)
  local function stem(t)
    return x+math.floor(t*lean/h+1.6*math.sin(t*.29))
  end
  for j=0,h do
    local a = stem(j)
    c:px(a+1,y+j,"leaf1")
    c:px(a,y+j,j<h*.75 and "leaf2" or "leaf3")
  end
  for j=0,h-2,3 do
    local a,b,d = stem(j),y+j,(j%2==0 and 1 or -1)
    local light = (j>h*.55 or j<4) and 2 or 1
    local size = j<h*.6 and 4 or 3
    for k=1,size do
      local u,v = a+d*k,b+k//2
      c:px(u,v-1,"leaf"..(light+(d==-1 and 2 or 1)))
      c:px(u,v,"leaf"..light)
      if k<size then c:px(u,v+1,"leaf1") end
    end
    c:px(a+d,b-1,"leaf"..(light+3))
  end
end
for _,v in ipairs({
  {4,29,17,2},{16,30,30,-4},{20,31,17,-2},{47,42,28,5},{55,43,12,-2},
  {84,33,12,-2},{89,32,31,-5},{107,40,11,1},{139,30,11,2},
  {222,38,12,-2},{247,31,25,4},{253,29,13,-1},{272,39,9,-3},
  {311,34,21,-4},{319,35,34,-3},{326,33,16,-2},{348,47,17,-3},
  {365,30,23,1},{372,29,16,0},{379,30,32,-2}
}) do vine(table.unpack(v)) end
for _,patch in ipairs({
  {2,30,7},{41,42,6},{81,32,4},{136,30,2},{244,30,5},
  {309,33,7},{341,48,3},{363,30,6},
}) do
  local x,y,n = table.unpack(patch)
  for j=0,n do
    local a,b = x+3*j,y+(j*7+x)%3-1
    local lit = b<33 and 4 or 3
    c:circle(a,b+1,2,"leaf1",true)
    c:circle(a,b,1,"leaf2",true)
    c:line(a-2,b,a,b-2,"leaf"..lit)
    c:px(a-1,b-1,"leaf"..(lit+1))
    c:px(a+1,b-1,"leaf3")
  end
end
return s
