-- Thawbud, N04. Ground (42,66). Host supplies the halo on Thaw Bloom pose 8.
local palette=require("palette")
for _,swatch in ipairs({
  {"pine","#153344"},{"fir","#145657"},{"leaf","#218574"},{"mint","#64c27c"},
  {"lime","#ceeb78"},{"berry","#782045"},{"wine","#bc204b"},{"melon","#f3374b"},
  {"blush","#ff7762"},{"shell","#ffb68a"},{"snow","#fff5d5"},{"white","#ffffff"},
  {"ice","#89f9ff"},{"frost","#369de0"},{"deep","#2a5086"},
  {"amber","#ff9431"},{"sun","#ffdd5b"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=84,h=78,palette=palette}
local function round(x) return math.floor(x+.5) end
local ink="outline"
local function draw(c,k)
  local dx,dy=k[1],k[2]
  local x,y=42+dx,54+dy
  local function line(a,b,u,v,col) c:line(x+a,y+b,x+u,y+v,col) end
  local function oval(a,b,w,h,col) c:ellipse(x+a,y+b,w,h,col,true) end
  local function grid(a,b,g)
    c:grid(x+a,y+b,g,{K=ink,S="pine",G="leaf",F="fir",L="mint",Y="lime",
      A="amber",O="sun",W="white",B="deep",D="frost",I="ice",R="blush"})
  end
  local function foot(near,stride)
    local a,b=near and -7 or 6,10-dy
    if stride then a,b=stride[1],b-stride[2] end
    a=a-dx
    local hip=near and -5 or 5
    for j=-2,2 do line(hip+j,2,a+j,b-2,j<0 and "fir" or "pine") end
    grid(a-4,b-4,near and {
      "..KFGFK...",".KLGGFSKK.","KGGFFFGGSK","KFFSSSSSSK",".KKKKKKKK."
    } or {
      "..KSFSK...",".KFFFSSKK.","KFSSSSFFSK","KSSSSSSSSK",".KKKKKKKK."
    })
  end
  foot(false,k.far)
  foot(true,k.near)
  -- A cupped petal measured along its axis, with a folded ivory lip.
  local function petal(a,b,u,v,r,green)
    local w,h=u-a,v-b
    local len=math.sqrt(w*w+h*h)
    for j=math.min(b,v)-r,math.max(b,v)+r do
      for i=math.min(a,u)-r,math.max(a,u)+r do
        local t=((i-a)*w+(j-b)*h)/(len*len)
        if t>=0 and t<=1 then
          local side=((i-a)*h-(j-b)*w)/len
          if w<h then side=-side end
          local d=math.abs(side)
          local width=r*math.sqrt(4*t*(1-t))*(.62+.71*t)
          if d<=width then
            local light=side>0 and d<width-.5
            local col
            if width-d<.85 or t>1-.8/len then col=ink
            elseif green then
              col=t<.3 and "pine" or light and (t>.65 and "mint" or "leaf") or "fir"
              if d<.65 and t>.35 then col="lime" end
            elseif t>.80-.11*(d/r) then
              col=light and "white" or (side<-.4*r and "shell" or "snow")
            elseif t<.24 or d>width-1.6 and not light then col="berry"
            elseif t<.46 or side<-.38*r then col="wine"
            elseif light and d>width-2.6 then col="blush"
            else col="melon" end
            if not green and d<.65 and t>.32 and t<.59 then col="blush" end
            c:px(x+i,y+j,col)
          end
        end
      end
    end
  end
  local sway,bend=k[3],k[4]
  local open=k.open or 1
  local root=-9+(k.stem or 0)
  local function tip(side,n) return sway+round(side*n*open) end
  petal(-6,2,-19,4+bend,4,true)
  petal(6,1,16,3-bend,4,true)
  oval(0,0,12,8,"pine")
  oval(-1,-1,11,7,"fir")
  oval(-3,-1,9,6,"leaf")
  oval(-6,0,4,4,"mint")
  oval(3,0,8,6,"pine")
  for i=-2,2 do line(i,-3,sway+i,root-4,i<0 and "leaf" or "pine") end
  for _,side in ipairs({-1,1}) do
    petal(0,root,tip(side,13),root-15+bend*side+(k.wilt or 0),6)
  end
  petal(0,root,sway,root-19+(k.wilt or 0),6)
  for _,side in ipairs({-1,1}) do
    petal(0,root+2,tip(side,20),root-6+bend*side+(k.curl or 0),6)
  end
  petal(-2,root+2,tip(-1,7),root-11,5)
  petal(0,root+2,tip(1,7),root-10,5)
  local function bead(a,b)
    grid(a-3,b-3,{"..KKK..",".KWIIB.","KWIIIDB","KIIDDBB","KIDDDIB",".BDIIB.","..BBB.."})
  end
  bead(sway+2,root-19+(k.wilt or 0)+(k.drop or 0))
  grid(tip(-1,15)-2,root-5-bend+(k.curl or 0),{".BB.","BWIB","BDIB",".BB."})
  grid(-14,-2,{"...KKK..",".KLYLGFK","KLLLGGFS","KGGGFFS.","KFFSSK..",".KKK...."})
  local f=k.look or 0
  for _,a in ipairs({f,f+7}) do
    if k.shut then
      grid(a-2,0,{"KK.KK",".KKK."})
    else
      grid(a-2,-3,{".KKK.","KWAOK","KOOAK","KOAAK","KAAAK",".KKK."})
    end
  end
  grid(2+f,3,{"K.K",".K."})
  grid(-4+f,2,{"RR."})
  c:outline(ink)
end

-- Body offset, crown sway and tilt. Each foot stays planted for four
-- host steps of 4 px. The trailing leaf lifts before the heel clears.
local function walk(run)
  local keys={}
  local lean=run and 3 or 0
  local stride={{8,0},{4,0},{0,0},{-4,0},{-8,0},{-10,2},{-3,4},{5,3}}
  for i=1,8 do
    local beat=(i-1)%4+1
    local side=i<=4 and 1 or -1
    keys[i]={lean,({0,1,-1,run and -3 or -2})[beat],
      ({0,2,1,-2})[beat]+lean,side*({0,1,2,1})[beat],
      near=stride[i],far=stride[(i+3)%8+1],
      stem=({-1,0,1,0})[beat],curl=run and -2 or 0}
  end
  return keys
end
local clips={
  {"idle",150,{
    {0,0,0,0},{0,0,1,0,stem=-1},{0,-1,2,1,stem=-1},{0,-1,2,1},
    {0,0,1,0},{0,1,0,-1,shut=true},{0,1,-1,-1,stem=1},{0,0,-1,0},
  }},
  {"patrol",100,walk(false)},
  {"turn",100,{
    {0,0,0,0},{1,1,2,1,look=-1},{0,-1,2,2,look=-3,near={-5,2}},
    {0,-1,-2,-2,look=-3,far={5,2}},{1,1,-1,-1,look=-1},{0,0,0,0},
  }},
  {"pursuit",50,walk(true)},
  {"hurt",50,{
    {-2,0,2,1,shut=true},{-4,-2,1,3,shut=true},{-3,-1,-4,2,shut=true},
    {-1,1,-4,-1},{0,0,-1,0},
  }},
  {"defeat",100,{
    {-2,-1,2,1},{-3,-3,-1,2,shut=true},{-2,-1,-5,2,shut=true},
    {-1,2,-6,0,wilt=3,shut=true},{0,2,-9,-1,wilt=7,curl=5,shut=true},
    {0,1,-12,1,wilt=10,curl=8,shut=true},{0,2,-13,1,wilt=13,curl=10,shut=true},
    {0,2,-13,1,wilt=13,curl=10,shut=true},
  }},
  -- The cap folds around a falling bead. Snap open at 700 ms.
  {"attack",100,{
    {0,0,0,0},{0,0,-1,0,open=.9,curl=-2,drop=2},
    {-1,1,-2,0,open=.74,curl=-5,drop=5},
    {-1,1,-2,0,open=.57,curl=-8,drop=9},
    {-1,2,-1,0,open=.43,curl=-11,drop=14,shut=true},
    {0,2,0,0,open=.38,curl=-12,drop=17,shut=true},
    {0,-1,0,0,stem=-5,open=.72,curl=-10,drop=12,shut=true},
    {0,-4,0,0,stem=-9,open=1.65,curl=7,drop=1},
    {0,-3,1,1,stem=-7,open=1.5,curl=9},
    {0,0,2,1,stem=-2,open=1.28,curl=5},
    {0,1,1,0,stem=1,open=1.1,curl=2},{0,0,0,0},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  local right={}
  for _,dir in ipairs({"right","left"}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      local c=s:cel("flower",frame)
      if dir=="right" then
        draw(c,k)
        right[i]=c
        if name=="turn" and i>3 then
          for j=0,77 do for u=0,41 do
            local a,b=c:get(u,j),c:get(83-u,j)
            c:px(u,j,b)
            c:px(83-u,j,a)
          end end
        end
      else
        for j=0,77 do for u=0,83 do c:px(83-u,j,right[i]:get(u,j)) end end
      end
      s:duration(frame,ms)
    end
    s:tag(name.."_"..dir,first,frame)
  end
end
return s
