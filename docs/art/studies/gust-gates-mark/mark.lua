-- Gust Gates, N05. Frost collecting on two wing shutters, behind the wind slot.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"umber","#472c38"},{"cedar","#784336"},{"nut","#995338"},{"wood","#be734c"},
  {"cut","#e1995d"},{"edge","#ffcc82"},{"rust","#873b38"},{"wine","#ab4139"},
  {"red","#d4543d"},{"poppy","#ef7050"},{"peel","#ff9c6a"},
  {"shade","#887176"},{"dust","#b9988b"},{"flax","#e2bf9e"},{"milk","#ffe2b7"},
  {"sun","#fff4d6"},{"snow","#fffdf7"},{"ice","#c2daee"},{"blue","#8694b8"},
  {"bronze","#90471f"},{"coin","#cd7d26"},{"gold","#ffa832"},{"light","#ffda78"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=580,h=249,palette=palette}
local c=s:layer("shutters")
local sin,abs,floor=math.sin,math.abs,math.floor
local function round(x) return floor(x+.5) end
local function colour(r,n) return r[math.max(1,math.min(#r,round(n)))] end
local red={"umber","rust","wine","red","poppy","peel","edge"}
local cream={"umber","shade","dust","flax","milk","sun","snow"}
local oak={"umber","cedar","nut","wood","cut","edge","sun"}
local brass={"umber","bronze","coin","gold","light","sun"}

-- Outer point, inner point, centreline at mast, half thickness.
-- A shorter lower fan opens up the sightline below both shutters.
local vanes={
  {50,8,172,78,29,10}, {19,5,187,97,48,11},
  {3,12,201,116,69,10}, {5,39,217,135,90,10},
  {16,73,230,155,111,11}, {31,99,223,174,132,10},
  {51,130,220,186,152,8}, {86,166,183,196,166,7},
}
local function shutter(dir)
  for i=#vanes,1,-1 do
    local a,b,u,v,m,h=table.unpack(vanes[i])
    for x=a,u do
      local xx=dir==1 and x or 579-x
      local t=(x-80)/(x<80 and (80-a) or (u-80))
      local y=m+((t<0 and m-b or v-m)+6-6*abs(t))*t
      local size=h*(1-.39*t*t-.57*t^8)
      local top,bot=round(y-size),round(y+size)
      for yy=top,bot do
        local stripe=x-.65*yy
        local paint=(stripe>62 and stripe<82) or
          ((i<=3 or i>=6) and stripe<62 and stripe> -63)
        local d=yy-top
        local grain=sin(round(yy-y)*1.6+sin(x*.11))*.35+sin(x*.13+i+dir)*.35
        local light=4.24+grain+.42*sin(x*.047+i)+(paint and 0 or .35)
        if xx>(dir==1 and 80 or 499) and abs(x-80)<19 then light=light-1.6 end
        if i>=6 then light=light-.7 end
        if d<4 and i>1 then light=light-1.15 end
        if abs(t)>.8 then light=light+.48 end
        local col=colour(paint and red or cream,light)
        if yy==bot then col="umber"
        elseif yy==bot-1 then col=colour(paint and red or cream,light-1.3)
        elseif d==0 then col="cedar"
        elseif d==1 then col=colour(paint and red or cream,light+1.4)
        elseif yy>=bot-3 and sin(x*.48+i)*sin(x*.17)>.61 then col="flax" end
        c:px(xx,yy,col)
      end
      local drift=sin(x*.18+dir)+sin(x*.55+i)
      if i==1 or (abs(t)>.62 and drift>-.25) then
        local depth=round(drift*.6)+(i==1 and 2 or 0)
        c:line(xx,top-depth,xx,top,"snow")
        c:px(xx,top+1,"ice")
      end
      if (x+7*i+dir)%43==0 and abs(t)>.55 then
        c:line(xx,bot,xx,bot+3+i%3,"ice")
        c:px(xx+1,bot,"blue")
      end
    end
  end
end
shutter(1)
shutter(-1)

local function beam(x,y,u,v,r,light)
  local n=math.max(abs(v-y),abs(u-x))
  local tall=abs(v-y)>=abs(u-x)
  for i=0,n do
    local xx,yy=round(x+(u-x)*i/n),round(y+(v-y)*i/n)
    for k=-r,r do
      local f=light+sin(k*1.9+.68*sin(i*.13+k))*.54+sin(i*.18+k)*.28
      if abs(k)==r or i==0 or i==n then f=1
      elseif k==1-r then f=5.6+sin(i*.23)*.55
      elseif k>=r*.43 then f=f-1.6 end
      c:px(xx+(tall and k or 0),yy+(tall and 0 or k),colour(oak,f))
    end
  end
end
local function ring(x,y,r)
  for k=r,1,-1 do
    local f=(k==r and 1 or k==r-1 and 4 or k==r-2 and 3 or 2)
    c:circle(x,y,k,brass[f],true)
    if k==r-1 then c:circle(x-1,y-1,k-1,"light",true) end
  end
  c:circle(x-1,y-1,math.max(1,r-3),"coin",true)
  c:px(x-1,y-1,"sun")
end
local function collar(x,y,r,h)
  for i=-r,r do
    local f=abs(i)==r and 1 or i< -r*.7 and 5 or i<0 and 4 or i<r*.55 and 3 or 2
    c:line(x+i,y,x+i,y+h,brass[f])
    c:px(x+i,y,colour(brass,f+1))
  end
  c:line(x-r,y+h,x+r,y+h,"umber")
end

beam(13,214,73,186,4,3)
for _,dir in ipairs({1,-1}) do
  local x=dir==1 and 80 or 499
  beam(x-10*dir,52,x-10*dir,247,6,3)
  beam(x,103,x+76*dir,183,4,3.8)
  beam(x,20,x,247,8,4)
  beam(x-37*dir,98,x+11*dir,108,5,3.6)
  collar(x,102,12,10)
  collar(x,228,11,19)
  collar(x,238,17,9)
  collar(x,233,6,14)
  for _,y in ipairs({26,45,199,240}) do ring(x-3,y,2) end
  ring(x+51*dir,157,2)
  c:line(x-8,20,x+6,20,"snow")
  c:line(x-10,228,x-1,228,"snow")
  c:line(x-8,227,x-4,227,"ice")
  c:line(x-16,238,x-12,238,"sun")
  c:line(x-35*dir,94,x-19*dir,97,"snow")
  for _,dx in ipairs({-12,12}) do ring(x+dx,242,2) end
end
beam(8,238,80,105,6,4)
beam(504,40,545,36,5,4)
beam(499,105,544,41,6,4)
for _,p in ipairs({{18,220},{41,179},{62,141},{515,82},{530,61}}) do
  ring(p[1],p[2],2)
end
for _,x in ipairs({80,499}) do
  ring(x,105,12)
  ring(x,105,6)
  c:line(x-6,97,x-3,95,"sun")
  c:line(x-9,101,x-7,98,"light")
  for _,d in ipairs({-6,6}) do
    c:px(x+d,99,"umber")
    c:px(x+d,111,"umber")
  end
end

-- Rope loop behind the spoke wheel. The lower eye carries the plumb bob.
for _,x in ipairs({551,567}) do
  for y=41,143 do
    c:px(x-1,y,"umber")
    c:px(x,y,y%4<2 and "edge" or "wood")
    c:px(x+1,y,"cedar")
  end
  c:line(x,143,559,150,"umber")
  c:line(x,142,559,149,"cut")
end
for _,x in ipairs({550,544}) do
  ring(x,41,17)
  c:circle(x,41,12,"umber",true)
  for i=0,5 do
    local dx,dy=round(math.cos(i*math.pi/3)*13),round(sin(i*math.pi/3)*13)
    for k=-1,1 do
      c:line(x,41+k,x+dx,41+dy+k,brass[4-k])
    end
  end
  ring(x,41,6)
end
c:line(535,27,540,25,"snow")
c:line(540,25,548,25,"snow")
c:line(548,25,553,26,"ice")
ring(559,147,5)
collar(559,149,8,5)
for y=154,213 do
  local r=round(math.min(6+(y-154)*.7,(214-y)*.34,14))
  for x=-r,r do
    local t=x/math.max(1,r)
    local f=3.6-t+sin(t*6)*.51-(y-154)*.016
    if t<-.38 and t>-.61 then f=f+1.4 end
    c:px(559+x,y,abs(x)==r and "umber" or colour(brass,f))
  end
end
collar(559,164,14,6)
for x=550,568,9 do ring(x,167,2) end
return s
