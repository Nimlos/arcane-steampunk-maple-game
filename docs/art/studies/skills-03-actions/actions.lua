-- Skills 03. The frame order follows the preview's six jobs.
local s = px.sprite{w=24,h=24,palette={
  {"n","#231634"},{"d","#47436c"},{"s","#808ab3"},{"i","#a1cbec"},{"f","#cef5ff"},
  {"o","#873e28"},{"g","#d79337"},{"y","#ffcc65"},{"l","#ffedaa"},{"w","#fffceb"},
  {"p","#54218c"},{"v","#9545ed"},{"m","#ce8fff"},{"h","#ffe1ff"},
  {"b","#23469c"},{"a","#2386de"},{"c","#45eaff"},
  {"t","#0c666c"},{"e","#14b699"},{"u","#64ffd1"},
  {"r","#a21d4b"},{"k","#f54155"},{"j","#ff958b"},{"x","#ff7829"},
}}
local c,frame=nil,0
local function start(name)
  frame=frame+1
  c=s:cel("enamel",frame)
  s:tag(name,frame,frame)
end
local function shape(col,...)
  local v,pts={...},{}
  for i=1,#v,2 do pts[#pts+1]={v[i],v[i+1]} end
  c:poly(pts,col)
end
local function star(x,y,r,col)
  shape(col,x,y-r,x+1,y-1,x+r,y,x+1,y+1,x,y+r,x-1,y+1,x-r,y,x-1,y-1)
  c:line(x,y-r+2,x,y+r-2,"w")
  c:px(x-1,y,"w")
end
local function wing(x,y,dir,light,mid,dark)
  for n=2,0,-1 do
    local a,b=x+dir*(9-n*2),y-9+n*5
    shape(dark,x,y+n*2,x,y+n*2-4,a,b,a-dir,b+4,a-dir*3,b+6)
    shape(mid,x,y+n*2-1,x,y+n*2-4,a,b,a-dir*2,b+4)
    c:line(x,y+n*2-4,a,b,light)
    c:line(a,b,a-dir,b+2,light)
  end
end
local function heart(x,y)
  shape("r",x-7,y-1,x-5,y-4,x-2,y-4,x,y-2,x+2,y-4,x+5,y-4,x+7,y-2,x+7,y+1,x,y+8,x-7,y+1)
  shape("k",x-6,y-2,x-4,y-4,x-2,y-4,x,y-2,x+3,y-4,x+5,y-3,x+5,y+1,x-1,y+6,x-6,y+1)
  shape("j",x-6,y-2,x-4,y-4,x-2,y-4,x,y-2,x-5,y+2)
  c:line(x-5,y-2,x-4,y-3,"w")
  c:line(x+2,y-3,x+4,y-3,"j")
  c:line(x+6,y+2,x+1,y+7,"x")
end
local function shield(shadow,mid,light)
  shape("o",3,6,11,2,20,6,19,15,12,22,4,16)
  shape("y",3,6,11,2,20,6,18,15,12,20,5,15)
  shape("g",12,4,20,6,18,15,12,20)
  shape(shadow,5,7,11,4,18,7,17,14,12,18,6,14)
  shape(mid,5,7,11,4,11,17,6,14)
  shape(light,5,7,11,4,11,7,6,12)
  c:line(4,6,10,3,"l")
  c:line(4,7,5,13,"l")
  c:line(13,19,18,14,"y")
end
local function sun(x,y,r)
  c:circle(x,y,r,"o",true)
  c:circle(x,y-1,r-1,"x",true)
  c:circle(x-1,y-1,r-2,"y",true)
  c:circle(x-1,y-2,r-3,"l",true)
  c:px(x-2,y-2,"w")
end

