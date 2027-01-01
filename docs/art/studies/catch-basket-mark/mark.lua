-- Seedfall. The brass stays at rest as the drifting seed passes.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"patina","#4e2829"}, {"umber","#864023"}, {"ochre","#bd6728"},
  {"amber","#ea9c39"}, {"honey","#ffcd60"}, {"glint","#fff1ad"},
}) do palette[#palette+1]=colour end
local s=px.sprite{w=105,h=88,palette=palette}
local c=s:layer("seed basket")
local brass={"outline","patina","umber","ochre","amber","honey","glint"}

-- Round wire. Store the nearest point to shade the whole bend as one piece.
local function wire(radius, shade, a,b,d,e)
  local mask={}
  for i=0,180 do
    local t=i/180
    local u=1-t
    local function coord(k)
      return u^3*a[k]+3*u*u*t*b[k]+3*u*t*t*d[k]+t^3*e[k]
    end
    local x,y=coord(1),coord(2)
    for yy=math.ceil(y-radius),math.floor(y+radius) do
      for xx=math.ceil(x-radius),math.floor(x+radius) do
        local dx,dy=xx-x,yy-y
        local dist=math.sqrt(dx*dx+dy*dy)
        local key=yy*105+xx
        if dist<=radius and (not mask[key] or mask[key]>dist) then
          mask[key]=dist
          local light=(-dx*.8-dy)/radius
          local shine=(xx+2*yy)%35
          local value=5.15+3.1*light+shade
          if shine<6 then value=value+1 elseif shine>27 then value=value-.8 end
          if dist>radius-.86 then value=radius<2.5 and 2 or 1 end
          c:px(xx,yy,brass[math.max(1,math.min(7,math.floor(value)))])
        end
      end
    end
  end
end
local function pair(r,shade,a,b,d,e)
  local function flip(p) return {104-p[1],p[2]} end
  wire(r,shade-.45,flip(a),flip(b),flip(d),flip(e))
  wire(r,shade,a,b,d,e)
end

-- Forged bail with reinforced grip and ferrules.
wire(2.5,0,{26,45},{28,-7},{89,-13},{79,45})
wire(3.35,.35,{49,7},{59,2},{70,4},{75,12})
wire(2.3,.55,{47,5},{48,6},{49,9},{50,10})
wire(2.3,0,{77,10},{76,11},{74,12},{72,14})

-- The far rim and the back of the open weave fall into shade.
wire(2.2,-1,{10,44},{29,39},{76,39},{94,44})
pair(1.75,-1.25,{46,41},{37,47},{32,54},{31,72})
pair(1.75,-1.35,{12,46},{25,51},{22,65},{41,79})

-- Swept petal ribs meet under the lip. Keep the centre hollow.
pair(2.6,.15,{9,44},{16,70},{31,81},{52,81})
pair(2.25,.25,{11,44},{34,52},{26,78},{52,81})
pair(2.3,.6,{51,47},{39,53},{35,70},{48,80})
pair(2.4,.5,{10,44},{43,44},{50,61},{52,80})
wire(2.45,.75,{9,44},{33,48},{72,48},{95,44})

-- Riveted hinges, a centre stop and the turned foot.
for _,p in ipairs({{26,45},{79,45},{52,47}}) do
  local x,y=p[1],p[2]
  wire(3.9,0,{x,y-3},{x,y-2},{x-1,y+1},{x-1,y+3})
  c:circle(x,y,2,"patina",true)
  c:circle(x,y,1,"honey",true)
  c:px(x,y-1,"glint")
end
wire(2.8,-.25,{37,85},{45,81},{59,81},{67,85})
wire(2.6,.1,{34,80},{43,82},{61,82},{70,80})
return s
