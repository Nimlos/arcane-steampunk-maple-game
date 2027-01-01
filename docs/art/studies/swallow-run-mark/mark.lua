-- Windward cape. Side elevation of the scarlet launch wing, 395 x 137.
local pal={table.unpack((require("palette")))}
for _,p in ipairs({
  {"wine","#51162d"},{"mulberry","#78182c"},{"blood","#a11c2c"},
  {"ruby","#c9202b"},{"red","#e92d26"},{"fire","#ff4a2d"},
  {"coral","#ff7342"},{"melon","#ff9556"},{"wheat","#ffc467"},
  {"gold","#ffe093"},{"sun","#fff7d1"},{"copper","#c26021"},
  {"bronze","#8d421e"},{"amber","#ef9b34"},{"plum","#39154f"},
  {"violet","#6d2e99"},{"shine","#bd6cf4"},{"frost","#e5d7ff"}
}) do pal[#pal+1]=p end
local s=px.sprite{w=395,h=137,palette=pal}
local c=s:layer("Swallow")
local cubic=require("arcane.curves").cubic
local function path(...)
  local q={...}
  local p={{q[1],q[2]}}
  local i=3
  while i<=#q do
    local v=q[i]
    if type(v)=="table" then
      for _,t in ipairs(cubic(p[#p],{v[1],v[2]},{v[3],v[4]},{v[5],v[6]})) do
        p[#p+1]=t
      end
      i=i+1
    else
      p[#p+1]={v,q[i+1]}
      i=i+2
    end
  end
  return p
end
local function fill(col,...) c:poly(path(...),col) end
local function line(col,...) c:path(path(...),col) end
local function knot(x,y)
  c:circle(x,y,3,"hair_d",true)
  c:circle(x,y,2,"copper",true)
  c:fill(x-2,y-1,4,2,"wheat")
  c:fill(x-1,y-2,2,2,"sun")
  c:px(x+1,y+1,"amber")
end
local function spar(x,y,u,v,lit)
  local dx,dy=0,1
  if math.abs(u-x)<math.abs(v-y) then dx,dy=1,0 end
  for i,col in ipairs({"wine",lit and "gold" or "amber","bronze","hair_d"}) do
    local a,b=dx*(i-2),dy*(i-2)
    c:line(x+a,y+b,u+a,v+b,col)
  end
end
-- Brocade. The wave crests overlap and break against the curved hems.
local function waves(x,y,r,tilt,lit)
  for n=0,2 do
    local w,h=r-n*4,math.floor(r*.79)-n*3
    line(n==0 and lit or "melon",x-w,y+tilt,
      {x-w+4,y-h+tilt,x+w-2,y-h-tilt,x+w,y-tilt})
    if n==0 then
      line("wheat",x-w+4,y+tilt-4,{x-w+8,y-h+tilt,x+2,y-h,x+5,y-h+3})
    end
  end
end
-- Silk pennants twist around their long axis.
fill("red",2,36,{29,4,40,31,66,12},{74,7,82,5,94,4},
  {71,10,69,34,40,27},{23,23,17,23,2,36})
fill("ruby",26,24,37,18,53,18,44,27)
fill("fire",45,27,64,16,85,6,63,22)
line("wheat",6,32,{28,9,38,31,70,10})
line("gold",48,25,{68,22,55,18,76,11})
fill("red",25,123,{45,97,64,121,86,80},{95,109,47,105,25,123})
line("wheat",29,119,{51,92,60,123,84,86})
fill("fire",2,81,{30,64,37,77,62,55},{47,75,29,69,2,81})

-- Distant foil and lower fork.
fill("ruby",141,3,219,12,282,29,167,38)
fill("fire",141,3,214,13,192,18,165,14)
line("gold",142,3,218,12,270,26)
line("melon",170,13,184,9,196,14)
line("wheat",176,13,184,11,190,14)
spar(220,13,211,25,true)
fill("wine",80,128,189,49,274,37,199,92,{215,64,172,78,80,128})
fill("blood",198,89,222,59,256,43)
fill("ruby",231,81,{247,52,219,64,209,59},271,33,296,52)
fill("blood",233,79,268,40,271,60)
fill("fire",232,81,264,47,250,67)
line("wheat",232,80,272,32)
line("copper",233,81,293,52)
fill("mulberry",25,85,{55,78,114,71,79,128},269,38,173,29)
fill("blood",55,79,93,76,114,75,89,99,83,85)
fill("ruby",81,126,91,99,121,76,157,70,131,92)
fill("fire",81,126,106,94,132,86,157,69,128,94)
fill("blood",132,90,168,60,228,48)
fill("wine",64,76,105,79,178,61,267,39,191,43)
line("wheat",82,125,127,94,269,38)
line("melon",90,115,{98,109,102,92,120,93})
line("gold",94,111,113,96,110,101,121,94)
spar(106,115,142,108)
spar(129,94,191,78)
spar(128,94,159,49)
spar(132,94,266,38)
spar(190,79,229,61)
spar(191,79,191,88)
spar(128,94,145,106)
for _,t in ipairs({{106,115},{129,94},{190,78},{229,61}}) do knot(t[1],t[2]) end

-- Glass pressure vessel bolted under the spine.
local tube={"hair_d","iron_l","frost","coat_l","violet","plum","plum","violet","coat_l","hair_d"}
local cap={"hair_d","amber","wheat","sun","amber","copper","bronze","bronze","leather","bronze","copper","wheat","bronze","hair_d"}
for x=138,202 do
  local y=math.floor(107-(x-143)*.333+.5)
  for d=-7,6 do
    local u=x-math.floor(d*.33)
    local edge=math.min(u-142,198-u)
    local col
    if edge>=6 then
      col=tube[d+6]
      if d==-2 and x%24<13 then col="shine" end
      if d==2 and x%16<6 then col="violet" end
    elseif edge>=0 then
      col=cap[d+8]
      if edge==0 or edge==5 then col="hair_d"
      elseif edge==2 and d<0 then col="sun" end
    elseif edge>=-4 and math.abs(d)<4 then col=cap[d+6] end
    if col then c:px(x,y+d,col) end
  end
end
line("shine",158,102,181,94)
line("frost",165,100,174,97)
c:fill(169,96,1,6,"frost")
c:fill(168,98,3,2,"sun")

-- Forward edge of the far wing.
fill("red",23,85,{62,62,81,44,60,35},{87,27,107,30,140,26},179,48)
fill("ruby",63,36,111,30,103,50,68,53)
fill("fire",36,78,79,51,117,39,103,63)
fill("melon",64,66,95,43,114,42,99,57)
waves(98,53,18,6,"sun")
waves(78,62,14,5,"sun")
line("gold",25,84,63,69,106,60)
line("wheat",60,35,{92,27,109,29,133,26})
line("wine",23,86,95,67,133,63)
knot(61,35)
knot(23,85)
line("amber",23,85,{12,90,7,96,2,102})
line("copper",77,127,68,134)
knot(79,127)

-- Broad near sail. Light pools around the scallop, then falls away under the spar.
fill("ruby",93,4,{123,21,114,46,95,66},265,40,198,21)
fill("blood",98,6,196,20,263,39,206,33,188,42,172,26,135,21,115,27)
fill("mulberry",107,8,207,21,260,39,189,25,137,19)
fill("red",96,65,{118,41,113,28,110,21},130,33,151,28,183,45,211,33,249,40)
fill("fire",97,64,114,41,133,49,164,38,177,49)
fill("ruby",126,48,143,39,158,40,164,47)
waves(143,48,18,2,"wheat")
waves(157,50,15,2,"gold")
waves(128,55,20,3,"gold")
line("gold",94,4,{123,21,114,46,95,66})
line("wine",95,66,190,51,266,40)
line("mulberry",95,65,191,50,261,40)
line("wheat",95,62,191,47,263,38)
line("sun",99,61,132,56)
spar(190,78,191,49)
spar(191,49,204,23,true)
spar(93,4,204,23,true)
spar(204,23,265,38,true)
line("sun",107,5,148,12)
for _,joint in ipairs({{116,8},{162,16},{229,29},{162,81}}) do
  local x,y=joint[1],joint[2]
  c:fill(x-1,y-2,3,5,"bronze")
  c:fill(x-1,y-1,2,3,"amber")
  c:fill(x-1,y-2,2,2,"sun")
end
for _,t in ipairs({{93,5},{96,64},{191,49},{204,23}}) do knot(t[1],t[2]) end

-- Knife-edge bow folded back over the crossbars.
fill("blood",262,40,271,61,392,13)
fill("mulberry",263,40,269,52,353,24)
fill("fire",272,59,321,37,390,13)
line("gold",262,40,271,60)
fill("red",262,40,274,27,392,13)
fill("fire",263,40,301,26,331,23,389,13)
fill("melon",263,40,293,30,345,22)
fill("gold",325,26,356,18,379,15)
line("wine",263,42,390,13)
line("sun",263,40,392,13)
line("sun",274,27,391,13)
line("wheat",262,40,274,27)
line("gold",287,28,321,24)
line("sun",346,20,372,16)

-- Broken strips of reflected sky follow the silk grain between creases.
local ramp={"mulberry","blood","ruby","red","fire","coral","melon"}
local silk={}
for n=2,5 do silk[ramp[n]]=n end
c:map(function(x,y,col)
  local n=silk[col]
  if not n then return col end
  local grain=y+.19*x
  local fold=math.sin(x*.17+grain*.36)+math.sin(grain*.91-x*.08)
  local fleck=math.sin(math.floor(x*.27)*26.3+math.floor(grain)*2.1)
  local v=fold+.48*fleck
  if v>1.55 then return ramp[n+1] end
  if v< -1.85 then return ramp[n-1] end
  return col
end)
c:outline("outline")
return s
