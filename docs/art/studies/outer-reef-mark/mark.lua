-- Outer Reef, red fan. The lace and its supporting rays share one still.
local palette = {table.unpack((require("palette")))}
local ramp = {}
for i,hex in ipairs({"#863d59","#b24b60","#d95e64","#ec6d71","#f8887d",
                     "#ffa18b","#ffb995","#ffd5a9","#ffedca"}) do
  ramp[i]="coral"..i
  palette[#palette+1]={ramp[i],hex}
end
local w,h=318,252
local s=px.sprite{w=w,h=h,palette=palette}
local c=s:layer("Red fan")
local sin,cos,floor,sqrt=math.sin,math.cos,math.floor,math.sqrt
local function ink(x,y,t)
  c:px(x,y,ramp[math.max(1,math.min(9,floor(t+.5)))])
end

-- Lobes of the colony. Adjacent cells share a wall. Bend the mesh to break
-- up straight edges, and keep only the outside cells' walls around the rim.
local lobes={
 {29,103,21,36},{36,73,28,30},{62,58,27,34},{90,48,31,34},
 {112,44,23,27},{146,42,29,26},{164,33,22,24},{191,42,27,31},
 {224,43,31,30},{254,40,27,21},{279,57,27,26},{289,74,18,20},
 {271,91,26,22},{237,98,28,24},{202,82,36,23},
 {160,90,35,28},{174,119,30,27},{144,130,33,24},{100,114,50,45},
 {67,136,35,34},{56,162,28,27},{77,172,26,24},{39,187,17,21},{36,148,19,26},
 {116,172,20,15},{99,202,21,14}
}
local step=10
local cells={}
local seed=317
local function jitter()
  seed=(seed*48271)%2147483647
  return (seed/2147483647-.5)*8.6
end
for j=-2,27 do for i=-2,34 do
  local x,y=i*step+jitter(),j*step+jitter()
  local live=false
  for _,lobe in ipairs(lobes) do
    if ((x-lobe[1])/lobe[3])^2+((y-lobe[2])/lobe[4])^2<1 then
      live=true
      break
    end
  end
  cells[i+j*64]={x,y,live}
end end
local function lace(x,y)
  local u=x+1.6*sin(.2*y+.09*x)+.7*cos(.48*y)
  local v=y+1.7*cos(.22*x-.1*y)+.55*sin(.4*x)
  local i,j=floor(u/step+.5),floor(v/step+.5)
  local d,e,live,other=999,999,false,false
  for b=j-1,j+1 do for a=i-1,i+1 do
    local cell=cells[a+b*64]
    local r=(u-cell[1])^2+(v-cell[2])^2
    if r<d then
      e,other,d,live=d,live,r,cell[3]
    elseif r<e then e,other=r,cell[3] end
  end end
  if live or other then return (sqrt(e)-sqrt(d))*.5,live~=other end
  return 20,false
end
for y=1,224 do for x=1,w-2 do
  local d,rim=lace(x,y)
  local width=rim and 1.65 or 1.05
  if d<width then
    local top=lace(x-1,y-1)>d
    ink(x,y,(top and 5.9 or 3.4)+(rim and 1 or 0)+.7*sin(x*.11+y*.17))
  end
end end

-- Tapered ridges through the lace. Join the forks in relief before lighting.
local relief={}
local function dab(cx,cy,r)
  for y=math.max(1,floor(cy-r)),math.min(h-2,floor(cy+r)) do
    for x=math.max(1,floor(cx-r)),math.min(w-2,floor(cx+r)) do
      local dx,dy=x-cx,y-cy
      local d=sqrt(dx*dx+dy*dy)
      local index=x+w*y
      if d<=r and (not relief[index] or relief[index].depth<r-d) then
        relief[index]={depth=r-d,light=-(dx*.64+dy*.77)/r,r=r}
      end
    end
  end
end
local function ray(path)
  for i=1,#path-1 do
    local a,b=path[i],path[i+1]
    local p,q=path[i-1] or a,path[i+2] or b
    local steps=math.ceil(2*math.max(math.abs(a[1]-b[1]),math.abs(a[2]-b[2])))
    for n=0,steps do
      local t=n/steps
      local function bend(k)
        return a[k]+t*t*(3-2*t)*(b[k]-a[k])
          +.5*t*(1-t)*((1-t)*(b[k]-p[k])-t*(q[k]-a[k]))
      end
      dab(bend(1),bend(2),bend(3))
    end
  end
end
ray{{56,246,19},{55,212,15},{63,184,13},{64,154,11},{78,121,10},{106,93,8},{148,73,6},{191,80,5},{226,71,4},{255,66,3},{283,51,1.4}}
ray{{65,158,10},{58,123,8},{39,102,6},{36,79,4},{20,65,1.6}}
ray{{41,104,5},{23,105,4},{11,95,1.4}}
ray{{57,126,7},{60,87,6},{49,65,4},{57,39,1.6}}
ray{{62,105,5},{75,80,4},{76,50,3},{89,27,1}}
ray{{79,119,8},{89,84,6},{101,61,5},{127,41,3},{142,22,1}}
ray{{99,66,4},{97,44,3},{106,25,1.4}}
ray{{110,91,5},{143,50,4},{171,41,3},{186,22,1}}
ray{{149,74,5},{177,57,4},{202,48,3},{224,24,1.3}}
ray{{189,79,4},{217,58,3},{256,39,1}}
ray{{250,67,3},{275,76,2},{304,72,1.4}}
ray{{209,77,4},{237,87,3},{265,101,1.3}}
ray{{69,138,8},{96,119,6},{127,108,5},{164,116,3},{193,131,1.4}}
ray{{155,75,4},{174,95,3},{181,116,1}}
ray{{126,108,4},{144,122,3},{151,146,1.4}}
ray{{58,206,11},{43,177,7},{44,148,5},{22,122,1.5}}
ray{{42,174,5},{28,162,3},{17,148,1.5}}
ray{{65,181,9},{86,156,6},{110,143,4},{129,122,1.4}}
ray{{58,215,8},{76,189,5},{95,177,3},{129,166,1.5}}
ray{{59,232,6},{83,209,4},{109,200,1.6}}
ray{{51,223,6},{37,206,4},{33,181,1}}
ray{{130,82,3},{117,65,2.4},{122,52,1}}
ray{{245,90,2.4},{240,103,2},{224,112,1}}
ray{{201,77,2.7},{209,91,2},{208,100,1}}
ray{{67,161,4},{91,143,3},{102,121,1}}
ray{{67,182,4},{85,173,3},{121,149,1}}
ray{{49,186,3},{32,189,2},{26,198,1}}
ray{{48,149,3},{31,139,2},{24,147,1}}
for index,p in pairs(relief) do
  local x,y=index%w,floor(index/w)
  local grain=.45*sin(x*.19+y*.17)+.36*cos(p.depth*2+.13*y)
  local t=4.2+p.light*3+grain
  if p.depth<.85 then t=p.light>.15 and 4 or 1.7
  elseif p.light>.53 and p.light<.76 then t=t+1.3 end
  ink(x,y,t-math.max(0,y-180)*.024)
end
-- Small calcareous buds round out the most exposed tips.
local function bud(x,y,r)
  for dy=-r,r do for dx=-r,r do
    if dx*dx+dy*dy<=r*r+.5 then
      ink(x+dx,y+dy,6-1.6*dx-1.9*dy)
    end
  end end
end
for _,p in ipairs({
  {17,148},{22,122},{20,65},{57,39},{89,27},{106,25},{142,22},
  {186,22},{224,24},{256,39},{283,51},{304,72},{265,101},{193,131},
  {151,146},{129,166},{5,69},{6,103},{18,151},{28,207},{45,25},{74,15},
  {99,13},{120,15},{149,13},{178,12},{205,11},{228,17},{258,18},
  {271,24},{300,36},{306,50},{308,73},{301,105},{280,111},{245,124},
  {194,135},{166,154},{125,185},{109,200},{26,198},{24,147}
}) do bud(p[1],p[2],2) end
return s
