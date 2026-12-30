-- Fog Duskfan, Surf canopy. Side view. The host flies (68,76) 32 px
-- above ground, lowers on defeat and launches the burr from the tail.
local palette = require("palette")
for _,swatch in ipairs({
  {"night","#1d1430"},{"navy","#392241"},{"denim","#654165"},{"dawn","#b06986"},
  {"wine","#502041"},{"rust","#df5c32"},
  {"apricot","#fd9048"},{"amber","#ffbf47"},{"sun","#ffdf89"},{"pearl","#fff5d5"},
  {"mauve","#bc8892"},{"shell","#ebcaba"},{"white","#ffffff"},
  {"pip","#182676"},{"berry","#2258d8"},{"blue","#42b5ff"},{"frost","#a1eaff"},
  {"abyss","#122140"},{"bay","#183d56"},{"kelp","#14636a"},{"surf","#18a591"},
  {"foam","#63dfb2"},{"spray","#baffd3"},{"coral","#fa6152"},{"peach","#ffb285"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=136,h=104,palette=palette}
local function round(x) return math.floor(x+.5) end
local function mix(a,b,t) return a+(b-a)*t end

-- Shoulder-relative wrist, three free digits and the ankle spur.
local fans={
  up={-14,-41, -41,-47, -47,-30, -42,-12, -30,1},
  sweep={-19,-39, -51,-40, -54,-22, -45,-3, -30,7},
  out={-27,-24, -59,-15, -52,4, -38,15, -24,14},
  press={-31,-9, -54,11, -43,24, -30,27, -20,18},
  down={-23,9, -39,35, -25,40, -14,33, -10,21},
  bend={-15,4, -39,30, -29,32, -19,27, -15,17},
  tuck={-12,-11, -44,14, -35,18, -27,16, -18,11},
  open={-12,-28, -45,-9, -42,5, -33,10, -23,9},
  arc={-24,-38, -57,-34, -56,-12, -47,4, -31,10},
  peak={-19,-43, -49,-46, -54,-25, -47,-5, -30,7},
  spread={-32,-23, -59,-26, -56,-9, -47,3, -33,7},
  brace={-35,-16, -60,-18, -57,-6, -50,3, -32,5},
  flat={-37,-10, -60,-12, -58,-3, -49,5, -34,7},
  bank={-12,-39, -24,-45, -31,-26, -28,-11, -20,1},
  rest={-9,-6, -42,7, -35,10, -25,9, -18,7},
  sail={-21,-34, -56,-28, -55,-8, -45,7, -27,11},
}
local function draw(c,face,k)
  local phase=k[3] or 0
  local x0,y0=68+(k.x or 0),55+k[2]
  local function at(x,y) return {round(x0+x),round(y0+y)} end
  local function points(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]=at(a[i],a[i+1]) end
    return b
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,y,w,h)
    local pt=at(x,y)
    c:ellipse(pt[1],pt[2],w,h,col,true)
  end

  -- Bramble Flick. Bend from the hip first. The grip at the tip
  -- unwinds last, handing the stone to the host on pose eight.
  local function tail()
    local curve={{-10,1},{-19,4},{-26,11},{-33,16},{-45,17},{-54,20},
      {-57,26},{-54,31},{-47,32},{-43,27},{-46,23},{-50,25}}
    if k.swing then
      curve={{-10,1}}
      for i=1,#k.swing,2 do curve[#curve+1]={k.swing[i],k.swing[i+1]} end
    end
    local samples={}
    for i=1,#curve-1 do
      for j=0,12 do
        local t=j/12
        local u=(i-1+t)/(#curve-1)
        local a,b=curve[i],curve[i+1]
        local x=mix(a[1],b[1],t)*(k.bank or 1)
        local y=mix(a[2],b[2],t)*(k.flat or 1)
        if not k.swing then
          y=y+u*(3*math.sin(4*u-phase)+(k.tail or 0))*(k.flat or 1)
        end
        local r=round(4-2.6*u+2.6*math.exp(-((u-.39)^2)/.012))
        samples[#samples+1]={x,y,r,u}
      end
    end
    for layer=1,3 do
      for _,pt in ipairs(samples) do
        local x,y,r,u=table.unpack(pt)
        if layer==1 then e("night",x,y,r,r)
        elseif layer==2 then e(u>.68 and "amber" or "denim",x,y-1,r-1,r-1)
        elseif u<.56 then e("dawn",x-1,y-r+1,1,1)
        elseif u>.72 then e("sun",x,y-r+1,1,1) end
      end
    end
    if k.burr then
      local x,y=table.unpack(k.burr)
      for j=0,6 do
        local a=j*2*math.pi/7 + phase*.25
        local dx,dy=math.cos(a),math.sin(a)
        p("wine",x+5*dx-2*dy,y+5*dy+2*dx,x+8*dx,y+8*dy,x+5*dx+2*dy,y+5*dy-2*dx)
        l("apricot",x+5*dx,y+5*dy,x+7*dx,y+7*dy)
      end
      e("abyss",x,y,6,6)
      e("pip",x,y,5,5)
      e("berry",x-1,y-1,4,4)
      e("blue",x-2,y-2,3,2)
      e("white",x-3,y-3,1,1)
      l("frost",x,y-4,x+2,y-3)
      l("blue",x+4,y,x+3,y+2)
      l("berry",x-1,y+4,x+1,y+4)
    end
  end
  local function wing(far)
    local a=fans[far and k.far or k[1]]
    local ink,shade,base,lit,rim,band="abyss","bay","kelp","surf","foam","pearl"
    if far then ink,shade,base,lit,rim,band="night","abyss","bay","kelp","surf","shell" end
    local function joint(i)
      local x,y=a[i],a[i+1]
      if far and k.fold then return x*.86+9,y-7 end
      if far then return -x*.94+5,y*.95-3 end
      return x-4,y
    end
    local wx,wy=joint(1)
    local ox=far and 6 or -3
    local function spoke(col,x,y,u,v,r)
      local n=math.max(1,math.sqrt((x-u)^2+(y-v)^2))
      local dx,dy=(v-y)*r/n,(x-u)*r/n
      p(col,x-dx,y-dy,x+dx,y+dy,u+dx*.38,v+dy*.38,u-dx*.38,v-dy*.38)
    end
    local hx,hy=far and -8 or -13,3
    p(ink,ox,2,wx,wy,hx,hy)
    for i=3,9,2 do
      local x,y=joint(i)
      local u,v=hx,hy
      if i<9 then u,v=joint(i+2) end
      local function panel(col,outer,inner,lo,hi)
        local function pt(t,r)
          local q=r*(1-.18*math.sin(math.pi*t))
          return at(mix(wx,mix(x,u,t),q),mix(wy,mix(y,v,t),q))
        end
        local pts={}
        for j=0,6 do pts[#pts+1]=pt(mix(lo,hi,j/6),outer) end
        for j=6,0,-1 do pts[#pts+1]=pt(mix(lo,hi,j/6),inner) end
        c:poly(pts,col)
      end
      panel(ink,1,0,0,1)
      panel(shade,.91,.08,.04,.96)
      panel(base,.78,.13,.06,.82)
      panel(lit,.65,.25,.1,.57)
      panel(rim,.52,.33,.15,.28)
      -- Twin rows of pale spots flex with each membrane.
      local function spot(t,q,r)
        local x1,y1=mix(wx,mix(x,u,t),q),mix(wy,mix(y,v,t),q)
        local size=math.min(r,round(math.sqrt((x-u)^2+(y-v)^2)*.16))
        if size>0 then
          e(ink,x1,y1,size+1,size+1)
          e(band,x1,y1,size,size)
          if size>1 then e("amber",x1,y1,1,1) end
        end
      end
      spot(.35,.6,3)
      spot(.71,.7,1)
      spoke(ink,wx,wy,x,y,1.8)
      spoke(rim,wx-1,wy,x,y,0.65)
    end
    local x,y=joint(3)
    spoke("navy",wx,wy,x,y,3)
    l("dawn",x,y,wx,wy-2)
    l("sun",wx,wy-2,mix(wx,x,.4),mix(wy,y,.4)-1)
    local ex,ey=mix(ox,wx,.64)+(far and -5 or 5),wy*.48
    spoke("night",ox,0,ex,ey,5)
    spoke("night",ex,ey,wx,wy,4)
    spoke("denim",ox,-2,ex,ey-2,3)
    l("dawn",ox,-5,ex,ey-3,wx,wy-2)
    e("night",wx,wy,4,3)
    e("denim",wx-1,wy-1,3,2)
    l("amber",wx-2,wy-2,wx,wy-4,wx+3,wy-5,wx+2,wy-3)
    l("pearl",wx-2,wy-2,wx,wy-4)
  end
  tail()
  wing(true)
  local function foot(far)
    local r=k.reach or 0
    local x=(far and 9 or -6)+r*(far and 1.18 or 1)
    local y=(far and 13 or 16)+r*.26-(k.tuck or 0)
    local h=far and 5 or -10
    p("night",h-5,1,h-6,8,x-3,y,x+4,y,h+5,3)
    p(far and "navy" or "denim",h-4,3,h-4,9,x-2,y-2,x+2,y-2,h+4,3)
    e("night",x,y,5,3)
    for i=-1,1 do
      local a=x+3*i
      l(far and "mauve" or "shell",a,y,a+1,y+1,a+1,y+3,a,y+4)
    end
  end
  foot(true)
  e("night",-1,0,21,12)
  e("navy",-2,-3,19,10)
  p("denim",-21,-3,-12,-12,5,-12,7,-4,-12,0,-9,-3)
  foot(false)
  wing(false)
  -- A pale bib and a deep indigo mane swept back by the wind.
  p("night",6,-15,-5,-16,-2,-12,-11,-10,-6,-6,-12,-1,-5,1,-10,5,-4,5,
    -8,12,-2,10,-3,15,5,12,8,16,19,9,23,1,17,-12)
  p("denim",4,-11,-7,-9,-2,-6,-8,-2,-1,-3,-4,3,8,-2)
  p("mauve",6,-6,-2,1,2,1,-3,7,4,5,1,11,7,9,7,14,16,9,22,0)
  p("shell",7,-6,0,0,4,0,0,5,7,2,4,9,12,6,9,11,18,6,20,-2)
  p("pearl",9,-6,3,-1,7,-1,4,4,10,1,8,6,16,1)
  x0,y0=x0+(k.head or 15),y0+(k.pitch or -6)
  local function ear(far)
    local earX=far and 8 or -5
    local function shell(col,...)
      local t={...}
      for i=1,#t,2 do
        local x,y=t[i],t[i+1]
        t[i]=earX+x*(far and -.73 or 1)+y*(k.tilt or 0)
        t[i+1]=y*(far and .89 or 1)
      end
      p(col,table.unpack(t))
    end
    shell("night",0,1,-12,-3,-19,-10,-22,-20,-21,-28,-18,-30,-11,-29,-3,-24,2,-15,4,-5)
    shell("coral",-2,-2,-12,-6,-18,-13,-20,-21,-19,-28,-13,-28,-5,-23,0,-16,2,-7)
    shell("peach",-19,-19,-19,-27,-14,-27,-7,-22,-12,-23,-16,-17,-15,-12)
    shell("mauve",-10,-6,-16,-14,-16,-21,-14,-24,-8,-22,-3,-14,-2,-6)
    shell("wine",-11,-7,-14,-14,-13,-20,-10,-21,-6,-17,-4,-9)
    shell("apricot",-10,-6,-14,-10,-16,-15,-11,-12,-12,-17,-8,-14,-6,-8)
    shell("pearl",-20,-21,-19,-27,-15,-28,-12,-26,-17,-25)
  end
  ear(true)
  e("night",1,0,14,12)
  ear(false)
  p("navy",-16,-9,-9,-7,-11,-12,-4,-9,1,-15,1,-12,7,-13,13,-8,15,1,11,7,-7,8,-15,6,-11,2,-17,0,-12,-2)
  p("denim",-12,-7,-5,-6,-7,-10,0,-8,1,-12,3,-10,7,-12,12,-8,13,-4,2,-6,-7,1,-5,-3)
  p("dawn",-7,-6,-1,-7,3,-10,8,-10,10,-8,4,-8,1,-6,-4,-4)
  p("night",-10,0,3,-5,12,-1,13,6,1,8,-5,5)
  p("shell",-10,1,-5,2,-7,4,1,4,9,1,18,2,17,7,11,10,2,9,-3,6,-9,6,-5,4)
  p("pearl",0,5,12,1,17,3,15,6,10,7,4,6)
  e("outline",17,2,3,2)
  l("rust",15,2,17,3,18,2)
  l("dawn",16,1,18,1)
  if k.jaw then
    p("shell",6,6,10,12,16,11,17,5)
    p("wine",5,5,10,11,15,10,17,5,11,6)
    l("rust",11,10,13,9,15,9)
    l("white",15,6,15,7)
  else l("night",6,6,10,7,15,6,17,4) end
  p("white",11,7,13,7,12,10)
  if k.shut then l("mauve",0,0,5,2,9,0)
  else
    e("apricot",5,0,4,4)
    e("amber",5,0,4,3)
    e("outline",6,-1,2,3)
    e("white",4,-1,1,1)
    l("apricot",8,1,8,2)
    l("sun",4,3,7,3)
  end
  l("foam",-11,-6,-8,-5,-5,-5)
  l("spray",-7,-3,-5,-3)
  l("night",-1,-5,4,-4,10,-1)
  l("sun",-2,-7,4,-6,9,-3)
  c:outline("outline")
  -- Reflect the finished drawing to keep all contour steps identical.
  if face<0 then
    local row={}
    for y=0,103 do
      for x=0,135 do row[x]=c:get(x,y) end
      for x=0,135 do c:px(x,y,row[135-x]) end
    end
  end
end
-- Each pose sets the near membrane, shoulder heave and trailing tail phase.
-- The far wing lags during the bank and folds behind the leading shoulder.
local clips={
  {"idle",150,{
    {"sail",0,0},{"arc",1,.8,tilt=.03},{"peak",2,1.6,pitch=-5,tilt=.08},
    {"arc",1,2.4,pitch=-5,tilt=.05},{"sail",-1,3.2},{"out",-2,4,shut=true},
    {"press",-3,4.8,pitch=-7,tilt=-.08},{"out",-2,5.6,pitch=-7},
  }},
  {"patrol",100,{
    {"up",2,0,tilt=.18},{"sweep",2,.8,tilt=.15},{"out",0,1.6},
    {"press",-2,2.4},{"down",-4,3.2,pitch=-7},{"bend",-3,4,pitch=-7},
    {"tuck",-1,4.8,tilt=.12},{"open",1,5.6,tilt=.2},
  }},
  {"turn",100,{
    {"sail",0,0},{"sweep",1,1,far="press",head=11,bank=.76,tilt=.15},
    {"bank",2,2,far="out",head=5,bank=.42,pitch=-4,shut=true},
    {"out",2,3,far="bank",head=5,bank=.42,pitch=-4,shut=true},
    {"press",0,4,far="sweep",head=11,bank=.76},{"sail",-1,5},
  }},
  {"pursuit",50,{
    {"sweep",1,0},{"sail",1,.8},{"out",0,1.6},{"press",-1,2.4},
    {"down",-2,3.2},{"tuck",-2,4},{"open",-1,4.8},{"up",0,5.6},
  }},
  {"hurt",50,{
    {"press",0,0,x=-3,head=11,shut=true},{"open",-2,1,x=-6,tilt=.36,head=10,shut=true,jaw=true},
    {"up",-3,2,x=-5,head=12,shut=true,tail=-8},{"sweep",-2,3,tail=-5},{"sail",0,4},
  }},
  {"defeat",100,{
    {"open",-2,1,head=11,jaw=true},{"up",-3,2,head=12,tilt=.22},
    {"up",-1,3,pitch=-1,tail=-7},{"sweep",0,4,pitch=2,tail=-13},
    {"open",1,5,pitch=4,tail=-18},{"rest",3,6,pitch=3,tilt=.75,tuck=6,flat=.27,fold=true},
    {"rest",3,6,pitch=4,tilt=.55,tuck=5,flat=.31,fold=true},
    {"rest",2,6,pitch=5,tilt=.72,tuck=6,flat=.31,fold=true},
  }},
  -- Air brake, coil, snap and recoil. At 700 ms the host places the
  -- flying burr 44 px forward and 7 px above the lifted anchor.
  {"attack",100,{
    {"sail",0,0,burr={-50,26}},
    {"arc",1,1,head=13,burr={-49,27},swing={
      -19,5,-29,13,-41,16,-53,18,-57,24,-56,31,-50,35,-43,32,-42,25,-46,20}},
    {"spread",2,2,head=12,tilt=-.1,burr={-47,24},swing={
      -20,6,-29,15,-42,17,-52,17,-56,23,-54,29,-48,32,-41,29,-39,23,-43,18}},
    {"brace",2,3,head=11,tilt=-.15,burr={-49,21},swing={
      -18,7,-24,18,-35,26,-47,30,-54,28,-58,22,-55,16,-49,13,-43,16,-41,22}},
    {"flat",1,4,head=11,tilt=-.16,jaw=true,burr={-50,19},swing={
      -15,8,-20,19,-31,26,-45,28,-54,26,-58,20,-55,13,-49,11,-43,15,-42,21}},
    {"flat",0,5,head=14,jaw=true,tuck=4,burr={-27,34},swing={
      -15,8,-14,18,-17,28,-21,38,-27,42,-34,39,-35,32,-31,27,-25,26,-20,30}},
    {"brace",-1,6,head=18,tilt=.24,tuck=7,burr={12,33},swing={
      -15,10,-16,18,-12,26,-3,34,8,40,15,40,20,35,19,29,14,25,9,26}},
    {"spread",-2,7,head=19,tilt=.5,pitch=-4,tuck=6,jaw=true,swing={
      -13,9,-11,16,-6,21,2,24,10,25,18,24,25,22,32,19,37,17,40,15}},
    {"sweep",-3,8,head=16,tilt=.4,tuck=5,swing={
      -15,8,-13,15,-8,21,2,24,15,23,26,19,33,12,38,5,40,-2,39,-6}},
    {"up",-1,9,head=12,tilt=.23,tuck=3,swing={
      -16,10,-14,17,-8,24,2,30,13,31,21,29,27,24,28,19,26,15,22,14}},
    {"peak",1,10,head=13,swing={
      -19,8,-25,16,-27,24,-25,31,-17,36,-9,37,-3,34,-1,29,-4,25,-8,25}},
    {"arc",1,11,head=14,swing={
      -19,7,-29,15,-39,20,-46,26,-47,33,-42,38,-35,38,-30,34,-31,29,-36,27}},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      if name=="defeat" then k.shut=true end
      if name=="pursuit" then k.head,k.pitch,k.tilt,k.tail=18,-2,.42,-14 end
      frame=frame+1
      draw(s:cel("fog-duskfan",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
