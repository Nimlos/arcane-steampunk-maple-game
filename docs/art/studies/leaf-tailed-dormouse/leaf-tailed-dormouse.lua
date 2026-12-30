-- Bellfruit Orchard • Leaf-tailed Dormouse, strict side profile.
-- Chestnut and jade, with magenta only at the growing ends of the briar.
-- Floor (48,66). The resting animal fills 20x16 excluding the leaf.
local palette=require("palette")
for _,swatch in ipairs({
  {"bark","#632532"},{"chestnut","#ab3922"},{"russet","#e65a1b"},
  {"flame","#ff9c36"},{"sun","#ffde69"},{"milk","#fff6d8"},
  {"rose","#fa8d74"},{"tongue","#d93856"},{"gum","#842340"},
  {"thorn","#381649"},{"briar","#8534ae"},{"tip","#ff46ce"},
  {"jade","#006463"},{"leaf","#009980"},
  {"mint","#30d399"},{"vein","#ddff92"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=96,h=80,palette=palette}
local ink={
  k="outline",d="bark",c="chestnut",r="russet",o="flame",y="sun",
  w="milk",p="rose",m="tongue",a="gum",b="skin_l",h="skin_d",
  v="thorn",u="briar",f="tip",g="jade",j="leaf",t="mint",l="vein"
}

-- The lower jaw pivots below the cheek fork. Keep the two front teeth
-- on the fixed upper jaw so the contact point stays visible on closure.
local face={
  "....or.....",
  "..orroor...",
  "ccrrryooc..",
  "rcckkrrrro.",
  "cdrkyokkock",
  "ccrdkyokpbk",
  "rbpbkkkbbh.",
}
local ear={
  "yoord..",
  "rpppdoc",
  "dmmadc.",
  ".ddd..."
}
local pinned={
  "orrrrc.",
  ".cpamcc",
  "..dddc."
}
local rump={
  "..oo.r..o...",
  "...royorcor.",
  ".oorccrrddd.",
  "oyrrocccrrrc",
  ".rccrrdccoco",
  "croyorddcroc",
  "orrrcrccrccd",
  "rrcccdcrccdh",
  "ccccddchhbh.",
  ".cddhhbbhh..",
  "..ddddd.....",
}

local function draw(c,dir,k)
  -- Local x=0..17, y=0..13. Reserve the outside row for ink.
  local function X(x) return dir==1 and 39+x or 56-x end
  local function dot(x,y,col) c:px(X(x),51+y,ink[col]) end
  local function line(x,y,u,v,col) c:line(X(x),51+y,X(u),51+v,ink[col]) end
  local function stamp(x,y,rows)
    for j,row in ipairs(rows) do
      for i=1,#row do
        local col=row:sub(i,i)
        if col~="." then dot(x+i-1,y+j-1,col) end
      end
    end
  end
  local x,y,hx,hy=k[1],k[2],7+k[3],1+k[4]

  -- Curved petiole and a saw-edged blade. Each rib carries its own
  -- outer and inner barb. The divided end trails a change in direction.
  local function leaf()
    local a,b=x-7,y+1+(k.dip or 0)
    local sway=k.sway or 0
    local ribs={}
    local angle=(k.angle or 0)*math.pi/180
    local co,si=math.cos(angle),math.sin(angle)
    local function round(n) return math.floor(n+.5) end
    for i=0,16 do
      local t=i/16
      local u=math.floor(19*t*t+.5)
      local v=math.floor(17*t-8*t*t+.5)
      local px=a+round(co*u-si*v+sway*t)
      local py=b-round(co*v+si*u)
      local nx=17-16*t
      local ny=38*t
      local len=math.sqrt(nx*nx+ny*ny)
      ribs[i]=function(width)
        width=width*(k.width or 1)
        return px+round((nx*co+ny*si)*width/len),
               py+round((ny*co-nx*si)*width/len)
      end
    end
    local function run(i,w,j,z,col)
      local x1,y1=ribs[i](w)
      local x2,y2=ribs[j](z)
      line(x1,y1,x2,y2,col)
    end
    local lastX,lastY=ribs[0](0)
    local stem={{x+1,y+8},{x-2,y+8},{a+2,y+7},{a,b+3},{lastX,lastY}}
    if k.down then stem={{x+1,y+8},{x-3,y+9},{lastX,lastY}} end
    for i=2,#stem do
      local u,v=table.unpack(stem[i-1])
      local p,q=table.unpack(stem[i])
      line(u,v,p,q,"d")
      line(u,v-1,p,q-1,i<3 and "r" or "o")
    end
    local function fill(col,points)
      local poly={}
      for _,point in ipairs(points) do
        local u,v=ribs[point[1]](point[2])
        poly[#poly+1]={X(u),51+v}
      end
      c:poly(poly,ink[col])
    end
    fill("g",{{0,0},{4,-2},{8,-3},{12,-2},{14,-1},{15,0},{12,2},{7,3},{4,2}})
    fill("j",{{0,0},{5,1},{11,0},{14,0},{11,2},{6,3}})
    for _,i in ipairs({4,7,10,12}) do
      fill("j",{{i-2,-1},{i+1,-3},{i,-1}})
      fill("t",{{i-2,1},{i+1,3},{i+1,2}})
      run(i-1,0,i+1,2,"g")
    end
    for i=1,14 do run(i-1,0,i,0,i<12 and "l" or "t") end
    run(13,0,15,0,"v")
    run(13,-1,15,-1,"u")
    run(14,0,15,1,"u")
    run(15,-1,16,-1,"f")
    run(15,1,16,3,"f")
  end
  leaf()
  -- Four pixels of travel per pose on both gaits. Opposite pairs
  -- exchange support every four poses. The hind heel leads its toes.
  local function leg(front,near)
    local root=front and 9+k[3] or 2+x
    local tx=front and (near and 9 or 13) or (near and 0 or 4)
    local ty=13
    local top=front and 8+k[4] or 8+y
    if k.step then
      local i=1+(k.step+(front==near and 4 or 0))%8
      tx=(front and 10 or 1)+({6,2,-2,-6,-7,-3,2,7})[i]
      ty=13-({0,0,0,0,2,4,4,2})[i]
    elseif k.feet then
      local i=(front and 1 or 5)+(near and 0 or 2)
      tx,ty=k.feet[i],k.feet[i+1]
    end
    local ankle=math.floor((tx+root)*.5)+(front and -1 or 1)
    local joint=math.min(ty-1,top+2)
    for i=0,1 do
      local col=near and (i==1 and "c" or "r") or "d"
      line(root+i,top,ankle+i,joint,col)
      line(ankle+i,joint,tx+i,ty-1,col)
    end
    stamp(tx,ty-1,near and {"cp.","ppb"} or {"dh.","hhc"})
  end
  leg(true,false)
  leg(false,false)
  stamp(x,y,rump)
  -- A stretch opens the neck. The belly connects the moving girdles.
  local gap=hx-x-7
  if gap>0 then
    for i=0,7 do
      line(x+8,y+2+i,hx+2,hy+1+i,({"c","r","c","d","c","r","h","d"})[i+1])
    end
  end
  leg(false,true)
  leg(true,true)
  stamp(hx,hy,face)
  dot(hx+(dir==1 and 4 or 5),hy+4,"y")
  if k.shut then stamp(hx+3,hy+4,{"ookk","ckkc"}) end
  if k.jaw==0 then
    stamp(hx+1,hy+7,{"hbbcckwb",".hdhbbd."})
  elseif k.jaw==2 then
    stamp(hx+1,hy+7,{"bcdkkkwwk",".hakkkwb.","..amkkw..","..dmmb...","...dhh..."})
  else
    stamp(hx+1,hy+7,{"hcdkkkww.",".hakkkb..","..dmmb...","...dd...."})
  end
  stamp(hx-2,hy+(k.pin and 2 or 1),k.pin and pinned or ear)
  stamp(hx-3,hy+4,{"f......",".vu....","..vu...","fuuvvv.","..fu..v"})
  stamp(x+3,y,{"f..f.",".uvu.","..vv."})
  if k.lunge then
    stamp(hx-3,hy+10,{"crd...",".rcdd.","..cpbb"})
    stamp(hx-10,hy+6,{"rrccc","ccddc","dddhh","hhbb."})
  end
  if dir==-1 then dot(x+5,y+5,"o") end
  c:outline("outline")
end

-- Pose keys are hip x/y and head x/y offsets. Paws have their own
-- coordinates, ordered near fore, far fore, near hind, far hind.
local function bound(fast)
  local poses={}
  for i=1,8 do
    local j=1+(i-1)%4
    local bob=({0,1,0,-1})[j]
    local nose=({-1,0,1,0})[j]
    poses[i]={fast and -1 or 0,bob,fast and 2 or 0,fast and math.min(1,nose+1) or nose,
      step=i-1,pin=fast,jaw=fast and 1 or 0,
      angle=({-2,-7,0,5})[j]-(fast and 4 or 0),sway=({1,0,-1,0})[j]}
  end
  return poses
end
local clips={
  {"idle",150,{
    {0,0,0,0},{0,0,0,-1,angle=3},{0,-1,0,-1,angle=5},
    {0,-1,0,-2,angle=7,jaw=2},{0,0,0,-1,angle=4,jaw=2},
    {0,0,0,0,shut=true,pin=true,angle=-1},
    {0,1,0,1,pin=true,jaw=0,angle=-5},{0,0,0,1,angle=-3},
  }},
  {"patrol",100,bound(false)},
  {"turn",100,{
    {0,0,0,0},{1,0,-1,-1,angle=9},{2,-1,-3,-3,angle=24,jaw=0},
    {2,-1,-3,-3,angle=31,jaw=0},{1,0,-1,-1,angle=12},{0,0,0,0},
  }},
  {"pursuit",50,bound(true)},
  {"hurt",50,{
    {-1,1,-2,1,pin=true,shut=true,jaw=0,angle=8},
    {-3,-2,-4,-2,pin=true,shut=true,angle=22,feet={8,10,11,11,-2,13,3,13}},
    {-4,-1,-4,-3,pin=true,shut=true,angle=27,feet={7,10,10,10,-3,13,2,13}},
    {-2,1,-2,1,pin=true,jaw=0,angle=3},{0,0,0,0,angle=-6},
  }},
  {"defeat",100,{
    {-1,1,-2,1,pin=true,shut=true,jaw=0,angle=8},
    {-2,-2,-3,-2,pin=true,shut=true,angle=35,feet={7,11,11,11,-2,13,3,13}},
    {-3,-2,-4,-3,shut=true,angle=70,feet={7,9,10,9,-3,13,2,13}},
    {-3,1,-3,0,shut=true,angle=100},
    {-2,3,-1,3,pin=true,shut=true,jaw=0,angle=127,dip=4,down=true},
    {-2,2,-1,2,pin=true,shut=true,jaw=0,angle=135,dip=5,down=true},
    {-2,3,-1,3,pin=true,shut=true,jaw=0,angle=140,dip=4,down=true,width=.7},
    {-2,3,-1,3,pin=true,shut=true,jaw=0,angle=148,dip=4,down=true,width=.55},
  }},
  -- Briar Bite. The host supplies the 24 px travel and 8 px arc.
  -- Signal with the leaf, flatten, bite on pose 8 (700 ms), catch and settle.
  {"attack",100,{
    {0,-1,1,-2,jaw=2,angle=11},
    {-1,-1,0,-2,jaw=2,angle=32},
    {-2,0,-2,-1,jaw=0,angle=58},
    {-2,1,-3,0,jaw=0,angle=67,pin=true},
    {-3,1,-4,1,jaw=0,angle=28,pin=true},
    {-3,2,-4,2,jaw=0,angle=-12,pin=true,width=.65},
    {-2,1,2,1,jaw=2,angle=-15,pin=true,width=.6,feet={13,11,16,10,-4,13,0,13}},
    {-2,1,7,0,jaw=2,angle=-14,lunge=true,pin=true,width=.6,feet={15,11,19,11,-7,10,-4,9}},
    {0,0,5,1,jaw=0,angle=-11,pin=true,feet={16,13,18,12,-5,10,0,11}},
    {1,2,3,2,jaw=0,angle=8,pin=true,feet={13,13,16,13,1,13,6,13}},
    {0,0,1,0,jaw=0,angle=12},
    {0,0,0,0},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      draw(s:cel("dormouse",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
