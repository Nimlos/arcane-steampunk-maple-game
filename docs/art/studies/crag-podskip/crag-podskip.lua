-- Crag Podskip, N07 seed pockets. A stone-grey jerboa with saffron cheeks.
-- Side view, 80×72, floor at (40,62). The host supplies the Spring Heel arc
-- (30 px forward, 14 px high). Hold defeat on the floor with zero lift.
local palette=require("palette")
for _,swatch in ipairs({
  {"slate","#37304a"},{"crag","#575677"},{"fur","#8493a3"},
  {"silver","#c7cdd0"},{"sun","#ffdd78"},{"silk","#fff8d6"},
  {"cream","#ffdfa1"},{"toast","#cf8e67"},{"rose","#ee6960"},
  {"night","#153949"},{"jade","#19ab97"},{"nut","#8d3c36"},
  {"cider","#e27522"},{"saffron","#ffab23"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=80,h=72,palette=palette}
local tone={
  k="outline",b="slate",n="crag",f="fur",a="silver",s="sun",w="silk",
  c="cream",t="toast",r="rose",d="night",j="jade",u="nut",o="cider",g="saffron"
}
local function round(x) return math.floor(x+.5) end
local function draw(c,k,dir)
  local function at(x,y) return 40+dir*round(x),62+round(y) end
  local function grid(x,y,rows)
    for j,row in ipairs(rows) do
      for i=1,#row do
        local col=tone[row:sub(i,i)]
        if col then
          local X,Y=at(x+i-1,y+j-1)
          c:px(X,Y,col)
        end
      end
    end
  end
  local function ellipse(col,x,y,w,h)
    local X,Y=at(x,y)
    c:ellipse(X,Y,w,h,tone[col],true)
  end
  local function stroke(col,...)
    local a,points={...},{}
    for i=1,#a,2 do points[#points+1]={at(a[i],a[i+1])} end
    c:path(points,tone[col])
  end
  local hip,back=k.hip or -3,k.back or -8
  local x,y=k[1],k[2]
  local tx,ty=k[3],k[4]

  -- Elastic, banded tail. The three lobes spread flat against the rock.
  local bend=k.bend or 0
  local elbowX,elbowY=tx+5,k.brace and back-1 or math.min(-4,ty+6+bend)
  for i,col in ipairs({"b","n","f","a"}) do
    stroke(col,hip,back+3-i,elbowX,elbowY+2-i,tx,ty+2-i-(k.brace and 3 or 0))
  end
  stroke("b",elbowX+1,elbowY-2,elbowX,elbowY+1)
  stroke("c",elbowX+2,elbowY-2,elbowX+1,elbowY+1)
  if k.brace then
    grid(tx-7,ty-6,{
      "....aaffa.....",
      "...affffnn....",
      ".nnffannnnb...",
      "bfnbbbbnffnb..",
      "nbsggbggbnbnb.",
      "bgouugooogogub",
      "uuuuuuuuuuuuu."
    })
  else
    grid(tx-6,ty-6+(k.tip or 0),{
      "....aaaf...",
      "..aawnnnf..",
      ".agganbnn..",
      ".sgubcbfn..",
      "agogbfffn..",
      "sgunffnnb..",
      "uubfannbn..",
      ".sggnbbnn..",
      ".gounnb....",
      "..ubnb....."
    })
  end

  -- Long hind shoes and a compact sprung haunch.
  local function foot(ax,ay,far)
    if k.kick then
      -- At release the far hock clears the near toes. Rotate the pads
      -- outward so both heels break the silhouette before the head does.
      local kneeX=hip+(far and 7 or 5)
      local kneeY=back+(far and -1 or 2)
      for j,col in ipairs(far and {"b","b","n","n"} or {"b","n","f","a"}) do
        stroke(col,hip,back+3-j,kneeX,kneeY+3-j,ax,ay+3-j)
      end
      grid(ax-1,ay-5,far and {
        "....bbt.","...nttub","..nftuob",".nfttou.",".nffbu..","nnnbb...","bbb....."
      } or {
        "....swc.","...awwcg","..awwtog","..afbuo.",".affugo.","fffnou..","nbbbu..."
      })
      return
    end
    stroke("b",hip,back,ax-2,ay-1,ax+4,ay)
    stroke(far and "n" or "f",hip,back,ax-1,ay)
    grid(ax-2,ay-2,far and {
      "..bnb...",".bnnttn.","bnnnnnnn"
    } or {
      ".bb.....","bfftwwcb","nnaaattn"
    })
  end
  foot(k.far or 5,k.fy or -2,true)
  if k.far and not k.kick then
    stroke("b",hip+3,back-2,x+3,math.min(y+6,-4),x+5,math.min(y+6,-4))
    stroke("t",x+3,math.min(y+5,-5),x+5,math.min(y+5,-5))
  end
  ellipse("b",hip+3,back,8,5)
  ellipse("n",hip+2,back-1,7,5)
  ellipse("c",hip+5,back,5,4)
  ellipse("w",hip+5,back-1,4,3)
  if k.kick then
    ellipse("f",hip+3,back-5,5,4)
    ellipse("c",hip+4,back-4,4,4)
    ellipse("w",hip+5,back-5,3,3)
  end
  foot(k.near or -5,k.ny or -2,false)
  grid(hip-5,back-5,{
    "....aasssaa.",
    "..sscaaafffn",
    ".awsaafffnnb",
    ".saafffnnnb.",
    "aaffffffnb..",
    "afffnaffnb..",
    "ffnaaafnnb..",
    "nffafnnnb...",
    ".nnffnnb....",
    "..bbnnb....."
  })
  if k.near and k.near<=-7 and k.ny then
    -- Push the free hock out beyond the haunch on the spring.
    local u,v=k.near-3,k.ny
    stroke("b",hip-2,back+1,u,v-1,u+4,v)
    stroke("a",hip-1,back+1,u+1,v-1,u+4,v-1)
    stroke("c",u,v-1,u+2,v-1)
  end
  local handX,handY=k.hand or x+1,k.hy or y+8
  stroke("b",hip+3,back,handX,handY,handX+1,handY)
  stroke("f",hip+3,back-1,handX,handY-1)
  grid(handX-2,handY-2,{"anc.","actt","nbbb"})

  local function ear(bx,by,lean,far)
    local height=math.sqrt(100-lean*lean)
    for layer=1,3 do
      for i=0,11 do
        local t=i/11
        local u,v=bx+t*lean,by-t*height
        local r=(i<2 or i>9) and 1 or 2
        if layer==1 then
          ellipse("b",u,v,r+1,r)
        elseif layer==2 then
          ellipse(far and "f" or "a",u,v-1,r,1)
        elseif i>1 and i<10 then
          ellipse(far and "b" or "n",u+.5,v,r-1,1)
        end
      end
    end
    stroke(far and "n" or "r",bx+lean*.2,by-height*.2,bx+lean*.85,by-height*.85)
    local tipX,tipY=bx+lean,by-height
    ellipse("k",tipX,tipY,2,2)
    stroke("n",tipX-dir,tipY-1,tipX,tipY-1)
    if not far then
      stroke("c",bx+lean*.7-dir,by-height*.7-1,bx+lean*.7,by-height*.7-1)
    end
  end
  ear(x+(k.front and 4 or 1),y-3,k.farEar or 2,true)
  ear(x-4,y-4,k[5],false)
  grid(x-7,y-6,{
    ".....asaa....",
    "...sscaaaaa..",
    "..saafffscaf.",
    ".aafffaaffffn",
    "safffffnfffaf",
    ".ffnaafnfffafc",
    "naawwwcaffnccrk",
    ".wcwwwwccwwwckk",
    "wwwwwwwcccbkb..",
    ".wccccccttwc...",
    "..cccttttttn...",
    "...tttnnnb....."
  })
  local function pouch(cx,cy)
    grid(cx-4,cy-3,{
      "..sssgg..",
      ".swsgggo.",
      "swgggggoo",
      "sgggggooo",
      "gggggooou",
      ".ogooouu.",
      "..ouuuu.."
    })
  end
  if not k.front then pouch(x-5,y+2) end
  if k.shut then
    grid(x,y-2,{"b....",".kkk.","....k"})
  else
    grid(x,y-3,{".kkk.","kkkkk","kkkdk","kdjjk",".kkk."})
    stroke("w",x+2-dir,y-2,x+2,y-2)
  end
  if k.front then
    -- Both cheeks and eyes appear as the head crosses the planted feet.
    grid(x-8,y-6,{
      ".....asasaa......",
      "...sccaaaaaaf....",
      "..saaffaaaffaf...",
      ".aafaaaafaafaaa..",
      ".afkkkfffffkkkf..",
      "afkwdkkaafkkwdkf.",
      "ffkkdjkccckkdjkff",
      "wwwkkkcrrrckkkwww",
      "wwwwwwwkkkwwwwwcc",
      ".wwwwccckcccwwct.",
      "..ccccbbtbbccct..",
      "....ttttttttt...."
    })
    pouch(x-7,y+3)
    pouch(x+7,y+3)
  end
  c:outline("outline")
end

-- Keys place the head, the tail pad, then the near ear tip's horizontal reach.
-- Hind toes stay on a shelf for two frames at 4 px of host travel per cel.
-- Poses 1 and 5 alternate the leading foot. The ears sweep back in pursuit.
local function scamper(chase)
  local reach=chase and 2 or 0
  local h=chase and 1 or 0
  local run={}
  for i,key in ipairs({
    {8,-12,-18,-13,-6,back=-8,hand=8,hy=-5},
    {8,-11,-19,-11,-5,back=-7,hand=6,hy=-4,tip=-1},
    {9,-13,-19,-10,-7,back=-9,hand=10,hy=-6,tip=-1},
    {9,-14,-18,-12,-8,back=-10,hand=11,hy=-7,tip=1},
    {8,-12,-17,-14,-7,back=-8,hand=9,hy=-5,tip=1},
    {8,-11,-18,-12,-6,back=-7,hand=7,hy=-4},
    {8,-12,-19,-10,-7,back=-9,hand=9,hy=-6,tip=-1},
    {9,-14,-19,-11,-8,back=-10,hand=11,hy=-7}
  }) do
    local stride=(i-1)%4+1
    local lead=({2,-2,-7-reach,-8-reach})[stride]
    local trail=({-8-reach,-7,-3,1})[stride]
    local lift=({-2,-2,-3,-5})[stride]
    local curl=({-4,-5,-5,-3})[stride]
    if i<=4 then
      key.near,key.ny,key.far,key.fy=lead,lift,trail,curl
    else
      key.near,key.ny,key.far,key.fy=trail,curl,lead,lift
    end
    key[1],key[2],key[3]=key[1]+reach,key[2]+h,key[3]-reach
    key[5]=math.max(-9,key[5]-reach)
    key.farEar=key[5]+6-reach
    key.hand=key.hand+reach
    run[i]=key
  end
  return run
end

local rest={7,-13,-17,-11,-6}
local clips={
  {"idle",150,{
    rest,{7,-14,-17,-11,-6,hand=7},
    {7,-14,-17,-12,-5,farEar=3,hand=7},
    {8,-14,-18,-12,-6,farEar=4,hand=8,tip=-1},
    {8,-13,-18,-12,-7,farEar=3,tip=-1},
    {7,-12,-17,-11,-7,shut=true},
    {7,-12,-17,-10,-6,farEar=1},
    {7,-13,-17,-10,-5,tip=-1}
  }},
  {"patrol",100,scamper(false)},
  {"turn",100,{
    rest,{4,-12,-15,-12,-4,hip=-2,near=-4,far=3,hand=6,farEar=5},
    {1,-13,-6,-14,-6,front=true,hip=-2,farEar=6,near=-6,far=1},
    {0,-14,-3,-15,-5,front=true,hip=-2,farEar=5,near=-6,far=1},
    {5,-12,-14,-14,-7,hip=-2,near=-4,far=3,farEar=2,tip=1},rest
  }},
  {"pursuit",50,scamper(true)},
  {"hurt",50,{
    {5,-13,-17,-11,-8,shut=true},
    {3,-16,-17,-10,-9,shut=true,back=-9,hand=8,hy=-8},
    {3,-17,-18,-12,-6,shut=true,back=-9,hand=8,hy=-9,tip=1},
    {5,-14,-18,-14,-4,farEar=4,tip=1},
    {7,-12,-17,-12,-5,farEar=3}
  }},
  {"defeat",100,{
    {4,-16,-17,-11,-8,hand=9,hy=-9},
    {4,-17,-18,-12,-7,back=-9,hand=8,hy=-10},
    {6,-14,-19,-15,-5,hand=10,hy=-7},
    {9,-10,-19,-14,-7,back=-7,near=-6,hand=12,hy=-3},
    {10,-7,-19,-12,-9,farEar=-4,back=-7,near=-7,hand=13,hy=-2},
    {10,-8,-19,-9,-9,farEar=-7,back=-7,near=-7,hand=13,hy=-2,tip=1},
    {10,-7,-19,-7,-10,farEar=-9,back=-7,near=-7,hand=13,hy=-2},
    {10,-7,-19,-6,-10,farEar=-9,back=-7,near=-7,hand=13,hy=-2,tip=1}
  }},
  -- Pad plants on four. Both heels spread on eight (700 ms).
  {"attack",100,{
    rest,
    {6,-14,-18,-9,-7,farEar=1,hand=8,hy=-7},
    {5,-13,-18,-4,-8,farEar=-3,hand=6,hy=-6,brace=true},
    {4,-11,-18,-2,-9,farEar=-6,hand=7,hy=-4,brace=true,back=-7},
    {3,-10,-18,-2,-10,farEar=-8,hand=6,hy=-4,brace=true,back=-7,shut=true},
    {2,-13,-18,-2,-10,farEar=-9,hand=7,hy=-7,brace=true,near=-3,far=4},
    {0,-17,-20,-6,-10,farEar=-9,hand=7,hy=-11,hip=-2,near=2,ny=-4,far=7,fy=-7},
    {-2,-18,-19,-10,-10,farEar=-9,hand=5,hy=-11,hip=-1,near=15,ny=-5,far=13,fy=-13,kick=true,bend=-6},
    {1,-16,-18,-13,-9,farEar=-8,hand=7,hy=-9,hip=-2,near=10,ny=-4,far=10,fy=-11,kick=true,bend=-3},
    {8,-10,-16,-14,-9,farEar=-5,hand=10,hy=-3,back=-7,near=-3,far=6,shut=true},
    {8,-12,-16,-12,-7,farEar=-1,hand=10,hy=-4,tip=1},
    rest
  }}
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      if name=="defeat" then k.shut=true end
      draw(s:cel("Crag Podskip",frame),k,name=="turn" and i>3 and -dir or dir)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
