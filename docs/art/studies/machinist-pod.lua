-- Gravity Grenade. A tumbling plumb opens into a five-petalled copper cradle.
-- Lob pivots at (16,16). The point of the open flower seats on row 23.
local palette = require("palette")
for _,swatch in ipairs({
  {"sun","#ffdd8a"}, {"milk","#fff1ce"}, {"gold","#ffaf16"},
  {"honey","#de7627"}, {"copper","#a04827"}, {"umber","#57263a"},
  {"deep","#4b107e"}, {"aether","#942bff"}, {"lilac","#ac88ff"},
  {"glint","#ffd2ff"}, {"raspberry","#ed51f6"},
}) do palette[#palette+1] = swatch end
local s = px.sprite{w=32, h=32, palette=palette}
s:tag("Lob",1,4)
s:tag("Open",5,8)
local key = {
  w="milk", s="sun", a="gold", g="honey", d="copper", b="umber",
  p="deep", v="aether", l="lilac", u="glint", r="raspberry",
  i="outline",
}

-- Five levels of opening, from a closed husk to upturned hooks. Coordinates
-- follow the outer lip of each petal relative to the pin in the centre.
local blades = {
  {7,-6,8,-2,7,2,4,5},
  {8,-5,9,-1,8,2,5,5},
  {10,-4,11,0,9,4,6,6},
  {12,-4,13,1,11,5,7,7},
  {13,-4,14,2,12,6,8,8},
}
for f=1,8 do
  local c=s:cel("pod",f)
  local phase=math.max(0,f-4)
  local y=({16,13,12,12,12})[phase+1]
  local function at(x,v)
    if f==2 then x,v=-v,x
    elseif f==3 then x,v=-x,-v
    elseif f==4 then x,v=v,-x end
    return {16+x,y+v}
  end
  local function stamp(x,v,rows)
    for j,row in ipairs(rows) do
      for i=1,#row do
        local tone=key[row:sub(i,i)]
        if tone then
          local p=at(x+i-1,v+j-1)
          c:px(p[1],p[2],tone)
        end
      end
    end
  end
  -- The cage turns around the liquid. The meniscus and reflected sky stay
  -- level, with the brightest reflection on the upper left of the glass.
  c:grid(10,y-5,{
    "....ipppi....",
    "..iplullvpi..",
    ".ipuwulllvpi.",
    ".ilwwulllvpi.",
    "iplullllvvppi",
    "iurruulllvpri",
    "ivppvvrrruuvi",
    "ippppppppppvi",
    ".ivvppppppri.",
    ".ipvrvvvvrpi.",
    "..ipvruurpi..",
    "....ipppi....",
  },key)
  stamp(-3,-11,{
    "..wsa..",
    ".w...g.",
    ".a...g.",
    ".g...d.",
    ".swaag.",
    "waasagd",
    "ddgggdb",
  })
  for dir=-1,1,2 do
    local x,t,a,b,u,v,q,r=table.unpack(blades[phase+1])
    local h=phase==0 and 7 or 20-y
    local function fan(tone,...)
      local coords,ps={...},{}
      for j=1,#coords,2 do ps[#ps+1]=at(dir*coords[j],coords[j+1]) end
      c:poly(ps,tone)
    end
    -- A turned-back rim, a shaded bowl and a narrow inner facet.
    fan("umber",x,t,a,b,u,v,q,r,1,h+1,1,h-2,q-1,r-4,u-3,v-3,x-1,t+3)
    fan("copper",x,t+1,a-1,b,u-1,v,q,r-1,2,h,q-2,r-3,u-2,v-3)
    fan("honey",x,t+1,a-1,b,u-2,v-1,q,r-2,3,h-2,u-3,v-3)
    fan(dir<0 and "milk" or "sun",x,t,x-1,t+4,u-3,v-3,q,r-2,u-2,v-2,a-1,b)
    fan("gold",a,b,u,v,q,r,u-1,v-1)
    if phase>=2 then
      local tip=5+phase
      fan("umber",tip,1,tip,5,6,8,2,h+1,1,6,5,5)
      fan("honey",tip,1,tip-1,5,3,h,4,6)
      fan("sun",tip,1,tip-2,5,3,h-1,5,5)
    end
  end
  if phase<=1 then
    stamp(-2,3,{ "..s..",".sag.","wagdb","sagdb",".adb.",".ag..","..g.." })
  else
    stamp(-3,2,{
      "...s...",
      "..wga..",
      ".sagdd.",
      "isaggdi",
      "isagddi",
      ".agdgb.",
      "..asb..",
      "..ggb..",
      "...a...",
    })
  end
  c:outline("outline")
  s:duration(f,50)
end
return s
