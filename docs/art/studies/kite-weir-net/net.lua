-- Kite Weir. A broadside fishing lift above the deck, 410 x 235 at 1x.
-- The oak and brass use the Shipyard Shelves study colours.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"deep","#30283e"},{"tar","#49364a"},{"knot","#744448"},
  {"oak","#9c5941"},{"amber","#c5824b"},{"cut","#edac61"},
  {"edge","#ffdb8d"},{"shine","#fff5bc"},{"rust","#9f5526"},
  {"gold","#e9952f"},{"blue","#485572"},{"steel","#7a95a8"},
  {"twist","#ae4624"},{"saffron","#f6791e"},{"sun","#ffbf32"},
  {"plum","#481960"},{"mana","#782eb0"},{"violet","#b15dea"},{"lilac","#f8b9ff"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=410,h=235,palette=palette}
local cubic=require("arcane.curves").cubic
local function round(x) return math.floor(x+.5) end
local c=s:layer("derrick")
local metal={d="deep",k="knot",r="rust",b="brass",g="gold",y="sun",l="edge",s="shine"}
local function stud(x,y)
  c:grid(x-2,y-2,{".kkk.","ksygd","kygrd","kgrkd",".ddd."},metal)
end
local function cuff(x,y,w,h)
  c:fill(x,y,w,h,"deep")
  for i=1,w-2 do
    local tone=i<=3 and "sun" or i<w*.54 and "gold" or i<w-4 and "brass" or "rust"
    c:line(x+i,y+1,x+i,y+h-2,tone)
    c:px(x+i,y+1,i<5 and "shine" or "edge")
    c:px(x+i,y+h-2,i<4 and "gold" or "rust")
  end
  if w>11 then
    c:line(x+2,y+2,x+2,y+h-3,"edge")
    c:line(x+w-4,y+2,x+w-4,y+h-3,"knot")
  end
end

-- A steam-bent lower spar with two open scrolls under the elbow.
local function spar(a,b,d,e,r)
  local path=cubic(a,b,d,e,230)
  for _,p in ipairs(path) do c:circle(p[1],p[2],r,"deep",true) end
  for _,p in ipairs(path) do c:circle(p[1],p[2],r-1,"oak",true) end
  for _,p in ipairs(path) do c:circle(p[1]-1,p[2]-1,r-2,"amber",true) end
  for _,p in ipairs(path) do c:px(p[1]-r+1,p[2]-1,"cut") end
end
spar({324,56},{323,27},{359,45},{356,69},3)
spar({356,69},{355,78},{347,78},{347,72},2)
spar({303,31},{315,34},{312,49},{319,53},2)
spar({365,48},{381,29},{386,47},{377,51},3)
spar({214,8},{285,18},{343,49},{359,112},4)

-- Strips of split light run around the knots in the post.
for y=44,230 do
  for i=1,15 do
    local grain=math.sin(y*.086+i*1.7)+.4*math.sin(y*.35+i)
    local level=round(6-i*.2+grain*.7)
    if i==1 or i==15 then level=1
    elseif i==2 then level=7
    elseif i==6 or i==13 then level=level-1 end
    if y<61 or y>109 and y<118 or y>185 then level=math.max(1,level-2) end
    c:px(354+i,y,({"deep","tar","knot","oak","amber","cut","edge"})[level])
  end
end
for _,p in ipairs({{360,76},{364,151},{359,166}}) do
  c:grid(p[1]-1,p[2]-4,{".o.","ao.","ao.","ako","lko","lo.",".o.",".o."},
    {a="amber",k="knot",o="oak",l="cut"})
end
cuff(353,100,19,11)
stud(362,105)

-- The iron shoe flares over a stone footing. Narrow daylight on the left.
for y=184,228 do
  local q=round((y-184)*.16)
  for i,col in ipairs({"deep","cut","amber","oak","knot","tar","deep"}) do
    c:px(366+i+q,y,col)
  end
end
for y=183,233 do
  local width=y<214 and 9 or 13
  for i=-width,width do
    local level=round(4.25-i*.12+.67*math.sin(y*.4+i*.45))
    if math.abs(i)==width or y==214 or y==233 then level=1
    elseif y==215 or i==-width+1 then level=6
    elseif i==width-2 or y==216 and i>1 then level=2 end
    c:px(362+i,y,({"deep","tar","knot","linen_d","skin","linen","skin_l"})[level])
  end
