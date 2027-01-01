-- Old Fern Bench, 530 × 239. Three ages of fern over cool columnar basalt.
local palette={table.unpack((require("palette")))}
local function ramp(id,values)
  local colors={}
  for i,v in ipairs(values) do
    colors[i]=id..i
    palette[#palette+1]={colors[i],"#"..v}
  end
  return function(i) return colors[math.max(1,math.min(#colors,math.floor(i+.5)))] end
end
local frond=ramp("leaf",{"283731","37492c","50622c","728330","95a537","bacc3d","e1e94b","fff076","fff8bf"})
local root=ramp("root",{"41373b","86654a","bd9771","e9ca9e","fff0cc","fffdf2"})
local basalt=ramp("stone",{"222836","303747","3b4454","4d5766","636c76","838781","b0a988"})
local s=px.sprite{w=530,h=239,palette=palette}
local c=s:layer("old fern")
local sin,cos,pi=math.sin,math.cos,math.pi
local function r(v) return math.floor(v+.5) end
local function line(x,y,u,v,col) c:line(r(x),r(y),r(u),r(v),col) end
local function poly(points,col)
  for _,p in ipairs(points) do p[1],p[2]=r(p[1]),r(p[2]) end
  c:poly(points,col)
end

-- A cut face breaks at a different height on each column.
local function column(x,y,w,i)
  local u=x+w
  local h=y+11+i*23%37
  local p=x+r(w*.64)
  local a=i*13%5
  poly({{x,238},{x,y+5},{x+5,y},{u-4,y+a},{u,y+6},{u,238}},basalt(1))
  poly({{x+1,238},{x+1,y+5},{x+5,y+1},{p,y+2},{p-2,h},{x+4,h+8},{p,h+2},{p-3,238}},basalt(3+i%2))
  poly({{p,y+3},{u-1,y+7},{u-3,238},{p-3,238},{p,h+2},{u-2,h-7},{p-2,h}},basalt(2))
  poly({{x+1,y+6},{x+6,y+1},{p,y+2},{x+5,y+6},{x+2,h+3}},basalt(5+i%2))
  poly({{x+2,h+11},{x+7,h+7},{x+4,h+31},{x+2,h+33}},basalt(5))
  for j=1,7 do
    local xx=x+2+(j*11+i)% (w-6)
    local yy=math.min(237,y+5+(j*17+i*3)%79)
    line(xx,yy,xx+2,yy-2,basalt(2+j%3))
  end
  for k=0,w-2 do
    local b=y+r(1.7*sin(x+k*.32)+1.2*sin(k*.76))
    local tail=r(4+3*sin(k*.5+i)+1.5*cos(k*2))
    line(x+k,b,x+k,b+tail,frond(3+sin(k*1.6)))
    line(x+k,b-1,x+k,b+1,frond(5.5+sin(k*.7)))
    if k%7<4 then line(x+k,b-1,x+k,b-1,frond(7)) end
  end
end
local x=34
for i,y in ipairs({227,223,204,202,192,185,184,182,162,154,151,145,128,122,125,115,111,115,123,128,152,174,197,216}) do
  local w=18+(i*7)%8
  column(x,y,w,i)
  x=x+w-1
end

-- Wormlike surface roots split repeatedly along the direction of fall.
local function tendril(x,y,u,v,w,bend,n)
  local steps=r(math.max(math.abs(u-x),math.abs(v-y))*3+90)
  local function at(t)
    return x+(u-x)*t+bend*(sin(pi*t)+.21*sin(4*pi*t)),y+(v-y)*t+3*sin(4*pi*t+sin(t*3))
  end
  if n>0 then
    for i=1,4 do
      local a,b=at(.20*i)
      tendril(a,b,a+(u-x)*.16+(-1)^i*(9+6*n),b+(v-y)*.3+11,w*.34,-bend*.47,n-1)
    end
  end
  for pass=1,4 do
    for i=0,steps do
      local a,b=at(i/steps)
      local d=w*(1-i/steps)^.85
      if d<.78 then
        if pass==3 then c:px(r(a),r(b),root(3.6+sin(a*.12)*.4)) end
      elseif pass==1 then c:circle(r(a),r(b+1),r(d),root(1),true)
      elseif pass==2 then c:circle(r(a),r(b),r(d),root(3),true)
      elseif pass==3 then c:circle(r(a-d*.28),r(b-d*.28),r(.63*d),root(5),true)
      elseif d>.65 then c:circle(r(a-d*.46),r(b-d*.46),r(.25*d),root(6),true) end
    end
  end
end
tendril(368,119,150,239,4,22,2)
tendril(398,131,498,240,6,-14,2)
tendril(405,127,374,242,5,12,2)
tendril(405,117,269,242,9,24,2)

-- A frond bends along its midrib. Smaller paired leaflets turn towards its tip.
local function blade(x,y,angle,len,wide,bow,light)
  local dx,dy=cos(angle),sin(angle)
  local function point(t,k)
    local d=bow*t*t+k
    return {x+t*len*dx-d*dy,y+t*len*dy+d*dx}
  end
  local count=math.max(4,r(len/7))
  for j=0,count-1 do
    local t=j/count
    local u=t+.91/count
    local b=wide*(.09+.91*sin(pi*(.13+.87*t))^.76)
    if j==count-1 then b=b*.61 end
    for _,side in ipairs({-1,1}) do
      local k=b*side
      local l=light+.9*t-side*dx-.5*sin(j*1.8)
      poly({point(t,0),point(t+.03,k*.68),point(u+.014,k),point(u+.044,k*.95),point(u,k*.29),point(u,0)},frond(l-2))
      poly({point(t+.02,0),point(t+.055,k*.58),point(u+.018,k*.83),point(u,k*.2),point(u,0)},frond(l))
    end
  end
  for j=0,count-1 do
    local a,b=point(j/count,0),point((j+1)/count,0)
    line(a[1],a[2],b[1],b[2],frond(light+1.4))
  end
end

local function fern(x,y,scale,shade)
  -- Cubic segments from the root crown through the last turn.
  local paths={
    {0,0,20,-72,-40,-117,-101,-113,7,3.8},
    {-101,-113,-169,-110,-191,-49,-143,-30,4,3},
    {-143,-30,-90,-10,-80,-72,-117,-68,3,2},
    {-117,-68,-144,-65,-134,-39,-119,-45,2,2},
    {-119,-45,-106,-51,-120,-61,-124,-54,2,1.6}
  }
  local function point(p,t)
    local a=1-t
    local function pos(i)
      return scale*(a^3*p[i]+3*a*a*t*p[i+2]+3*a*t*t*p[i+4]+t^3*p[i+6])
    end
    return x+pos(1),y+pos(2),scale*(p[9]*a+p[10]*t)
  end
  for j,p in ipairs(paths) do
    local count=({10,13,12,8,4})[j]
    for i=0,count-1 do
      local t=i/count
      local a,b=point(p,t)
      local u,v=point(p,t+.01)
      local angle=math.atan(v-b,u-a)
      local light=shade+math.min(2,(x-a)/80)
      for _,side in ipairs({1,-1}) do
        local len=({79-49*t,29-21*t,10-4*t,6-2*t,2})[j]*scale
        if side==1 then len=math.min(len,15+(b-22)*.73) end
        len=len*(1+.12*sin(i*3.4+side))
        local direction=angle+side*(.98+.085*sin(i*1.7))
        if j==1 and side==1 and i<4 then direction=direction+.31 end
        if len>3 then
          blade(a,b,direction,len,math.min(10*scale,len*.31),side*len*.39,light+.5*side+.8*sin(i*2.7))
        end
      end
    end
  end
  for pass=1,5 do
    for j,p in ipairs(paths) do
      local steps=({330,300,190,110,50})[j]
      for i=0,steps do
        local a,b,d=point(p,i/steps)
        local k=({0,.03,.18,.42,.55})[pass]*d
        local radius=({1.1,.85,.58,.3,.11})[pass]*d
        local tone=({1,2.3,4,5.6,7.3})[pass]+shade-4+.45*sin(a*.11)
        if pass==1 and radius<.5 then c:px(r(a),r(b),frond(3))
        elseif pass==4 and radius<.5 then c:px(r(a-k),r(b-k),frond(tone))
        else c:circle(r(a-k),r(b-k),r(radius),frond(tone),true) end
      end
    end
  end
end
fern(102,207,.31,4.2)
fern(198,180,.53,4.1)
fern(403,146,1,4.35)
for i,p in ipairs({{34,238},{100,220},{155,237},{213,186},{252,238},{333,218},{455,237},{494,234}}) do
  for j=0,4 do
    blade(p[1],p[2],-2.85+j*.62,14+(i*7+j*11)%16,4,(j-2)*3,3.8+j*.21)
  end
end
return s
