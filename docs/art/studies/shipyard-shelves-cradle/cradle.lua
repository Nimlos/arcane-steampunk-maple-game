-- Shipyard Shelves, dry dock at (0,145). Side elevation in morning sun.
local p={table.unpack((require("palette")))}
for _,q in ipairs({{"slate","#394158"},{"wet","#514653"},{"oak","#785754"},
  {"cut","#ab7659"},{"amber","#d59866"},{"lit","#efbd85"},{"edge","#ffdfac"},
  {"glass","#a6add2"},{"mana","#64359d"},{"glint","#c48bff"}}) do p[#p+1]=q end
local s=px.sprite{w=390,h=108,palette=p}
local c=s:cel("cradle",1)
local round=function(x) return math.floor(x+.5) end
local wood={"pants_d","slate","wet","oak","cut","amber","lit","edge"}
-- Grain follows each timber. Light reaches the left bevel, breaks at checks.
local function beam(x,y,u,v,w,k)
  local post=math.abs(v-y)>math.abs(u-x)
  local n=math.max(math.abs(v-y),math.abs(u-x))
  for i=0,n do
    local a,b=round(x+(u-x)*i/n),round(y+(v-y)*i/n)
    for j=0,w-1 do
      local d=j-w//2
      local grain=math.sin(i*.22+x+j*9)+.5*math.sin(1.3*i+j)
      local t=k+grain*.59
      if j==0 then t=k+2 elseif j==w-1 then t=1
      elseif j>=w-2 then t=k-2 elseif j==2 and grain<-.4 then t=k-1 end
      c:px(a+(post and d or 0),b+(post and 0 or d),wood[math.max(1,math.min(8,round(t)))])
    end
  end
end
local function bolt(x,y)
  c:circle(x,y,2,"hair_d",true)
  c:circle(x,y,1,"brass",true)
  c:px(x,y,"brass_l")
  c:px(x-1,y-1,"edge")
end
local nodes={{8,14},{63,15},{119,19},{163,22},{207,25},{246,29},{279,32},{318,36},{352,40},{381,43}}
for i,a in ipairs(nodes) do
  local x,y=a[1],a[2]
  beam(x-5,y,x-5,107,6,2)
  if i>1 then
    local l,h=table.unpack(nodes[i-1])
    beam(l,h+44,x,y+44,6,2)
    beam(l,h+5,x+9,y+43,6,3)
    beam(l+8,h+45,x,y+4,6,5)
    beam(l,h+49,x,y+48,8,4)
    beam(l,h+51,x+6,107,5,3)
    beam(l,h+5,x,y+5,9,3)
    beam(l,h+2,x,y+2,6,5)
  end
end
for i,a in ipairs(nodes) do
  local x,y=a[1],a[2]
  local big=i>=4 and i<=7
  local w=big and 10 or 6
  local foot=big and 12 or 4
  beam(x,y+3,x+foot,y+48,w,6)
  beam(x+foot,y+48,x+foot,107,w,4)
  beam(x+foot-w//2,y+48,x+foot+w//2,y+48,6,4)
  bolt(x+foot,y+48)
  beam(x-w//2-1,y+3,x+w//2+1,y+3,8,6)
  bolt(x+1,y+3)
end
-- Narrow handrails outside the cradle.
for _,a in ipairs({{1,12,110,15},{285,29,387,40}}) do
  local x,y,u,v=table.unpack(a)
  beam(x,y-5,u,v-5,3,5)
  for t=x+3,u,16 do
    local h=round(y+(t-x)*(v-y)/(u-x))
    beam(t,h-8,t,h+3,3,5)
  end
end
-- Feed rises at the stern. Purple liquid fills the lower half of clear glass.
local function pipe(x) return 4+round((x-111)*.107)-round((math.max(x-289,0)/20)^2*6) end
for x=111,309 do
  local y=pipe(x)
  for i,k in ipairs({"pants_d","glass","pants_l","mana","glint","coat_d"}) do
    c:px(x,y+i-3,k)
  end
  if x%39<8 then c:px(x,y-1,"linen_l") end
end
for _,x in ipairs({112,152,198,215,251,264,292,308}) do
  local y=pipe(x)
  c:ellipse(x,y,3,4,"hair_d",true)
  c:fill(x-2,y-3,4,7,"brass_d")
  c:fill(x-1,y-3,2,6,"skin_d")
  c:line(x-1,y-2,x-1,y+1,"brass_l")
  c:line(x-1,y-2,x+1,y-2,"edge")
  c:px(x,y+2,"amber")
end
return s
