-- Shipyard derrick. Sun strikes the left cheek of each beam.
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

local swing={0,2,4,5,4,2,0,-2,-4,-5,-4,-2}
for f,dx in ipairs(swing) do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  c=s:cel("tackle",f):clear()
  local x,y=99+dx,88
  for _,k in ipairs({-3,3}) do
    c:line(99+k,17,x+k,y,"deep")
    c:line(98+k,17,x-1+k,y,"leather")
  end
  c:grid(x-6,y+4,{
    "....ddddd....",
    "....dhgad....",
    "....dggad....",
    "....ddddd....",
    ".....dsd.....",
    "....dhbd.....",
    "...dhbbd.....",
    "..dhbdd...dd.",
    "..dsbd...dsd.",
    "..dsbdd.ddbd.",
    "..dbssddbbd..",
    "...dbbbbbd...",
    "....ddddd....",
  },{d="deep",h="shine",g="gold",a="rust",s="steel",b="blue"})
  boss(x,y,6)
end
s:tag("Loop",1,12)
return s
