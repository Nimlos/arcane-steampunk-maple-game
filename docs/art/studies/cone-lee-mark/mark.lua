-- Cone Hollow. The grain twists from the lee roots out along the crown.
local palette = {table.unpack((require("palette")))}
local function ramp(name,colors)
  local r={}
  for i,h in ipairs(colors) do
    r[i]=name..i
    palette[#palette+1]={r[i],"#"..h}
  end
  return function(t) return r[math.max(1,math.min(#r,math.floor(t+.5)))] end
end
local wood=ramp("bark",{"29202a","3d2c32","543533","704334","925038","ba633c","dd8146","f4ab58","ffdb85"})
local pine=ramp("needle",{"18262c","203637","2c4841","40604b","59734a","839047","bbaf4d","ecc75b","ffdf84"})
local snow=ramp("drift",{"68627a","9495ba","bdc9e7","e8eeff","fff5df"})
local s=px.sprite{w=550,h=253,palette=palette}
local c=s:layer("Wind pine")
local sin,cos,abs=math.sin,math.cos,math.abs

-- Each station gives the sunward edge, the shaded edge and the local light.
-- Interpolate both edges so the large knees can open out into broad flares.
local function stem(p)
  local run=p[1][1]*.83
  for i=1,#p-1 do
    local a,b,d,e=p[math.max(1,i-1)],p[i],p[i+1],p[math.min(#p,i+2)]
    local n=math.ceil(3*math.max(abs(d[1]-b[1]),abs(d[2]-b[2]),abs(d[3]-b[3]),abs(d[4]-b[4])))
    for j=0,n do
      local u=j/n
      local function get(k)
        local m=(d[k]-a[k])*.5
        local h=d[k]-b[k]
        local z=(e[k]-b[k])*.5
        return b[k]+u*(m+u*(3*h-2*m-z+u*(m+z-2*h)))
      end
      local x,y,dx,dy,v=get(1),get(2),get(3)-get(1),get(4)-get(2),get(5)
      local w=math.sqrt(dx*dx+dy*dy)
      run=run+.33
      local steps=math.ceil(w*2)
      for q=0,steps do
        local f=q/steps
        local t=f*w
        local grain=f+t*.16+sin(.095*run+t*.19)*.32+.17*sin(.21*run+t*.3)
        local plate=grain%1
        local k=v-2.85*f+sin(grain*2.1)*.84+sin(run*.18+grain*5)*.49
        local flake=cos(math.floor(grain*3)*5.7+math.floor(run/7+grain)*3.76)
        if flake>.8 then k=k+.74 elseif flake<-.86 then k=k-.64 end
        if plate<.17 then k=k-1.6 elseif plate<.38 then k=k+1 end
        if f<.17 then k=k+.55 elseif f>.85 then k=k+.55 end
        local color=wood(k)
        if t<.7 or w-t<.88 then color="outline" end
        c:px(x+dx*f,y+dy*f,color)
      end
    end
  end
end
local function twig(p)
  c:path(p,wood(2))
  for _,pt in ipairs(p) do pt[2]=pt[2]-1 end
  c:path(p,wood(5))
end

-- A spray opens from a single bud. Curved needles overlap at the heel,
-- spreading into separated tips above the dark underside.
local function spray(x,y,r,tilt,lit)
  for i=0,3*r do
    local f=i/(1.5*r)-1
    local a=tilt+1.02*f+.06*sin(i*7.4+x)
    local l=r*(.87+.13*sin(i*5.7+y)+.105*cos(i*2.3+x))
    local dx,dy=l*sin(a),-l*cos(a)
    local mx,my=x+dx*.6+dy*.105,y+dy*.6-dx*.105
    local tx,ty=x+dx,y+dy
    local light=lit-1.3*f+sin(2.57*i+y)*1.21+sin(i*.67)*.71
    c:line(x,y,mx,my,pine(1)):line(mx,my,tx,ty,pine(2))
    c:line(x,y-1,mx,my-1,pine(light-2.5)):line(mx,my-1,tx,ty-1,pine(light-1))
    if i%3~=2 then c:line(.35*mx+.65*tx,.35*my+.65*ty-1,tx,ty-1,pine(light)) end
  end
end
local function grove(p)
  for _,a in ipairs(p) do spray(table.unpack(a)) end
end

-- Gathered boughs beneath the loose needles.
c:poly({{74,49},{99,24},{166,5},{229,20},{263,18},{318,52},
        {369,42},{395,63},{331,79},{255,69},{191,57},{160,30}},pine(2))
c:poly({{235,58},{358,78},{420,84},{473,78},{515,101},{533,138},
        {445,125},{396,114},{324,101},{259,81}},pine(2))
-- High broken fork and the far windward tips.
stem{{-18,108,18,137,6},{-9,43,17,56,6},{9,20,20,31,7},{37,1,39,9,7},{54,-6,57,-4,6}}
twig{{7,46},{31,31},{54,27},{66,17},{82,14}}
twig{{9,33},{29,9},{30,-5}}
twig{{39,31},{56,15},{60,5},{77,1}}
twig{{149,74},{167,61},{192,60},{209,49},{234,44}}
twig{{254,88},{287,64},{331,68},{369,52},{396,41}}
twig{{367,107},{420,98},{472,80},{487,69}}
grove{
  {122,43,31,.36,5},{156,32,37,.79,5},{195,36,37,.93,4},
  {227,31,27,.87,4},{260,32,28,.76,5},{285,48,30,.99,4},
  {313,66,23,.85,4},{339,64,28,1.04,5},{369,53,26,.76,6},
  {386,64,27,1.25,4},{420,101,32,.72,4},{459,90,32,.69,6},
  {483,112,32,1,4},{513,125,32,1.32,4},
  {199,112,17,1.95,3},{238,118,16,2,3},{302,124,20,1.83,3},
  {372,127,20,1.9,3},{429,136,21,1.83,3},{509,139,30,1.8,3}
}

-- A sheltered arch and its two great roots.
stem{{-32,268,146,265,4},{-17,222,102,228,4},{-13,176,77,180,4},
     {-4,119,84,135,4},{17,58,115,109,5},{86,66,136,104,4},
     {144,67,156,111,4},{181,91,178,119,5},{245,86,237,112,4},
     {302,105,297,121,4},{373,111,368,122,4},{431,132,425,136,4},{518,141,518,142,4}}
stem{{32,173,53,179,4},{43,211,67,206,4},{72,242,80,229,5},{107,253,111,246,5},{137,255,140,252,4}}
stem{{-22,184,-6,209,6},{29,210,14,219,6},{48,236,36,241,5},{101,254,97,262,6}}

stem{{-5,56,11,101,6},{31,43,33,66,7},{48,44,47,63,6},{76,62,74,73,4},{110,74,109,84,5}}
stem{{14,210,35,206,5},{34,137,47,144,6},{45,100,58,108,5},{78,79,85,87,6},{109,89,109,90,4}}
stem{{34,238,47,238,4},{27,199,50,189,4},{37,152,52,157,4},{73,134,74,138,4}}
-- Upper prong rising behind the elbow.
stem{{72,76,83,98,6},{111,62,126,77,7},{139,30,150,44,6},{175,23,176,29,5},
     {221,29,220,32,4},{268,17,270,18,5}}
twig{{113,69},{122,36},{116,22},{92,14}}
twig{{123,37},{141,23},{165,22},{188,11}}
twig{{124,29},{102,38},{75,52}}
grove{
  {85,48,23,-.37,7},{105,38,21,.29,6},{122,22,25,.1,8},
  {151,27,28,.59,7},{180,30,25,.76,6},{208,29,22,1.22,5},
  {221,60,30,.43,4},{254,56,29,.41,5},{289,68,31,.83,4}
}

grove{
  {106,49,21,-.19,6},{138,23,29,.28,7},{175,23,27,.56,6},
  {208,36,23,1.04,4},{241,39,24,.98,4},{278,46,19,.93,5},
  {293,54,20,.89,4},{327,71,26,1.22,4},{361,65,21,.58,5},
  {393,76,23,1.24,4},{407,88,23,.65,4},{436,92,26,.76,5},
  {468,92,21,1.13,4},{492,106,26,1.14,4}
}

-- The near buttress turns into a rope of bark along the main limb.
stem{{-19,207,23,207,6},{-7,146,31,152,7},{13,82,47,104,7},
     {45,53,57,79,8},{76,64,68,86,7},{104,89,99,105,6},
     {128,83,136,101,5},{156,68,153,87,6},{192,94,189,103,6},
     {214,88,216,94,5},{233,70,236,75,5},{272,69,272,71,4}}
stem{{174,110,174,116,4},{211,104,213,113,4},{240,110,238,120,5},
     {268,92,269,101,5},{291,96,287,100,5},{329,103,328,104,4}}
stem{{246,103,242,111,4},{283,122,281,131,5},{312,119,315,127,5},
     {336,103,338,108,5},{381,115,381,117,4}}
stem{{309,120,308,122,4},{343,127,343,133,5},{359,127,359,131,5},{385,121,385,124,5},{413,121,413,123,5},{426,110,428,111,4}}
twig{{367,117},{406,139},{433,136},{465,144}}
twig{{411,131},{444,118},{474,121},{509,140},{543,145}}
stem{{85,48,89,51,5},{101,41,102,46,5},{123,37,127,39,6}}
stem{{181,61,178,63,5},{191,81,186,82,4},{208,100,212,98,4}}
twig{{162,34},{184,50},{201,70},{225,75}}
twig{{188,77},{196,75},{203,61}}
twig{{238,101},{250,81},{266,77}}
twig{{271,101},{278,111},{302,122}}
twig{{327,104},{346,112},{361,107},{380,118}}
twig{{211,85},{221,61},{240,54},{262,64}}
twig{{268,98},{281,72},{303,71},{316,62}}

grove{
  {182,65,21,-.57,4},{206,65,20,.17,5},{231,65,22,.58,5},
  {252,79,24,.2,6},{279,82,26,.8,5},{302,93,26,1.19,4},
  {331,100,27,.53,6},{354,94,27,.58,6},{381,92,23,.88,5},
  {375,114,25,1.19,4},{401,105,27,.65,4},{427,103,24,.93,5},
  {445,125,28,1.26,4},{470,120,27,.83,5},{493,129,24,1.05,4},
  {517,137,23,1.37,4}
}
grove{
  {161,51,17,-.43,4},{183,66,21,-.57,5},{204,72,21,.28,4},{176,63,23,-.33,4},{199,64,26,.36,5},
  {221,71,20,.62,5},{253,76,21,.39,6},{269,86,20,.81,4},
  {288,93,15,1.32,4},{306,106,20,1.16,4},{344,104,23,.74,6},
  {358,110,18,1.38,4},{391,116,19,.85,4},{398,124,18,1.33,4},
  {417,124,22,.95,4},{432,134,19,1.21,4},{451,133,26,1.57,4},
  {479,128,21,.98,4},{508,143,23,1.34,4}
}
-- Flakes of lichen around the inner crook and at the roots.
for _,p in ipairs{{36,148},{39,139},{43,118},{47,108},{55,100},
                  {61,94},{74,87},{92,86},{136,92},{150,86},
                  {56,225},{74,237},{90,242},{14,201}} do
  local x,y=table.unpack(p)
  for i=1,12 do
    local u,v=x+sin(i*1.36+x)*4,y+cos(i*4.3+y)*4
    if c:get(math.floor(u),math.floor(v)) then
      c:ellipse(u,v,1+i%2,1,pine(3+i%3),true)
      c:line(u-1,v-1,u,v-1,i%3==0 and "linen_d" or pine(5))
    end
  end
end
-- Snow caught along the windward edge, thinning to broken fringes.
local function dust(p)
  for i=1,#p-1 do
    local x,y,h=table.unpack(p[i])
    local a,b,d=table.unpack(p[i+1])
    for u=x,a do
      local f=(u-x)/(a-x)
      local t=y+(b-y)*f+.48*sin(u*.56)
      local l=t+h+(d-h)*f+.69*cos(u*.75)+1.2*sin(u*.27)
      if sin(u*1.94)>.85 then l=l+2 end
      for v=math.floor(l),math.floor(t),-1 do
        c:px(u,v,snow(4.5-(v-t)*.41+.56*sin(u*.21+v*.49)))
      end
    end
  end
end
dust{{0,41,3},{9,47,5},{31,38,7},{45,40,4},{66,53,4},{92,70,6},{111,74,0}}
dust{{0,173,3},{12,186,5},{31,198,2},{40,209,0}}
dust{{180,40,0},{222,33,5},{244,29,8},{261,30,5},{283,39,3},{302,40,0}}
dust{{279,66,0},{300,61,4},{334,72,5},{371,67,3},{391,70,0}}
dust{{392,86,0},{416,82,4},{429,86,3},{436,91,0}}
dust{{432,110,0},{461,100,6},{483,111,5},{513,124,0}}
return s