start("palm-wave")
for i=0,2 do
  local x,y=20-i*5,2+i*2
  shape("p",x-8,y,x-2,y+2,x+2,10,x+1,15,x-3,19-i*2,x-9,21-i*2,x-4,14,x-4,10)
  shape("v",x-8,y,x-2,y+2,x+1,10,x,15,x-4,19-i*2,x-9,21-i*2,x-3,14,x-3,10)
  shape("m",x-7,y,x-2,y+3,x,10,x-1,15,x-4,18-i*2,x-2,14,x-2,10)
  c:line(x-6,y+1,x-2,y+4,"h")
  c:line(x,10,x-1,14,"h")
end
star(6,12,4,"c")

start("heavy-strike")
shape("r",1,9,7,12,6,4,14,11,22,6,18,17,12,22,4,16)
shape("x",2,12,9,15,16,14,21,11,18,16,12,20)
shape("o",6,6,15,4,18,7,17,14,15,16,15,20,8,20,8,15,6,13)
shape("g",7,11,16,8,15,14,13,16,13,19,9,19,9,15)
for i=0,3 do
  local x,y=5+i*3,math.abs(1-i)+4
  c:rect(x,y,3,7,"o")
  c:rect(x,y,2,5,"y")
  c:rect(x,y,2,2,"l")
  c:px(x,y,"w")
end
shape("o",10,10,16,8,18,9,17,13,14,15,14,12,11,12)
shape("y",10,10,16,8,17,10,15,13,15,10,11,11)
c:line(11,10,16,8,"l")
c:line(8,15,14,16,"l")
star(18,5,3,"y")

start("second-wind")
wing(10,13,-1,"f","u","t")
wing(13,13,1,"f","u","t")
heart(12,13)
c:rect(10,9,3,9,"l")
c:rect(7,12,9,3,"l")
c:line(11,10,11,16,"w")
c:line(8,13,14,13,"w")
star(11,5,3,"y")

start("trail-sense")
shape("t",2,19,8,11,9,5,20,3,18,13,11,17)
shape("e",2,19,8,11,9,5,20,3,12,14)
shape("u",9,5,20,3,10,8,8,11)
shape("l",2,20,10,9,17,6,14,13)
shape("g",2,20,17,6,14,13)
star(17,17,4,"u")
star(5,6,2,"y")

start("aether-guard")
shield("b","a","c")
star(12,11,6,"c")
star(5,6,3,"l")

start("vault-step")
for i=0,2 do
  c:line(2+i*2,9+i*4,11+i*2,9+i*4,"v")
  c:line(6+i*2,8+i*4,11+i*2,8+i*4,"m")
end
shape("p",9,5,15,5,21,12,14,20,8,20,15,12)
shape("v",8,5,15,5,21,12,14,18,9,18,15,12)
shape("m",9,5,14,5,19,12,14,17,11,17,16,12)
c:line(13,6,18,12,"h")
star(19,12,4,"l")

start("rally")
c:rect(5,4,2,18,"g")
c:line(5,5,5,19,"l")
shape("r",7,5,11,4,16,6,21,5,18,10,20,14,16,16,11,14,7,15)
shape("k",7,5,11,4,16,6,21,5,17,9,19,13,16,14,11,12,7,13)
shape("j",7,5,11,4,14,6,7,10)
c:line(7,5,11,4,"l")
c:line(11,4,16,6,"y")
c:line(16,6,20,5,"g")
star(12,9,4,"y")
star(6,4,3,"y")

start("steady-heart")
c:circle(12,12,9,"g")
c:ellipse(12,12,10,4,"y")
heart(12,11)
star(5,6,3,"l")

start("lance-ward")
shield("t","e","u")
shape("n",8,10,12,1,16,10,13,13,12,19,10,13)
shape("f",9,10,12,1,15,10,12,13)
shape("i",12,3,15,10,12,13)
c:line(12,10,12,18,"y")
c:line(8,12,16,12,"l")

start("sky-step")
wing(12,12,-1,"f","c","a")
shape("b",8,19,14,9,20,7,18,14,13,20)
shape("c",8,19,14,9,20,7,12,18)
star(17,8,6,"l")
c:line(3,21,10,14,"f")

