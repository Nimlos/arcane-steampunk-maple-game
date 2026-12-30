-- Snow Duskfan, glacier lips. Side view. The host flies (68,76) 32 px
-- above ground, moves through the dive and lowers the defeated animal.
local palette = require("palette")
for _,swatch in ipairs({
  {"night","#171734"},{"navy","#252650"},{"denim","#384179"},{"dawn","#656eac"},
  {"wine","#502041"},{"rust","#df5c32"},
  {"apricot","#fd9048"},{"amber","#ffbf47"},{"sun","#ffdf89"},{"pearl","#fff5d5"},
  {"mauve","#bc8892"},{"shell","#ebcaba"},{"white","#ffffff"},
  {"drift","#f5fcff"},{"mist","#c7ebf7"},{"floe","#8fcde9"},{"lake","#5e93c9"},
  {"deep","#335d96"},{"glow","#ffb371"},{"seal","#426396"},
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
  cradle={-18,-3, -13,33, -24,27, -28,13, -25,5},
  overlap={-19,-7, 16,24, 2,26, -15,23, -22,10},
  wrap={-18,-10, 31,7, 22,18, 5,23, -14,20},
  close={-15,-10, 32,7, 21,17, 3,21, -12,17},
  release={-14,-13, 17,17, 3,20, -14,17, -23,8},
  rake={-14,-21, -54,-28, -45,-13, -35,-6, -23,0},
  dart={-11,-12, -53,-21, -40,-9, -31,-5, -22,0},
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

  -- A muscular tail with a hooked brush. The wave travels out from the hip.
  local function tail()
    local curve={{-10,1},{-19,4},{-25,12},{-32,18},{-43,21},{-52,19},
      {-57,14},{-56,9},{-52,6},{-47,7},{-46,11},{-49,13}}
    -- The tip streams uphill when the body drops.
    if k.straight then
      for i,pt in ipairs(curve) do
        local u=(i-1)/(#curve-1)
        pt[1]=mix(pt[1],-10-52*u,k.straight)
        pt[2]=mix(pt[2],1+5*math.sin(4.5*u),k.straight)
      end
    end
    for layer,col in ipairs({"night","lake","drift"}) do
      for i=1,#curve-1 do
        for j=0,10 do
          local t=j/10
          local u=(i-1+t)/(#curve-1)
          local a,b=curve[i],curve[i+1]
          local x=mix(a[1],b[1],t)*(k.bank or 1)
          local y=mix(a[2],b[2],t)*(k.flat or 1)+u*(3*math.sin(4*u-phase)+(k.tail or 0))
          local r=round(4-3*u+2.6*math.exp(-((u-.39)^2)/.012))
          if layer==1 then e(col,x,y,r,r)
          elseif layer==2 then e(u>.64 and "navy" or col,x-1,y-1,r-1,r-1)
          elseif u<.53 then e(col,x-1,y-r+1,1,1) end
        end
      end
    end
  end
  local function wing(far)
    local a=fans[far and k.far or k[1]]
    local ink,shade,base,lit,rim,band="deep","lake","mist","drift","white","floe"
    if far then ink,shade,base,lit,rim,band="navy","deep","lake","floe","mist","drift" end
    if k.wrap and not far then
      ink,shade,base,lit,rim,band="lake","mist","drift","white","pearl","floe"
    end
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
    if k.wrap and not far then hx=-19 end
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
      panel(band,.83,.73,.11,.84)
      panel("pearl",.66,.61,.23,.49)
      if i<9 then
        panel(ink,.89,.82,.16,.28)
        panel(ink,.90,.85,.39,.45)
        panel("drift",.78,.74,.56,.67)
      end
      spoke(ink,wx,wy,x,y,1.8)
      spoke(rim,wx-1,wy,x,y,0.65)
    end
    local x,y=joint(3)
    spoke(k.wrap and "lake" or "navy",wx,wy,x,y,3)
    l("dawn",x,y,wx,wy-2)
    l("sun",wx,wy-2,mix(wx,x,.4),mix(wy,y,.4)-1)
    local ex,ey=mix(ox,wx,.64)+(far and -5 or 5),wy*.48
    spoke("night",ox,0,ex,ey,5)
    spoke("night",ex,ey,wx,wy,4)
    spoke("floe",ox,-2,ex,ey-2,3)
    l("drift",ox,-5,ex,ey-3,wx,wy-2)
    e("night",wx,wy,4,3)
    e("mist",wx-1,wy-1,3,2)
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
  if not k.wrap then wing(false) end
  -- Winter ruff. Dark flecks stay fixed to the tufts through the bank.
  p("night",6,-15,-5,-16,-2,-12,-11,-10,-6,-6,-12,-1,-5,1,-10,5,-4,5,
    -8,12,-2,10,-3,15,5,12,8,16,19,9,23,1,17,-12)
  p("lake",4,-11,-7,-9,-2,-6,-8,-2,-1,-3,-4,3,8,-2)
  p("floe",6,-6,-2,1,2,1,-3,7,4,5,1,11,7,9,7,14,16,9,22,0)
  p("mist",7,-6,0,0,4,0,0,5,7,2,4,9,12,6,9,11,18,6,20,-2)
  p("drift",9,-6,3,-1,7,-1,4,4,10,1,8,6,16,1)
  p("mist",-4,-4,-15,2,-10,2,-17,8,-11,7,-14,12,-5,9,0,12,4,4)
  p("drift",-2,-3,-12,1,-7,1,-14,6,-6,5,-10,9,-3,7,0,10,6,0)
  l("seal",-6,3,-4,2)
  l("lake",-1,6,0,5)
  l("seal",5,8,6,7)
  e("seal",3,4,1,1)
  if k.wrap then wing(false) end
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
    shell("mist",-2,-2,-12,-6,-18,-13,-20,-21,-19,-28,-13,-28,-5,-23,0,-16,2,-7)
    shell("pearl",-19,-19,-19,-27,-14,-27,-7,-22,-12,-23,-16,-17,-15,-12)
    shell("rust",-10,-6,-16,-14,-16,-21,-14,-24,-8,-22,-3,-14,-2,-6)
    shell("wine",-11,-7,-14,-14,-13,-20,-10,-21,-6,-17,-4,-9)
    shell("apricot",-10,-6,-14,-10,-16,-15,-11,-12,-12,-17,-8,-14,-6,-8)
    -- Soft copper hairs stream past the white outer ear.
    shell("rust",-10,-21,-17,-29,-26,-32,-21,-28,-30,-28,-23,-24,-27,-22,-20,-22,-17,-17)
    shell("glow",-11,-22,-18,-29,-24,-31,-19,-27,-28,-27,-20,-24,-24,-23,-17,-21,-15,-17)
    shell("sun",-14,-23,-21,-26,-18,-26,-21,-29,-16,-26)
    shell("pearl",-20,-21,-19,-27,-15,-28,-12,-26,-17,-25)
  end
  ear(true)
  e("night",1,0,14,12)
  ear(false)
  p("lake",-16,-9,-9,-7,-11,-12,-4,-9,1,-15,1,-12,7,-13,13,-8,15,1,11,7,-7,8,-15,6,-11,2,-17,0,-12,-2)
  p("mist",-12,-7,-5,-6,-7,-10,0,-8,1,-12,3,-10,7,-12,12,-8,13,-4,2,-6,-7,1,-5,-3)
  p("drift",-7,-6,-1,-7,3,-10,8,-10,10,-8,4,-8,1,-6,-4,-4)
  l("deep",-9,-4,-7,-5)
  e("seal",-5,-7,1,1)
  l("deep",1,-9,2,-9)
  p("night",-10,0,3,-5,12,-1,13,6,1,8,-5,5)
  p("mist",-10,1,-5,2,-7,4,1,4,9,1,18,2,17,7,11,10,2,9,-3,6,-9,6,-5,4)
  p("drift",0,5,12,1,17,3,15,6,10,7,4,6)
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
    {"open",1,5,pitch=4,tail=-18},{"rest",3,6,pitch=3,tilt=.75,tuck=6,flat=.38,fold=true},
    {"rest",3,6,pitch=4,tilt=.55,tuck=5,flat=.47,fold=true},
    {"rest",2,6,pitch=5,tilt=.72,tuck=6,flat=.45,fold=true},
  }},
  -- White Fold. The wing tips cross under the muzzle as the tail uncurls.
  -- Release the leading wing, then both paws reach at 700 ms.
  {"attack",100,{
    {"sail",0,0},{"press",1,1,head=13,straight=.18},
    {"cradle",2,2,far="bend",pitch=-6,tilt=-.1,straight=.45,tuck=3,wrap=true},
    {"overlap",2,3,far="cradle",pitch=-7,head=13,straight=.72,tail=-4,tuck=5,wrap=true},
    {"wrap",1,4,far="overlap",pitch=-7,head=13,straight=1,tail=-8,tuck=6,wrap=true},
    {"close",0,5,far="overlap",pitch=-5,head=15,tilt=.2,straight=1,tail=-13,tuck=6,wrap=true},
    {"release",0,6,far="tuck",pitch=1,head=18,tilt=.52,reach=14,straight=1,tail=-24,wrap=true,fold=true},
    {"dart",1,7,pitch=6,head=19,tilt=.8,reach=26,straight=.92,tail=-32,fold=true,jaw=true},
    {"rake",2,8,pitch=4,head=18,tilt=.64,reach=23,straight=.78,tail=-29,fold=true,jaw=true},
    {"open",3,9,pitch=1,tilt=.4,reach=12,straight=.6,tail=-20},
    {"up",2,10,pitch=-4,tilt=.24,reach=3,straight=.35,tail=-10},{"sweep",1,11,tail=-5},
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
      draw(s:cel("snow-duskfan",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
