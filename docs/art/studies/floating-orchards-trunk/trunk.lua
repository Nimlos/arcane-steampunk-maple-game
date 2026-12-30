-- Floating orchards. Side view of a 384 x 152 fruit tree in copper and plum.
-- Use screen coordinates throughout so the three hanging joints stay visible.
local sprite = px.sprite{w=384, h=152, palette=require("palette")}
local bark = sprite:layer("trunk")
local floor, ceil, sin, sqrt = math.floor, math.ceil, math.sin, math.sqrt
local scale = {"outline","pants_d","coat_d","hair","leather","leather_l","brass","brass_l"}

-- Sweep a tapered brush along the spine of each limb. Measure grain along
-- the curve, so that the ridges turn with the wood around each bend.
local function limb(exposure, points)
  local field, length = {}, 0
  for i=1,#points-1 do
    local a,b=points[math.max(1,i-1)], points[i]
    local c,d=points[i+1], points[math.min(#points,i+2)]
    local function curve(j,t)
      local u,v,w,z = a[j],b[j],c[j],d[j]
      return v+.5*t*(w-u+t*(2*u-5*v+4*w-z+t*(3*v-3*w+z-u)))
    end
    local count=ceil(2*sqrt((c[1]-b[1])^2+(c[2]-b[2])^2))
    for k=0,count do
      local t=k/count
      local x,y,r=curve(1,t),curve(2,t),curve(3,t)
      local vx,vy=curve(1,t+.01)-x,curve(2,t+.01)-y
      length=length+sqrt(vx*vx+vy*vy)*100/count
      for row=ceil(y-r),floor(y+r) do
        for col=ceil(x-r),floor(x+r) do
          local dx,dy=(col-x)/r,(row-y)/r
          local dist=sqrt(dx*dx+dy*dy)
          local id=(row-35)*384+col-52
          if dist<=1 and (not field[id] or field[id].dist>dist) then
            local across=dist*(vx*dy>vy*dx and 1 or -1)
            local light=-.57*dx-.82*dy
            local ring=across*(r*.71+2.1)+1.28*sin(length*.13+across*2)+.34*sin(length*.39)
            local split=sin(ring)+.45*sin(ring*2.31+length*.22)
            local facet=sin(length*.34+ring*.5)+.46*sin(length*.73)
            local tone=3.45+exposure+light*2.65+split*.87+facet*.86
            if split<-.84 then tone=tone-1.6 end
            if (1-dist)*r<.88 then
              tone=light>.55 and 6.4+facet+exposure or 1
            end
            field[id]={dist=dist, colour=scale[math.min(8,math.max(1,floor(tone+.5)))]}
          end
        end
      end
    end
  end
  for id,p in pairs(field) do bark:px(id%384,id//384,p.colour) end
end

-- Crown forks. The far right twig shoulders the lowest fruit.
limb(-.6,{{112,88,3},{99,86,2},{88,90,1.4},{65,93,1}})
limb(-.4,{{125,92,3},{111,85,2},{104,74,1},{94,70,.8}})
limb(-.6,{{154,109,7},{144,103,7},{134,93,5},{122,91,4},{109,84,3},{91,85,2},{76,80,1}})
limb(-.7,{{145,64,3},{131,60,2},{121,52,1},{110,53,.8}})
limb(-.5,{{150,96,6},{139,73,5},{145,58,4},{158,51,2},{164,42,1}})
limb(-.5,{{191,52,3},{177,47,2},{173,38,1}})
limb(-.7,{{199,52,3},{214,55,2},{231,53,1.5},{242,44,.8}})
limb(-.2,{{176,74,5},{191,68,4},{196,54,3.8},{211,48,3},{224,48,2},{241,39,1}})
limb(-.4,{{281,83,4},{308,72,2},{321,72,1.6},{343,63,.8}})
limb(-.6,{{306,74,2},{301,65,1},{290,60,.8}})
limb(-.3,{{349,102,3},{367,97,2.4},{378,88,1.4},{398,86,1}})
limb(-.3,{{385,105,2},{400,111,1.6},{420,108,1.3},{431,110,.75}})
limb(-.2,{{385,105,2},{392,113,2},{397,124,1.6},{406,128,2},{412,126,1.4},{416,119,.85}})
limb(-.4,{{275,82,5},{298,84,4.6},{308,89,4.5},{320,101,4},{330,104,4},
  {345,102,3.6},{359,104,3.4},{373,101,3},{387,106,2.3},{394,116,1}})
limb(-.7,{{199,121,7},{221,117,4},{231,104,3},{235,95,1}})
limb(.05,{{186,121,11},{214,111,8},{232,95,7},{249,85,6.8},{263,83,6},
  {279,83,5},{296,77,2.6},{305,70,1}})

-- Rear buttresses and the open arch.
limb(-.8,{{181,141,11},{179,157,9},{191,169,7},{211,177,4},{215,183,1}})
limb(-.85,{{151,136,8},{136,143,10},{118,154,9},{111,165,7},{97,173,5},{88,182,1.5}})
limb(-.6,{{124,156,6},{122,167,6},{115,179,3},{105,182,1}})
limb(-.65,{{214,163,4},{220,170,3},{221,179,2},{225,183,1}})
limb(-.25,{{260,169,4},{255,175,3},{254,181,2},{249,183,1}})
limb(.35,{{241,158,5},{264,161,4.8},{278,166,4.2},{285,178,3},{292,183,1}})
limb(.15,{{147,155,12},{159,171,10},{184,175,7},{202,174,8},{219,161,7.3},
  {232,157,6},{247,158,6.5},{260,165,6},{270,179,4.5},{277,183,1}})

-- Shoulder, waist and divided foot.
limb(-.35,{{133,174,9},{143,150,15},{168,141,14},{189,128,15},{185,115,13},
  {158,108,10},{149,97,8},{155,81,6},{166,75,5},{184,72,3}})
limb(.15,{{147,89,3},{153,102,6},{174,108,10},{191,116,11.8},{194,132,12},
  {182,142,12.5},{157,148,13},{144,158,11},{142,169,9},{130,176,6},{122,183,1.6}})
limb(.25,{{187,122,2},{185,132,5},{176,138,6},{156,142,7},{144,152,8.5},
  {143,163,8},{151,170,7.6},{151,179,4.3},{147,183,1}})
limb(.4,{{146,164,3.7},{153,168,5},{164,172,4.2},{170,182,1.8}})
limb(-.4,{{131,174,3},{123,175,3},{116,183,1}})

-- A healed knot above the crook and a few splinters catching the sun.
local function scar(colour, coords)
  local p = {}
  for i=1,#coords,2 do p[#p+1]={coords[i]-52,coords[i+1]-35} end
  bark:path(p,colour)
end
scar("outline",{174,143,180,140,183,135,187,132,191,132,192,136,188,140,183,141,178,142})
scar("leather_l",{180,139,184,133,187,131,191,131,193,134})
scar("brass_l",{184,133,187,131,188,131})
scar("hair_l",{183,139,186,135,189,134,190,136,188,138})
scar("leather",{185,138,187,136,189,135})
scar("coat_d",{192,138,188,141,182,142})
scar("outline",{146,150,151,145,159,144,164,141})
scar("brass",{147,148,151,144,155,143})
scar("brass_l",{148,146,151,144})
scar("outline",{141,158,142,163,146,167,146,170})
scar("brass",{139,160,140,163,142,165})
scar("hair_d",{169,107,178,109,184,114,188,115,192,121})
scar("brass",{175,107,180,109,183,112})
scar("brass_l",{179,108,181,109})
scar("outline",{198,129,196,123,195,118,190,114})
scar("leather_l",{198,125,196,118,193,115})
scar("outline",{210,172,221,162,226,161,231,158,238,158})
scar("leather_l",{215,166,221,161,226,160})
scar("brass_l",{221,157,225,155,228,155})
scar("brass",{238,153,243,153,250,156})
scar("leather_l",{309,89,315,96,322,101})
scar("brass",{234,87,242,83,247,82})
scar("outline",{234,91,242,86,251,85,257,82})
scar("brass_l",{239,85,243,83})
bark:outline("outline")
return sprite
