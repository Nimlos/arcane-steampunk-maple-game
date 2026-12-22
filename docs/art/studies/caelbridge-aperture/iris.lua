-- Six overlapping brass leaves inside the passenger koi's gold lens.
-- Transparent 48 x 48 overlay. Centre (24,24) on the hull at (880,176).
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"wine","#50223c"},{"umber","#602e2c"},{"rust","#9e492d"},
  {"copper","#c06b34"},{"bronze","#d39050"},{"apricot","#f3ac66"},
  {"gold","#ffbd45"},{"foil","#ffdc75"},{"spark","#fff4b1"},
  {"lit","#ffffe6"},{"glaze","#ffdc75a0"},{"haze","#ffffe66a"},
}) do palette[#palette+1]=p end
local s=px.sprite{w=48,h=48,frames=60,palette=palette}

-- The rotating collar carries the leading edge of each leaf inwards.
-- At each pixel, the previous leaf's trailing bevel bounds the visible
-- portion of this one. The hexagonal opening still shows the original lamp.
local function shutter(c,amount)
  local u,v={},{}
  for i=0,5 do
    local angle=i*math.pi/3+.53*amount
    u[i],v[i]=math.cos(angle),math.sin(angle)
  end
  local radius=8.5-6.1*amount
  for y=-8,8 do
    for x=-8,8 do
      if x*x+y*y<=72 then
        local previous=x*u[5]+y*v[5]
        for i=0,5 do
          local d=x*u[i]+y*v[i]
          if d>=radius and previous<radius then
            local level=x+y
            local colour=level<-4 and "bronze" or level<4 and "copper" or "rust"
            if d-radius<.9 then
              colour="wine"
            elseif radius-previous<.8 then
              colour="umber"
            elseif radius-previous<1.7 then
              colour=level<0 and "foil" or "gold"
            elseif d-radius<1.8 then
              colour=level<0 and "gold" or "apricot"
            end
            c:px(24+x,24+y,colour)
            break
          end
          previous=d
        end
      end
    end
  end
end

-- A sliver of reflected sky passes over the convex glass as the iris opens.
local function gleam(c,step)
  for y=-7,7 do
    for x=-7,7 do
      if x*x+y*y<=52 then
        local d=x+.45*y+.026*y*y+11-step
        if d>=0 and d<4 then
          local col=d<1 and "glaze" or d<2 and "lit" or "haze"
          c:px(24+x,24+y,col)
        end
      end
    end
  end
end

local function ease(t) return .5-.5*math.cos(math.pi*t) end
for f=0,59 do
  local c=s:cel("aperture",f+1)
  if f>=11 and f<=35 then
    shutter(c,ease(math.min(1,(f-10)/11,(36-f)/12)))
  end
  if f>=32 and f<=54 then gleam(c,f-32) end
  s:duration(f+1,100)
end
s:tag("Aperture",1,60)
return s
