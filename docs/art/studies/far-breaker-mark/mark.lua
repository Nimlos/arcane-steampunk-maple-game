-- Far Breaker. A sunlit reef window in side elevation, 344 × 205.
local palette = {table.unpack((require("palette")))}
local rock = {"slate","deep","blue","mist","clay","buff","shell","bone","salt"}
local pink = {"wine","berry","rose","petal","pearl"}
local function extend(names,colours)
  for i,name in ipairs(names) do palette[#palette+1]={name,"#"..colours[i]} end
end
extend(rock,{"555371","696c88","8992ad","b5b4bd","cfae96","efcca0","ffe6bb","fff3d4","fffef1"})
extend(pink,{"733c68","b64571","ec5c83","ff93a1","ffdbcb"})
local s=px.sprite{w=344,h=205,palette=palette}
local c=s:layer("sea window")
local sin,round=math.sin,function(x) return math.floor(x+.5) end
local function stone(t) return rock[math.max(1,math.min(9,round(t)))] end
local function poly(points,t)
  local p={}
  for i=1,#points,2 do p[#p+1]={points[i],points[i+1]} end
  c:poly(p,stone(t))
  c:path(p,stone(t),true)
end

-- Crown of eroded reef. Long lee faces alternate with broken sunward tips.
poly({3,202,22,195,46,192,60,183,68,181,86,167,105,159,118,141,
  139,131,153,119,177,106,197,92,230,67,252,52,272,18,
  291,76,309,99,325,107,333,146,328,173,341,202,
  292,202,258,198,276,150,219,116,179,164,203,200,176,203},7)
local function tooth(x,y,h,w)
  local function facet(t,...)
    local p={...}
    for i=1,#p,2 do p[i],p[i+1]=round(x+w*p[i]),round(y+h*p[i+1]) end
    poly(p,t)
  end
  facet(3,-1,1,-.46,.54,-.38,.29,0,0,.1,.04,.2,.39,.39,.54,.43,.76,.76,1)
  facet(5,-.83,1,0,0,.08,.28,.2,.46,.11,.41,.26,.88,.4,1)
  facet(8,-1,1,-.46,.54,-.38,.29,0,0,-.15,.42,-.08,.38,-.16,.65,-.42,.98)
  facet(9,-1,1,-.52,.62,-.3,.33,-.55,.79)
  facet(6,-.51,1,-.22,.58,-.3,.92)
end
for _,p in ipairs({
  {72,161,29,13},{86,134,48,17},{98,152,19,10},{118,127,33,16},
  {142,107,32,14},{165,98,22,14},{191,81,27,12},{200,73,28,11},
  {217,57,38,13},{233,49,26,13},{247,34,37,17},{267,13,51,20},
  {278,2,91,24},{299,40,65,21},{312,65,47,15},{325,83,36,13}
}) do tooth(table.unpack(p)) end

poly({33,197,67,180,111,151,108,148,138,130,174,107,185,104,219,79,
  248,56,258,50,268,36,262,64,277,94,283,162,307,187,309,201,246,199,
  213,134,168,166,200,201,117,202},8)
poly({61,186,109,153,133,141,125,151,171,115,192,104,171,121,127,155,100,161},9)
poly({160,125,225,77,244,67,264,43,251,68,225,81,213,93,217,87},9)

-- A chipped vaulted intrados with a narrower band of reflected sea light.
local vault={{207,205},{192,194},{177,179},{171,164},{172,145},
  {179,132},{191,120},{207,111},{226,107},{244,109},{261,118},
  {273,135},{276,153},{271,175},{257,191},{241,205}}
local function arch(d,t)
  local p={{223,232}}
  for i,a in ipairs(vault) do
    local x,y=a[1],a[2]
    local r=1+d/53
    p[#p+1]={round(223+(x-223)*r),round(159+(y-159)*r)}
    if vault[i+1] then
      local u,v=vault[i+1][1],vault[i+1][2]
      p[#p+1]={round(223+((x+u)/2-223)*r+sin(i*4+d)*1.6),
               round(159+((y+v)/2-159)*r+sin(i*7+d)*2.8)}
    end
  end
  c:poly(p,t and stone(t) or nil)
end
for _,p in ipairs({{20,9},{17,6},{14,4},{11,3},{8,2},{6,4},{4,3},{2,2}}) do arch(p[1],p[2]) end
tooth(294,62,68,16)
tooth(307,85,80,20)
tooth(329,96,65,17)
tooth(292,148,54,30)
tooth(129,166,36,25)
tooth(97,176,25,26)
arch(0)

-- Small changes of direction break the vertical grain into connected flakes.
for y=1,203 do
  for x=1,342 do
    local col=c:get(x,y)
    if col then
      local u=x+.45*y+1.6*sin(.4*y+.33*x)
      local f=.58*sin(.86*u)+.59*sin(.43*u+.27*x)+.38*sin(.73*x+.83*y)
      for j,name in ipairs(rock) do
        if name==col then c:px(x,y,stone(j+f)) break end
      end
    end
  end
end

-- Sea borings. Shade under the lips, then bounce light onto the far wall.
local function pit(x,y,w,h,lean)
  for v=-h-3,h+3 do
    for u=-w-h-3,w+h+3 do
      local b=v/h
      local a=(u+lean*v)/w
      local r=a*a+b*b+.104*sin(a*5+b*3)+.09*sin(b*6-a*3+x)
      local t
      if r<1 then
        t=2.3+a*.64+b*1.14+.52*sin(.65*u+.29*v)+.45*sin(.88*u-.37*v)
        if r>.58 and a+b<0 then t=1.5 end
      elseif r<1+2.7/w then t=(a+b>0 and 8 or 5)
      elseif r<1+5/w and a+b>0 then t=9 end
      if t and c:get(x+u,y+v) then c:px(x+u,y+v,stone(t)) end
    end
  end
end
for _,p in ipairs({
 {87,174,10,5,.9},{77,174,2,3,.6},{104,161,3,5,.5},{116,145,3,5,.4},
 {114,168,5,7,.55},{125,155,3,3,.2},{131,146,2,5,.6},{144,138,9,10,.5},
 {141,177,10,14,.12},{128,172,3,5,.42},{132,192,4,3,0},{154,186,3,6,-.3},
 {148,157,2,3,.1},{157,129,2,5,.46},{170,117,4,5,.67},{181,110,2,2,0},
 {198,99,5,3,.9},{212,92,2,2,0},{225,84,5,4,.65},{234,86,3,3,0},
 {246,78,10,8,.35},{255,65,2,3,.2},{262,87,2,5,-.4},{271,94,3,4,-.25},
 {273,61,4,10,-.18},{278,37,2,5,0},{288,115,3,5,.3},{302,133,4,8,-.25},
 {317,146,6,9,.4},{295,178,4,7,.65},{320,183,8,7,.1}
}) do pit(table.unpack(p)) end

-- Staghorn fans catching the spray. The pale tips are the newest growth.
local function fan(x,y,h,seed)
  local branches={}
  local function branch(u,v,length,angle,depth)
    local a,b=round(u+length*sin(angle)),round(v-length*math.cos(angle))
    branches[#branches+1]={u,v,a,b,depth}
    if depth>0 then
      local curl=sin(seed+#branches*1.1)
      branch(a,b,length*.74,angle*.74+curl*.3,depth-1)
      branch(a,b,length*.66,angle*.68+(curl>0 and -.92 or .92),depth-1)
    end
  end
  for i=-1,1 do branch(x,y,h*.36,i*.92+.18*sin(seed+i),3) end
  for k=1,3 do
    for _,p in ipairs(branches) do
      local u,v,a,b,d=table.unpack(p)
      local r=(d>=2 and 2 or 1)
      if k<3 then
        local color=pink[k==1 and 1 or (d>1 and 2 or 3)]
        for t=0,math.max(math.abs(a-u),math.abs(b-v)) do
          local f=t/math.max(1,math.abs(a-u),math.abs(b-v))
          c:circle(round(u+f*(a-u)),round(v+f*(b-v)),r+1-k,color,true)
        end
      else
        c:line(u-r+1,v-1,a-r+1,b-1,pink[d>1 and 3 or 4])
        if d==0 then c:px(a,b-1,pink[5]) end
      end
    end
  end
end
for _,p in ipairs({
  {35,199,17,6},{52,195,28,5},{65,197,13,9},{90,199,26,10},
  {106,201,15,4},{168,199,13,2},{184,202,18,8},{197,202,10,5},
  {272,201,17,5},{306,144,26,7},{317,134,29,1},{329,131,13,9},
  {328,202,17,4}
}) do fan(table.unpack(p)) end

-- Broken wet edge at the waterline.
for x=0,343 do
  local base=201+round(sin(x*.07)+sin(x*.15))
  for y=196,204 do
    if y>base then c:px(x,y,nil)
    elseif c:get(x,y) and y>=base-1 then
      c:px(x,y,stone(6+sin(x*.27)+sin(x*.74)+2*(base-y)))
    end
  end
end
return s
