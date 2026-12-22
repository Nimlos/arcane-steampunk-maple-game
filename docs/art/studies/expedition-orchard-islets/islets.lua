-- Bellfruit Orchard, flooded groves. Side elevation 960 x 256 at (0,0).
-- Shares 50% parallax with the lake. Reserve the lowest 66 rows for play.
local palette={table.unpack((require("palette")))}
-- Haze over water softens bark and ruins to the distant wetland's blues.
for _,p in ipairs({
  {"fir","#397690"}, {"bay","#488e98"}, {"leaf","#60ada2"},
  {"sage","#8dcca6"}, {"shoot","#cfdfa2"}, {"tip","#ffeca0"},
  {"stem","#506484"}, {"limb","#6a7ca0"}, {"ring","#aa9fae"},
  {"rock","#8d99a8"}, {"sun","#ced4bc"}, {"fruit","#e6ac72"},
  {"wake","#abdfdb"}, {"wave","#79c6ce"},
  {"glint","#efd99d9e"}, {"deep","#205579bf"}, {"shallow","#54959d60"},
}) do palette[#palette+1]=p end
local s=px.sprite{w=960,h=256,palette=palette}
local c=s:cel("islets",1)
local round=function(n) return math.floor(n+.5) end
local function hash(x,y)
  local n=(x*374761393+y*668265263+1447)&0xffffffff
  n=((n ~ (n >> 13))*1274126177)&0xffffffff
  return (n ~ (n >> 16))%65521
end

-- Keep the leading edge broken, especially below the navigable shelves.
local function bank(x,y,w)
  c:ellipse(x,y-2,w,2,"fir",true)
  for a=x-w,x+w,3 do
    local h=hash(a,x)
    local height=round((.25+.75*(1-((x-a)/w)^2))*(4+h%7))
    c:fill(a,y-height,3,height,"fir")
    c:fill(a,y-height,3,math.min(2,height),"leaf")
    for j=0,2 do
      local i=a+j
      local tip=y-height-hash(i,y)%4
      c:line(i,y-height,i+j-1,tip,j==0 and "sage" or "leaf")
      if h%5==1 then c:px(i+j-1,tip-1,j==2 and "tip" or "shoot") end
    end
  end
  for i=0,w do
    local k=hash(i,x)
    local a=x-w+k%(2*w)
    local d=hash(i,y)%17+1
    if i<w//4 then
      c:fill(a-3,y-k%2,3+k%8,1,i%4==0 and "wake" or "wave")
    elseif k%23==1 then
      c:fill(a,y+d,2+k%3,1,"glint")
    else
      c:fill(a,y+d,2+k%8,1,d<6 and "deep" or "shallow")
    end
  end
end

-- Grow light, tapered leaf sprays from overlapping blue-green shadow masses.
local function spray(x,y,r,far)
  local base=far and "bay" or "fir"
  c:ellipse(x,y,r,round(r*.64),base,true)
  for j=1,2*r do
    local h=hash(x+j,y)
    local a=x+h%(r*2)-r
    local b=y+(h//127)%r-r//2
    local w=2+(h//37)%math.max(2,r//3)
    c:ellipse(a,b,w,2,base,true)
    c:line(a,b,a+(h%3-1),b+3,base)
  end
  for j=1,r*r//2 do
    local h=hash(x-j,y)
    local a,b=h%(r*2)-r,(h//73)%(r+2)-r*2//3
    if a*a+2*b*b<r*r then
      local shade=b*2+a//2+hash(x+j,y)%6
      local col=shade>4 and "bay" or shade>0 and "leaf" or shade>-r//2 and "sage" or "shoot"
      local u,v=x+a,y+b
      c:line(u,v,u+2,v-1,col)
      c:px(u+2,v,col)
      if shade<0 and h%6==0 then c:px(u,v-1,far and "shoot" or "tip") end
    end
  end
end

local function bell(x,y,far)
  if far then
    c:fill(x,y,2,3,"brass_l")
    c:px(x,y,"tip")
  else
    c:line(x,y-2,x,y,"stem")
    c:ellipse(x,y+2,2,2,"fruit",true)
    c:fill(x-1,y,2,4,"brass_l")
    c:fill(x-2,y+3,5,1,"brass_l")
    c:fill(x-1,y+1,1,2,"tip")
    c:px(x-1,y+1,"linen_l")
  end
end

local function tree(x,y,r,lean)
  local far=r<10
  local function at(a,b) return {x+round(lean*a*r/10),y-round(b*r/10)} end
  local function path(color,...)
    local raw,p={...},{}
    for i=1,#raw,2 do p[#p+1]=at(raw[i],raw[i+1]) end
    c:poly(p,color)
  end
  -- Bent trunks, splayed roots and one long, low fruiting branch.
  path("stem",-12,4,-5,9,-2,16,-4,23,-14,29,-7,28,0,25,5,31,9,30,3,21,
    4,18,11,19,19,24,16,19,10,16,3,15,2,8,10,4)
  path("limb",-9,5,-3,9,0,16,-3,23,-10,27,-4,25,2,20,2,15,0,9,3,6)
  path("ring",-8,5,-3,8,0,13,-1,8)
  local hanging={}
  for k,b in ipairs({{-17,26},{-9,33},{0,35},{12,31},{21,25},{-2,26},{7,29},{-12,25}}) do
    local h=hash(x,k)
    local p=at(b[1],b[2]+h%5-2)
    local a,d=p[1],p[2]
    spray(a,d,r-1+h%3,far)
    hanging[k]={a+(h//19)%5-2,d+r//3}
  end
  for i,p in ipairs(hanging) do
    local a,b=p[1],p[2]
    bell(a,b,far)
    if not far and i%2==1 then bell(a+6,b+2,false) end
  end
  bank(x,y,r*3)
end

-- Voussoirs mark the former watercourse. Leave the openings clear.
local function arch(x,y,r,broken)
  local thick=round(r*.55)
  local mid=y-r-3
  for _,side in ipairs({-1,1}) do
    local a=side==1 and x+r or x-r-thick
    for z=mid,y,5 do
      c:fill(a,z,thick,5,"stem")
      c:fill(a,z,thick-1,4,hash(z,a)%2==1 and "limb" or "rock")
      c:fill(a,z,1,4,"sun")
    end
    c:fill(a-2,mid,thick+4,2,"limb")
    c:fill(a-2,mid,thick+3,1,"ring")
    for k=0,3 do
      local u=a+side*7*(k+1)
      local h=hash(u,x)%8+4
      c:fill(u,y-h,8,h,"limb")
      c:fill(u+1,y-h,6,3,"rock")
      c:fill(u,y-h-1,8,1,"sage")
    end
  end
  local function point(i,radius)
    local angle=math.pi*i/11
    return {x-round(radius*math.cos(angle)),mid-round(radius*math.sin(angle))}
  end
  for i=0,10 do
    if not broken or i<4 or i>8 then
      local a,b=point(i,r),point(i+1,r)
      local d,e=point(i,r+thick),point(i+1,r+thick)
      c:poly({a,b,e,d},i%3==2 and "ring" or "rock")
      c:path({a,b},"stem")
      c:line(a[1],a[2]+1,b[1],b[2]+1,"stem")
      c:path({d,a},"limb")
      c:path({d,e},"sun")
      if i<5 or i==6 or i>8 then
        local u,v=d[1],d[2]
        c:ellipse(u,v,4,2,"leaf",true)
        for j=-3,3 do
          local h=hash(u+j,x)
          c:line(u+j,v,u+j,v+h%7,"bay")
          c:line(u+j,v-1,u+j-1,v-h%4,"sage")
          if h%3==1 then c:px(u+j-1,v-h%4,"tip") end
        end
      end
    end
  end
  bank(x-r-9,y,23)
  bank(x+r+10,y,21)
end

-- Group the trees into groves, with open water along the sun's path.
tree(219,121,11,1)
tree(267,118,8,-1)
tree(333,113,9,1)
tree(587,121,10,1)
tree(665,123,12,-1)
tree(754,116,8,-1)
tree(937,119,6,1)
tree(111,131,12,-1)
tree(398,128,10,1)
tree(859,133,11,1)
arch(279,146,10,true)
arch(712,143,10,false)
tree(42,154,19,1)
tree(471,145,17,-1)
tree(912,158,20,-1)
arch(135,167,14,false)
arch(544,170,15,false)
bank(355,161,13)
bank(792,153,15)
s:tag("FloodedGroves",1,1)
s:duration(1,1000)
return s
