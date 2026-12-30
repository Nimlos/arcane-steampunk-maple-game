-- Windcut turf and slumping slabs, 640 x 110, repeating side elevation.
local p={table.unpack((require("palette")))}
for _,pair in ipairs({
 {"joint","#15192c"},{"sink","#232941"},{"cold","#303852"},{"blue","#404967"},
 {"slate","#535b76"},{"grey","#6b6d80"},{"warm","#93877f"},{"rim","#daba8c"},
 {"peat","#332330"},{"loam","#513433"},{"clay","#704637"},
 {"leaf","#222e27"},{"pine","#414d24"},{"moss","#737e23"},{"green","#a4b628"},
 {"lime","#d5de37"},{"hay","#f7ee51"},{"spark","#fffca0"},
 {"iris","#543d81"},{"bell","#9552bc"},{"petal","#da87eb"},{"dew","#ffc9ed"}
}) do p[#p+1]=pair end
local s=px.sprite{w=640,h=110,palette=p}
local c=s:layer("terrain")
local seed=596
local function r(n)
 seed=seed*16807%2147483647
 return seed%n
end
local function grain(x,y)
 local n=(x*3478531+y*725377+91)&0xffffffff
 n=((n ~ (n>>13))*1274126177)&0xffffffff
 return (n ~ (n>>16))%997
end
local rock={"joint","sink","cold","blue","slate","grey","warm","rim"}
local soil={"outline","peat","loam","clay"}
local moss={"leaf","pine","moss","green","lime","hay","spark"}
local function pick(t,n) return t[math.max(1,math.min(#t,math.floor(n)))] end
-- Independent tilted beds with a broken bevel along the sunlit fracture.
local start=0
local beds={}
for i,w in ipairs({43,63,29,79,34,52,68,22,47,83,31,55,34}) do
 local bed={x=start,w=w,slope=.23+r(21)/100}
 local top=27+r(22)
 while top<150 do
  local h=20+r(29)
  bed[#bed+1]={top,h,3.8+r(16)/10,r(6)}
  top=top+h
 end
 start=start+w
 beds[i]=bed
end
assert(start==640)
for x=0,639 do
 for y=5,109 do
  local n=grain(x,y)
  local u=(x+.32*y+grain(x//5,y//7)%3*.52+n%3*.27+2*math.sin(y/9))%640
  local b=beds[1]
  for _,q in ipairs(beds) do if q.x<=u then b=q end end
  local a=u-b.x
  local d=b.w-a
  local v=y+a*b.slope+grain(x//6,y//4)%3*.53+n%2*.44
  local m=grain((u//4),(v//5))%7
  local col=pick(soil,2+math.min(1,(y-16)/8)+(m==1 and 1 or 0)-(m==5 and 1 or 0))
  for _,q in ipairs(b) do
   local t,h=v-q[1],q[2]
   if t>=0 and t<h then
    local j=h-t
    local k=q[3]-.012*y
    if a+t*.68<q[4]+2 or d+j*.6<7 then k=1 end
    if a+t*.28<b.w*.31 then k=k+.65 end
    if d+t*.41<b.w*.47 then k=k-.65 end
    if j<3 or d<3+math.sin(y/6)*2 then k=k-1.6 end
    if j<1.1 or d<1.6 then k=1 end
    if t<1+d*.032 and k>2 then k=k+1.6 end
    if t<.84 and k>4 and m>2 then k=k+1 end
    if m==1 then k=k+.64 elseif m==4 then k=k-.68 end
    if n%31==1 then k=k+.8 end
    if y<23 then k=k-1 end
    if y<18 then k=k-2 end
    col=pick(rock,k)
   end
  end
  c:px(x,y,col)
 end
end
-- Hair roots crossing the loose earth.
for _,x in ipairs({30,90,116,194,228,299,363,435,477,539,580,615}) do
 local u=x
 for y=13,27+r(17) do
  local v=u+r(3)-1
  c:line(u+1,y,v+1,y+1,"outline")
  c:line(u,y,v,y+1,y<25 and "leather_l" or "leather")
  if y%8==0 then c:line(u,y,u+4,y+3,"leather") end
  u=v
 end
end
-- Rock violets trailing from joints.
for _,f in ipairs({{12,46,48,.31},{55,61,45,.28},{142,77,51,-.39},
 {228,38,28,-.35},{289,91,21,-.37},{362,50,45,-.29},{459,96,59,-.34},
 {515,36,23,-.27},{546,54,60,-.33}}) do
 local flowers={}
 for i=0,f[3] do
  local x=f[1]+i
  local y=f[2]+math.floor(i*f[4])+r(5)-2
  local h=r(8)+2
  c:line(x,y,x-2,y+h,"leaf")
  c:line(x,y,x-1,y+h//2,pick(moss,2+r(2)))
  c:line(x,y,x+1,y+1,pick(moss,3+r(3)))
  if r(8)==0 then flowers[#flowers+1]={x,y-1} end
 end
 for _,pt in ipairs(flowers) do
  local x,y=table.unpack(pt)
  c:circle(x,y,3,"iris",true)
  c:circle(x,y,2,"bell",true)
  c:line(x-2,y-1,x-1,y,"petal")
  c:line(x+1,y-2,x+2,y-1,"petal")
  c:px(x,y,"dew")
 end
end
-- Sod overhang and short blades combed by the wind.
for x=0,639 do
 local h=13+grain(x//6,17)%4+r(4)
 for y=5,h+2 do
  local k=6.2-(y-6)*.47+grain(x//5,y//2)%3*.52+r(3)*.33
  if y>=h then k=1 elseif y>11 then k=k-1 end
  c:px(x,y,y>h and "outline" or pick(moss,k))
 end
end
for x=0,639 do
 local h=(r(4)+grain(x//9,15)%4)*5//6
 for i=0,h do c:px((x+i)%640,5-i,pick(moss,4+h%2+i//2)) end
 local y=7+r(6)
 c:fill(x,y,2+r(4),1,pick(moss,6-(y-7)*.4+r(2)))
 if r(2)==0 then c:line(x,11,x-2,12+r(4),pick(moss,3+r(3))) end
end
return s
