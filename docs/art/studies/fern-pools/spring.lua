-- Spring cup at (427,150). Water sits at (507,187) and follows the rim.
local motion=require("arcane.motion")
local p={table.unpack((require("palette")))}
for i,v in ipairs({"#182438","#103c39","#05584d","#00725b","#09976d",
                    "#4e9229","#8cac1c","#d6d624","#ffef56","#ffffba"}) do
  p[#p+1]={"fern"..i,v}
end
local s=px.sprite{w=154,h=110,palette=p}
local offsets=require("arcane.fern_pools").bend

local function draw(frame)
  local c=s:cel("Fern",frame):clear()
  local function at(x,y,r,i)
    local rise=math.min(1,math.max(0,(255-y)/46))
    local yy=y-150+math.floor(.5+offsets[frame]*rise)
    if r<.5 then c:px(math.floor(x+.5)-427,math.floor(yy+.5),"fern"..i)
    else c:circle(math.floor(x+.5)-427,math.floor(yy+.5),math.floor(r+.5),"fern"..i,true) end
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
  -- A young fork curls below the cup.
  stem({477,255,473,223,493,227,486,210},3,2)
  scroll(479,210,7,1)
  stem({480,255,477,228,509,218,509,200},5,3)
  stem({475,255,469,220,503,218,499,203},5,3)
  leaf({475,243,469,233,466,230,460,233},2,false)

  -- Backlit pinnae on the long, upswept right tip.
  for i=0,9 do
    local x=508+5*i
    local y=189-12*(i/9)^2
    leaf({x,y,x+8,y-10,x+12,y-11,x+14,y-10+i%3},3,true)
  end
  stem({518,200,556,197,553,162,570,170},3,2)
  stem({570,170,575,172,574,177,571,178},2,1)
  for i=0,6 do
    local x=529+i*4
    local y=200-i*3
    leaf({x,y,x+8,y-2,x+10,y-4,x+11,y-11},2,true)
  end

  -- A broad fold at the back of the bowl, dark on the underside.
  for x=452,550 do
    local u=(x-452)/98
    local top=181+5*math.sin(math.pi*u)
    local bottom=183+22*math.sin(math.pi*u)^.56+2*math.sin(u*math.pi*4)
    for y=math.floor(top),math.floor(bottom) do
      at(x,y,0,y>bottom-2 and 1 or y>bottom-4 and 2 or y<top+2 and 6 or 3)
    end
    if x%7==0 then at(x,bottom+1,1,6) end
    if x%13==0 then at(x,bottom+2,1,3) end
  end
  for i=0,5 do
    local x,y=451+3*i,174+i*4
    leaf({x,y,x-9,y-7,x-16,y-4,x-17,y+2},3,true)
  end
  stem({493,203,461,195,443,176,452,163},4,2)
  scroll(459,165,8,-1)
  for i=0,5 do
    local x,y=455+4*i,181+3*i
    leaf({x,y,x-1,y-4,x-8,y-10,x-5,y-14},2,true)
  end

  -- Layered blades taper to a gold line just beneath the water.
  for _,side in ipairs({-1,1}) do
    for i=6,0,-1 do
      local x=499+side*5*i
      local y=205-i*2
      leaf({x,y,x+side*7,y-6,x+side*13,y+1,x+side*19,y-5-i},2,false)
    end
    for i=7,1,-1 do
      local x=499+side*i*3
      local y=205-i
      local tx=499+side*i*(side==1 and 7 or 6)
      local ty=192-8*(i/7)^2+math.sin(i*3.9)
      leaf({x,y,x+side*(4+i),y-6,tx-side*5,ty+1,tx,ty},i<4 and 5 or 3,true)
    end
  end
  leaf({499,206,496,199,506,195,500,191},5,true)
  leaf({499,206,494,199,497,195,500,191},3,false)
  stem({495,211,496,201,469,204,453,181},2,1)
  stem({495,212,508,197,539,210,556,178},2,1)
  stem({498,207,503,199,499,196,500,192},1,.2)
  for i=1,104 do
    local x=435+(i*137)%140
    local y=159+(i*43)%47
    local col=c:get(x-427,y-150+offsets[frame])
    if col=="fern8" or col=="fern7" then at(x,y,0,10) end
  end
end
draw(1)
motion.loop(s,"Bend",12,200,draw)
return s