end
for _,y in ipairs({182,199}) do
  cuff(351,y,22,6)
  stud(359,y+2)
end
c:line(353,217,356,219,"linen_d")
c:path({{370,228},{368,224},{369,220},{373,215}},"tar")

-- Curved jib, tapering to the travelling block at its left end.
for x=179,390 do
  local u=(x-179)/211
  local top=round(1+49*u*u)
  local h=round(8+5*u)
  for i=0,h do
    local g=math.sin(x*.15+i*.9)+.36*math.sin(x*.38+i*2)
    local level=round(6.7-i/h*4.4+.65*g)
    if i==0 or i==h or x==179 then level=1
    elseif i==1 then level=x<284 and g>-.7 and 8 or 7
    elseif i==h-2 or i==4 and g<0 then level=level-1 end
    c:px(x,top+i,({"deep","tar","knot","oak","amber","cut","edge","shine"})[level])
  end
end
cuff(176,2,7,8)
cuff(183,1,9,11)
cuff(216,2,5,11)
cuff(354,35,16,19)
stud(362,45)
cuff(384,48,8,15)

-- Sheave with daylight between its four spokes. Swivel below the rim.
local function eye(x,y)
  c:grid(x-3,y-3,{"..kkk..",".ksygk.","ksr.krd","ky...rd","kgr.brd",".krgrd.","..ddd.."},metal)
end
eye(187,13)
c:fill(186,15,3,14,"knot")
c:fill(180,21,15,3,"knot")
c:line(186,15,186,29,"sun")
c:line(180,21,194,21,"sun")
for y=-9,9 do
  for x=-9,9 do
    local r=math.sqrt(x*x+y*y)
    if r>=5.6 and r<9.5 then
      local light=-x*.55-y*.8
      local col=r>8.6 and "deep" or r<6.4 and "knot" or light>5 and "edge"
        or light>0 and "gold" or light< -4 and "rust" or "brass"
      c:px(187+x,22+y,col)
    end
  end
end
stud(187,22)
eye(187,32)

-- Each lift rope carries a fine diagonal twist.
local function cord(x1,y1,x2,y2)
  local dx,dy=x2-x1,y2-y1
  local n=math.max(math.abs(dx),math.abs(dy))
  local a,b=math.abs(dx)<math.abs(dy) and 1 or 0,math.abs(dx)>=math.abs(dy) and 1 or 0
  for i=0,n do
    local x,y=round(x1+dx*i/n),round(y1+dy*i/n)
    c:px(x-a,y-b,i%5<2 and "shine" or "sun")
    c:px(x,y,i%5==1 and "edge" or "gold")
    c:px(x+a,y+b,i%5==0 and "amber" or "rust")
  end
end
-- The long cords fan out under the load. Every cross cord droops a pixel
-- between knots. Stop each thread at the bowed edges of the sail.
local function side(x)
  local t=math.abs(x-187)/(x<187 and 177 or 132)
  return round(47+(x<187 and 89 or 93)*t+29*t*(1-t))
end
local function belly(x)
  local t=(x-10)/309
  return round(136+4*t+72*t*(1-t))
end
local function tie(i,j)
  local t=j/13
  local x=round(187-20*t+i*(5.4+3.8*t)+math.sin(i*1.32+j*.58)*1.3)
  local y=round(47+(belly(x)-47)*t+math.sin(j*1.8+i*.55)*1.2)
  return x,y
end

