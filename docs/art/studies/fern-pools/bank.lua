-- Pools in the ferns, bank at (0,252). The unbroken walk line is row 8.
-- Reedbank Trail's jittered fracture field, tilted into dipping slate.
local p={table.unpack((require("palette")))}
for _,pair in ipairs({
  {"deep","#201b35"},{"shale","#2b2641"},{"cold","#39304e"},
  {"grey","#4a405b"},{"dust","#5e5271"},{"pale","#847086"},
  {"fleck","#c49d8a"},{"wet","#263355"},{"blue","#485681"},
  {"soil","#362437"},{"rooted","#483326"},{"shade","#41471e"},
  {"moss","#637323"},{"green","#91ab16"},{"lime","#c6d826"},
  {"gold","#f5eb39"},{"glint","#fffd98"},{"spark","#fffde5"}
}) do p[#p+1]=pair end
local s=px.sprite{w=640,h=64,palette=p}
local c=s:cel("bank",1)
local function hash(x,y)
  local n=(x*374761393+y*668265263+1447)&0xffffffff
  n=((n ~ (n >> 13))*1274126177)&0xffffffff
  return (n ~ (n >> 16))%997
end

-- Nearest two sites give the distance to the joint. Break its edge with
-- small chips. West-facing flakes take the sun, undersides catch waterlight.
local sites={}
for i=-2,37 do
  sites[i]={}
  for j=-1,5 do
    local x=18*i+hash(i,j)%17
    local y=13*j+hash(i+1,j+1)%12
    sites[i][j]={x,y,hash(x,y)}
  end
end
local shades={"deep","shale","cold","grey","dust","pale","fleck"}
c:fill(0,8,640,56,"outline")
for y=12,63 do
  for x=0,639 do
    local n=hash(x,y)
    local u=x+(y-32)*.62+hash(x//4,y//3)%3+n%2
    local v=y+hash(x//7,y//3)%2
    local a,b,first,second
    first,second=1e5,1e5
    for i=u//18-1,u//18+1 do
      for j=v//13-1,v//13+1 do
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
    if y<26+hash(x//10,44)%7 then value=value-1 end
    if hash((u+21)//52,5)%5==0 and y>24 then value=value+1 end
    if hash((u//3),y//5)%6==0 then value=value-1 end
    if dx+dy<0 and gap<1+a[3]%3 then
      value=value+1
      if gap<1 and a[3]%4==0 and n%4~=0 then value=value+1 end
    elseif dx+dy>=0 and gap<3 then
      value=value-1
    end
    if gap<.47 then value=0 end
    if n%33==0 and value>2 then value=value+1 end
    local shade=shades[math.min(7,math.max(1,value))]
    if value<=0 then shade="outline" end
    if y>54+n%4 and (dy>0 or n%4==0) then
      if value==2 then shade="wet" elseif value>3 then shade="blue" end
    end
    c:px(x,y,shade)
  end
end

-- Damp fissures and small tufts tucked into the exposed slate.
for i=1,61 do
  local x,y=hash(i,6)%640,23+hash(i,12)%37
  c:path({{x-6,y+9},{x-2,y+5},{x-2,y+3},{x+3,y-1}},"deep",false)
  c:line(x-4,y+8,x-2,y+6,i%5==0 and "pale" or "grey")
  if i%3==0 then
    for k=1,9 do
      local u=x+hash(i,k)%10-5
      local v=y+hash(k,i)%3+math.abs(u-x)//3
      c:line(u,v,u+1,v+2,"shade")
      c:px(u,v,k%3==0 and "green" or "moss")
    end
  end
end

-- Scallops of peat cast shadows below the turf, broken by longer moss tips.
for x=0,639 do
  local n=hash(x,27)
  local drop=15+hash(x//6,17)%4+(hash(x//12,71)%5==0 and 4 or 0)
  local tip=drop+n%3
  c:line(x,10,x,tip+4,"deep")
  c:line(x,10,x,tip+2,"outline")
  c:line(x,10,x,tip,"soil")
  c:line(x,10,x,tip-2,"rooted")
  local fringe=drop-2+hash(x//2,13)%3
  c:line(x,9,x,fringe,"shade")
  c:line(x,9,x,fringe-2,"moss")
  c:line(x,9,x,11+n%3,"green")
  c:line(x,8,x,9+n%2,"lime")
  c:px(x,8,n%3==0 and "glint" or "gold")
end
for x=0,639,2 do
  local n=hash(x,90)
  local tall=1+hash(x//12,52)%3+n%3
  local lean=n%5-2
  c:line(x,10,x+lean,9-tall,"moss")
  c:line(x+1,9,x+lean+1,9-tall,n%2==0 and "gold" or "lime")
  c:line(x,9,x+1+n%2,7,n%4==0 and "glint" or "gold")
  if n%5==0 then c:px(x+lean+1,9-tall,"spark") end
  if n%3==0 or hash(x//10,12)%6==0 then
    local tip=12+hash(x//8,46)%6+n%5+hash(x//12,61)%3
    c:line(x,11,x-1,tip,"moss")
    c:line(x,10,x-1,tip-2,"green")
    c:px(x,12,"lime")
    if n%4==0 then c:line(x,11,x+1,14,"lime") end
    if n%2==0 then c:px(x-1,tip-2,"lime") end
  end
end
for x=0,639 do
  local n=hash(x,49)
  c:px(x,8,n%4==0 and "glint" or "gold")
  if n%5==0 then c:line(x,9,x+2,9,"glint") end
end
return s
