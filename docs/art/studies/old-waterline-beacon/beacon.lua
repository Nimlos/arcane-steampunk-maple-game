-- Old Waterline, shoal beacon. 124 x 148 side elevation, last sunlight at right.
local palette = {table.unpack((require("palette")))}
for _,p in ipairs({
  {"deep","#34456b"},{"blue","#415989"},{"slate","#5976a0"},{"mist","#838bb0"},
  {"dusk","#b197ab"},{"chalk","#e1b5a2"},{"ivory","#ffdaa6"},
  {"kelp","#326079"},{"jade","#397f87"},{"foam","#67aaa0"},{"glaze","#a4c29d"},
  {"oxide","#634969"},{"rust","#9e5560"},{"coin","#db7e56"},{"gold","#ffa95e"},
  {"amber","#ffdb74"},{"flare","#fff6c2"},{"pool","#47749a"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=124,h=148,palette=palette}
local c=s:layer("beacon")
local function bar(x,y,w,col) c:fill(x,y,w,1,col) end

-- Cylindrical masonry with staggered courses of damaged paint.
local stone={"blue","slate","mist","dusk","chalk","ivory"}
local green={"deep","blue","kelp","jade","foam","glaze"}
for y=44,111 do
  local h=10+((y-44)//9)
  local colors=((y-47)//12)%2==1 and green or stone
  for x=-h,h do
    local f=x/h
    local n=f<-.86 and 2 or f<-.58 and 1 or f<-.27 and 2 or f<.13 and 3
      or f<.52 and 4 or f<.84 and 5 or 6
    local course=y//4
    local joint=(x+course%2*4)%9
    if y%4==0 and (joint<3 or joint==8) and (course+x//5)%3==1 then n=n-1 end
    if y%4==3 and joint==8 then n=n-1 end
    if y<51-x//4 then n=n-2 end
    c:px(62+x,y,colors[math.max(1,n)])
  end
end
local function arch(x,y,height,light)
  for i,col in ipairs({"chalk","blue","deep"}) do
    local r=4-i
    c:circle(x,y,r,col,true)
    c:fill(x-r,y,2*r+1,height,col)
  end
  if light then
    c:fill(x,y-1,2,height,"coin")
    c:fill(x,y,1,height-2,"amber")
  else
    c:line(x+1,y,x+1,y+height-1,"kelp")
  end
  bar(x-4,y+height,9,"blue")
  bar(x,y+height,5,"skin")
end
arch(64,53,4,true)
arch(64,77,4,false)
arch(64,99,10,false)
for i=0,2 do
  bar(43+i,110-i*2,39-i*2,"deep")
  bar(65,109-i*2,17-i,"mist")
end

-- The lamp, glazed all around with gold at the centre.
c:fill(51,26,23,16,"oxide")
c:fill(53,27,19,14,"coin")
c:fill(55,28,15,12,"gold")
c:ellipse(62,34,6,6,"amber",true)
c:ellipse(62,34,3,5,"flare",true)
for _,x in ipairs({52,57,67,72}) do
  c:fill(x,26,1,16,"oxide")
  c:fill(x+1,28,1,11,x==57 and "gold" or "rust")
  bar(x-1,28,3,"rust")
end
for _,x in ipairs({55,60,70}) do c:line(x,32,x+1,30,"flare") end
-- Copper dome with raised seams and a pierced spear finial.
for i,w in ipairs({2,3,5,7,9,10,11,12,12,13,15,17}) do
  local y=13+i
  bar(62-w,y,w*2+1,"oxide")
  bar(62-w//2,y,w+w//2+1,"rust")
  bar(63,y,w,"coin")
  bar(62+w*2//3,y,w//3+1,"gold")
  c:px(62+w,y,"ivory")
  c:px(62-w*2//3,y,"rust")
  c:px(62+w//3,y,"rust")
  c:px(63+w//3,y,"gold")
end
bar(45,26,35,"deep")
bar(61,25,18,"gold")
bar(48,27,29,"oxide")
c:grid(58,1,{
  "....d....","....g....","...dgf...","...d.g...","..d...g..",
  "...d.g...","...dgf...","....d....",".dddgfgf.","..dddgf..",
  "...ddg...","..ddggf..",".dddrggf.","...ddg..."
},{d="oxide",g="gold",f="flare",r="rust"})
-- Open rail and corbels.
for _,x in ipairs({45,51,57,62,67,73,79}) do
  c:line(x,36,x,41,"deep")
  c:px(x,35,"coin")
  c:px(x+1,36,"ivory")
end
bar(45,37,35,"oxide")
for i,w in ipairs({19,19,17,16,15,13,12}) do
  local y=i+40
  bar(62-w,y,w*2+1,"deep")
  if i==1 or i==4 then
    bar(48,y,26,"rust")
    bar(65,y,9,"coin")
    bar(72,y,w-9,"ivory")
  elseif i<6 then bar(67,y,w-5,"oxide") end
end

-- Broken rock faces, rounded by the wash at their feet.
local function rock(x,y,w,h)
  local function plane(color,...)
    local pts={}
    local list={...}
    for i=1,#list,2 do
      pts[#pts+1]={x+list[i]*w//10,y+list[i+1]*h//10}
    end
    c:poly(pts,color)
  end
  plane("deep",0,10,1,5,4,1,7,0,9,5,10,10)
  plane("blue",1,7,4,1,7,0,6,5,4,9,4,6)
  plane("slate",7,0,9,5,10,10,8,7,7,8,6,5)
  plane("mist",3,3,4,1,7,0,9,5,6,2)
  plane("chalk",6,0,7,0,9,5,7,2)
end
rock(20,109,48,20)
rock(44,110,57,19)
rock(68,103,23,26)
rock(27,105,24,24)
rock(10,118,30,11)
rock(78,115,31,14)
rock(98,121,19,8)
rock(45,117,25,12)
rock(31,122,20,7)
for _,p in ipairs({{31,111},{40,105},{46,107},{84,107},{94,116},{75,120},{23,118}}) do
  local x,y=table.unpack(p)
  for i=0,5 do
    local a,b=x+2*i-5,y-(i*7+x)%5
    c:circle(a,b,3,"kelp",true)
    c:circle(a+1,b-1,2,"jade",true)
    bar(a+1,b-3,2,i%3==0 and "glaze" or "foam")
  end
end

-- Lacunae let the moving lake show through the reflection.
for _,r in ipairs({
  {4,129,111,"deep"},{84,129,24,"chalk"},{111,129,10,"ivory"},
  {15,130,81,"blue"},{31,131,28,"kelp"},{69,131,32,"pool"},
  {21,133,73,"pool"},{26,133,14,"blue"},{66,133,17,"blue"},
  {45,134,26,"blue"},{83,135,13,"mist"},{10,135,16,"slate"},
  {27,136,35,"pool"},{65,136,12,"pool"},{58,136,9,"dusk"},
  {42,139,32,"pool"},{55,139,7,"mist"},{64,139,9,"chalk"},
  {47,142,14,"pool"},{64,142,4,"ivory"},{70,142,6,"mist"},
  {58,145,7,"mist"},{66,145,6,"dusk"}
}) do bar(table.unpack(r)) end
return s