local function lift(frame,angle)
  -- Swing all three knots about the same eye. Reconnect each cord to
  -- its new endpoints before drawing the braid over the cut ends.
  local sn,cs=math.sin(angle),math.cos(angle)
  local function project(x,y)
    local dx,dy=x-187,y-33
    return 187+round(dx*cs+dy*sn),33+round(dy*cs-dx*sn)
  end
  local knots={{10,136},{319,140},{187,47}}
  c=s:cel("bridle",frame)
  for _,p in ipairs(knots) do cord(187,33,project(p[1],p[2])) end
  eye(project(187,42))
  c=s:cel("net",frame)
  local function thread(x,y,a,b,row,tone)
    local x1,y1=project(x,y)
    local x2,y2=project(a,b)
    local n=math.max(math.abs(x2-x1),math.abs(y2-y1))
    for k=0,n do
      local u=k/n
      local sag=row and 4*u*(1-u) or 0
      local xx=round(x+(a-x)*u)
      local yy=round(y+(b-y)*u+sag)
      if xx>=10 and xx<=319 and yy>=side(xx) and yy<=belly(xx) then
        c:px(round(x1+(x2-x1)*u),round(y1+(y2-y1)*u+sag),tone)
      end
    end
  end
  for j=0,13 do
    for i=-23,23 do
      local x,y=tie(i,j)
      local a,b=tie(i+1,j)
      thread(x,y,a,b,true,(j+i)%7<3 and "cut" or "amber")
      if j<13 then
        local u,v=tie(i,j+1)
        thread(x,y,u,v,false,(j+2*i)%5<3 and "brass" or "gold")
      end
      if x>=10 and x<=319 and y>=side(x) and y<=belly(x) then
        x,y=project(x,y)
        c:px(x-1,y,"edge")
        c:px(x,y,"rust")
      end
    end
  end
  for _,curve in ipairs({side,belly}) do
    local prevX,prevY=project(10,curve(10))
    for x=10,319 do
      local y=curve(x)
      local bx,by=project(x,y)
      local k=(x+y//3)%5
      local colors={k<2 and "shine" or "sun",k==1 and "edge" or "gold",
        k==2 and "sun" or "saffron",k==3 and "saffron" or "twist","rust"}
      for j,col in ipairs(colors) do
        c:line(prevX,prevY+j-3,bx,by+j-3,col)
      end
      prevX,prevY=bx,by
    end
  end
  for _,p in ipairs(knots) do
    local x,y=project(p[1],p[2])
    c:grid(x-6,y-5,{"....kkk.kk...","..kklyyklyk..",".ksykgyykygk.","kslyrkgygkgrk",
      "ksygbkrgygkrk","kygbgrkrgykrk","kgbgrrkbggrrd",".kgrrrkrbrkd.",
      "..kkkrkrkrd..","....ddkddd...","......d......"},metal)
  end

end

-- The plummet stays vertical below a swivel. Liquid follows the swing
-- with a short delay, while the top of the cord stays on the outer pin.
local function plummet(frame,angle,tilt)
  local dx,dy=round(61*math.sin(angle)),round(61*math.cos(angle))-61
  c=s:cel("line",frame)
  cord(387,57,387+dx,118+dy)
  c=s:cel("plummet",frame)
  eye(387,118)
  for y=-15,13 do
    local w=y< -5 and round(6+(y+15)*.7) or round(math.sqrt(13*13-y*y))
    for x=-w,w do
      local col
      local edge=w-math.abs(x)
      local surface=round(-2-.022*x*x+tilt*x)
      if edge==0 then col=x<0 and "blue" or "knot"
      elseif edge==1 then col=x<0 and "rune_l" or "steel"
      elseif y==surface then col="lilac"
      elseif y>surface then
        local r=math.sqrt((x+3)^2+(y-4)^2)
        col=y<1 and "plum" or y>10 and "lilac" or r>10 and "plum" or y>7 and "violet" or "mana"
        if x==7 and y>=2 and y<=6 or x==2 and y==7 then col="violet" end
      elseif x==-w+2 or x==w-2 then col="iron_l" end
      if col then c:px(387+x,146+y,col) end
    end
  end
  c:path({{382,132},{378,140},{378,144}},"shine")
  c:line(379,138,379,142,"rune_l")
  c:line(379,145,380,149,"lilac")
  c:line(395,136,397,140,"linen_l")
  c:line(395,151,391,155,"lilac")
  c:fill(383,147,2,2,"violet")
  c:px(383,147,"lilac")
  cuff(383,120,9,8)
  cuff(379,127,17,5)
  cuff(383,158,9,5)
  stud(387,163)
  c:shift(dx,dy)
end

local derrick=c
for frame=1,12 do
  if frame>1 then s:cel("derrick",frame):copy_from(derrick) end
  local phase=(frame-1)*math.pi/6
  lift(frame,.029*math.sin(phase))
  plummet(frame,-.050*math.sin(phase),.084*math.sin(phase-.65))
end
s:duration(200)
s:tag("Loop",1,12)
return s
