-- Broad cup. Place at (205,115). The spill leaves the right lip at (369,150+tip).
-- The front of the water sheet should finish at y156+tip.
local motion=require("arcane.motion")
local p={table.unpack((require("palette")))}
for i,v in ipairs({"#182438","#103c39","#05584d","#00725b","#09976d",
                    "#4e9229","#8cac1c","#d6d624","#ffef56","#ffffba"}) do
  p[#p+1]={"fern"..i,v}
end
local s=px.sprite{w=210,h=145,palette=p}
local offsets=require("arcane.fern_pools").bend

local function draw(frame)
  local c=s:cel("Fern",frame):clear()
  local function at(x,y,r,i)
    local rise=math.min(1,math.max(0,(254-y)/59))
    local yy=y-115+math.floor(.5+offsets[frame]*rise)
    if r<.5 then c:px(x-205,yy,"fern"..i)
    else c:circle(math.floor(x+.5)-205,math.floor(yy+.5),math.floor(r+.5),"fern"..i,true) end
  end
  local function arc(a,t)
    local u=1-t
    return a[1]*u^3+3*a[3]*u*u*t+3*a[5]*u*t*t+a[7]*t^3,
           a[2]*u^3+3*a[4]*u*u*t+3*a[6]*u*t*t+a[8]*t^3
  end
  local function cane(path,w,v)
    for _,band in ipairs({{0,0,1,1},{0,0,.79,3},{.18,.18,.5,2},
                         {-.22,-.18,.48,6},{-.37,-.24,.23,7},{-.44,-.28,.07,9}}) do
      for i=0,108 do
        local t=i/108
        local x,y=path(t)
        local r=w*(1-t)+v*t
        at(x+r*band[1],y+r*band[2],r*band[3],band[4])
      end
    end
  end
  local function stem(a,w,v) cane(function(t) return arc(a,t) end,w,v) end
  local function scroll(cx,cy,r,dir)
    cane(function(t)
      local a=t*math.pi*2.35
      local radius=r*(1-.89*t)
      return cx+dir*radius*math.cos(a),cy-radius*math.sin(a)
    end,r*.27,1)
  end
  -- Pointed folded leaves, pale upper edge and a seam of gold in the fold.
  local function leaf(a,w,bright)
    local side=a[7]>a[1] and 1 or -1
    for i=0,76 do
      local t=i/76
      local x,y=arc(a,t)
      local x1,y1=arc(a,t+.005)
      local dx,dy=x1-x,y1-y
      local len=math.max(.0001,math.sqrt(dx*dx+dy*dy))
      local nx,ny=side*dy/len,-side*dx/len
      local thick=w*math.sin(math.pi*t)^.74
      for j=-math.floor(thick),math.floor(thick) do
        local k=j/math.max(.1,thick)
        local col=k<-.65 and 2 or k<0 and 3 or k<.6 and 4 or 5
        if k>.45 and t>.48 and bright then col=t>.62 and 8 or 6 end
        if j==math.floor(thick) then col=bright and (t>.65 and 10 or 9) or 7 end
        if j==0 and t<.9 then col=t<.36 and 6 or 7 end
        if j==1 and i%19<4 then col=9 end
        at(x+nx*j,y+ny*j,0,col)
      end
    end
  end
  -- Basal stalk. The paired shoots carry different portions of the bowl.
  stem({270,250,260,204,302,199,299,181},8,5)
  stem({259,254,246,216,298,203,273,185},4,3)
  scroll(265,193,12,1)
  stem({259,250,247,221,291,202,303,185},5,3)

  -- Backlit pinnae above the rim, bending over the right lip.
  for i=0,8 do
    local x=335+3*i
    leaf({x,149,x+10,134-i%3,x+18,129-i%2,x+24,134+math.abs(i-5)},3,true)
  end
  for i=0,6 do
    local x=363+i*4
    leaf({x,146,x+8,137,x+19,135+i*2,x+17,143+i*3},3,true)
  end
  for i=0,6 do
    local x=237+i*3
    leaf({x+5,158+i*3,x-12,139+i*3,x-19,143+i*3,x-26,147+i*5},3,true)
  end

  -- A continuous dark cradle keeps the foliage closed against the backlight.
  for x=236,380 do
    local u=(x-236)/144
    local top=147+5*math.sin(math.pi*u)
    local bottom=math.max(157,151+33*math.sin(math.pi*u)^.62+5*math.sin(u*math.pi*4))
    for y=math.floor(top),math.floor(bottom) do
      at(x,y,0,y>bottom-2 and 1 or y>bottom-5 and 2 or y<top+2 and 6 or 3)
    end
    if x%7==0 then at(x,bottom+1,1,6) end
    if x%13==0 then at(x,bottom+2,1,3) end
  end
  -- The left crozier is deliberately above the broad bowl.
  stem({290,180,254,175,227,160,243,134},4,3)
  scroll(256,134,13,-1)
  for i=1,5 do
    local x=237+i*3
    leaf({x,152+i*2,x-3,146+i,x-3,137+i*2,x-8,136+i*2},2,true)
  end
  -- Lower leaflets, then the upper fan with its network of veins.
  for i=0,6 do
    local x,y=301+i*8,186-i*3
    leaf({x,y,x+12,y-11,x+20,y+1,x+28,y-7-i},3,false)
  end
  for i=0,5 do
    local x,y=299-i*8,181-i*2
    leaf({x,y,x-13,y-8,x-22,y+1,x-28,y-6-i},3,false)
  end
  for _,side in ipairs({-1,1}) do
    for i=7,1,-1 do
      local x=298+side*i*5
      local y=181-i*2
      local tx=298+side*i*(side==1 and 10.6 or 7.8)
      local ty=155-8*(i/7)^2+2*math.sin(i*3.9)
      leaf({x,y,x+side*(4+i),y-6,tx-side*7,ty+2,tx,ty},i<4 and 7 or 5,true)
    end
  end
  leaf({299,184,297,172,307,164,298,156},8,true)
  leaf({300,184,290,173,297,165,298,156},4,false)
  stem({295,192,303,175,261,182,239,153},2,1)
  stem({295,193,315,172,356,178,378,152},3,1)
  stem({299,186,302,178,298,166,298,157},1,.2)
  -- Broken sun specks along veins and crown.
  for i=1,106 do
    local x=218+(i*137)%183
    local y=132+(i*47)%55
    local col=c:get(x-205,y-115+offsets[frame])
    if col=="fern8" or col=="fern7" then at(x,y,0,10) end
  end
end
draw(1)
motion.loop(s,"Bend",12,200,draw)
return s
