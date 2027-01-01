-- The Dew Vault. One fixed limb, its glasswork and the wet groove.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"heart","#321b37"},{"bark","#48243f"},{"split","#603052"},{"wood","#7b4162"},
  {"bud","#995979"},{"sap","#bd787e"},{"warm","#edaa85"},
  {"twig","#493060"},{"vine","#65427e"},{"leaf","#8852a3"},{"lilac","#ae77cb"},
  {"pitch","#422337"},{"umber","#763736"},{"copper","#aa5635"},{"honey","#df893b"},
  {"gold","#ffbe57"},{"wax","#ffe195"},{"sun","#fff9d8"},
  {"well","#250e34"},{"pool","#3b1145"},{"plum","#521555"},{"wine","#74236c"},
  {"berry","#a2388f"},{"foam","#dd71c4"},{"ice","#ffcbef"},
  {"wet","#764678"},{"spray","#b485b6"},{"rose","#f6b6bd"},
}) do palette[#palette+1]=colour end
local s=px.sprite{w=480,h=253,palette=palette}
local c=s:layer("Vault")
local cubic=require("arcane.curves").cubic
local sin,cos,abs,sqrt,floor=math.sin,math.cos,math.abs,math.sqrt,math.floor
local function round(v) return floor(v+.5) end
local function ramp(t,v) return t[math.max(1,math.min(#t,round(v)))] end
local bark={"heart","bark","split","wood","bud","sap","warm"}
local brass={"pitch","umber","copper","honey","gold","wax","sun"}
local function stroke(points,r,col,dx,dy)
  for _,p in ipairs(points) do
    c:circle(p[1]+(dx or 0),p[2]+(dy or 0),r,col,true)
  end
end
local function twig(a,b,d,e,r)
  local q=cubic(a,b,d,e,90)
  for k=0,2 do
    for i,p in ipairs(q) do
      local w=r*(1-i/#q)
      if w>=k then
        c:circle(p[1],p[2]-k*.6,math.max(.25,w-k*1.3),bark[k*2+1],true)
      end
    end
  end
end
local function frond(x,y,n,dir)
  local q=cubic({x,y},{x-9*dir,y+9},{x+7*dir,y+n-8},{x-3*dir,y+n},n)
  c:path(q,"twig")
  for i=4,n,6 do
    local a,b=table.unpack(q[i])
    for _,k in ipairs({-1,1}) do
      local u,v=a+k*(5+sin(i)*2),b+9
      c:poly({{a,b},{u,b+4},{u,v},{a+k,b+6}},"twig")
      c:poly({{a,b+1},{u-k,b+4},{u,v-1},{a+k,b+5}},k<0 and "leaf" or "vine")
      c:line(a,b+1,u-k,b+5,k<0 and "lilac" or "leaf")
    end
  end
end
twig({433,112},{471,72},{417,42},{469,3},19)
twig({454,76},{459,52},{461,63},{474,39},7)
twig({417,65},{392,44},{366,56},{351,1},10)
twig({54,21},{41,24},{20,12},{10,25},4)
twig({138,12},{104,21},{91,60},{29,55},6)
twig({60,31},{69,0},{42,17},{35,2},4)
for _,f in ipairs({{31,53,21,1},{68,53,35,-1},{111,35,23,1},
  {38,18,38,1},{23,23,22,-1},{14,19,34,1},{457,20,19,1},{469,43,23,-1},
  {310,48,25,1},{343,63,38,-1},{356,64,21,1},{360,16,24,1}}) do frond(table.unpack(f)) end

-- Bark grain follows the bend, opening into ridges as the trunk flares.
local function grain(u,v)
  local g=v+1.9*sin(u*.072+v*.12)+sin(.123*u-.11*v)
  return .69*sin(g*.71)+.46*sin(g*1.39)+.32*sin(g*.21+u*.06)+.32*sin(floor(g)*3.4+floor(u/6))
end
for x=13,424 do
  local t=(x-13)/411
  local mid=20+10*sin(x*.044)+4*sin(.108*x)+35*t^5
  local r=(4+23*t^.73+9*t^8+1.8*cos(.16*x))*math.min(1,(x-13)/34)
  for y=math.max(0,round(mid-r)),round(mid+r) do
    local f=(y-mid)/r
    local v=3.45-f*1.5+grain(x,f*25)
    if f>.92 then v=1 elseif f>.82 then v=5+sin(.2*x)
    elseif f<-.94 then v=1 end
    c:px(x,y,ramp(bark,v))
  end
end
for y=30,252 do
  local t=(y-30)/222
  local mid=348+79*sin(t*4.4+.12)+76*t*t
  local r=24+31*t+5*sin(y*.077)+3*sin(y*.16)+48*t^8
  local a,b=round(mid-r),round(mid+r)
  for x=a,b do
    local f=(x-mid)/r
    local v=3.5-f*1.1+grain(y,41*f+sin(t*12)*2)
    if x==a or x==b then v=1 elseif x<=a+2 then v=6 end
    if y>65 or x>395 or not c:get(x,y) then c:px(x,y,ramp(bark,v)) end
  end
end
local function run(q,r)
  stroke(q,r+2,"bark")
  stroke(q,r,"wet")
  stroke(q,r-2,"spray",-2,-1)
  stroke(q,3,"wine")
  stroke(q,2,"pool")
  for i,p in ipairs(q) do
    if i%18<10 then c:px(p[1]-5,p[2]-3,"ice") end
  end
end
local track=cubic({378,52},{406,57},{423,74},{420,93})
for _,p in ipairs(cubic({420,93},{415,141},{344,170},{328,231},120)) do track[#track+1]=p end
run(track,8)

-- Old roots emerge in front of the trunk.
for _,q in ipairs({
  cubic({389,251},{382,197},{456,160},{441,95},130),
  cubic({387,163},{374,190},{379,224},{304,251},130),
  cubic({383,251},{431,183},{413,186},{436,137},130),
  cubic({264,13},{322,62},{354,26},{418,70},130)
}) do
  for i,p in ipairs(q) do
    local h=sin(i*math.pi/#q)
    for k=0,10*h do
      if c:get(p[1]+k,p[2]) then
        c:px(p[1]+k,p[2],ramp(bark,3.2+1.7*sin(k*.65)+.55*sin(i*.36)))
      end
    end
  end
end
for i,p in ipairs(track) do
  local h=sin(i*.18)+.67*sin(i*.5)
  if h>-.5 then
    local x,y=p[1]-12,p[2]-6
    c:circle(x,y,3+h,"leather_d",true)
    c:circle(x-1,y-2,3+h,"brass_d",true)
    c:circle(x-1,y-4,2+h,"brass",true)
    c:line(x-1,y-5,x+1,y-6,"brass_l")
  end
end
for _,f in ipairs({{44,23,26,1},{51,19,17,-1},{76,12,22,1},{88,9,15,-1},
   {142,11,26,1},{151,15,12,-1},{451,43,33,1},{461,33,22,-1},
   {352,32,14,1},{362,25,11,1},{340,33,11,1}}) do frond(table.unpack(f)) end
for i=0,5 do
  c:ellipse(329,233+i*4,24+i*7,6,"wet",true)
  c:ellipse(329,231+i*4,21+i*7,4,"spray",true)
  c:ellipse(329,231+i*4,18+i*6,2,"ice")
end

-- Feed line. The bright side of its glass runs uninterrupted under the ferrules.
local pipe=cubic({238,38},{240,10},{266,16},{294,14})
for _,p in ipairs(cubic({294,14},{342,10},{300,57},{378,52},90)) do pipe[#pipe+1]=p end
stroke(pipe,6,"heart")
stroke(pipe,5,"spray")
stroke(pipe,4,"ice",-1,-1)
stroke(pipe,3,"wet")
stroke(pipe,2,"plum")
stroke(pipe,1,"berry",0,-1)
for i,p in ipairs(pipe) do if i%29<21 then c:px(p[1]-1,p[2]-4,"sun") end end
local function band(x,y,r,h,angle)
  for dx=-r-h-2,r+h+2 do
    for dy=-r-h-2,r+h+2 do
      local i=round(dx*cos(angle)+dy*sin(angle))
      local t=round(dy*cos(angle)-dx*sin(angle))-floor((i/(r+1))^2*1.5)
      local w=r+(abs(t)>=h-2 and 1 or 0)
      if abs(t)<=h and abs(i)<=w then
        local f=i/w
        local z=4-f*1.3+1.3*sin(7*f)+.44*sin(f*19)
        if abs(f+.48)<.15 then z=6.9 end
        if abs(t)==h or abs(i)==w or abs(t)==h-3 then z=1
        elseif abs(t)==h-1 then z=t<0 and 6 or 3
        elseif t==0 then z=z-.65 end
        c:px(x+dx,y+dy,ramp(brass,z))
      end
    end
  end
end
band(271,15,7,5,math.pi/2)
band(320,27,7,5,-.6)
band(371,52,7,8,math.pi/2)

-- Blow the two halves to the same profile. Leave the far mountains visible.
local profile={}
for _,q in ipairs({cubic({13,43},{21,68},{62,78},{62,122},130),
                   cubic({62,122},{62,153},{36,176},{0,176},120)}) do
  for _,p in ipairs(q) do profile[p[2]]=p[1] end
end
local liquid={"well","pool","plum","wine","berry","foam","ice"}
local function level(x) return round(128-2.1*sin(x*.057)-.016*x) end
for y=43,176 do
  local r=profile[y]
  for x=-r,r do
    local d=r-abs(x)
    local f=x/math.max(1,r)
    local h=y-level(x)
    local col
    if h>=0 then
      local l=2.4-f*.48+sin(h*.24+sin(x*.071))*.34+.32*cos(.13*x-.23*h)
      if h<1 then l=7 elseif h<3 then l=5.6 elseif h<5 then l=4 end
      if y>160 then l=l+(y-160)*.14 end
      if d<8 then l=l+1 end
      col=ramp(liquid,l)
    end
    if d==0 then col="heart"
    elseif d==1 then col=x<0 and "rose" or "wet"
    elseif d==2 then col="ice"
    elseif d==3 then col=x<0 and "sun" or "rose"
    elseif d<=5 then col="spray"
    elseif d==6 and y<124 then col="rose"
    elseif x<0 and y>71 and y<109 and abs(d-11)<4.5*sin((y-71)*math.pi/38) then
      col=d<10 and "wax" or "sun"
    elseif x<0 and y<91 and abs(f+.62)<.04 then col="ice"
    elseif x>0 and y<73 and abs(f-.7)<.045 then col="rose"
    elseif x>0 and y>98 and y<122 and abs(d-11)<.9 then col="ice"
    end
    if col then c:px(228+x,y,col) end
  end
end
for _,b in ipairs({{-41,9},{-8,5},{22,8},{39,4}}) do
  for x=b[1],b[1]+b[2] do c:px(228+x,level(x)+2,"sun") end
end
for _,b in ipairs({{229,161,2},{224,155,1},{235,144,2},{239,140,1},{201,137,2},{198,142,1},{260,136,1}}) do
  c:circle(b[1],b[2],b[3],"berry")
  c:px(b[1]-1,b[2]-1,"ice")
end
local function stud(x,y,r)
  c:circle(x,y,r,"pitch",true)
  c:circle(x,y,r-1,"copper",true)
  c:circle(x-1,y-1,r-2,"gold",true)
  c:line(x-2,y-2,x-1,y-2,"sun")
end
-- Collector crown and the leaf-shaped cradle.
stud(228,20,4)
band(228,29,4,5,0)
band(228,39,15,7,0)
local function gold(q,r)
  stroke(q,r+1,"pitch")
  stroke(q,r,"copper")
  stroke(q,r-1,"gold",-1,-1)
  c:path(q,"honey")
end
for _,sign in ipairs({-1,1}) do
  local function at(x,y) return {228+sign*x,y} end
  for _,q in ipairs({{40,160,56,160},{45,155,62,153},{52,150,68,145},
    {61,142,73,135},{65,133,73,124},{65,125,70,113},
    {41,158,42,138},{48,151,49,135},{55,146,56,132}}) do
    local x,y,u,v=table.unpack(q)
    local leaf=cubic(at(x,y),at(x,y-5),at(u-5,v-2),at(u,v))
    for _,p in ipairs(cubic(at(u,v),at(u,v+5),at(x+5,y+5),at(x,y))) do leaf[#leaf+1]=p end
    c:poly(leaf,"honey"):path(leaf,"pitch",true)
    c:line(228+sign*x,y-1,228+sign*(u-2),v,"wax")
  end
  gold(cubic(at(0,177),at(44,177),at(33,158),at(56,145)),2)
  gold(cubic(at(56,145),at(65,140),at(70,125),at(64,112)),1.2)
  gold(cubic(at(34,166),at(43,143),at(18,144),at(25,156)),1.3)
  stud(228+sign*26,155,3)
end
stud(228,195,6)
band(228,187,6,4,0)
stud(228,177,10)
stud(228,175,4)
return s
