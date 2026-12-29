-- H3 attachment contract. At local frame 1 the stream is at full reach.
-- Offset the cup, water, spill and splash together in the scene layout.
local pools={}
pools.bend={0,1,1,0,-1,-2,-2,-2,-1,-1,0,0}

function pools.surface(w,h,cx,cy,rx,ry,lip)
  local p={table.unpack((require("palette")))}
  for i,hex in ipairs({"#116ca1","#138ec3","#00b5d5","#20dfeb",
                       "#67f6f2","#a4fcff","#e2ffff","#ffffff"}) do
    p[#p+1]={"pool"..i,hex}
  end
  local s=px.sprite{w=w,h=h,palette=p}
  local offsets=pools.bend
  local drain={0,.18,.52,.86,1,.96,.8,.66,.48,.3,.1,0}
  local function round(x) return math.floor(x+.5) end

  local function draw(f)
    local c=s:cel("Surface",f):clear()
    local phase=(f-1)*math.pi/6
    -- The near edge stays against the leaves as the far edge recedes.
    local a=rx-round(rx*.11*drain[f])
    local b=ry-round(ry*.36*drain[f])
    local y0=cy+offsets[f]+ry-b
    local function span(x1,x2,y,col)
      c:line(cx+x1,y0+y,cx+x2,y0+y,"pool"..col)
    end
    -- Dark reflected canopy behind the sunlit shallows.
    for y=-b,b do
      local bound=round(a*math.sqrt(1-(y/(b+.18))^2))
      local v=y/b
      local base=v<-.55 and 2 or v<-.05 and 3 or v<.55 and 4 or 5
      span(-bound,bound,y,base)
      for i=1,math.floor(bound/5) do
        local t=phase+i*1.6+y*9
        local x=(i*41+y*19)% (2*bound)-bound+round(2*math.cos(t))
        local width=round(4+3*math.sin(t))
        local col=base+((i+y)%3-1)
        if x>=-bound and x<bound then span(x,math.min(bound,x+width),y,col) end
      end
    end
    -- Broken concentric arcs and the bright meniscus along the near lip.
    for x=-a,a do
      local u=x/a
      local edge=round(b*math.sqrt(1-u*u))
      span(x,x,-edge,math.sin(u*14+phase)>.12 and 7 or 5)
      span(x,x,edge,math.cos(u*17-phase)>-.42 and 8 or 6)
      if math.abs(u)<.78 then
        local y=round(b*.57*math.sqrt(1-(u/.78)^2))
        if math.cos(20*u+phase)>.05 then span(x,x,-y,6) end
        if math.sin(17*u-phase)>.42 then span(x,x,y,7) end
      end
    end
    -- Flickering bars break into tiny four-point reflections.
    for i,spark in ipairs({{-.84,0},{-.53,-.3},{-.31,.4},{-.1,0},
                            {.14,-.24},{.35,.3},{.61,-.3},{.75,.16}}) do
      local t=phase+i*2.35
      local x=round(a*spark[1]+1.5*math.sin(t))
      local y=round(b*spark[2])
      local r=round((1+math.cos(t))*a*.039)
      span(x-r,x+r,y,8)
      if math.cos(t)>.71 then
        span(x,x,y-1,8)
        span(x,x,y+1,7)
      end
    end
    if f==12 or f<=3 then
      local tip=lip-cx
      local dy=cy+offsets[f]-y0
      span(tip-11,tip+2,dy,6)
      span(tip-6,tip+3,dy-1,8)
      span(tip-4,tip+1,dy+1,5)
    end
  end
  draw(1)
  require("arcane.motion").loop(s,"Flow",12,200,draw)
  return s
end

function pools.cascade(w,h,lipX,lipY,footX,footY,depth,spread)
  local p={table.unpack((require("palette")))}
  for i,v in ipairs({"#68dcff60","#2f9fd9ca","#2ccde9","#79efff","#c9ffff","#fbffff"}) do
    p[#p+1]={"spill"..i,v}
  end
  local s=px.sprite{w=w,h=h,palette=p}
  local function round(v) return math.floor(v+.5) end
  local tip=pools.bend

  local function pour(c,f)
    local phase=f%12
    local volume=({[0]=.72,.95,1,.8,.55,.3})[phase]
    -- t is flight time. The cross section turns from vertical to horizontal
    -- as the sheet leaves the lip, then fans out into strands.
    local function at(t,u)
      local rise=lipY+tip[f]
      local x=lipX+(footX-lipX)*(1-(1-t)^1.66)
      local y=rise+(footY-rise)*t*t
      local ripple=.46*math.sin(21*t-2*phase+u*3)
      x=x+(u*spread*volume+ripple)*math.min(1,t*3)
      y=y-u*depth*volume*(1-t)^3
      return round(x),round(y)
    end
    local function stroke(u,a,b,k)
      if phase==0 then b=math.min(b,.653+.043*math.sin(6*u)+.029*u) end
      if phase==4 then a=math.max(a,.56+.093*math.sin(7*u)) end
      if a>b then return end
      local x,y=at(a,u)
      for i=1,math.ceil((b-a)*180) do
        local nx,ny=at(math.min(b,a+i/180),u)
        c:line(x,y,nx,ny,"spill"..k)
        x,y=nx,ny
      end
    end
    local function bead(t,u,n)
      local x,y=at(t,u)
      c:line(x,y-n,x,y,"spill4")
      if n>=3 then
        c:fill(x-1,y-1,3,2,"spill3")
        c:px(x,y+1,"spill5")
      end
      c:px(x,y-1,"spill6")
    end
    if phase==5 then
      for _,v in ipairs({{.73,-.84,2},{.81,-.37,4},{.9,.45,2},{.94,-1.6,1},{.98,1.3,4}}) do
        bead(table.unpack(v))
      end
      return
    end
    -- Overlapping ribbons keep their own catches of light along the bend.
    for i=-44,44 do
      local u=i/40
      local k=math.abs(u)>1 and 1 or u<-.7 and 4 or u<-.34 and 2 or u<.12 and 3
              or u<.52 and 4 or u<.87 and 3 or 5
      stroke(u,0,1,k)
    end
    for _,v in ipairs({{-.94,.18,.84,5},{-.65,.01,.58,5},{-.49,.47,1,4},
        {-.16,.12,.68,4},{.15,0,.81,5},{.38,.33,.92,6},{.7,.45,.79,2},
        {.92,0,.65,6},{1.17,.23,.47,5},{-1.25,.43,.61,4}}) do
      stroke(table.unpack(v))
    end
    for i=1,21 do
      local t=(i*.382+phase*.19)%1
      local u=(i*17%23-11)/10
      stroke(u,t,math.min(1,t+.018+.019*(i%4)),i%3==0 and 5 or 6)
    end
    -- The lower ribbons fray into pale threads just above the splash.
    for i=-8,8 do
      local t=.79+.012*((5*i+phase*3)%14)
      stroke(i/8,t,1,i%3==0 and 6 or 5)
      stroke(i/8,t-.04,t-.032,6)
    end
    for i=1,10 do
      local t=(i*.271+phase*.19)%1
      if t>.35 and (phase~=0 or t<.69) and (phase~=4 or t>.43) then
        bead(t,(-1)^i*(1.17+.12*(i%4)),i%3+1)
      end
    end
    if phase==0 then bead(.72,.18,4) end
  end

  for f=1,12 do
    if f>1 then s:dup_frame(1) end
    s:duration(f,200)
    local c=s:cel("Spill",f):clear()
    if f<=5 or f==12 then pour(c,f) end
  end
  return s
end

return pools
