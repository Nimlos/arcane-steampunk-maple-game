-- Hollow Sluice, west face of the shutter. Water runs on its own plane
-- immediately in front of this one. Both follow half the camera travel.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"deep","#303858"},{"seam","#3e4563"},{"wet","#465476"},
  {"slate","#626788"},{"heather","#797996"},{"quartz","#948da5"},
  {"chalk","#b2a1ad"},{"sun","#e8c89f"},{"gleam","#fff2b0"},
  {"gold","#f8be68"},{"amber","#d78f4c"},{"rust","#9e6541"},
  {"umber","#694843"},{"oxide","#638385"},{"patina","#57716d"},
  {"root","#1c4253"},{"fern","#275b58"},{"ivy","#49814f"},
  {"lime","#9cb93c"},{"shoot","#dfdc48"},{"pollen","#fff581"},
  {"bud","#764aae"},{"petal","#cb81ea"},{"bloom","#ffdefc"},
}) do palette[#palette+1]=p end
local s=px.sprite{w=960,h=360,palette=palette}
local c=s:cel("iris",1)
local pi,cos,sin=math.pi,math.cos,math.sin
local function int(n) return math.floor(n+.5) end
local function hash(x,y)
  local n=(x*374761393+y*668265263+1447)&0xffffffff
  n=((n ~ (n >> 13))*1274126177)&0xffffffff
  return (n ~ (n >> 16))%65521
end
local function line(x,y,u,v,col)
  c:line(int(x),int(y),int(u),int(v),col)
end
local function disk(x,y,r,col)
  c:circle(int(x),int(y),r,col,true)
end
local function arc(x,y,r,a,b,col)
  local n=int(math.abs(a-b)*r)+1
  local u,v=x+r*cos(a),y+r*sin(a)
  for i=1,n do
    local t=a+(b-a)*i/n
    local j,k=x+r*cos(t),y+r*sin(t)
    line(u,v,j,k,col)
    u,v=j,k
  end
end
-- Arrises catch the western light. Broad blue patches mark damp courses.
local stone={"deep","seam","wet","slate","heather","quartz","chalk","sun","gleam"}
local function face(x,y,level)
  local n=hash(x,y)
  local patch=hash((x-y//2+n%2)//5,(y+n%2)//4)
  if patch%7==0 then level=level-1 elseif patch%9==1 then level=level+1 end
  if n%97==0 then level=level+2 end
  return stone[math.max(1,math.min(9,level))]
end
local function block(x,y,w,h,tone)
  local k=hash(x,y)
  for v=0,h-1 do
    for u=0,w-1 do
      local m=tone
      if u<3 and k%2==0 then m=m+1 end
      if v==0 or u==0 then m=tone+2+k%2
      elseif v==h-1 or u==w-1 then m=2
      elseif v>=h-3 or u>=w-2 then m=tone-1 end
      if (u+v==0 or w-u+v<3) and k%3==0 then m=2 end
      c:px(x+u,y+v,face(x+u,y+v,m))
    end
  end
  if k%4==0 and h>8 then
    c:path({{x+w//2,y},{x+w//2+2,y+2},{x+w//2,y+4},{x+w//2+1,y+6}},"seam")
  end
end
local function pier(x,y,w)
  local start=y
  while y<204 do
    local k=hash(x,y)
    local h=math.min(204-y,10+k%6)
    local d=w//2-4+k%8
    block(x,y,d,h,4+k%2)
    block(x+d,y,w-d,h,3+k%2)
    y=y+h
  end
  block(x-3,start,w+6,5,6)
  block(x-1,start+5,w+2,3,4)
  block(x-2,191,w+4,6,4)
end
-- Ruined outer galleries. Each aperture stays open to the distant water.
local function arch(x,y,r,w)
  for b=-r-w,0 do
    for a=-r-w,r+w do
      local d=int(math.sqrt(a*a+b*b))
      if d>=r and d<=r+w then
        local t=math.atan(b,a)
        local m=math.floor(t*13/pi)
        local value=4+hash(m,x)%2
        if d<r+5 then value=2
        elseif d==r+5 then value=7
        elseif d==r+6 or d==r+w then value=1
        elseif d==r+w-1 then value=7
        elseif (t*13/pi)%1<.09 then value=1
        elseif (t*13/pi)%1<.18 then value=7 end
        c:px(x+a,y+b,face(x+a,y+b,value))
      end
    end
  end
end
arch(314,164,37,18)
pier(260,157,18)
pier(350,119,23)
arch(726,174,31,16)
pier(682,141,16)
pier(756,171,18)
pier(342,97,35)
pier(367,55,32)
pier(399,29,18)
pier(659,78,32)
pier(636,119,28)
block(357,98,44,7,5)
block(638,145,38,7,5)

-- Last leaf of the shutter. Keep its missing teeth angular against the sky.
local blade={{540,34},{560,63},{570,84},{569,98},{573,96},{578,107},
  {577,115},{572,120},{569,118},{573,138},{570,152},{566,163},
  {584,159},{600,153},{619,141},{635,126},{640,55}}
c:poly(blade,"umber")
-- Glazed bronze, with verdigris spreading in from the outer rim.
for y=44,161 do
  for x=548,636 do
    local l,r
    for i=1,#blade do
      local p,q=blade[i],blade[i%#blade+1]
      if (p[2]<=y and q[2]>y) or (q[2]<=y and p[2]>y) then
        local u=p[1]+(q[1]-p[1])*(y-p[2])/(q[2]-p[2])
        if u<=x then l=math.max(l or 0,u) else r=math.min(r or 1000,u) end
      end
    end
    if l and r then
      local n=hash(x,y)
      local k=hash((x+n%2)//4,(y-x//3+n%2)//5)
      local d=x-l
      local col=d<1 and "gleam" or d<2 and "gold" or d<4 and "rust" or d<13 and "amber" or "rust"
      if d>4 and (k%5==1 or y>139 and k%3==0) then col=k%2==0 and "oxide" or "patina" end
      if n%59==0 then col="gold" end
      if (x-528)^2+(y-144)^2>98^2 then col="umber" end
      c:px(x,y,col)
    end
  end
end
local function gilt(points)
  local shadow={}
  for i,p in ipairs(points) do shadow[i]={p[1]+1,p[2]+1} end
  c:path(shadow,"umber")
  c:path(points,"gold")
end
gilt({{567,161},{583,157},{600,151},{618,140},{633,125}})
gilt({{574,155},{582,140},{596,121},{602,106},{603,93},{598,78}})
for i=0,8 do
  local x,y=603-int((i-2)^2*.43),91+i*5
  gilt({{x,y},{x+5,y-3},{x+8+i,y-9},{x+6+i*2,y-14}})
  gilt({{x-2,y},{x-6,y-6},{x-8-i//2,y-13}})
  line(x,y,x+3,y-2,"gleam")
end
c:path({{574,153},{583,137},{596,119},{601,107},{602,94},{598,79}},"gleam")
c:path({{568,160},{584,156},{598,151}},"gleam")
gilt({{578,147},{586,140},{594,136},{600,137},{602,141},{600,144},{597,144},{596,142}})
gilt({{590,94},{586,92},{582,94},{582,99},{585,101},{587,99},{586,97}})

-- The lower arc was swept away. The active flow and the ram occupy the gap.
local cx,cy=528,144
for y=1,207 do
  for x=cx-143,cx+143 do
    local u,v=x-cx,y-cy
    local d=int(math.sqrt(u*u+v*v))
    local a=math.atan(u,-v)
    local edge=195+hash(x//7,19)%10+hash(x,20)%4
    if d>=101 and d<=143 and y<=edge then
      local joint=(a*20/pi+.5)%1
      local tile=math.floor(a*20/pi+.5)
      local n=hash(tile,d//22)
      local m=4+n%2
      if d<110 then m=2+n%2
      elseif d<120 then m=5+n%2 end
      if d==101 or d==110 or d==119 or d==122 or d==141 then m=1
      elseif d==104 or d==107 then m=4
      elseif d==111 or d==139 then m=7
      elseif d==142 or d==143 then m=u<0 and 8 or 6
      elseif joint<.05 then m=1
      elseif joint<.10 then m=7
      elseif joint>.94 then m=3 end
      if u<0 and d>109 and m>=6 and n%3~=2 then m=m+1 end
      if y>edge-5 then m=2 end
      local col=face(x,y,m)
      if d==120 then col="amber" elseif d==121 then col="gold" end
      c:px(x,y,col)
    end
  end
end
for side=-1,1,2 do
  for j=0,6 do
    local points={}
    for i=0,36 do
      local a=pi*.05*i
      local r=7-.16*i
      local t=side*(.318+.212*j+r*sin(a)/129)
      local d=129-r*cos(a)
      points[i+1]={cx+int(d*sin(t)),cy-int(d*cos(t))}
    end
    gilt(points)
  end
end
for i=1,16 do
  local a=i*pi/8
  local r=i%4==0 and 21 or i%2==0 and 18 or 14
  for _,o in ipairs({1,0}) do
    line(cx+o,23+o,cx+o+r*sin(a),23+o+r*cos(a),o==1 and "umber" or "gold")
  end
end
disk(cx,23,10,"deep")
disk(cx,23,9,"gold")
disk(cx,23,8,"rust")
disk(cx,23,7,"umber")
disk(cx,23,6,"amber")
disk(cx-1,22,5,"gold")
disk(cx-3,20,2,"gleam")

-- The little gateposts carry the same dawn emblem as the great shutter.
local function sunrise(x,y)
  block(x-11,y-26,23,29,4)
  block(x-13,y-29,27,4,6)
  block(x-12,y+2,25,4,5)
  for i=-2,2 do
    local u=x+4*i
    gilt({{x,y},{u,y-14},{u+i,y-19}})
  end
  gilt({{x,y-14},{x-3,y-19},{x,y-23},{x+3,y-19},{x,y-14}})
  disk(x,y,7,"seam")
  arc(x,y,7,-pi,0,"amber")
  arc(x,y,8,-pi,0,"gold")
end
sunrise(352,126)
sunrise(678,117)

-- Branching strands drape across the dry inside lip. Water in the centre
-- stays unbroken below the blade, even in the middle camera position.
local function trail(x,y,n,bright)
  local base=x
  for i=0,n do
    local k=hash(base+i,y)
    local j=base+int(1.3*sin(i/5+base))
    line(x,y+i-1,j,y+i,"root")
    x=j
    if i%3==0 then
      local side=i%2==0 and 1 or -1
      local v=x+side*(1+k%2)
      line(x,y+i,v,y+i+2,"fern")
      line(v,y+i+2,v,y+i+4,"root")
      line(v-1,y+i+1,v-1,y+i+2,
        bright and (i<n//2 and "lime" or "ivy") or "fern")
      if bright and k%3==0 then c:px(v-1,y+i,"shoot") end
    end
  end
end
local function moss(x,y,w,depth)
  for i=0,w,2 do
    local a=x+i
    local k=hash(a,y)
    local b=y+int(1.5*sin(a*.3))+k%3-2
    local d=math.min(i+1,w-i+1,depth,k%depth+3)
    if k%4==0 then trail(a,b,d*2,true) end
    c:ellipse(a,b+2,3,d//2+1,"root",true)
    c:ellipse(a-1,b,3,2,"fern",true)
    line(a-2,b,a+1,b-2,"ivy")
    line(a-2,b-2,a,b-3,"lime")
    if k%3~=1 then line(a-2,b-3,a,b-4,"shoot") end
    if k%5==1 then c:px(a,b-5,"pollen") end
  end
end
local function flower(x,y,h)
  trail(x,y,h,false)
  for i=0,h,2 do
    local side=i%4==0 and 1 or -1
    local a=x+int(sin(i/5+x))
    local d=side*(i<h*.6 and 2 or 1)
    line(a,y+i,a+d,y+i+2,"bud")
    line(a,y+i-1,a+d,y+i+1,"petal")
    c:px(a+d,y+i,"bloom")
  end
end
local function frond(x,y,dir)
  for j=0,3 do
    local u,v=x,y
    for i=1,16 do
      local a=x+dir*int(i*(.26+.26*j))
      local b=y-int((i*3-i*i*.12)*(1-j*.19))
      line(u,v,a,b,"ivy")
      u,v=a,b
      if i%2==0 then
        line(a,b,a+dir*2,b-2,"lime")
        line(a,b,a+dir,b+2,"fern")
        c:px(a+dir,b-2,"shoot")
      end
    end
  end
end
moss(256,157,24,10)
moss(281,118,12,8)
moss(295,111,30,10)
moss(321,112,23,13)
moss(335,97,28,8)
moss(340,158,21,6)
moss(364,56,35,11)
moss(395,30,22,10)
frond(357,95,-1)
frond(394,54,-1)
flower(323,113,18)
flower(330,115,23)
flower(338,114,10)
flower(372,59,18)
moss(659,78,35,13)
moss(664,89,27,9)
moss(686,141,16,7)
moss(702,132,21,10)
moss(743,137,14,7)
moss(751,171,24,8)
frond(670,77,1)
frond(755,170,-1)
flower(685,92,25)
flower(693,80,30)
flower(711,134,13)
-- Moss follows the arch in broken groups, with leaves catching the light
-- on outward steps and deeper ivy rooted under the stones.
for _,p in ipairs({{-1.36,-.77},{-.73,-.37},{.46,.94},{1.08,1.26}}) do
  for i=0,int((p[2]-p[1])*53) do
    local a=p[1]+i/53
    local x,y=cx+int(142*sin(a)),cy-int(142*cos(a))
    if hash(x,y)%4~=1 then moss(x-1,y+1,4,7) end
  end
end
for _,x in ipairs({441,446,452,458,471,477,481,499,517,522,535,539,546}) do
  local y=cy-int(math.sqrt(101^2-(x-cx)^2))
  trail(x,y-2,5+hash(x,y)%22,false)
end
trail(449,78,43,false)
trail(573,120,23,true)
trail(571,157,17,true)
trail(593,18,42,true)
trail(600,24,27,true)
trail(432,42,30,true)
trail(413,61,24,true)
flower(619,39,20)
flower(626,45,13)
s:tag("Iris",1,1)
s:duration(1,1000)
return s
