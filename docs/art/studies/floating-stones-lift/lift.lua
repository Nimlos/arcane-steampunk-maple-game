-- Floating Stones freight lift. Mast and wheel from shipyard-shelves-crane.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"deep","#30283e"},{"tar","#49364a"},{"knot","#744448"},
  {"oak","#9c5941"},{"amber","#c5824b"},{"cut","#edac61"},
  {"edge","#ffdb8d"},{"shine","#fff5bc"},{"rust","#9f5526"},
  {"gold","#e9952f"},{"blue","#485572"},{"steel","#7a95a8"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=112,h=144,palette=palette}
local c=s:cel("frame",1)
local round=function(n) return math.floor(n+.5) end
local wood={"deep","tar","knot","oak","amber","cut","edge","shine"}
local function beam(x,y,u,v,w,light)
  local n=math.max(math.abs(u-x),math.abs(v-y))
  local horizontal=math.abs(u-x)==n
  for i=0,n do
    local a,b=round(x+(u-x)*i/n),round(y+(v-y)*i/n)
    for j=0,w-1 do
      local k=j-w//2
      local grain=math.sin(i*.17+j*1.7)+.42*math.sin(i*.53+j)
      local t=round(light+grain*.69-3*j/w)
      if j==0 or j==w-1 or i==0 or i==n then t=1
      elseif j==1 or i==1 then t=light+1
      elseif j%5==0 then t=t-2 end
      c:px(a+(horizontal and 0 or k),b+(horizontal and k or 0),wood[math.max(1,t)])
    end
  end
end
local function band(x,y,w,h)
  c:rect(x,y,w,h,"deep")
  c:rect(x+1,y+1,w-2,h-3,"blue")
  c:rect(x+1,y+1,3,h-3,"steel")
  c:rect(x+w-4,y+1,3,h-3,"iron_d")
  c:rect(x+1,y+1,w-2,1,"amber")
  c:rect(x+2,y+1,w//2,1,"edge")
  for i=x+3,x+w-3,7 do
    c:circle(i,y+h//2,1,"deep",true)
    c:px(i,y+h//2-1,"edge")
    c:px(i,y+h//2,"gold")
  end
end
local function boss(x,y,r)
  for i,col in ipairs({"deep","rust","gold","edge","blue","deep","gold","shine"}) do
    if i>r+1 then break end
    c:circle(x,y-((i==4 or i==8) and 1 or 0),r+1-i,col,true)
  end
end

-- Backstay, lifting cable and legs behind the upright.
for i=0,2 do
  local col=i==1 and "amber" or "deep"
  c:line(7+i,134,25+i,21,col)
  c:line(24,18+i,98,3+i,col)
  c:line(8+i,36,19+i,97,col)
end
beam(24,71,7,139,10,5)
beam(27,65,56,138,12,5)
beam(26,86,79,16,10,5)
beam(27,17,27,141,16,6)
band(17,15,20,8)
band(17,48,20,8)
band(17,112,20,8)
beam(3,40,104,10,13,6)
for _,x in ipairs({10,27,54,76,99}) do
  local y=round(40-30*(x-3)/101)
  for i=-3,3 do
    c:line(x+i,y-6,x+i+3,y+5,({"deep","edge","gold","amber","rust","rust","deep"})[i+4])
  end
  boss(x+1,y,3)
end
boss(28,33,8)
boss(99,10,8)
band(1,130,15,8)
band(45,130,17,8)
beam(1,139,64,139,9,5)
band(15,133,24,11)

-- Open flywheel with a stepped bronze rim and eight riveted spokes.
local X,Y=28,91
local function polar(a,r)
  return X+round(math.cos(a)*r),Y+round(math.sin(a)*r)
end
for j=0,7 do
  local a=j*math.pi/4
  for r=4,20 do
    local x,y=polar(a,r)
    c:circle(x,y,2,"deep",true)
    c:circle(x,y,1,"rust",true)
  end
  local x,y=polar(a,19)
  c:line(X-1,Y-1,x-1,y-1,"cut")
end
local metal={"deep","rust","gold","edge","shine"}
for y=-23,23 do
  for x=-23,23 do
    local r=round(math.sqrt(x*x+y*y))
    if r>=17 and r<=23 then
      local light=round(2.7-(x+y)/24+.45*math.sin((x-y)*.3))
      local t=({1,light-1,light+1,light,light-1,light+1,1})[r-16]
      c:px(X+x,Y+y,metal[math.min(5,math.max(1,t))])
    end
  end
end
for i=0,7 do
  local x,y=polar(i*math.pi/4,20)
  boss(x,y,2)
end
boss(X,Y,7)

-- Twin falls, sheave and slung freight crate. Ease into the two stops.
local x=98
local frames=120
for f=1,frames do
  local y=round(71+38*math.cos(2*math.pi*(f-1)/frames))
  if f>1 then s:dup_frame(1) end
  s:duration(f,20)
  c=s:cel("tackle",f):clear()
  for _,side in ipairs({-1,1}) do
    local u=x+side*5
    c:line(u,17,u,y,"deep")
    c:line(u-1,17,u-1,y,"leather")
    for h=19+(side==1 and 2*y%5 or 0),y-3,5 do c:px(u-1,h,"cut") end
    for i=-1,1 do
      c:line(x+i,y+3,x+side*10+i,y+15,i==0 and "steel" or "deep")
    end
  end
  boss(x,y,6)
  local a=(109-y)/5
  c:px(x+round(3*math.cos(a)),y+round(3*math.sin(a)),"shine")

  local top=y+14
  c:rect(x-13,top,27,21,"deep")
  for i=0,3 do
    beam(x-12,top+3+i*5,x+12,top+3+i*5,5,6-i//2)
  end
  beam(x-10,top+17,x+10,top+3,5,6)
  for _,v in ipairs({top+1,top+18}) do
    c:rect(x-12,v,25,2,"rust")
    c:rect(x-12,v,23,1,"edge")
  end
  for _,u in ipairs({x-10,x+10}) do
    for i,col in ipairs({"deep","edge","gold","rust","deep"}) do
      c:rect(u+i-3,top,1,20,col)
    end
    for _,v in ipairs({top+2,top+17}) do
      c:rect(u-2,v-1,5,3,"blue")
      c:rect(u-2,v-1,5,1,"steel")
      c:px(u,v-1,"shine")
      c:px(u,v,"gold")
    end
  end
end
s:tag("Loop",1,frames)
return s
