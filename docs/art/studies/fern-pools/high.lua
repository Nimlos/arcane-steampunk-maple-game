-- High cup at (80,80). Surface at (156,120), with a raised crozier behind each lip.
local motion=require("arcane.motion")
local p={table.unpack((require("palette")))}
for i,v in ipairs({"#182438","#103c39","#05584d","#00725b","#09976d",
                    "#4e9229","#8cac1c","#d6d624","#ffef56","#ffffba"}) do
  p[#p+1]={"fern"..i,v}
end
local s=px.sprite{w=155,h=140,palette=p}
local offsets=require("arcane.fern_pools").bend

local function draw(frame)
  local c=s:cel("Fern",frame):clear()
  local function at(x,y,r,i)
    local rise=math.min(1,math.max(0,(211-y)/53))
    local yy=y-80+math.floor(.5+offsets[frame]*rise)
    if r<.5 then c:px(math.floor(x+.5)-80,yy,"fern"..i)
    else c:circle(math.floor(x+.5)-80,math.floor(yy+.5),math.floor(r+.5),"fern"..i,true) end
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
  -- The crozier branches left from the outer stalk.
  stem({122,211,113,173,149,162,150,146},7,4)
  stem({127,183,143,160,119,145,115,159},3,2)
  scroll(123,159,8,-1)
  stem({116,211,109,175,145,162,144,148},4,2)

  for i=0,5 do
    local x=101+i*3
    leaf({x+5,123+i*3,x-8,112+i*2,x-13,114+i*2,x-17,121+i*4},3,true)
  end
  for i=0,7 do
    local x=176+i*4
    leaf({x,120,x+7,111-i,x+14,110-i,x+17,115-i},3,true)
  end

  -- A dark cradle sits under the separate, animated water surface.
  for x=102,214 do
    local u=(x-102)/112
    local top=120-6*math.sin(math.pi*u)^.6
    local bottom=122+26*math.sin(math.pi*u)^.68+3*math.sin(4*math.pi*u)
    for y=math.floor(top),math.floor(bottom) do
      at(x,y,0,y>bottom-2 and 1 or y>bottom-4 and 2 or y<top+2 and 8 or 3)
    end
  end
  stem({147,145,118,141,96,123,101,98},4,3)
  scroll(112,98,11,-1)
  stem({170,143,212,137,211,112,220,102},4,2)
  scroll(226,102,6,-1)
  for i=0,5 do
    local x=100+i*3
    leaf({x+5,124+i*2,x-4,120+i,x-6,106+i*3,x-10,108+i*3},2,true)
  end
  for i=0,6 do
    local x=209-i*3
    leaf({x-6,129+i*2,x+7,122+i*3,x+4,107+i*4,x+10,105+i*4},2,true)
  end
  for _,side in ipairs({-1,1}) do
    for i=0,5 do
      local x,y=150+side*i*6,151-i*2
      leaf({x,y,x+side*7,y-9,x+side*17,y+2,x+side*22,y-6-i},3,false)
    end
    for i=6,1,-1 do
      local x,y=150+side*i*4,146-i*2
      local tx=150+side*i*(side==1 and 9 or 7)
      local ty=125-6*(i/6)^2+math.sin(i*3.9)
      leaf({x,y,x+side*(4+i),y-6,tx-side*5,ty+1,tx,ty},i<4 and 6 or 4,true)
    end
  end
  leaf({150,149,147,138,159,132,153,125},7,true)
  leaf({150,149,142,140,151,131,153,125},4,false)
  stem({144,155,150,142,116,146,101,120},2,1)
  stem({144,155,162,138,195,147,210,119},2,1)
  stem({150,149,154,139,151,132,153,125},1,.2)
  for i=1,86 do
    local x=89+(i*101)%137
    local y=96+(i*47)%55
    local col=c:get(x-80,y-80+offsets[frame])
    if col=="fern8" or col=="fern7" then at(x,y,0,10) end
  end
end
draw(1)
motion.loop(s,"Bend",12,200,draw)
return s
