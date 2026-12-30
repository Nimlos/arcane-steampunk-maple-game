-- Drying Canopy, the forested cape at the edge of the cloud sea.
local p={table.unpack((require("palette")))}
for i,v in ipairs({"3c7384","437f90","518e9f","609eb0","75b0c1","8bc3d0",
                   "a5d6de","b9e2e7","55958e","73a594","9ab786","c9c79e",
                   "80a6b0","a5bcbc","d9d4b8","e4f6ef"}) do
  p[#p+1]={"cape"..i,"#"..v}
end
local s=px.sprite{w=340,h=130,palette=p}
local c=s:cel("cape",1)
local seed=345
local function roll(n)
  seed=seed*48271%2147483647
  return seed%n
end
local floor,sin=math.floor,math.sin
local edge={}
local points={{3,109},{44,91},{72,67},{103,49},{126,47},{150,58},
  {175,55},{210,43},{235,46},{250,58},{261,85},{289,114}}
for i=2,#points do
  local a,b=table.unpack(points[i-1])
  local x,y=table.unpack(points[i])
  for u=a,x do edge[u]=floor(b+(u-a)*(y-b)/(x-a)) end
end
-- Folded forest with two banks of rising fog.
for x=3,289 do
  for y=edge[x],floor(115+sin(x*.14)*1.5+sin(x*.053)*2) do
    local ridge=sin(x*.13+y*.05)+sin(x*.31+y*.15)*.6+sin(x*.71-y*.19)*.3
    local bank=y+sin(x*.06)*7+ridge*3
    local v=2.2+ridge*.76+math.max(0,bank-52)/14+math.max(0,76-x)/25
    c:px(x,y,"cape"..math.max(1,math.min(8,floor(v+.5))))
  end
end
local function pine(x,y,h,v)
  local base="cape"..v
  c:fill(x,y-h,1,h+1,base)
  for t=3,h,2 do
    local r=1+t//6
    for side=-1,1,2 do
      local a=x+side*(r-roll(2))
      c:line(x,y-h+t-2,a,y-h+t,base)
      c:line(x,y-h+t-1,a,y-h+t+1,base)
      if side==1 and roll(3)==0 then c:px(a,y-h+t,"cape"..(v+1)) end
    end
  end
end
for layer=1,2 do
  local x=9
  while x<245 do
    local v=math.min(7,math.max(1,3-layer+(edge[x]-40)//15+roll(2)))
    pine(x,edge[x]+(layer-1)*7,5+roll(11)+layer*2,v)
    x=x+2+roll(4)
  end
end
pine(110,52,39,1)
pine(127,52,30,2)
pine(93,56,28,2)
-- Fractured seaward face and detached stacks.
local function facet(i,...)
  local q,t={...},{}
  for j=1,#q,2 do t[#t+1]={q[j],q[j+1]} end
  c:poly(t,"cape"..i)
end
facet(3,217,58,237,45,248,50,266,78,278,80,298,114,221,114)
facet(2,228,80,238,54,252,88,247,83,244,106)
facet(4,236,48,248,50,267,82,259,76,275,108,257,93)
facet(13,241,49,248,50,266,82,256,68,257,76)
facet(12,245,49,250,52,260,70,254,64)
facet(5,235,74,249,91,254,113,246,103)
facet(13,252,84,268,98,277,113,265,110)
facet(14,255,86,267,97,272,106)
facet(2,263,92,273,73,280,76,297,113,282,113)
facet(4,272,74,278,74,297,113,284,100)
facet(14,275,74,281,77,295,107,286,97)
facet(15,278,75,282,78,290,96)
facet(4,300,114,310,99,315,98,325,114)
facet(14,314,98,319,101,325,114)
for i=1,140 do
  local x=188+roll(59)
  local y=edge[x]+roll(14)
  local d=roll(6)
  c:line(x,y,x+d//2,y+d,"cape"..(9+roll(x>222 and 3 or 2)))
end
for i=1,135 do
  local x=8+roll(317)
  c:fill(x,113+roll(5),2+roll(9),1,"cape"..(roll(4)==1 and 16 or 7))
end
return s
