-- Old Waterline, 640 x 54. Sunlit moss spills over a dark cut bank.
local p={table.unpack((require("palette")))}
for _,pair in ipairs({
  {"deep","#251f2b"},{"peat","#392c36"},{"shale","#4a3b42"},
  {"grey","#614e50"},{"dust","#80655b"},{"pale","#ac8567"},
  {"wet","#25313d"},{"blue","#394655"},{"slate","#50606a"},
  {"damp","#232b25"},{"root","#38421b"},{"shade","#56651b"},
  {"green","#81901b"},{"tip","#b0b51e"},{"gold","#dfc830"},
  {"spark","#ffed78"}
}) do p[#p+1]=pair end
local s=px.sprite{w=640,h=54,palette=p}
local c=s:cel("terrain",1)
local function hash(x,y)
  local n=(x*374761393+y*668265263+1447)&0xffffffff
  n=((n ~ (n >> 13))*1274126177)&0xffffffff
  return (n ~ (n >> 16))%997
end
local function ramp(t,n) return t[math.max(1,math.min(#t,n))] end

-- Flatten the Fern Pools fracture field into bands of embedded stones.
-- The field repeats every 50 cells and samples neighbours across the seam.
local sites={}
for i=-3,52 do
  sites[i]={}
  for j=-1,7 do
    local x=12.8*i+hash(i%50,j)%12
    local y=8*j+hash((i+1)%50,j+1)%8
    sites[i][j]={x,y,hash(i%50,j+18)}
  end
end
local earth={"deep","peat","shale","grey","dust","pale"}
local stone={"deep","wet","blue","slate","iron","linen_d"}
c:fill(0,0,640,44,"deep")
for x=0,639 do
  local toe=45+hash((x+5)%640//16,5)%4+hash((x+1)%640//4,72)%2
  for y=13,toe do
    local n=hash(x,y)
    local u=x+(y-32)*.32+hash((x+1)%640//4,y//3)%3+n%2
    local v=y+hash((x+2)%640//5,y//3)%2
    local a,b,first,second
    first,second=1e5,1e5
    for i=u//12.8-1,u//12.8+1 do
      for j=v//8-1,v//8+1 do
        local seed=sites[i][j]
        local d=(u-seed[1])^2+(v-seed[2])^2
        if d<first then
          second,b,first,a=first,a,d,seed
        elseif d<second then
          second,b=d,seed
        end
      end
    end
    local dx,dy=b[1]-a[1],b[2]-a[2]
    local gap=(second-first)/(2*math.sqrt(dx^2+dy^2))
    local value=2+a[3]%3
    if y<24+hash(x//10,44)%7 then value=value-1 end
    if hash((x+1)%640//4,y//3)%6==0 then value=value-1 end
    if dx>dy and gap<1+a[3]%3 then
      value=value+1
      if gap<1 and a[3]%4==0 and n%4~=0 then value=value+1 end
    elseif dx<=dy and gap<2 then value=value-1 end
    if gap<.43 then value=1 end
    if y>toe-4 then value=value-1 end
    c:px(x,y,ramp((a[3]%5==0 or y>=toe-1) and stone or earth,value))
  end
end

-- A few deep tongues of peat alternate with exposed faces.
local drops={{-2,7,9},{39,12,16},{70,6,6},{116,11,15},{139,10,8},
  {204,9,10},{219,5,7},{252,13,19},{315,8,11},{329,6,7},
  {405,11,9},{414,8,15},{449,6,4},{492,9,11},{521,12,17},{581,5,8},{626,10,15}}
local function fringe(x)
  x=x%640
  local rise=0
  for _,q in ipairs(drops) do
    local d=(x-q[1]+320)%640-320
    rise=math.max(rise,q[3]*(1-math.abs(d)/q[2]))
  end
  return 16+math.floor(rise)+hash((x+2)%640//8,24)%5+hash((x+1)%640//3,16)%3
end
local moss={"damp","root","shade","green","tip","gold","spark"}
for x=0,639 do
  local base=fringe(x)
  c:line(x,5,x,base+3,"deep")
  c:line(x,5,x,base+1,"outline")
  for y=5,base do
    local v=5-(y-9)//2+hash(x//3,y//2)%2
    c:px(x,y,ramp(moss,v))
  end
end

-- Drooping, forked cushions. Each tuft has a dark return and warm top edge.
for row=3,0,-1 do
  for i=0,212 do
    local n=hash(i,59+row)
    local x=i*3+n%3
    local y=9+(fringe(x)-11)*row//3+n%2
    local reach=2+n%4
    local lean=hash(i,row)%7-3
    local light=5-row+hash(i//2,row+12)%3
    for j=0,reach do
      local u=x+math.floor(lean*math.min(1,j/3))
      local w=(j==reach and 0 or 1)
      for k=-w,w do
        local v=light-j//2+(k==1 and 0 or -1)
        c:px((u+k)%640,y+j+1,ramp(moss,v-2))
        c:px((u+k)%640,y+j,ramp(moss,v))
      end
    end
    c:px(x%640,y,ramp(moss,light))
    if n%3==0 then c:px((x+1)%640,y-1,ramp(moss,light+1)) end
  end
end
return s
