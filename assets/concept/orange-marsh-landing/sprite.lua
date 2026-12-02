-- Orange marsh landing. 640x360 side-view concept for a clear footing edge,
-- a heron-inspired freight crane and an entirely organic wading bird.
local palette = require("palette")
local swatches = {
  {"sky","#69bce4"},{"air","#98d8e6"},{"mist","#c4e3df"},{"cream","#fff0ca"},
  {"far","#97adc0"},{"hill","#7e9ca4"},{"willow","#617e7f"},{"marsh","#889d85"},
  {"pool","#64a1ae"},{"shallows","#86bac0"},{"deep","#467485"},
  {"ochre","#c48247"},{"reed","#ae5636"},{"amber","#efad57"},{"plume","#f6d487"},
  {"umber","#713f38"},{"shadow","#483743"},{"glint","#cceded"}
}
for _,v in ipairs(swatches) do palette[#palette+1]=v end
local s=px.sprite{w=640,h=360,palette=palette}
local c=s:layer("marsh")
local floor=math.floor
local function shape(points,color) c:poly(points,color) end
local function bank(points,color)
  local p={table.unpack(points)}
  p[#p+1]={639,359}; p[#p+1]={0,359}
  shape(p,color)
end
local function at(x,y,k,points,color)
  local p={}
  for i,v in ipairs(points) do p[i]={x+floor(k*v[1]),y+floor(k*v[2])} end
  shape(p,color)
end
local function cloud(x,y,k)
  at(x,y,k,{{0,22},{21,19},{32,19},{40,14},{49,14},{55,8},{64,8},{72,0},{88,0},{97,4},{102,11},{113,11},{120,15},{134,15},{140,18},{164,19},{154,22},{125,23},{93,22},{61,25},{19,25}},"mist")
  at(x,y,k,{{21,20},{37,17},{44,14},{53,14},{59,9},{65,9},{73,2},{88,1},{94,4},{101,12},{113,12},{117,15},{106,17},{88,16},{82,19},{61,18},{55,21}},"cream")
end
c:fill(0,0,640,360,"sky")
bank({{0,99},{83,99},{94,97},{202,97},{223,99},{359,99},{379,97},{546,97},{555,95},{639,95}},"air")
cloud(-19,61,.96); cloud(81,78,.36); cloud(239,53,.54); cloud(475,42,.86)
-- Long pale ridges leave air behind the silhouette of the lifting arm.
bank({{0,147},{27,141},{44,127},{58,127},{73,118},{84,122},{109,98},{118,99},{139,121},{151,114},{184,138},{198,136},{225,150},{261,157},{295,150},{310,151},{344,132},{358,134},{376,116},{389,115},{404,101},{413,102},{427,117},{443,110},{468,131},{495,136},{517,127},{534,129},{559,112},{573,113},{603,91},{611,93},{639,118}},"far")
shape({{69,133},{93,114},{109,99},{117,99},{128,113},{117,107},{111,105},{102,119},{95,119},{85,128}},"mist")
shape({{374,125},{400,105},{404,101},{412,103},{420,114},{410,108},{405,109},{397,118},{389,119}},"mist")
bank({{0,158},{41,151},{70,151},{102,145},{136,146},{182,164},{222,160},{265,169},{313,159},{359,158},{405,145},{463,144},{497,151},{542,139},{592,139},{639,127}},"hill")
bank({{0,165},{61,162},{118,165},{170,171},{234,167},{287,175},{353,165},{421,153},{473,157},{532,149},{597,153},{639,142}},"marsh")
-- Distant stones are carried on broad, nearly horizontal rock strata.
local function shelf(x,y,k)
  at(x,y,k,{{0,7},{10,3},{23,4},{33,0},{50,0},{62,3},{66,6},{61,9},{55,10},{50,15},{44,14},{39,19},{33,18},{28,13},{19,14},{14,11},{7,11}},"hill")
  at(x,y,k,{{0,7},{10,3},{22,4},{33,0},{50,0},{63,4},{45,4},{33,7},{16,8}},"linen")
  at(x,y,k,{{13,9},{27,9},{43,6},{58,6},{50,8},{37,9},{29,12},{22,12}},"far")
end
shelf(54,50,.92); shelf(133,66,.5); shelf(183,76,.29)
for _,t in ipairs({{76,53,9},{82,52,15},{88,51,8},{145,68,6}}) do
  local x,y,h=table.unpack(t)
  shape({{x,y-h},{x+2,y-5},{x+1,y-5},{x+3,y-1},{x-3,y-1},{x-1,y-6},{x-2,y-5}},"willow")
end

bank({{0,178},{70,175},{134,179},{196,176},{253,178},{332,175},{402,168},{472,170},{540,162},{639,164}},"ochre")
bank({{0,187},{95,180},{153,184},{215,180},{299,183},{366,179},{419,182},{464,178},{521,180},{581,173},{639,175}},"shallows")
bank({{0,203},{102,200},{165,201},{225,195},{310,196},{346,192},{427,195},{515,190},{583,193},{639,188}},"pool")
-- Clumps share a direction within each patch. Open water remains between banks.
local function reeds(x,y,height,stalk,tip,lean)
  for j=0,4 do
    local offset=(j*7)%12
    local root=x+offset
    local h=math.max(3,floor(height*(0.62+((j*5)%9)/22)))
    local endx=root+lean+((j*3)%5)-2
    c:line(root,y,endx,y-h,stalk)
    c:line(endx,y-h,endx+1,y-h-math.max(1,floor(h/7)),tip)
    if h>16 then
      local crown=math.max(3,floor(h/5))
      shape({{endx-1,y-h+1},{endx-2,y-h-2},{endx,y-h-crown},{endx+2,y-h-crown-2},{endx+2,y-h-3}},tip)
      shape({{root,y},{root-4,y-floor(h*.44)},{root-6,y-floor(h*.57)},{root-6,y-floor(h*.64)},{root-2,y-floor(h*.53)},{root+1,y-4}},stalk)
    end
  end
end
for i=0,81 do
  local x=i*8+floor(3*math.sin(i*1.7))
  local y=179+floor(3*math.sin(i*.27))-floor(x*.012)
  reeds(x,y,4+floor(5*(1+math.sin(i*.61))),"ochre","amber",floor(2*math.cos(i*.32)))
end
local function islet(x,y,k)
  at(x,y,k,{{0,1},{9,-2},{16,-1},{24,-4},{45,-4},{60,-2},{85,0},{73,2},{89,3},{50,4},{37,6},{17,5},{22,3}},"willow")
  at(x,y,k,{{4,0},{19,-2},{26,-4},{48,-4},{64,-1},{56,0},{38,-1},{29,1},{15,2}},"ochre")
  for i=0,6 do reeds(x+floor((7+i*8)*k),y-1, floor((7+(i*11)%9)*k),"reed","amber",1) end
end
islet(8,201,.95); islet(169,188,.58); islet(238,212,.73); islet(502,189,.8)
-- Contiguous reflection marks group into currents around the mudbanks.
for i=1,94 do
  local x=(i*173)%638
  local y=190+(i*47)%156
  local w=2+(i*7)%16
  c:fill(x,y,w,1,i%4==0 and "mist" or "shallows")
  if i%5==0 then c:fill(x+6,y+3,w+4,1,"deep") end
end
-- Stepping stones with separate water shadows. One is just lifting out of the pool.
for _,p in ipairs({{107,226,11},{130,221,17},{157,219,13}}) do
  local x,y,w=table.unpack(p)
  c:fill(x+2,238,w+3,1,"deep")
  shape({{x,y},{x+4,y-2},{x+w-3,y-2},{x+w,y},{x+w-3,y+3},{x+4,y+3}},"iron")
  c:line(x+2,y-1,x+w-3,y-2,"linen")
end
-- Wild heron. The tucked neck, forward bill and trailing toes carry the pose.
c:path({{129,199},{130,210},{137,216},{138,219},{144,219}},"brass_d")
c:path({{134,199},{137,204},{148,206},{152,203},{158,203}},"brass_d")
shape({{109,196},{117,193},{124,184},{136,181},{140,183},{138,192},{132,200},{124,201},{118,199},{107,201}},"iron_d")
shape({{111,195},{122,185},{134,181},{139,182},{140,187},{134,193},{126,197},{118,198}},"linen_l")
shape({{115,196},{122,187},{132,185},{134,187},{128,193},{119,198}},"iron_l")
shape({{134,192},{137,181},{146,174},{143,168},{142,163},{146,160},{153,161},{155,164},{150,166},{149,169},{152,176},{151,180},{143,187},{141,193}},"linen_l")
c:line(140,184,147,178,"linen_d")
c:fill(151,162,2,1,"outline")
shape({{154,162},{169,164},{154,166}},"brass")
c:line(145,161,139,164,"iron_d")

-- Shallow ripples beneath the bird hold a broken reflection of its ivory breast.
c:fill(116,237,17,1,"shallows"); c:fill(133,235,8,1,"mist")
c:fill(122,241,16,1,"shallows"); c:fill(137,243,9,1,"shallows")
-- Timber quay and its broken reflection. Plank seams stop below the walking edge.
for _,x in ipairs({305,378,454,561,625}) do
  shape({{x-4,252},{x+5,252},{x+4,284},{x+7,289},{x+2,295},{x-5,292}},"deep")
  c:fill(x-3,248,7,33,"leather_d"); c:fill(x-3,249,2,30,"leather_l")
end
c:fill(289,241,351,13,"leather_d")
c:fill(289,241,351,3,"linen_l"); c:fill(289,244,351,6,"leather_l")
for x=300,639,17 do c:line(x,245,x-1,249,"leather") end
for _,x in ipairs({312,386,467,568}) do
  shape({{x,254},{x+5,254},{x-7,267},{x-9,267}},"leather")
end

-- Side elevation of the shelter: one glazed arch above a level timber beam.
-- Both posts run from the same beam to the same quay edge.
local eave, quay = 189, 241
for _,post in ipairs({542,621}) do
  c:fill(post,eave+4,5,quay-eave-4,"leather")
  c:fill(post,eave+4,1,quay-eave-4,"leather_l")
end
local arch={{536,eave},{541,183},{549,177},{561,172},{573,169},
            {589,169},{601,172},{613,177},{621,183},{626,eave}}
shape(arch,"air")
c:path(arch,"iron_d")
for _,bar in ipairs({{551,177},{566,172},{581,170},{596,172},{611,177}}) do
  c:fill(bar[1],bar[2],1,eave-bar[2],"brass_d")
end
c:fill(555,179,1,5,"glint"); c:fill(570,174,2,7,"glint")
c:fill(600,177,1,4,"glint")
c:fill(536,eave,91,4,"leather")
c:fill(536,eave,91,1,"brass")

-- The crane folds at the same two bends as the bird's neck. The outer brass
-- casting and the glass mana pipe follow separate edges of the arm.
local function girder(x1,y1,x2,y2,width)
  local dx,dy=x2-x1,y2-y1
  local len=math.sqrt(dx*dx+dy*dy)
  local nx,ny=floor(-dy/len*width+.5),floor(dx/len*width+.5)
  shape({{x1+nx,y1+ny},{x2+nx,y2+ny},{x2-nx,y2-ny},{x1-nx,y1-ny}},"iron_d")
  c:line(x1+nx,y1+ny,x2+nx,y2+ny,"brass_l")
  for i=-1,1 do c:line(x1+i,y1,x2+i,y2,"brass") end
end
shape({{433,240},{437,232},{455,225},{471,225},{481,234},{482,240}},"iron_d")
c:fill(434,236,48,3,"brass"); c:fill(440,232,34,2,"iron_l")
girder(458,229,443,206,7)
girder(443,206,471,160,6)
girder(471,160,446,125,5)
girder(446,125,401,144,4)
shape({{410,136},{399,140},{376,150},{398,147},{409,144}},"brass")
c:line(380,149,401,140,"brass_l")
-- Clear pipe with a plum core, from the base to the pulley.
local supply={{465,230},{451,207},{479,161},{453,125},{446,119},{402,138}}
for _,d in ipairs({-1,0,1}) do
  local p={}
  for i,v in ipairs(supply) do p[i]={v[1]+d,v[2]} end
  c:path(p,d==1 and "glint" or "coat_d")
end
for _,v in ipairs({{458,229,7},{443,206,6},{471,160,6},{446,125,5},{397,144,4}}) do
  local x,y,r=table.unpack(v)
  c:circle(x,y,r,"iron_d",true); c:circle(x,y,r-2,"brass",true)
  c:line(x-2,y-2,x+1,y-2,"brass_l"); c:fill(x,y,2,2,"leather")
end
c:line(396,148,396,198,"iron_d")
c:path({{396,196},{398,200},{397,203},{394,204},{392,202}},"iron_d")
local function crate(x,y,w,h)
  c:fill(x,y,w,h,"leather_d"); c:fill(x+1,y+1,w-2,h-3,"leather_l")
  c:line(x+3,y+h-4,x+w-4,y+3,"linen_d")
  for _,cx in ipairs({x+3,x+w-6}) do c:fill(cx,y,3,h,"iron_d"); c:px(cx+1,y+2,"iron_l") end
end
c:line(395,204,385,214,"leather"); c:line(396,204,406,214,"leather")
crate(382,214,29,18); crate(590,225,25,16); crate(615,220,24,21)

-- A 48-pixel mechanic plants both boots and reaches left to the valve.
local x,y=498,193
at(x,y,1,{{-3,28},{5,28},{7,34},{10,41},{13,44},{12,47},{4,47},{2,43},{0,36},{-2,41},{-5,46},{-12,46},{-13,43},{-9,41}}, "pants_d")
c:fill(485,237,9,4,"leather_d"); c:fill(501,237,11,4,"leather_d")
at(x,y,1,{{-2,14},{4,13},{9,19},{7,26},{9,31},{0,34},{-8,30},{-6,23},{-9,23},{-14,20},{-11,16},{-7,18}},"rune_d")
at(x,y,1,{{-4,15},{0,15},{3,21},{2,25},{-2,25},{-5,21},{-8,22},{-14,20},{-12,17},{-7,18}},"linen")
at(x,y,1,{{1,18},{5,17},{4,23},{7,29},{6,32},{-3,32},{-4,29},{0,25}},"leather_l")
c:fill(494,195,11,9,"hair_d")
at(x,y,1,{{-4,4},{5,4},{6,8},{3,10},{3,13},{-2,14},{-5,11},{-7,10},{-5,8}},"skin")
at(x,y,1,{{-8,5},{-4,1},{1,0},{6,2},{7,6},{-1,6},{-5,7},{-10,7}},"leather")
c:fill(489,198,12,2,"brass"); c:px(495,201,"outline")
girder(454,220,477,210,2)
c:circle(477,210,6,"iron_d",false); c:line(471,210,483,210,"iron_d"); c:line(477,204,477,216,"iron_d")
c:fill(481,209,6,5,"brass_d"); c:fill(481,209,4,2,"brass_l")

-- Layered reedbanks frame the open water. Shadows in the lower corners make
-- the pale boardwalk edge easier to find without painting a line on the reeds.
bank({{0,252},{27,247},{48,251},{65,251},{83,263},{103,269},{116,281},{148,288},{160,294},{179,294},{196,302},{225,306},{253,318},{277,320},{298,329},{329,330},{341,338},{386,341},{418,333},{449,333},{470,318},{503,315},{533,301},{571,296},{603,282},{639,277}},"reed")
for i=0,69 do
  local x=i*10-16+floor(4*math.sin(i*.94))
  local y=floor(263+69*math.sin(math.pi*(x+35)/700))
  reeds(x,y,10+floor(10*(1+math.sin(i*.47))),"ochre","amber",2+floor(3*math.sin(i*.42)))
end
bank({{0,278},{35,275},{64,282},{97,287},{142,309},{190,314},{242,333},{293,339},{338,351},{396,354},{430,342},{473,340},{520,320},{561,319},{598,299},{639,295}},"umber")
for i=0,44 do
  local x=(i*83)%650-8
  local y=340+floor(15*math.sin(i*1.71))+((i*3)%17)
  reeds(x,y,14+(i*9)%21,"reed","ochre",4)
end
for _,v in ipairs({{-6,310,69},{10,326,52},{25,309,39},{44,337,47},{71,345,56},{580,346,44},{600,329,46},{621,320,63},{637,335,54}}) do
  reeds(v[1],v[2],v[3],"shadow","ochre",4)
end

-- A towpath crosses the marsh at boot level. Turf and bridge planks meet
-- flush, so their shared top edge reads as one continuous walking surface.
local ground_y=326
local function towpath_bank(x,width)
  c:fill(x,ground_y,width,360-ground_y,"leather")
  c:fill(x,ground_y,width,2,"linen_l")
  c:fill(x,ground_y+2,width,4,"brass_d")
  c:fill(x,ground_y+6,width,2,"leather_d")
  for i=0,width-22,27 do
    local y=ground_y+11+(i%7)
    c:line(x+i,y,x+i+8,y+1,"leather_l")
    c:fill(x+i+9,y+2,5,1,"leather_d")
  end
end
towpath_bank(0,125)
towpath_bank(520,120)
c:fill(125,ground_y,395,14,"leather_d")
c:fill(125,ground_y,395,2,"linen_l")
c:fill(125,ground_y+2,395,5,"leather_l")
for x=128,518,19 do c:fill(x,ground_y+2,1,5,"leather") end
for x=133,518,62 do
  c:fill(x,ground_y+10,7,24,"leather_d")
  c:fill(x,ground_y+13,2,21,"leather_l")
  shape({{x+6,ground_y+14},{x+22,ground_y+14},{x+6,ground_y+29}},"leather")
  c:px(x+3,ground_y+9,"brass")
end

-- Freight staging decks step up to the quay. Keep their open ends visible,
-- and put the joints and knee braces below the landing surface.
local function staging_deck(x,y,width)
  for _,post in ipairs({x+8,x+width-14}) do
    c:fill(post,y+7,5,ground_y-y-7,"leather")
    c:fill(post,y+8,1,ground_y-y-8,"leather_l")
    shape({{post+5,y+7},{post+12,y+7},{post+5,y+16}},"leather_d")
  end
  c:fill(x,y,width,8,"leather_d")
  c:fill(x,y,width,2,"linen_l")
  c:fill(x+1,y+2,width-2,3,"leather_l")
  for seam=x+14,x+width-4,17 do c:fill(seam,y+2,1,3,"leather") end
end
staging_deck(128,273,76)
staging_deck(225,255,48)

-- Use the project character in walking pose as the scale reference.
local skeleton=require("skeleton")
local outfit={require("golden.body.sprite"),(require("golden.coat.sprite"))}
local frame=3
local feet=skeleton.anchors(frame).feet
for _,name in ipairs(skeleton.order) do
  for _,part in ipairs(outfit) do
    local cel=part.frames[frame].cels[name]
    if cel then
      for y=0,cel.h-1 do
        for x=0,cel.w-1 do
          local color=cel:get(x,y)
          if color then c:px(84-feet[1]+x,ground_y-1-feet[2]+y,color) end
        end
      end
    end
  end
end
return s
