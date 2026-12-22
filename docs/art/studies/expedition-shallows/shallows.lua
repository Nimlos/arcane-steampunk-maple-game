-- Glasswater shallows, 40% camera drift. Sunlight reaches the lake bed
-- behind the three dark shells. Distant sedges grow in broken crescents.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
 {"haze","#e4fcff3a"},{"spark","#fff4daa1"},{"shine","#fff9d6"},{"foam","#c5f8ee"},
 {"low","#30699a98"},{"shade","#296489"},{"dark","#265983"},{"cold","#46889c"},
 {"stem","#4d817f"},{"reed","#74aea4"},{"grass","#95c792"},{"leaf","#bed68a"},
 {"ear","#ffe6b1"},{"gold","#ffc987"},{"amber","#cc9489"},{"petal","#faacff"},
 {"lilac","#a081df"},{"bud","#fff2fd"},{"dust","#fddcff85"},{"pink","#fc9aff55"},
 {"ray","#fff5d571"},{"aqua","#9ceff56e"},{"reflect","#93eaf0b4"},
 {"cloud","#ccf4ef53"},{"bay","#5abcd580"},{"iris","#9264dd60"},
}) do p[#p+1]=v end
for i=0,36 do p[#p+1]={"light"..i,string.format("#7bddfa%02x",i*5)} end
local s=px.sprite{w=1408,h=280,palette=p}
local c=s:layer('water')
local round=function(x) return math.floor(x+.5) end
local function hash(x,y)
 local n=(x*374761393+y*668265263+1447)&0xffffffff
 n=((n ~ (n >> 13))*1274126177)&0xffffffff
 return (n ~ (n >> 16))%65521
end
local function h(x,y,w,k) c:fill(x,y,w,1,k) end
local function oval(x,y,w,r,k) c:ellipse(x,y,w,r,k,true) end
for y=104,279 do
 local i=math.min(36,round(36*((y-104)/155)^1.55))
 h(0,y,1408,"light"..i)
 for x=0,1407,22 do
  local a=hash(x,y)
  if a%11==0 then h(x+a%19,y,3+a%12,"haze") end
 end
end
-- Extend the current's glints in short, staggered arcs of reflected light.
for _,a in ipairs({{229,184,80},{639,214,119},{1164,191,88}}) do
 local x,y,r=table.unpack(a)
 for i=-r,r,2 do
  local n=hash(x+i,y)
  local b=y-round(9*math.sin(3*i/r))
  if n%4~=0 then
   h(x+i,b+n%2,3+n%8,"pink"); h(x+i-6,b+4+n%3,6,"dust")
  end
  if n%9==0 then h(x+i,b+n%11-4,2,"spark") end
 end
end
-- Soft waterline with ripples. Avoid a single hard platform edge.
local function sedges(x,y,r,height)
 for j=1,2*r do
  local n=hash(j,x)
  local a=x+n%(2*r)-r
  local b=1+hash(x,j)%math.max(1,height)
  h(a,y+b,3+n%6,b<height//2 and "low" or "bay")
 end
 for i=-r,r do
  local n=hash(i,x)
  local k=round(height*math.sqrt(1-(i/r)^2)*(.75+hash(i//4,x)%26*.01))
  local a=x+i
  local dir=n%7-3
  local b=y-k
  local t=round(math.sin(i*.22)*2)
  c:line(a,y,a+dir,b+t,'shade')
  c:line(a,y-1,a+dir,b+3,n%2==0 and 'cold' or 'stem')
  c:line(a+dir-1,b+t+3,a+2*dir,b+t-1,n%3==0 and 'grass' or 'reed')
  if n%7==0 and k>2 then
   local u=a+dir*2
   local v=b-2-n%5
   c:line(a,y-2,u,v,'grass')
   c:line(u,v,u+dir,v-2,'gold')
   c:line(u-1,v-1,u+dir,v-3,n%3==0 and 'ear' or 'leaf')
  end
  if n%3==0 then h(a,y+n%3,4,"shade") end
  if n%5==1 then h(a,y+2,3+n%5,"reflect") end
 end
 for i=0,r//3 do
  local n=hash(i,y)
  h(x+n%(2*r)-r,y+1+n%9,2+n%6,i%5==0 and 'spark' or 'aqua')
 end
end
for _,a in ipairs({
 {34,136,51,10},{134,125,32,8},{291,146,46,16},{364,140,21,9},
 {571,126,37,8},{756,146,58,14},{847,134,40,9},{1098,143,41,12},
 {1184,125,27,6},{1400,142,58,12},{36,198,66,23},{148,177,42,18},
 {480,172,46,17},{525,181,31,11},{699,198,43,20},{935,179,50,18},
 {1015,169,26,10},{1275,193,44,16},{1331,207,37,18}
}) do sedges(table.unpack(a)) end
local function lotus(x,y)
 for i=1,14 do
  local n=hash(i,x)
  h(x+n%28-14,y+3+i,2+n%8,i%4==0 and "spark" or i%3==0 and "dust" or "aqua")
 end
 for i=-2,2 do
  local a,b=x+8*i,y+hash(i,x)%4
  oval(a,b,7,2,"shade")
  oval(a,b-1,6,1,"grass")
  h(a-4,b-2,5,"leaf")
 end
 for i=-2,2 do
  local a,b=x+4*i,y-10+math.abs(i)*2
  c:poly({{x-3,y},{a,b},{x+4,y}},'lilac')
  c:line(a,b,x,y-2,'petal'); c:line(a,b,a-i,b+3,'bud')
 end
 oval(x,y-2,3,1,"ear"); c:px(x,y-4,"shine")
end
for _,a in ipairs({{111,206},{272,224},{395,189},{470,215},{604,160},{784,214},
                    {972,232},{1089,192},{1248,220},{1372,176}}) do lotus(table.unpack(a)) end
for i=1,330 do
 local x,y=hash(i,6)%1408,117+hash(12,i)%122
 h(x,y,1+i%4,i%5==0 and "spark" or "haze")
 if i%19==0 then
  h(x-1,y,3,"spark"); c:line(x,y-2,x,y+2,'spark'); c:px(x,y,'shine')
 end
end
s:tag("Shallows",1,1)
s:duration(1,1000)
return s
