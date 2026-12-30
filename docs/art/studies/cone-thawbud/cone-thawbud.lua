-- Cone Thawbud, N05. Anchor (42,66). The host supplies Root Spring's arc.
local palette=require("palette")
for _,swatch in ipairs({
  {"pine","#153344"},{"fir","#145657"},{"leaf","#218574"},{"mint","#64c27c"},
  {"lime","#ceeb78"},{"berry","#782045"},{"wine","#bc204b"},{"melon","#f3374b"},
  {"blush","#ff7762"},{"white","#ffffff"},
  {"ice","#89f9ff"},{"frost","#369de0"},{"deep","#2a5086"},
  {"pitch","#482131"},{"heart","#80332b"},{"wood","#b5582d"},
  {"resin","#e78b41"},{"sap","#ffd27c"},{"amber","#ff9431"},{"sun","#ffdd5b"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=84,h=78,palette=palette}
local function round(x) return math.floor(x+.5) end
local ink="outline"
local function draw(c,k)
  local dx,dy=k[1],k[2]
  local x,y=42+dx,51+dy
  local function line(a,b,u,v,col) c:line(x+a,y+b,x+u,y+v,col) end
  local function oval(a,b,w,h,col) c:ellipse(x+a,y+b,w,h,col,true) end
  local function grid(a,b,g)
    c:grid(x+a,y+b,g,{K=ink,S="pine",G="leaf",F="fir",L="mint",Y="lime",
      A="amber",O="sun",W="white",B="deep",D="frost",I="ice",R="blush"})
  end

  local sway,bend=k[3],k[4]
  local function foot(near,stride)
    local a,b=near and -7 or 6,13-dy
    if stride then a,b=stride[1],b-stride[2] end
    a=a-dx
    local hip=near and -5 or 5
    local knee=round((hip+a)/2)+(near and -2 or 2)
    local mid=round((b+1)/2)
    for i=-2,2 do
      local color=near and ({"berry","blush","melon","wine","berry"})[i+3] or "berry"
      line(hip+i,2,knee+i,mid,color)
      line(knee+i,mid,a+i,b-2,color)
    end
    grid(a-4,b-4,near and {
      "..KFGFK...",".KLGGFSKK.","KGGFFFGGSK","KFFSSSSSSK",".KKKKKKKK."
    } or {
      "..KSFSK...",".KFFFSSKK.","KFSSSSFFSK","KSSSSSSSSK",".KKKKKKKK."
    })
  end
  foot(false,k.far)
  foot(true,k.near)
  -- A bright twisted root braces the cone between the two leaf shoes.
  local tension=k.tension or 0
  for i=0,2 do
    local a=-round(dx*i/3)
    local b=5+round((7-dy-(k.tuck or 0))*i/3)
    local r=5+tension-i
    oval(a,b,r,2,"berry")
    oval(a-1,b-1,r-1,1,"wine")
    line(a-r+1,b,a+1,b-1,"melon")
    line(a-r+2,b-1,a-2,b-1,"blush")
  end
  local function needle(a,b,u,v)
    for d=-1,1 do
      line(a,b+d,u,v+d,({"mint","leaf","pine"})[d+2])
    end
    line(a,b,round((a+u)/2),round((b+v)/2),"lime")
  end
  for _,side in ipairs({-1,1}) do
    for i=0,2 do needle(side*7,1,side*(19-2*i),bend*side-3+4*i) end
  end
  oval(0,0,12,8,"pine")
  oval(-1,-1,11,7,"fir")
  oval(-3,-1,9,6,"leaf")
  oval(-6,0,4,4,"mint")
  oval(3,0,8,6,"pine")

  if tension>0 then
    -- The root winds around the cheeks as it takes the load.
    local reach=5+tension
    for i=-reach,reach do
      local b=8-round(4*(i/reach)^2)
      line(i,b-1,i,b+1,"wine")
      line(i,b-1,i,b-1,i<2 and "blush" or "melon")
      line(i,b,i,b,i<0 and "melon" or "wine")
    end
  end

  -- Four overlapping courses of scales. Outer lips fold down first.
  local height=22+(k.stem or 0)
  local function scale(a,b,lean,shade)
    local colors={K=ink,P="pitch",H="heart",B="wood",C="resin",Y="sap",W="white"}
    if shade then colors.C,colors.Y,colors.W,colors.B="wood","resin","sap","heart" end
    local shape={
      "....KKK....","...KYYCK...","..KWCCBHK..",".KYCBHCBPK.","KYCCBHBBHPK",
      "KCBCHHBBHPK",".KBHHBBHPK.","..KHBCHPK..","...KYCPK...","....KKK...."}
    for i,row in ipairs(shape) do
      c:grid(x+a-5+round(lean*(10-i)/9),y+b+i-10,{row},colors)
    end
  end
  -- The crown pivots about the neck. Each shingle keeps a sunlit top
  -- as the heavy cone rolls onto its side in defeat.
  local angle=math.rad(k.angle or 0)
  local sn,cs=math.sin(angle),math.cos(angle)
  local function pivot(a,b)
    return round(a*cs-b*sn),round(b*cs+a*sn)-5+(k.sink or 0)
  end
  local tip,top=pivot(sway,-height)
  needle(tip,top,pivot(sway-11,-height-6+bend))
  needle(tip,top,pivot(sway-6,-height-10+bend))
  needle(tip,top,pivot(sway+6,-height-7-bend))
  local function tier(j,count)
    local b=-height*j/4
    local a=round(sway*j/4)
    for i=1,count do
      local col=i-1-(count-1)/2
      local u,v=pivot(a+8*col,b+bend*col)
      scale(u,v,
        round(col*(k.flare or 3)+sway/5),col>0)
    end
  end
  tier(3,2)
  tier(2,3)
  tier(1,4)
  tier(0,3)
  grid(tip-3,top-6,{"..KKK..",".KWIIB.","KWIIIDB","KIIDDBB","KIDDDIB",".BDIIB.","..BBB.."})
  if angle>-.65 then grid(-14,-2,{"...KKK..",".KLYLGFK","KLLLGGFS","KGGGFFS.","KFFSSK..",".KKK...."}) end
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
      stem=({-1,0,1,0})[beat],angle=run and 9 or 0}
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
    {-2,-1,2,1},{-3,-3,-1,2,shut=true},{-2,-1,-3,1,angle=-19,shut=true},
    {-1,1,-2,0,angle=-45,shut=true},
    {0,3,-2,0,angle=-88,sink=2,flare=1,shut=true},
    {0,2,-1,0,angle=-73,sink=1,flare=2,shut=true},
    {0,4,-1,0,angle=-90,sink=1,flare=0,shut=true},
    {0,4,-1,0,angle=-90,sink=1,flare=0,shut=true},
  }},
  -- Shingles flatten against the scarlet root, then lever forward.
  -- Both shoes trail the crown at 700 ms. The host moves the anchor.
  {"attack",100,{
    {0,0,0,0},{-1,1,-1,0,stem=-2,tension=1},
    {-2,2,-3,0,stem=-5,flare=2,tension=3},
    {-2,3,-4,0,stem=-8,flare=1,tension=5},
    {-2,4,-5,0,stem=-10,flare=0,tension=7,shut=true},
    {-1,4,-4,0,stem=-11,flare=0,tension=8,shut=true},
    {1,-5,-3,0,stem=1,angle=12,near={-10,0},far={-1,3}},
    {3,-2,1,0,angle=35,tuck=5,near={-13,5},far={7,5}},
    {2,0,1,0,angle=19,tuck=2,near={-9,3},far={11,2}},
    {0,3,3,1,stem=-7,flare=5,tension=4,shut=true},
    {0,-1,-1,0,stem=1,flare=4},{0,0,0,0},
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
      local c=s:cel("cone",frame)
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
