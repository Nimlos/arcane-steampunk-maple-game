-- Floating Stones, side elevation. Windswept grass, inky blue-green undercut.
local p={table.unpack((require("palette")))}
for i,h in ipairs({"#213e4b","#225552","#2c7150","#518c39","#84b638",
  "#aacf37","#cfe84d","#edf777","#fff6aa","#ffcc53"}) do p[#p+1]={"t"..i,h} end
local s=px.sprite{w=460,h=90,palette=p}
local c=s:cel("Crest",1)
local seed=83
local function r(n)
 seed=seed*16807%2147483647
 return seed%n
end
-- Profiles in screen coordinates. Back ridge, fold, moss line.
local ridge={{166,49,53,58},{176,42,49,55},{204,31,42,58},{227,29,39,52},
 {258,25,40,52},{279,20,39,55},{301,18,42,65},{323,15,38,53},
 {352,18,34,48},{384,17,31,46},{405,11,30,40},{435,10,31,39},
 {457,6,36,45},{480,8,32,41},{512,2,27,34},{528,0,20,30},
 {553,-5,18,26},{568,-7,11,21},{599,-12,1,10},{622,-13,-5,3}}
local function height(x,i)
 for j=2,#ridge do
  local a,b=ridge[j-1],ridge[j]
  if x<=b[1] then return math.floor(.5+a[i]+(b[i]-a[i])*(x-a[1])/(b[1]-a[1])) end
 end
end
local function stroke(x,y,u,v,t) c:line(x-165,y+1,u-165,v+1,"t"..t) end
local function shape(t,...)
 local xy,pts={...},{}
 for i=1,#xy,2 do pts[#pts+1]={xy[i]-165,xy[i+1]+1} end
 c:poly(pts,"t"..t)
end
for x=166,622 do
 local a,b,d=height(x,2),height(x,3),height(x,4)
 local m=math.floor((b+d)/2)
 local z=math.floor(2*math.sin(x*.29)+math.sin(x*.71))
 stroke(x,a,x,d+z,2)
 stroke(x,a,x,m+z,3)
 stroke(x,a,x,b+z,4)
 stroke(x,a,x,b-2,5)
 stroke(x,a,x,b-5,6)
end
-- Sweeping swaths across the two slopes
shape(5,178,42,229,30,265,28,246,33,270,31,221,42,213,40,180,48)
shape(7,208,37,310,17,363,20,303,25,327,26,281,34,252,35,275,28)
shape(5,337,23,395,14,450,12,418,23,372,24,393,19)
shape(7,305,36,377,23,441,22,416,28,432,29,360,29,342,34)
shape(8,340,28,390,21,418,22,372,25)
shape(7,439,20,491,8,529,3,507,14,466,17,483,15)
shape(5,504,23,545,7,591,0,562,13,540,14)
-- Tufts hang in small curtains over the brow
for _,v in ipairs({{175,12},{196,7},{268,8},{302,12},{311,6},{366,13},{454,8},{510,13},{558,8},{596,10}}) do
 local x,h=table.unpack(v)
 local y=height(x,4)-4
 stroke(x,y,x-4,y+h,1)
 stroke(x-4,y+h,x-3,y+h+4,2)
 for i=h,0,-1 do
  local u=x-math.floor(i*4/h)+r(5)-2
  stroke(u,y+i,u-2,y+i+2,2+r(2))
 end
end
for x=173,607,2 do
 local b=height(x,3)+math.floor(2*math.sin(x*.31))
 local k=math.floor(1.7*math.sin(x*.042)+.6*math.cos(x*.23))
 for j=0,3 do
  local y=b+5-j*3+r(4)
  local t=math.max(2,math.min(8,3+j+r(2)+math.floor(k*.6)))
  local u=x-3-r(5)
  local d=y+2+r(5)
  stroke(x,y,u,d,t)
  stroke(x-2,y,u,d-2,t)
 end
end
for i=1,380 do
 local x=180+r(390)
 local y=height(x,2)+r(13)
 local t=5+r(4)
 stroke(x,y,x+2+r(10),y-1-r(3),t)
end
-- Wind-clipped bushes, warm seedheads along their upper rims
local function bush(x,y,w)
 shape(3,x-w,y+1,x-w+4,y-6,x+w,y-7,x+w-5,y)
 for i=1,w*2 do
  local u=x+r(2*w)-w
  local v=y-4-r(5)+math.floor(math.abs(u-x)*4/w)
  local k=2+r(2)
  c:ellipse(u-165,v+1,4,3,k==2 and "t2" or "t3",true)
  stroke(u-3,v,u+4,v-4,4)
  stroke(u,v-3,u+5,v-5,5+r(2))
  if r(3)==0 then stroke(u+4,v-5,u+6,v-6,7+r(3)) end
 end
end
bush(209,34,18)
bush(224,29,11)
bush(290,23,24)
bush(313,18,15)
bush(438,14,15)
shape(3,317,21,321,15,330,13,341,18,339,20)
shape(6,322,16,329,13,341,18,335,19,329,15)
shape(9,326,14,331,13,338,16,334,16)
for _,x in ipairs({181,234,244,253,297,321,334,362,380,396,448,496}) do
 local y=height(x,2)+1
 for i=1,5 do
  local u=x+r(10)
  local v=y-2-r(4)
  stroke(u,y,u+4,v,6)
  stroke(u+4,v,u+5,v,8+r(3))
 end
end
return s