start("rallying-call")
shape("o",2,14,11,10,14,4,18,3,22,14,20,17,12,14,3,17)
shape("g",2,13,11,9,14,4,18,3,21,15,12,13,3,16)
shape("y",2,13,11,9,14,4,16,9,3,15)
c:line(3,13,11,9,"l")
for i=0,3 do
  c:line(14+i,5,18+i,15,"r")
end
c:line(14,4,18,16,"l")
c:line(15,4,19,16,"y")
c:line(17,3,21,15,"y")
c:line(8,12,10,17,"l")
c:line(10,17,15,15,"g")
star(7,6,3,"c")

start("firm-stance")
shape("d",7,4,16,4,15,12,20,15,20,18,5,18,5,14)
shape("s",7,4,15,4,12,12,18,15,7,15)
shape("i",7,5,11,5,7,14)
c:rect(6,4,11,3,"g")
c:line(6,4,15,4,"l")
c:rect(4,17,17,2,"g")
c:line(4,17,16,17,"y")
c:line(2,20,21,20,"u")
star(12,11,4,"l")

local function halo()
  c:ellipse(12,5,8,3,"g")
  c:ellipse(12,4,8,3,"l")
  c:line(7,2,12,1,"w")
end
start("halo-ward")
shield("p","v","m")
halo()
star(12,13,4,"y")

start("light-step")
wing(13,13,-1,"w","l","g")
shape("v",8,21,13,13,9,13,17,3,21,3,16,10,20,10)
shape("y",8,21,14,12,10,12,17,3,21,3,15,10,19,10)
shape("w",9,20,15,11,12,11,18,3,19,3,14,10,17,10)

start("sanctuary")
wing(11,14,-1,"w","m","v")
wing(13,14,1,"w","m","v")
c:rect(10,5,5,16,"g")
c:rect(5,9,15,5,"g")
c:rect(11,5,3,15,"l")
c:rect(5,10,14,3,"l")
star(12,11,4,"c")

start("devotion")
heart(12,13)
halo()
star(11,14,4,"l")

start("dawn-guard")
shield("r","k","j")
sun(12,11,5)
c:line(6,12,18,12,"l")
c:line(8,14,16,14,"y")

local function rays()
  for i=0,11 do
    local angle=i*math.pi/6
    local function point(rad)
      return math.floor(12.5+math.cos(angle)*rad),math.floor(12.5+math.sin(angle)*rad)
    end
    local x,y=point(6)
    local u,v=point(10-i%2)
    c:line(x,y,u,v,i%2==0 and "y" or "x")
  end
end
start("daybreak")
rays()
sun(12,12,7)
shape("r",2,20,13,7,10,13,21,3,15,15)
shape("j",2,20,13,7,10,13,21,3,14,14)
shape("w",2,20,11,13,21,3,13,14)

start("radiance")
rays()
sun(12,12,7)
star(12,12,8,"l")

start("first-light")
sun(12,12,7)
c:rect(4,14,16,5,"t")
c:line(2,14,21,14,"f")
c:line(4,16,17,16,"u")
c:line(10,18,19,18,"e")
c:line(8,20,15,20,"c")
star(6,6,3,"l")
star(17,5,2,"y")

start("solar-ward")
rays()
shield("o","x","y")
star(12,10,6,"l")

start("flare-step")
wing(12,11,-1,"l","x","r")
shape("r",2,18,15,9,21,6,18,16,7,21,13,15)
shape("x",2,18,15,9,21,6,17,14,9,19,14,14)
sun(16,10,5)
star(16,10,5,"l")

start("sun-chorus")
wing(11,13,-1,"l","y","x")
wing(13,13,1,"l","y","x")
sun(12,13,6)
c:ellipse(11,15,3,2,"r",true)
c:rect(13,5,2,10,"r")
c:line(13,4,18,6,"l")
c:line(14,5,18,7,"y")
c:line(13,4,13,12,"r")
c:line(9,14,12,13,"k")

start("bright-heart")
rays()
heart(12,11)
star(12,12,5,"y")
assert(frame==24)
return s
