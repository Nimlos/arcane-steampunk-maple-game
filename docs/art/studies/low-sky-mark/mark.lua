-- Low Sky. The clearance, screen origin (35, 0).
local palette={table.unpack((require("palette")))}
local function ramp(prefix, codes)
  local r={}
  for hex in codes:gmatch("%x+") do
    r[#r+1]=prefix..(#r+1)
    palette[#palette+1]={r[#r],"#"..hex}
  end
  return r
end
local slate=ramp("slate","201927 281e2d 302637 393145 453c53 514861 615977 766e87 928697 b3a2a3 d6c0ad fbe6c5")
local ore=ramp("ore","211927 2c202d 392935 48323e 5b4149 705456 8c665b a97c60 c99467 e5b67b ffe0a2")
local hay=ramp("hay","534132 746033 938038 b3983c d8b34b f5ce5a ffe68a fff2b0")
local s=px.sprite{w=570,h=196,palette=palette}
local c=s:layer("Low Sky")
local floor,abs,min,max=math.floor,math.abs,math.min,math.max
local function shade(r,t) return r[max(1,min(#r,floor(t+.5)))] end
local function hash(x,y)
  local z=(x*71+y*311+151)%8191
  return (z*z*127%8191)/8191
end
local function cloud(x,y)
  local a,b=floor(x),floor(y)
  x,y=x-a,y-b
  return (hash(a,b)*(1-x)+hash(a+1,b)*x)*(1-y)
       +(hash(a,b+1)*(1-x)+hash(a+1,b+1)*x)*y-.5
end
local function profile(p,x)
  for i=3,#p,2 do
    if x<=p[i] then
      return p[i-1]+(p[i+1]-p[i-1])*(x-p[i-2])/(p[i]-p[i-2])
    end
  end
  return p[#p]
end

-- The beds slope up to the right. Their spacing compresses in the deep shade.
local rim={0,42,37,32,55,33,90,42,132,48,165,44,213,50,277,43,317,35,358,37,395,31,423,34,467,27,515,19,547,13,569,18}
local foot={0,67,13,90,32,102,46,137,68,149,94,171,109,175,125,189,147,195,412,195,437,188,472,171,487,167,514,138,527,130,542,100,560,81,569,60}
local beds={
  {0,75,60,67,102,65,161,63,193,59,256,57,304,51,401,36,455,30,569,19},
  {0,94,52,90,111,85,162,83,216,80,265,68,347,55,385,49,467,41,569,22},
  {0,99,67,99,107,111,169,102,224,97,278,86,316,79,383,68,461,65,569,49},
  {0,145,55,139,92,130,152,125,243,120,322,114,366,109,407,96,473,91,569,66},
  {0,162,103,148,204,141,285,138,348,130,388,122,457,117,512,106,569,90},
  {0,181,137,165,255,158,342,153,418,137,492,131,569,106},
  {0,197,106,178,171,175,271,173,358,168,446,155,525,144,569,125},
  {0,205,128,189,224,184,323,185,412,179,499,168,569,148}
}
-- Through joints break at different depths. The offset determines which
-- cheek catches light at the lip of each fracture.
local joints={
  {0,23,59,105,127,162,261,321,353,401,454,532,550,600},
  {0,34,93,136,208,248,283,331,384,445,484,551,600},
  {0,47,82,121,186,227,312,374,418,463,509,558,600},
  {0,62,132,196,267,344,421,488,527,600}
}
local heights={}
for x=1,568 do
  local h=floor(profile(rim,x)+3*cloud(x/13,6)+2*cloud(x/4,12))
  heights[x]=h
  local bottom=floor(profile(foot,x)+((x<147 or x>412) and cloud(x/6,2)*2 or 0))
  local cuts={}
  for i,p in ipairs(beds) do cuts[i]=profile(p,x)+4*cloud(x/21,i)+1.4*cloud(x/6,i) end
  for y=h,bottom do
    local i=1
    while cuts[i] and y>cuts[i] do i=i+1 end
    local a=max(h,cuts[i-1] or h)
    local b=cuts[i] or 197
    local u=x+(x-245)*.0023*(y-62)
    local grain=cloud((x+.7*y)/6,y/5)
    local flake=cloud((x+.55*y)/2,y/2)
    u=u+grain*5+flake*1.6+cloud(x/16,y/17)*10
    local cracks=joints[min(4,i)]
    local j=2
    while j<#cracks and u>cracks[j] do j=j+1 end
    local left,right=u-cracks[j-1],cracks[j]-u
    local r=hash(j,i*3)
    local distance=min(x,570-x)
    local edge=max(0,1-distance/147)
    local v=y+.138*x
    local mass=cloud((x+.55*y)/27,v/15)
    local warm=cloud(x/14,v/7)+.42*grain
    local t=6.7+2.6*(r-.5)+2*mass+.95*grain+.51*flake
    if i==1 and j==4 then t=t-1 end
    if y-a<1.6+5*max(0,mass) then t=t+1.4 end
    if left<7+grain*8 then t=t+1.4 elseif right<6+grain*5 then t=t-1.6 end
    if (y-a)*1.8+left<16 then t=t+.9 end
    if b-y<2.8+grain*3 then t=t-1.3 end
    if b-y<.85 or right<1.2 then t=2.2+grain end
    if right<3 and b-y<5 then t=1.6 end
    -- Stretch a single cool shadow across the entire underside.
    local shadeEdge=96+edge*42-.089*x+mass*6
    local shadow=max(0,min(1,(y-shadeEdge)/66))
    local value=t*(1-.71*shadow)+edge*1.2
    if y>shadeEdge and i>=4 then value=value-.5 end
    if y>175 then value=value+(y-175)*.106 end
    if y>138 and i>=6 and distance>104 then
      local blend=min(1,(y-138)/34,(distance-104)/24)*.67
      local reflected=1.6+mass+cloud(x/45,y/3)+max(0,y-172)*.09
      value=value*(1-blend)+reflected*blend
    end
    if y==bottom or x==1 or x==568 then value=1 end
    if y==h and r>.27 then value=10.4+grain*3 end
    c:px(x,y,shade((warm>.28 or (b-y<3 and warm>.05)) and ore or slate,value))
  end
end

-- Prairie crown. The pale seed heads bend right while the root mat
-- clings to the brow in torn clumps.
local crown={0,30,39,23,92,20,130,21,163,25,206,26,252,31,309,24,372,20,444,14,511,10,569,9}
for x=1,568 do
  local h=heights[x]
  local top=floor(profile(crown,x)+3*cloud(x/13,21)+hash(x,4)*2)
  local overhang=cloud(x/32,44)+.26*cloud(x/7,55)
  local tip=max(h-1,floor(h+overhang*16))
  for y=top,tip do
    local brush=cloud((x+y*.7)/3,y/4)
    local t=5.1+cloud(x/15,y/6)*3+brush*2+cloud((x+y*.75)/2,y/2)*1.5
    if y-top<2 then t=t+1 end
    if y>h-6 then t=t-(y-h+6)*.41 end
    if y>tip-3 then t=t-1.6 end
    if y>h+overhang*16 then t=2.8+brush*1.6 end
    c:px(x,y,shade(hay,t))
  end
  if x<556 and hash(x,12)<.39+.65*cloud(x/22,14) then
    local len=floor(2+hash(x,3)*5+max(0,cloud(x/30,21))*16)
    len=min(len,top-3)
    local lean=floor(len*(.35+hash(x,24)*.51))
    c:line(x,top+2,x+lean,top-len,shade(hay,3+hash(x,5)*4))
    if len>=6 then
      c:line(x+lean-1,top-len+1,x+lean+3,top-len-2,hay[7])
      c:line(x+lean+1,top-len,x+lean+3,top-len-1,hay[6])
    end
  end
  if x>6 and tip>h and hash(x,9)<.6 then
    local length=floor(2+hash(x,13)*6)
    c:line(x,h-2,x-3,h+1,hay[4])
    c:line(x-3,h+1,x-5,h+length,shade(hay,2+hash(x,7)*3))
  end
end
-- Outcrops interrupt the rolling horizon.
local function crag(x,y,w,h,t)
  local function p(d,points)
    local a={}
    for i=1,#points,2 do
      a[#a+1]={x+floor(w*points[i]),y-floor(h*points[i+1])}
    end
    c:poly(a,shade(slate,t+d))
  end
  p(-3,{0,0,.14,.6,.51,1,.76,1,1,.4,1,.08,.54,-.05})
  p(0,{.03,.12,.17,.6,.53,.98,.69,.97,.48,.16})
  p(2,{.09,.24,.17,.6,.53,.98,.35,.64,.27,.25})
  p(3,{.15,.6,.49,1,.75,1,.89,.7,.54,.85})
  p(-1,{.68,.78,.85,.58,.97,.23,.55,.16})
end
crag(66,22,44,13,6)
crag(97,23,22,6,6)
crag(119,24,12,4,7)
crag(179,36,39,9,6)
crag(467,19,30,7,5)
for x=6,560 do
  local y=floor(profile(crown,x)+hash(x,2)*7)
  if hash(x,15)<.67 then
    c:line(x,y+1,x+3,y-3,shade(hay,3+hash(x,8)*4))
    c:line(x+1,y+1,x+5,y-1,shade(hay,4+hash(x,7)*4))
  end
end
-- The smallest chips hang free in the two wedges of daylight.
for _,p in ipairs({
  {17,114,10,8},{34,137,3,3},{51,160,6,4},{78,176,3,2},
  {99,189,7,5},{120,193,2,2},{454,191,4,3},{481,181,9,6},
  {496,173,2,2},{519,157,6,5},{532,144,3,2},{547,127,11,8}
}) do
  local x,y,w,h=table.unpack(p)
  local d=x<250 and 1 or -1
  if d<0 then x=x+w end
  w=w*d
  local u,v=x+w,y-h
  local m,n=x+floor(w*.4),y-floor(h*.56)
  c:poly({{x,v+1},{x+d,v},{m,v},{u,n},{u,y},{u-2*d,y},{x+d,n}},slate[3])
  c:line(x+d,v,m,v,slate[9])
  c:line(x+d,v+1,u-d,y-1,slate[7])
  c:line(m,v+1,u,n,slate[5])
end
return s
