-- Aboard the Koi. Morning in the observation saloon, fixed 640x360.
-- Our own glass, brass and velvet ramps for the study. The landscape
-- travels behind the windows while the company walks along y272.
local curves=require("arcane.curves")
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"ink","#251935"},{"ironblue","#31234F"},{"hull","#3C2B5B"},
  {"indigo","#513865"},{"damson","#69456C"},{"cord","#7D5477"},
  {"edge","#4A2636"},{"bronze","#813F2B"},{"copper","#B66330"},
  {"honey","#EA923D"},{"gold","#FFC45A"},{"cream","#FFE493"},{"sun","#FFFFDE"},
  {"shade","#151D3A"},{"night","#142E46"},{"ocean","#19435C"},
  {"teal","#166079"},{"silk","#328294"},{"leaf","#91BF44"},
  {"lime","#D7DA4A"},{"orchid","#C364CC"},{"bloom","#FFB9C9"},
  {"berry","#391367"},{"juice","#6820AC"},{"violet","#A557F2"},
  {"lilac","#D189FF"},{"pearl","#FFD9FF"},{"azure","#6EB9FF"},
  {"lens","#ABCFFF"},{"shimmer","#FEF8FF85"},{"shine","#F3D0FF45"},
  {"glint","#FFF9D158"},{"amber","#FF995231"},{"haze","#FFAA4620"},{"aura","#FFBB5C47"},
}) do palette[#palette+1]=p end
local glass={"#30317F","#353AA1","#4549C5","#505BDA","#5F6DE9","#737CEE",
             "#828DF6","#9D9CF6","#B5B3FC","#D4C1FF","#FCDAFF","#FFF5CB"}
for i,rgb in ipairs(glass) do palette[#palette+1]={"pane"..i,rgb} end
local s=px.sprite{w=640,h=360,palette=palette}
local c=s:layer("vault")
local sin,cos,pi=math.sin,math.cos,math.pi
local function int(x) return math.floor(x+.5) end
local function line(x,y,u,v,col)
  c:line(int(x),int(y),int(u),int(v),col)
end
local function disk(x,y,r,col)
  c:circle(int(x),int(y),r,col,true)
end
local function arc(x,y,rx,ry,lo,hi,col)
  local n=math.ceil(math.max(rx,ry)*math.abs(hi-lo))
  local a,b=x+rx*cos(lo),y+ry*sin(lo)
  for i=1,n do
    local t=lo+(hi-lo)*i/n
    local u,v=x+rx*cos(t),y+ry*sin(t)
    line(a,b,u,v,col)
    a,b=u,v
  end
end
local function bez(x,y,a,b,d,e,u,v,col)
  c:path(curves.cubic({x,y},{a,b},{d,e},{u,v}),col)
end
local function bead(x,y,r)
  disk(x,y,r+1,"edge")
  disk(x,y,r,"honey")
  disk(x,y,r-1,"gold")
  c:px(x,y-r,"sun")
end
local function trim(x,y,w,ramp)
  for i,v in ipairs(ramp) do c:fill(x,y+i-1,w,1,v) end
end
local function post(x,y,h,ramp)
  for i,v in ipairs(ramp) do c:fill(x+i-1,y,1,h,v) end
end
local narrow={"edge","gold","copper","edge"}
local wide={"edge","honey","cream","gold","copper","bronze","edge"}
local function collar(x,y,r)
  trim(x-r,y,r*2+1,narrow)
  c:fill(x-1,y+1,2,2,"cream")
end

-- Crown and cornice are different elliptical sections. The radial
-- mullions open out towards the cornice, with each pane catching sky
-- at a slightly different angle.
local function crown(x) return 29+76*(math.abs(x-320)/320)^2.12 end
local function cornice(x)
  local u=math.abs(x-320)/320
  return 133+22*u^2+9*u^9
end
local function roof(x,t) return int(crown(x)*(1-t)+cornice(x)*t) end
local function rib(k,t)
  return int(320+k*(42+14*t*(2-t))-.079*k^3)
end
for x=0,639 do
  local a,b=roof(x,0),roof(x,1)
  for y=a,b do
    local v=(y-a)/(b-a)
    local u=(x-320)/(42+14*v*(2-v))
    local wave=sin(x*.06+y*.09)+.53*cos(y*.24-x*.14)
    local stripe=(u*3+.07*wave)%1
    local flash=math.max(0,1-math.abs(math.abs(x-320)-146-40*v)/25)
    local z=2.7+v*4.5+.65*wave+.8*sin(5*u)+flash*4.7
    if stripe<.06 then z=z+1.6 end
    if stripe>.85 then z=z-.7 end
    if v<.08 then z=z-.8 end
    if v>.94 then z=z-1.6 end
    c:px(x,y,"pane"..math.min(12,math.max(1,int(z))))
  end
end
-- Narrow diagonal reflections and fragmented sky across the curved glass.
for i=0,94 do
  local x=(i*89)%632
  local y=roof(x,.18+(i*53%65)/100)
  local length=1+i*3%8
  local dx=(x-320)/240*length+2
  line(x,y,x+dx,y+length,i%4==0 and "shimmer" or "shine")
  if i%7==0 then line(x+3,y,x+dx+3,y+length,"shine") end
end
for _,t in ipairs({.13,.31,.52,.73,.92}) do
  for x=0,639 do
    local y=roof(x,t)
    c:px(x,y,"indigo")
    if x%36<17 then c:px(x,y+1,"cord") end
  end
end
for k=-23,23 do
  local x=rib(k/3,0)
  local y=roof(x,0)
  local ramp=k%3==0 and {"ink","bronze","gold","copper","edge"} or {"ironblue"}
  for h,col in ipairs(ramp) do
    local dx=h-(#ramp+1)//2
    for j=0,100 do
      local u=rib(k/3,j/100)
      local v=roof(u,j/100)
      if j>0 then line(x+dx,y,u+dx,v,col) end
      x,y=u,v
    end
  end
  for _,t in ipairs({.13,.31,.52,.73,.92}) do
    x=rib(k/3,t)
    y=roof(x,t)
    if k%3==0 then bead(x,y,1)
    else c:px(x,y,"copper") c:px(x,y-1,"cream") end
  end
end
-- Pool the reflection of the western sun around two crossing ribs.
c=s:layer("sunlight")
for _,p in ipairs({{141,109,17},{489,87,10},{70,123,6}}) do
  local x,y,r=table.unpack(p)
  disk(x,y,r,"haze")
  disk(x,y,int(r*.63),"amber")
  disk(x,y,int(r*.32),"glint")
  line(x-r,y,x+r,y,"glint")
  line(x,y-r,x,y+r,"glint")
  line(x-4,y,x+4,y,"sun")
  line(x,y-5,x,y+5,"sun")
end
c=s:layer("roofline")
for x=0,639 do
  local y=roof(x,0)
  trim(x,y-3,1,{"ironblue","lens","pane3","ironblue","edge","gold","honey","bronze","ink"})
end
for k=-8,8 do
  local x=rib(k,0)
  local y=roof(x,0)
  post(x-2,y-4,9,{"edge","gold","honey","bronze","edge"})
  collar(x,y+2,3)
  c:fill(x-1,y-4,2,1,"sun")
end

-- Oak deck with enamelled broadside, bull's-eye windows and brass knees.
c=s:layer("deck")
c:fill(0,272,640,88,"hull")
for x=0,639 do
  local d=(x+14)%55
  if d<14 or d>44 then c:fill(x,286,1,74,"ironblue") end
  if d%27==1 then
    c:fill(x,286,1,74,"ink")
    for y=291,359,9 do c:px(x,y,"cord") end
  end
end
trim(0,272,640,{"cream","honey","copper","damson","cord","damson","cord","bronze","gold","copper","edge","ink","ironblue","ink"})
trim(0,302,640,{"ink","indigo"})
for x=13,639,55 do
  post(x-2,284,76,{"ink","bronze","copper","edge","ink"})
  line(x,286,x,319,"honey")
  for _,d in ipairs({-1,1}) do
    for j=0,2 do
      bez(x+d*j,296,x+d*2,287,x+d*3,285,x+d*9,285-j,({"edge","honey","bronze"})[j+1])
    end
    c:px(x+d*5,285,"cream")
  end
  bead(x,286,2)
  for dx=-9,9 do
    if math.abs(dx)<=2 or (x+dx)%4==0 then line(x+dx,273,x+dx,278,"honey") end
  end
  local u=x+27
  disk(u,302,10,"ink")
  disk(u,302,9,"bronze")
  disk(u,302,8,"honey")
  disk(u,302,7,"edge")
  disk(u,302,6,"pane3")
  arc(u,302,9,9,pi,1.8*pi,"gold")
  arc(u,302,6,6,.1*pi,.86*pi,"pane7")
  arc(u,302,5,5,.1*pi,.84*pi,"pane6")
  line(u-4,303,u,299,"pane10")
  line(u-4,305,u-1,304,"pane8")
  line(u-1,304,u+2,304,"pane8")
  line(u+2,304,u+4,302,"pane9")
  c:px(u-2,300,"pearl")
  c:px(u+2,306,"pearl")
  line(u-2,304,u+2,300,"pane7")
  line(u+2,305,u+4,303,"pane9")
  for j=0,7 do
    c:px(u+int(8*cos(j*pi/4)),302+int(8*sin(j*pi/4)),j<=3 and "edge" or "cream")
  end
end

-- Brass fans are a repeated cabin maker's mark, from low rails to crown.
local function fan(x,y,r)
  for i=-2,2 do
    local a,b=x+int(i*r*.49),y-r+int(math.abs(i)*r*.23)
    local u=x+int(i*r*.27)
    for dx=-2,2 do
      bez(x,y,u,y-int(.9*r),u+dx,b,a+dx,b,({"edge","copper","gold","honey","edge"})[dx+3])
    end
    c:px(a,b,"cream")
  end
  bead(x,y,1)
end
c=s:layer("windows")
c:fill(0,255,640,17,"indigo")
for x=0,639,40 do
  arc(x,267,20,11,pi,2*pi,"edge")
  arc(x,267,19,10,pi,2*pi,"honey")
  fan(x,267,8)
end
trim(0,254,640,wide)
trim(0,268,640,narrow)
local function scroll(x,y,d,r)
  bez(x,y,x+d*int(r*.3),y-r,x+d*r,y-r,x+d*r,y-int(r*.55),"edge")
  bez(x,y-1,x+d*int(r*.3),y-r-1,x+d*r,y-r-1,x+d*r,y-int(r*.55)-1,"gold")
  local u,v=x+d*int(r*.8),y-int(.55*r)
  arc(u,v,int(.2*r),int(.19*r),0,pi,"honey")
  c:px(u,v,"cream")
end
local function lantern(x,y)
  disk(x,y,12,"haze")
  disk(x,y,8,"aura")
  trim(x-5,y-4,11,narrow)
  post(x-4,y-2,7,{"edge","honey","cream","sun","sun","sun","gold","copper","edge"})
  line(x,y-2,x,y+4,"gold")
  trim(x-4,y+4,9,{"edge","gold","edge"})
  c:poly({{x-5,y-4},{x,y-8},{x+5,y-4}},"bronze")
  line(x-4,y-5,x,y-8,"gold")
  bead(x,y+7,1)
end
local posts={8,96,155,214,273,367,426,485,544,603,632}
for i,x in ipairs(posts) do
  local y=roof(x,1)
  post(x-2,y,272-y,{"edge","cream","honey","bronze","edge"})
  post(x-3,256,16,wide)
  collar(x,254,5)
  collar(x,267,5)
  local u=posts[i+1]
  if u then
    local w=(u-x)//2
    local mid=x+w
    local top=roof(mid,1)+12
    local base=top+29
    for j=0,3 do
      arc(mid,base,w,29-j,pi,2*pi,narrow[j+1])
    end
    for _,d in ipairs({-1,1}) do
      scroll(mid,base-3,d,int(w*.7))
      local q=mid+d*w
      for j=0,1 do
        bez(q,base,q,base-13-j,mid+d*4,base-25-j,mid,base-9-j,j==0 and "edge" or "honey")
      end
      collar(q,base,3)
    end
    line(mid,top-5,mid,base+1,"edge")
    line(mid-1,top-2,mid-1,base,"gold")
    bead(mid,top+2,1)
    bead(mid,base-8,1)
    if w>=40 then fan(mid,base-6,13)
    elseif mid>191 and mid<440 or mid>530 then lantern(mid,base+4) end
  end
end
-- Teal velvet with alternating scale and braid embroidery.
c=s:layer("velvet")
local function curtain(a,b,x,y)
  local top=roof((a+b)//2,1)+4
  local ramp={"night","ocean","teal","teal","silk","teal","ocean","night","shade"}
  for v=top,255 do
    local t=(v-top)/(y-top)
    local l,r
    if v<y then
      l=int(a+(x-5-a)*t^2.2)
      r=int(b+(x+5-b)*t^1.8)
    else
      l=x-4-int(6*(t-1))
      r=x+4+int(9*(t-1))
    end
    for u=l,r do
      local f=(u-l)/(r-l)
      local k=(f*6+.08*sin(v*.09))%1
      local col=ramp[1+math.floor(k*9)]
      if v<top+8 or math.abs(y-v)<3 then col="night" end
      if f<.01 or f>.99 then col="edge"
      elseif u==l+1 or u==r-1 then col="honey"
      elseif (u==l+3 or u==r-3) and v%6<3 then col="gold"
      elseif (u==l+4 or u==r-4) and v%6==1 then col="honey"
      elseif v>250 and (u+v)%5<2 then col="brass" end
      c:px(u,v,col)
    end
  end
  for i=0,2 do
    line(x-6,y+1+i,x+6,y-2+i,i==1 and "gold" or "bronze")
  end
  line(x,y,x-1,y+8,"gold")
  post(x-2,y+7,9,{"edge","gold","honey","copper","edge"})
  bead(x,y+7,1)
  for j=0,2 do
    local radius=(b-a)/6
    arc(int(a+radius*(2*j+1)),top,int(radius),10,0,pi,"bronze")
    arc(int(a+radius*(2*j+1)),top,int(radius),9,0,pi,"gold")
  end
end
curtain(21,89,80,209)
curtain(129,195,164,211)
curtain(441,525,487,214)
curtain(578,640,622,205)
-- The conductor's clock, hung from the velvet valance.
local function clock(x,y,r)
  disk(x,y,r+2,"edge")
  disk(x,y,r+1,"honey")
  arc(x,y,r+1,r+1,pi,1.85*pi,"gold")
  disk(x,y,r,"bronze")
  disk(x,y,r-1,"cream")
  for i=0,11 do
    line(x+(r-2)*cos(i*pi/6),y+(r-2)*sin(i*pi/6),
         x+(r-3)*cos(i*pi/6),y+(r-3)*sin(i*pi/6),"edge")
  end
  line(x,y,x+r*.55,y-r*.47,"ink")
  line(x,y,x-r*.35,y-r*.33,"ink")
  c:px(x,y,"copper")
end
fan(482,164,9)
clock(482,176,10)
local function planter(x,y)
  line(x,y-20,x,y,"gold")
  for i=-6,6 do
    local r=3+math.abs(i)
    local l=6+(i+7)*7%13
    local d=i<0 and -1 or 1
    bez(x,y,x+d*r,y-14,x+d*(r+5),y-6,x+d*(r+3),y+l,"night")
    for j=1,l do
      local u=x+d*(r+3+int(1.5*sin(j*.26)))
      line(u,y+j,u+(j%2*2-1),y+j+1,i%3==0 and "leaf" or "teal")
    end
  end
  disk(x,y,8,"edge")
  disk(x,y,7,"bronze")
  disk(x-2,y,5,"copper")
  c:fill(x-3,y+1,2,4,"gold")
  collar(x,y-2,9)
  bead(x,y+8,1)
  for i=0,39 do
    local dx=i*7%25-12
    local v=y-4-i*11%9+math.abs(dx)//3
    if i%3==1 then
      disk(x+dx,v,2,"orchid")
      c:px(x+dx,v-1,"bloom")
      c:px(x+dx-1,v,"cream")
    else
      line(x+dx,v,x+dx*1.35,v-4,i%2==0 and "leaf" or "lime")
    end
  end
end
planter(80,175)
planter(166,173)
planter(512,174)

-- Passage surround and a fixed stained glass fanlight. The jambs stop
-- exactly outside the independently lit doorway at x32..64.
c=s:layer("vestibule")
local frame={"edge","gold","honey","bronze","ink","indigo","gold","copper","edge"}
disk(48,207,24,"pane2")
disk(48,207,19,"pane4")
disk(48,207,14,"pane7")
for i=0,6 do
  line(48,207,48+17*cos(pi*i/6),207-17*sin(pi*i/6),"copper")
end
for j,col in ipairs(frame) do
  arc(48,207,26-j,26-j,pi,pi*2,col)
end
post(23,207,65,frame)
post(65,207,65,frame)
trim(32,203,33,narrow)
fan(48,188,11)
for _,x in ipairs({27,69}) do
  for _,y in ipairs({205,209,264,268}) do collar(x,y,4) end
end
c:fill(32,207,33,65,nil)
-- Remove the room's transom and skirting through the aperture.
for _,name in ipairs({"windows","velvet"}) do
  s:cel(name,1):fill(32,207,33,65,nil)
end

-- Glass lift feed bends in one continuous run around the ceiling rim.
c=s:layer("lift")
local tube={"ink","copper","gold","bronze","ink","pane6","lens","berry",
  "juice","violet","berry","pearl","pane4","ink","honey","bronze","ink"}
for x=0,639 do
  local y=roof(x,1)
  trim(x,y-5,1,tube)
  if x%36<12 then c:px(x,y+3,"lilac") end
  if x%37<4 then c:px(x,y+1,"sun") end
  if x%51==11 then c:px(x,y+4,"pearl") end
end
for j=-8,8 do
  local x=rib(j,1)
  local y=roof(x,1)
  collar(x,y-6,4)
  post(x-2,y-2,12,{"edge","gold","honey","bronze","edge"})
  collar(x,y+9,3)
end
local liquid={"ink","pane4","lens","berry","juice","violet","berry","pearl","pane4","ink"}
for j,col in ipairs(liquid) do
  local r=j+11
  arc(527,162,r,r,1.5*pi,2*pi,col)
end
post(539,162,20,liquid)
post(539,228,41,liquid)
-- Liquid visible in a wider gauge, with headspace under the top ferrule.
post(537,177,57,{"ink","pane7","lens","pane3","pane5","pane6","pane7","pane8",
                 "pane7","pane6","pane4","pane5","pearl","pane5","ink"})
post(539,189,42,{"lilac","juice","berry","berry","juice","berry","berry","juice","violet","juice","lilac"})
c:ellipse(544,189,5,1,"violet",true)
line(542,188,547,188,"pearl")
for i=0,10 do
  local x=540+i*5%9
  local y=193+i*7%34
  c:px(x,y,"lilac")
  if i%3==1 then c:px(x,y+1,"pearl") end
end
line(539,182,539,211,"sun")
line(539,215,539,228,"pearl")
line(549,207,549,221,"lilac")
for _,y in ipairs({168,174,231,236,262}) do collar(544,y,7) end
line(548,248,555,248,"edge")
line(548,249,555,249,"gold")
clock(555,248,5)
trim(535,266,19,narrow)
trim(532,269,25,{"edge","cream","honey"})

-- Main shell crest and its echo on the arch below the chimes.
c=s:layer("crests")
for _,spec in ipairs({{320,43,21},{320,152,13}}) do
  local x,y,r=table.unpack(spec)
  for _,d in ipairs({-1,1}) do
    scroll(x+d*5,y,d,int(1.95*r))
    scroll(x+d*4,y-1,d,int(1.88*r))
    scroll(x+d*5,y-3,d,int(1.6*r))
    local nx,ny=x+d*int(1.4*r),y-int(.98*r)
    bead(nx,ny,2)
    bez(x,y-6,x+d*13,y-int(1.4*r),nx+d*3,ny+3,nx,ny,"honey")
    local u=x+d*int(1.25*r)
    local v=y-int(1.21*r)
    bez(x,y,x+d*9,y-r,u+d*11,v+6,u,v,"bronze")
    bez(x,y-1,x+d*9,y-r-1,u+d*11,v+5,u,v-1,"gold")
    bead(u,v,1)
  end
  fan(x,y,r)
  for j=-1,1 do
    local a,b=x+j*int(.5*r),y-int((1.54-.25*math.abs(j))*r)
    c:poly({{x,y},{a-4,b+5},{a,b},{a+4,b+5}},"edge")
    c:poly({{x,y-3},{a-3,b+5},{a,b+1},{a+3,b+5}},"honey")
    line(x,y-4,a,b+1,"gold")
    line(x-1,y-7,a-1,b+3,"cream")
    line(x+1,y-5,a+1,b+4,"copper")
    line(a-2,b+4,a,b+1,"cream")
  end
  c:poly({{x-4,y},{x,y-8},{x+4,y},{x,y+8}},"edge")
  c:poly({{x-3,y},{x,y-6},{x+3,y},{x,y+6}},"gold")
  line(x,y-4,x,y+3,"copper")
  c:px(x-1,y-2,"sun")
end

return s
