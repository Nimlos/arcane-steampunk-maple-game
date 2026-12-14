-- Aether koi ferry. Original side elevation, 160x80, 36 x 100 ms swim.
-- The approved still is phase zero. Only fin control geometry flexes;
-- saloon, passengers and machinery share a single rigid vertical lift.
-- Approved pass-2 study-only RGBA palette. The shared art lock is untouched.
-- Copy entries, then extend only this sprite.
local palette={}
for _,v in ipairs(require('palette')) do palette[#palette+1]={v[1],v[2]} end
for _,v in ipairs({
  {'fin_air','#BCA4FF38'}, {'fin_silk','#C3A6FF60'},
  {'fin_fold','#8161CD88'}, {'fin_root','#AB73E8AC'},
  {'fin_edge','#DBB7FFBE'}, {'glass_top','#C3B4FF68'},
  {'glass_mid','#9276C580'}, {'glass_deep','#383354B4'},
  {'glass_flash','#F5DEFFB0'}, {'glass_sunset','#FFD4A878'},
  {'cabin_glass','#E8AC83C0'}, {'head_glass','#AF90E578'},
  {'halo_outer','#984BFF20'}, {'halo_inner','#B45FFF54'},
  {'energy_violet','#CB82F5DB'}, {'energy_light','#E5A8FFFF'},
  {'energy_core','#FFF0FFFF'}, {'metal_violet','#BA92D2FF'},
  {'metal_indigo','#39304EFF'}, {'sun_glint','#FFE2AFFF'}
}) do palette[#palette+1]=v end
local s = px.sprite{w=160,h=80,palette=palette}
local c
local phase, appendage = 0, nil
local curves=require("arcane.curves")
local lighting=require("arcane.lighting")
local motion=require("arcane.motion")
local bez=curves.cubic
local tau=2*math.pi
local function clamp(v) return math.max(0,math.min(1,v)) end
-- Move authored control points BEFORE sampling curves, never image pixels.
-- Rest-subtracted waves preserve every original coordinate at phase zero.
local function posed(q)
  if not appendage or phase==0 then return q end
  local x,y=q[1],q[2]
  local function wave(lag)
    return math.sin(tau*phase-lag)+math.sin(lag)
  end
  local w,dx,dy
  if appendage=='tail' then
    w=clamp((43-x)/33)
    dx=1.8*w*wave(.35+.8*w)
    dy=4.2*w^1.3*wave(1.05*w)
    -- The two lobes breathe differently, while the peduncle stays fixed.
    dy=dy+.65*w*((y-41)/22)*math.sin(2*tau*phase)
  elseif appendage=='dorsal' then
    w=clamp((25-y)/20)
    dx=3.0*w*wave(.4+.9*w)
    dy=2.0*w*wave(.15+.65*w)
  elseif appendage=='near' then
    w=clamp((y-50)/19)
    dx=3.8*w*wave(.85+.9*w)
    dy=2.4*w*wave(.65+.8*w)
  else -- Far ventral: quieter, earlier response than the near pectoral.
    w=clamp((y-50)/15)
    dx=2.5*w*wave(.2+.7*w)
    dy=2.0*w*wave(.1+.65*w)
  end
  return {x+dx,y+dy}
end
local function curve(a,b,d,e,col)
  c:path(bez(posed(a),posed(b),posed(d),posed(e)),col,false)
end
local function detail(points,col)
  local p={}
  for _,q in ipairs(points) do
    local v=posed(q)
    p[#p+1]={math.floor(v[1]+.5),math.floor(v[2]+.5)}
  end
  c:path(p,col,false)
end
local function shape(segments,col)
  local controls={}
  for _,seg in ipairs(segments) do
    controls[#controls+1]={posed(seg[1]),posed(seg[2]),posed(seg[3]),posed(seg[4])}
  end
  local p=curves.contour(controls)
  c:poly(p,col)
  return p
end
local function fin(segments,rays)
  local p=shape(segments,'fin_silk')
  -- Broad transparent panes, a folded lower edge and denser violet root.
  -- These are named palette-index writes, not same-cel alpha painting.
  local miny,maxy=80,0
  for _,q in ipairs(p) do miny=math.min(miny,q[2]); maxy=math.max(maxy,q[2]) end
  for y=miny,maxy do for x=0,159 do
    if c:get(x,y)=='fin_silk' then
      local t=(y-miny)/math.max(1,maxy-miny)
      if x>108 and y>46 and y<56 then c:px(x,y,'fin_root')
      elseif t>.79 then c:px(x,y,'fin_fold')
      elseif t<.44 then c:px(x,y,'fin_air') end
    end
  end end
  c:path(p,'fin_edge',true)
  -- Supporting spars remain opaque; membrane and luminous edge transmit sky.
  for _,v in ipairs(rays) do
    curve(v[1],v[2],v[3],v[4],'skin_l')
  end
  return p
end

-- Tight coloured falloff follows only the propulsion path, never the silhouette.
local function falloff(a,b,d,e)
  local pts=bez(posed(a),posed(b),posed(d),posed(e))
  lighting.glow(c,pts,{{3,"halo_outer"},{1.6,"halo_inner"}})
end
local function draw(frame,t)
phase,appendage=t,nil
c = s:cel('localized light',frame)
falloff({20,43},{34,40},{43,40},{61,44})
falloff({56,48},{82,54},{104,53},{123,48})
appendage='near'
falloff({112,50},{108,58},{97,65},{95,62})
c = s:cel('ferry',frame)

-- Far ventral sail: swept backwards, behind the hull.
appendage='far'
fin({{{91,48},{86,57},{78,62},{66,65}},
     {{66,65},{84,68},{105,60},{111,49}},
     {{111,49},{104,48},{98,48},{91,48}}},
    {{{98,49},{92,58},{82,63},{67,65}},
     {{105,50},{99,58},{91,63},{80,65}}})
curve({68,64},{83,65},{104,58},{110,50},'brass_l')

-- Tall, recurved dorsal fin. Ray spacing increases toward the trailing edge.
appendage='dorsal'
fin({{{62,29},{64,20},{58,12},{51,10}},
     {{51,10},{73,3},{104,7},{116,26}},
     {{116,26},{98,23},{80,25},{62,29}}},
    {{{53,10},{65,11},{72,19},{72,27}},
     {{66,8},{79,10},{85,18},{85,25}},
     {{82,10},{92,12},{99,19},{99,25}},
     {{97,14},{106,17},{109,22},{111,26}}})
curve({52,10},{72,3},{103,8},{115,25},'brass_l')
curve({58,11},{73,7},{85,10},{91,12},'linen_l')
curve({63,25},{80,19},{102,20},{113,24},'fin_fold')
curve({61,20},{72,16},{91,16},{105,20},'glass_flash')
curve({67,23},{80,20},{96,20},{108,22},'glass_sunset')
detail({{73,12},{75,14},{76,14}},'rune_l')
detail({{95,17},{98,18},{99,20}},'linen_l')

-- Forked tail: two lobes bend back from the narrow caudal peduncle.
appendage='tail'
fin({{{44,38},{32,36},{26,20},{10,19}},
     {{10,19},{17,23},{18,32},{24,37}},
     {{24,37},{30,42},{29,45},{12,58}},
     {{12,58},{28,58},{35,46},{44,44}},
     {{44,44},{47,41},{47,40},{44,38}}},
    {{{11,20},{24,23},{30,37},{43,40}},
     {{18,26},{29,29},{31,38},{43,41}},
     {{14,57},{26,53},{34,43},{43,42}},
     {{24,53},{31,51},{35,44},{43,43}}})
curve({11,19},{28,20},{32,36},{44,38},'brass_l')
curve({13,58},{29,58},{35,46},{44,44},'brass')
curve({21,32},{30,37},{32,40},{44,41},'fin_root')
curve({18,54},{28,48},{31,43},{43,42},'linen_l')
curve({30,39},{34,40},{37,41},{44,41},'energy_light')

-- Full koi body; the round shoulder narrows gradually into a small tail joint.
appendage=nil
local hull={{{41,38},{62,30},{65,22},{99,23}},
 {{99,23},{120,22},{140,28},{151,39}},
 {{151,39},{147,46},{128,53},{108,55}},
 {{108,55},{81,58},{62,51},{42,44}},
 {{42,44},{39,43},{39,40},{41,38}}}
local hp=shape(hull,'glass_deep')
shape({{{43,38},{66,30},{69,24},{99,24}},
 {{99,24},{122,24},{137,29},{146,36}},
 {{146,36},{121,33},{98,32},{75,35}},
 {{75,35},{61,38},{49,42},{43,42}},
 {{43,42},{41,40},{41,39},{43,38}}},'glass_top')
shape({{{46,42},{71,36},{108,31},{137,35}},
 {{137,35},{132,43},{124,49},{106,51}},
 {{106,51},{79,54},{62,47},{46,44}},
 {{46,44},{44,43},{44,42},{46,42}}},'glass_mid')
shape({{{54,37},{72,28},{96,26},{119,28}},
 {{119,28},{106,27},{76,31},{54,39}},
 {{54,39},{54,38},{54,38},{54,37}}},'glass_flash')

-- Continuous passenger saloon behind the curved glass, not separate box windows.
shape({{{64,36},{80,30},{102,29},{123,32}},
 {{123,32},{123,37},{121,41},{118,45}},
 {{118,45},{100,49},{78,47},{63,43}},
 {{63,43},{63,40},{63,38},{64,36}}},'leather')
shape({{{65,36},{81,31},{104,30},{122,33}},
 {{122,33},{122,35},{121,37},{121,39}},
 {{121,39},{99,37},{81,39},{64,41}},
 {{64,41},{64,39},{64,37},{65,36}}},'cabin_glass')
curve({65,36},{84,30},{106,30},{122,33},'brass_l')
curve({65,37},{85,32},{105,31},{121,34},'skin_l')
-- Tiny passengers have distinct hair, shoulders, hands and seated/standing poses.
local function person(x,y,shirt,seated)
  c:fill(x,y,2,2,'skin_l'); c:line(x-1,y-1,x+1,y-1,'hair_d')
  c:px(x-1,y,'hair_d'); c:px(x+2,y+1,'skin')
  c:line(x,y+2,x+1,y+2,'skin')
  c:fill(x-1,y+3,4,3,shirt)
  c:line(x+2,y+3,x+3,y+5,'skin')
  if seated then
    c:line(x,y+6,x+4,y+6,'pants_d'); c:line(x+4,y+6,x+4,y+8,'pants_d')
  else
    c:line(x,y+6,x,y+8,'pants_d'); c:line(x+2,y+6,x+2,y+8,'pants_d')
  end
end
c:line(75,44,114,44,'brass_d')
c:line(87,42,99,42,'coat_d')
person(67,37,'coat_d',false)
person(79,36,'rune_d',true)
person(92,35,'linen_l',false)
person(105,36,'coat_d',true)
-- Parcel and travel case at the narrow rear bay.
c:fill(61,40,4,4,'leather_d'); c:rect(61,40,4,4,'brass')
c:px(63,41,'brass_l')
-- Pendant pools read as amber light against the darker cabin floor.
for _,v in ipairs({{78,34},{91,33},{105,33},{117,34}}) do
  c:px(v[1],v[2],'brass_d'); c:line(v[1]-1,v[2]+1,v[1]+1,v[2]+1,'brass_l')
  c:px(v[1],v[2]+2,'linen_l')
end

-- Belly catches purple conduit light; warm upper-left hull edge remains dominant.
curve({44,44},{66,50},{83,57},{110,53},'metal_violet')
curve({51,45},{73,50},{96,51},{123,47},'skin_l')
curve({52,46},{78,52},{101,52},{127,46},'metal_indigo')
curve({53,47},{80,53},{104,52},{129,45},'energy_violet')
curve({59,48},{82,52},{106,51},{127,46},'energy_core')
curve({76,51},{91,54},{110,52},{120,50},'energy_violet')
c:path(hp,'outline',true)
curve({42,38},{65,30},{70,23},{98,23},'brass_l')
curve({98,23},{121,23},{140,29},{150,39},'skin_l')
curve({43,44},{67,51},{83,57},{108,55},'brass_d')
curve({58,49},{76,55},{95,56},{110,54},'brass')
curve({108,55},{128,53},{144,47},{150,40},'brass')

-- Elliptical ribs: each bends around the hull, changing curvature along its length.
local ribs={
 {55,34,51,39,52,44,57,48}, {66,29,60,35,60,45,68,51},
 {78,25,71,32,71,45,79,54}, {91,24,84,31,84,45,91,55},
 {104,24,98,30,98,45,102,54}, {117,26,113,31,111,43,114,53},
 {129,29,125,33,122,44,125,49}}
for _,r in ipairs(ribs) do
  local a,b,d,e={r[1],r[2]},{r[3],r[4]},{r[5],r[6]},{r[7],r[8]}
  curve({a[1]+1,a[2]}, {b[1]+1,b[2]}, {d[1]+1,d[2]}, {e[1]+1,e[2]},'leather_d')
  curve(a,b,d,e,'brass')
  curve(a,b,{d[1],d[2]-3},{e[1]-2,e[2]-5},'brass_l')
  c:px(a[1],a[2],'sun_glint'); c:px(e[1],e[2],'metal_violet')
  c:px(e[1],e[2]-1,'metal_violet')
end
-- Long rails unify the cabin and tie all the ribs into a boat-like structure.
curve({46,38},{70,29},{98,25},{126,30},'brass')
curve({46,37},{70,28},{98,24},{126,29},'brass_l')
curve({49,43},{73,49},{100,49},{122,45},'brass_d')
curve({49,42},{73,48},{100,48},{122,44},'brass_l')
-- Short, aligned specular streaks on the glazing, clear of the faces.
for _,v in ipairs({{68,30,65,34},{80,27,77,32},{93,27,90,31},{106,27,103,30},{119,29,117,32}}) do
  c:line(v[1],v[2],v[3],v[4],'glass_flash')
end
c:line(56,38,53,40,'iron_l'); c:px(58,37,'linen_l')
-- Lower glass reflects the sky in broken broad facets, between the silhouettes.
c:path({{76,43},{75,45},{77,46},{81,46}},'coat_l',false)
c:path({{89,42},{88,45},{90,46},{94,46}},'coat_l',false)
c:path({{103,43},{102,45},{107,45}},'coat_l',false)
c:line(69,35,67,36,'linen_l')
c:line(82,34,81,35,'iron_l')
c:line(95,33,94,34,'iron_l')
c:line(109,34,108,35,'linen_l')

-- Glass koi head, gilded gill scroll, small mouth and one suspended eye.
shape({{{128,31},{138,31},{145,35},{150,39}},
 {{150,39},{142,39},{140,44},{132,47}},
 {{132,47},{126,45},{123,38},{128,31}}},'head_glass')
shape({{{132,39},{140,38},{146,39},{148,40}},
 {{148,40},{140,46},{131,49},{128,43}},
 {{128,43},{127,42},{128,40},{132,39}}},'glass_mid')
curve({127,31},{121,35},{123,45},{133,48},'leather_d')
curve({128,31},{123,36},{124,44},{133,47},'brass_l')
curve({130,34},{135,37},{127,37},{128,41},'skin_l')
curve({128,41},{130,45},{138,44},{136,41},'skin_l')
curve({130,42},{132,44},{136,42},{134,40},'brass')
curve({130,32},{133,30},{136,31},{137,32},'iron_l')
curve({131,33},{133,32},{135,32},{136,33},'linen_l')
curve({134,45},{140,44},{143,42},{145,41},'skin_l')
c:line(143,37,146,38,'iron_l')
c:ellipse(139,35,3,3,'leather_d',true)
c:ellipse(139,35,2,2,'brass_l',true)
c:line(139,34,139,36,'coat_d'); c:px(138,34,'linen_l')
curve({143,32},{148,35},{150,37},{151,39},'brass_l')
c:path({{151,39},{147,40},{144,42},{148,42}},'outline',false)
c:path({{150,39},{146,40},{144,41}},'skin_l',false)
curve({145,43},{141,49},{136,49},{132,47},'skin_l')
curve({149,42},{148,48},{153,48},{154,46},'brass')
c:px(154,45,'brass_l')

-- Exposed purple liquid lift line, clamp rings and caudal propulsion fitting.
curve({43,40},{49,39},{55,43},{61,44},'outline')
curve({43,39},{50,38},{56,42},{62,43},'glass_flash')
curve({43,40},{50,39},{56,43},{62,44},'coat_d')
curve({43,41},{50,40},{56,44},{62,45},'energy_light')
c:line(43,38,43,43,'brass'); c:px(43,38,'brass_l')
c:line(48,38,47,43,'brass'); c:px(48,38,'linen_l')
c:ellipse(121,48,4,4,'leather_d',true)
c:ellipse(121,48,3,3,'brass',true)
c:ellipse(121,48,2,2,'coat_d',true)
c:line(120,47,121,46,'energy_core'); c:px(122,49,'energy_light')
curve({120,50},{115,54},{102,54},{96,55},'energy_violet')

c = s:cel('near fin',frame)
appendage='near'
-- Near pectoral fin: a long taper, with visible membrane between fine rays.
fin({{{111,47},{101,52},{100,62},{82,69}},
     {{82,69},{101,69},{120,60},{125,50}},
     {{125,50},{120,48},{115,47},{111,47}}},
    {{{118,49},{114,58},{100,67},{83,69}},
     {{112,49},{108,58},{98,65},{87,68}},
     {{123,50},{120,57},{110,63},{101,65}}})
curve({111,48},{102,53},{101,62},{83,69},'brass_l')
curve({83,69},{101,69},{119,60},{124,51},'brass')
curve({103,59},{110,59},{117,55},{122,52},'glass_flash')
curve({96,64},{104,63},{114,59},{119,55},'glass_flash')
curve({110,49},{114,47},{120,48},{124,50},'brass_l')
c:px(111,48,'linen_l')

-- Root illumination enters the membrane; spar tips retain warm metal.
curve({116,50},{111,56},{103,63},{94,66},'energy_violet')
curve({115,50},{111,55},{108,58},{105,60},'energy_core')
c:px(111,49,'energy_light')

-- A restrained attached energy wake: fine filaments, not a particle cloud.
appendage=nil
curve({41,41},{32,42},{23,45},{19,43},'energy_violet')
curve({36,41},{29,41},{25,44},{22,43},'energy_core')
c:line(16,44,17,44,'fin_edge')

-- A short glint travels aft along the existing belly propulsion line.
-- Fade at both ends makes the periodic wrap invisible, including frame one.
c=s:cel('travelling aether',frame)
local strength=motion.pulse(t)
if strength>.025 then
  local route=bez({127,46},{106,51},{82,52},{59,48},96)
  local at=1+math.floor(t*96)
  for j=-2,2 do
    local q=route[math.max(1,math.min(#route,at+j))]
    local col='halo_inner'
    if strength>.28 then col='energy_violet' end
    if j==0 and strength>.65 then col='energy_light' end
    c:px(q[1],q[2],col)
  end
end
-- Three one-pixel motes: slow drift, staggered lives, transparent births/deaths.
for i=0,2 do
  local x,y,fade=motion.particle(t+i/3,18,40+i*3,-14,2-i,1)
  fade=fade*strength
  if fade>.10 then
    local col=fade>.58 and 'fin_edge' or (fade>.28 and 'halo_inner' or 'halo_outer')
    c:px(x,y,col)
  end
end
-- Integer translation keeps all cabin pixels and attached roots registered.
local lift=motion.bob(t,1)
for _,name in ipairs({'localized light','ferry','near fin','travelling aether'}) do
  s:cel(name,frame):shift(0,lift)
end
end

for frame=1,36 do
  draw(frame,motion.phase(frame,36))
  s:duration(frame,100)
end
s:tag('Koi',1,36)
return s
