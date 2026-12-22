-- Weeping willow at the two ends of the crossing. Keep the centre open
-- above the iris, including during the return jump.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"bark","#302442"},{"bough","#62414a"},{"amber","#a66e54"},
  {"dark","#183250"},{"fir","#145060"},{"bay","#22746a"},{"leaf","#549454"},
  {"gold","#a3b732"},{"shoot","#edcf42"},{"sun","#fff18b"},
  {"wake","#88d3e6"},{"pool","#153259"},{"lily","#ce74ce"},{"bloom","#ffb5ea"}
}) do p[#p+1]=v end
local s=px.sprite{w=1280,h=306,palette=p}
local c=s:cel("willows",1)
local round=function(x) return math.floor(x+.5) end
local function hash(x,y)
  local n=(x*23884129+y*88431237+45)&0xffffffff
  n=((n ~ (n>>13))*1274126177)&0xffffffff
  return (n ~ (n>>16))%65521
end

local ramp={"dark","fir","bay","leaf","gold","shoot","sun"}
local function plume(x,y,length,light)
  local phase=hash(x,y)%16
  local function at(i)
    return x+round(1.7*math.sin(phase+i*.17)+i*.07)
  end
  for i=0,length do
    c:px(at(i),y+i,"fir")
  end
  for i=length,0,-4 do
    local h=hash(x,i)
    local j=i+(h%3)
    local a,b=at(j),y+j
    local d=(i//4)%2==0 and 1 or -1
    local u,v=a+d*(1+h%4),b+4+h%6
    local lit=math.max(1,math.min(5,light+(h//7)%3-1+(i>length-7 and 1 or 0)))
    c:poly({{a,b},{u,b+3},{u+d,v},{u-d,b+5}},ramp[lit])
    c:line(a,b+1,u,b+4,ramp[lit+1])
    c:line(u,b+4,u+d,v-1,ramp[lit+1])
    if h%3==0 then c:line(a,b,u,b+3,ramp[lit+2]) end
  end
end

local function willow(x,d,reach,height)
  -- A forked limb rises out of the picture, with leaf curtains on both sides.
  local function at(i)
    return x+d*i,round(height*(1-i/reach)^2-10+4*math.sin(i*.065))
  end
  for i=1,reach,5 do
    local u,v=at(i)
    plume(u,v-12,16+hash(i,x)%36,1)
  end
  for i=0,reach do
    local u,v=at(i)
    local r=round(2+8*(1-i/reach))
    c:fill(u,v-r,1,2*r+1,"bark")
    c:fill(u,v-r+1,1,r,"bough")
    c:fill(u,v-r+1,1,hash(u,v)%4,"amber")
    if i%34==4 then c:line(u,v,u+d*32,v-32,"bark") end
  end
  for i=0,reach,4 do
    local u,v=at(i)
    local h=hash(u,v)
    local scale=math.max(0,1-i/reach)
    local len=round((.4+.6*scale)*(18+h%44+10*math.cos(.23*i)))
    plume(u,v-20,len,2+h%3)
    if i%20==0 then plume(u+3,v-8,len+13,4) end
  end
  for i=0,reach//2,5 do
    local u=x+d*i
    plume(u,-7,7+hash(u,x)%36,2+hash(x,u)%3)
  end
end
willow(-4,1,181,74)
willow(1284,-1,182,89)
for _,group in ipairs({{235,94},{920,78}}) do
  for i=0,group[2],4 do
    local x=group[1]+i
    plume(x,-14,round((16+hash(x,3)%28)*math.sin(math.pi*i/group[2])),2+hash(x,1)%3)
  end
end

-- Small rafts float in the narrow visible strip beneath the bridge.
for _,x in ipairs({32,152,311,457,633,790,994,1141,1257}) do
  local y=300+hash(x,0)%4
  for i=0,6 do
    local h=hash(i,x)
    local u,v=x+h%37-18,y+h%6-2
    c:ellipse(u,v,6,2,"pool",true)
    c:ellipse(u,v-1,5,1,i%3==0 and "leaf" or "gold",true)
    c:line(u-4,v-2,u-1,v-2,"shoot")
    c:fill(u+1,v+2,4,1,"wake")
  end
  for j=-2,2 do
    local u,v=x+j*3,y-9+math.abs(j)*2
    c:poly({{x,y},{u-2,v+3},{u,v},{u+2,v+3}},"lily")
    c:line(u,v,x,y-2,"bloom")
    c:px(u,v,"linen_l")
  end
  c:fill(x-2,y-3,5,2,"sun")
end
s:tag("Willows",1,1)
s:duration(1,1000)
return s
