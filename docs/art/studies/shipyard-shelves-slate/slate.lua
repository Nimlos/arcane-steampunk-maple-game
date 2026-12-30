-- Shipyard Shelves. A repeating course of dressed limestone on dipping slate.
local p={table.unpack((require("palette")))}
for _,pair in ipairs({
  {"fissure","#152f40"},{"wet","#1d4056"},{"ink","#254860"},
  {"dark","#305269"},{"blue","#3d607b"},{"face","#4c708c"},
  {"scree","#5c7992"},{"mica","#788997"},{"ore","#968f81"},
  {"ledge","#46553c"},{"olive","#778138"},{"grass","#acb534"},
  {"gold","#e7d943"},{"sun","#fff496"},{"chalk","#fff8e4"},
  {"ice","#92b6da"},{"snow","#bfdafa"},{"drift","#e0edff"},{"white","#fffefa"}
}) do p[#p+1]=pair end
local s=px.sprite{w=640,h=90,palette=p}
local c=s:cel("slate",1)
local function hash(x,y)
  local n=(x*374761393+y*668265263+1447)&0xffffffff
  n=((n ~ (n >> 13))*1274126177)&0xffffffff
  return (n ~ (n >> 16))%997
end
-- Tilt the fracture field from Fern Pools, wrapping the sites every 32 columns.
local ramp={"fissure","wet","ink","dark","blue","face","scree","mica","ore"}
for y=12,85 do
  for x=0,639 do
    local h=hash(x,y)
    local u=(x+y*.6+hash(x//5,y//4)%2)%640
    local v=y*.57+hash(x//8,y//4)%2*.5
    local a,b,first,second=nil,nil,1e5,1e5
    for i=u//20-1,u//20+1 do
      for j=v//16-1,v//16+1 do
        local seed={i*20+hash(i%32,j)%17,j*16+hash(i%32,j+37)%14,hash(i%32,j-8)}
        local d=(u-seed[1])^2+(v-seed[2])^2
        if d<first then
          second,b,first,a=first,a,d,seed
        elseif d<second then second,b=d,seed end
      end
    end
    local dx,dy=b[1]-a[1],b[2]-a[2]
    local gap=(second-first)/(2*math.sqrt(dx^2+dy^2))
    local value=3+a[3]%4
    if dx+dy<0 and gap<1+a[3]%3 then value=value+1
    elseif dx+dy>0 and gap<3 then value=value-1 end
    if hash(u//4,y//6)%6==0 then value=value+1 end
    if gap<.54 then value=1 end
    if y<19+h%3 or y>76+h%5 then value=value-1 end
    if h%31==0 then value=value+1 end
    if y<83+hash(x//7,23)%3 then
      c:px(x,y,ramp[math.max(1,math.min(9,value))])
    end
  end
end

-- Windblown snow collects along broken ledges.
local function drift(nodes)
  for i=2,#nodes do
    local a,b=nodes[i-1],nodes[i]
    for x=a[1],b[1]-1 do
      local t=(x-a[1])/(b[1]-a[1])
      local y=math.floor(a[2]*(1-t)+b[2]*t)
      local bottom=math.floor(a[3]*(1-t)+b[3]*t)
      local n=hash(x,6)
      if bottom-y>2 and y>10 then
        y=y-hash(x//4,9)%2
        bottom=bottom+hash(x//5,42)%2
      end
      if bottom>10 then
        c:line(x,bottom,x,bottom+1+n%2,"ink")
        if hash(x//7,8)%4==0 then c:px(x,bottom+1,n%3==0 and "olive" or "ledge") end
      end
      for v=y,bottom do
        local k=v-y
        local color=k==0 and "white" or k<3+n%2 and "drift" or "snow"
        if v==bottom and k>1 and n%4~=0 then color="ice" end
        c:px(x,v,color)
      end
    end
  end
end
drift{{37,21,21},{60,23,27},{82,32,34},{104,36,37},{120,31,37},{145,38,42},{156,38,41},{175,46,46}}
drift{{98,54,54},{126,47,51},{157,39,48},{175,44,46}}
drift{{154,71,71},{178,63,69},{203,68,76},{220,80,81}}
drift{{239,34,34},{257,27,32},{273,35,36},{286,37,42},{306,34,38},{341,33,33}}
drift{{300,78,78},{339,64,70},{353,61,67},{366,69,69}}
drift{{422,55,55},{461,46,52},{500,29,30}}
drift{{480,72,72},{520,61,73},{556,45,57},{586,33,42},{612,40,44},{638,32,32}}
drift{{14,5,5},{29,1,6},{47,5,5}}
drift{{69,5,5},{87,2,6},{111,5,5}}
drift{{281,5,5},{300,3,5},{310,5,5}}
drift{{466,5,5},{479,2,6},{500,5,5}}
drift{{580,5,5},{602,1,6},{618,5,5}}

-- Chipped coping. Carry the last block across the wrap.
local x=-7
for i=1,26 do
  local w=i==26 and 633-x or 22+hash(i,8)%6
  for k=0,w-1 do
    local u=(x+k)%640
    local n=hash(u,10)
    local edge=k==0 or k==w-1
    local bevel=9+(edge and 1 or 0)
    c:line(u,5,u,15,"fissure")
    c:line(u,5,u,bevel,edge and "linen" or "chalk")
    c:px(u,5,n%3==0 and "linen" or "linen_l")
    if n%6==1 then c:px(u,7,"linen_l") end
    c:px(u,bevel,edge and "linen_d" or "linen_l")
    if k>0 then
      c:line(u,bevel+1,u,13+(edge and 0 or 1),n%3==1 and "mica" or "iron")
      c:px(u,bevel+1,n%3==0 and "linen" or "iron_l")
      if n%5==1 then c:px(u,bevel+2,"linen_d") end
    end
  end
  x=x+w
end
for _,x in ipairs{6,33,37,92,124,165,179,241,247,256,302,355,374,409,461,505,517,555,603,631} do
  for d=-6,6 do
    local u=(x+d)%640
    local n=hash(u,42)
    local v=16+math.floor((6-math.abs(d))*.6)-n%4
    c:line(u,13,u,v,"ledge")
    c:px(u,13,n%3==0 and "grass" or "olive")
    if n%3==0 then c:px(u,14,"olive") end
  end
end
for _,x in ipairs{4,57,126,150,194,228,275,313,330,401,414,450,487,541,561,624} do
  for d=-7,7 do
    local u=(x+d)%640
    local n=hash(u,7)
    c:px(u,5,n%3==0 and "olive" or "grass")
    local h=(8-math.abs(d))*(n%6)//8
    c:line(u,5,u+d//3,5-h,"olive")
    c:px(u+d//3,5-h,n%3==0 and "sun" or "gold")
  end
end
return s
