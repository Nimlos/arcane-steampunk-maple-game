-- Lower city docks, 640x360. A warm inhabited dock beneath the shadow of a suspended city.
local palette = require("palette")
-- Atmospheric colors for this study.
for _, swatch in ipairs({
  {"sky_top", "#434062"}, {"sky_mid", "#615476"}, {"sky_low", "#856983"},
  {"haze", "#a58095"}, {"sunset", "#c79b9d"}, {"cloud_light", "#ddb5a1"},
  {"far_dark", "#665670"}, {"far_rock", "#756580"}, {"far_light", "#95809a"},
  {"roof", "#55445f"}, {"stone", "#433b54"}, {"stone_light", "#675672"},
  {"shadow", "#2c283e"}, {"ochre", "#ad776b"}, {"window", "#efbd81"},
  {"mana", "#462b63"}, {"mana_edge", "#a571a8"}, {"glass", "#8e879e"},
}) do
  table.insert(palette, swatch)
end

local W, H = 320, 180
local scene = px.sprite{w=W*2, h=H*2, palette=palette}
local sky_pixels = scene:layer("sky")
local far_pixels = scene:layer("far")
local near_pixels = scene:layer("near")

-- Keep the silhouettes on the original layout grid, and rasterize them directly
-- onto the larger canvas. Details below use native pixel coordinates.
local function layout(canvas)
  local function points_at_native_size(points)
    local scaled = {}
    for i, point in ipairs(points) do
      scaled[i] = {point[1]*2, point[2]*2}
    end
    return scaled
  end
  return {
    fill = function(_, x, y, w, h, color) canvas:fill(x*2,y*2,w*2,h*2,color) end,
    rect = function(_, x, y, w, h, color) canvas:rect(x*2,y*2,w*2,h*2,color) end,
    line = function(_, x1, y1, x2, y2, color) canvas:line(x1*2,y1*2,x2*2,y2*2,color) end,
    path = function(_, points, color) canvas:path(points_at_native_size(points),color) end,
    poly = function(_, points, color) canvas:poly(points_at_native_size(points),color) end,
  }
end

local sky, far, near = layout(sky_pixels), layout(far_pixels), layout(near_pixels)

local function cloud(canvas, x, y, w, color)
  canvas:poly({{x,y+8},{x+12,y+7},{x+19,y+3},{x+32,y+3},{x+40,y},
    {x+w-32,y},{x+w-23,y+4},{x+w-13,y+4},{x+w,y+7},{x+w-18,y+10},
    {x+32,y+10},{x+23,y+12},{x+6,y+11}}, color)
end

sky:fill(0,0,W,H,"sky_top")
sky:poly({{0,41},{35,41},{55,39},{94,39},{111,37},{169,37},{187,40},
  {233,40},{246,36},{319,36},{319,179},{0,179}}, "sky_mid")
cloud(sky,-20,48,119,"sky_top")
cloud(sky,77,64,126,"sky_low")
sky:poly({{0,84},{42,84},{54,81},{87,80},{110,83},{177,83},{209,77},
  {263,75},{319,79},{319,179},{0,179}}, "sky_low")
sky:poly({{0,117},{54,117},{76,112},{109,111},{148,112},{173,109},
  {207,109},{240,104},{319,103},{319,179},{0,179}}, "haze")
sky:fill(0,137,W,43,"sunset")
cloud(sky,-16,82,130,"sky_mid")
cloud(sky,77,104,197,"haze")
cloud(sky,-22,127,231,"sunset")
cloud(sky,58,150,185,"cloud_light")
cloud(sky,182,162,165,"cloud_light")

local function island(x, y, breadth)
  far:rect(x+3,y-1,breadth-6,10,"far_dark")
  far:poly({{x,y+1},{x+breadth,y+1},{x+breadth-8,y+13},{x+breadth-16,y+17},
    {x+breadth-24,y+31},{x+24,y+24},{x+20,y+18},{x+10,y+15}}, "far_rock")
  far:poly({{x+3,y+1},{x+breadth-2,y+1},{x+breadth-13,y+7},{x+22,y+9},
    {x+11,y+7}}, "far_light")
end

local function distant_house(x, floor, w, h)
  local y = floor-h
  far:fill(x,y+3,w,h-3,"far_dark")
  far:poly({{x-2,y+4},{x+1,y},{x+w-4,y},{x+w+2,y+4}}, "far_dark")
  far:fill(x+2,y+6,2,h-7,"far_rock")
  if h > 10 then
    far:fill(x+w-4,y+7,2,2,"sunset")
  end
end

island(14,101,103)
for _, house in ipairs({{21,12,16},{33,10,26},{46,18,19},{66,10,35},{77,17,14},{97,12,19}}) do
  distant_house(house[1],101,house[2],house[3])
end
far:fill(69,61,2,7,"far_dark")
island(105,119,63)
for _, house in ipairs({{114,14,18},{129,11,14},{142,17,22}}) do
  distant_house(house[1],119,house[2],house[3])
end
far:line(102,103,127,113,"far_dark")
far:line(104,106,129,116,"far_rock")
island(264,146,69)

-- Small koi ferry crosses the open air between the piers.
far:poly({{106,85},{114,83},{112,77},{119,83},{126,81},{132,77},{145,77},
  {153,81},{155,85},{151,90},{138,92},{126,89},{118,87},{112,92},{114,87}}, "roof")
far:poly({{127,83},{132,79},{144,79},{151,83},{149,85},{131,85}}, "glass")
far:fill(134,81,1,4,"roof")
far:fill(142,80,1,5,"roof")
far:fill(132,86,13,2,"mana")
far:fill(136,86,6,1,"mana_edge")
far:poly({{135,89},{144,88},{140,94},{135,95}}, "far_dark")

-- The upper city's deck extends beyond the frame. The ribs show its underside in side elevation.
near:poly({{141,0},{319,0},{319,36},{304,39},{291,48},{254,48},{243,55},
  {208,55},{202,49},{185,48},{177,39},{152,35},{145,24}}, "shadow")
near:poly({{141,0},{319,0},{319,17},{282,21},{260,18},{244,24},{211,24},
  {197,20},{159,18},{145,13}}, "stone")
near:fill(159,12,161,4,"stone_light")
near:fill(161,16,159,3,"roof")
near:fill(227,27,93,4,"stone")
for _, rib in ipairs({{159,27,187,44},{202,30,219,51},{248,30,261,45},{290,25,301,39}}) do
  local x,y,foot,bottom = table.unpack(rib)
  near:poly({{x,y},{x+8,y},{foot+7,bottom},{foot,bottom},{x+9,bottom-5}}, "stone")
  near:line(x,y,foot,bottom,"stone_light")
end

-- Shared lift supply curves down out of the deck toward the lower dwellings.
near:poly({{208,16},{221,16},{221,45},{224,48},{268,48},{273,53},{273,89},
  {265,89},{265,57},{262,55},{220,55},{213,51},{210,46}}, "roof")
near:path({{214,20},{214,45},{218,51},{264,51},{269,55},{269,83}}, "glass")
near:path({{215,20},{215,45},{218,50},{264,50},{270,55},{270,83}}, "mana")
near:path({{216,31},{216,45},{219,50},{256,50}}, "mana_edge")
near:fill(209,28,12,3,"brass_d")
near:fill(224,47,3,9,"brass_d")
near:fill(245,47,3,9,"brass_d")
near:fill(265,70,10,3,"brass_d")

-- Rods and brackets suspend homes under the main deck.
for _, beam in ipairs({{216,51,96},{234,54,104},{277,47,109},{302,37,96}}) do
  local x, top, bottom = table.unpack(beam)
  near:fill(x,top,3,bottom-top,"stone")
  near:fill(x,top,1,bottom-top,"stone_light")
end

local function dwelling(x, y, w, h, face, awning)
  near:fill(x,y+3,w,h,"shadow")
  near:fill(x+1,y+4,w-2,h-5,face)
  near:poly({{x-3,y+4},{x+1,y},{x+w-3,y},{x+w+3,y+4}}, "roof")
  near:fill(x+1,y,w-4,1,"stone_light")
  near:fill(x+4,y+8,w-8,1,"stone_light")
  for window_x=x+4,x+w-5,8 do
    near:fill(window_x,y+12,4,6,"shadow")
    near:fill(window_x+1,y+13,2,4,"window")
  end
  if awning then
    near:poly({{x,y+22},{x+w,y+22},{x+w+3,y+25},{x-3,y+25}}, awning)
    near:fill(x-3,y+25,w+6,2,"roof")
  end
  near:fill(x-2,y+h,w+4,3,"shadow")
end

dwelling(202,77,32,31,"stone_light","ochre")
dwelling(232,87,27,29,"roof",nil)
dwelling(273,86,29,30,"stone","ochre")
dwelling(299,70,26,37,"roof",nil)
near:fill(195,109,43,3,"stone")
near:fill(195,109,43,1,"stone_light")
near:fill(238,115,82,4,"shadow")
near:fill(238,115,81,1,"stone_light")
near:poly({{240,117},{246,117},{249,129},{255,130},{256,118},{259,118},
  {258,133},{247,132}}, "stone")
near:poly({{280,117},{286,117},{295,130},{305,130},{311,117},{314,117},
  {308,135},{293,135}}, "stone")

-- The small span of laundry marks the inhabited lower tier.
near:path({{233,102},{242,105},{254,107},{266,107},{278,104}}, "shadow")
near:poly({{242,105},{247,106},{247,113},{242,112}}, "ochre")
near:poly({{251,106},{256,107},{255,113},{251,113}}, "linen_d")
near:poly({{261,107},{265,107},{265,112},{261,111}}, "coat_l")

-- Thin bands of cloud and strata add detail where they meet open sky.
sky_pixels:poly({{0,285},{60,284},{74,281},{160,280},{156,283},{71,285},{56,288},{0,290}}, "haze")
sky_pixels:poly({{349,309},{395,305},{448,305},{468,308},{487,308},{481,310},{459,310},
  {441,308},{394,308}}, "cloud_light")
sky_pixels:line(44,323,109,322,"cloud_light")
far_pixels:path({{44,226},{66,230},{134,230},{146,225},{172,225},{187,216}}, "far_dark")
far_pixels:path({{57,239},{72,243},{110,243},{124,246},{156,246},{173,239}}, "far_dark")
far_pixels:path({{226,251},{241,256},{280,259},{294,257},{316,250}}, "far_light")
far_pixels:path({{254,267},{286,270},{305,263}}, "far_dark")

-- Raised metal rail and narrow posts on the distant pedestrian bridge.
far_pixels:path({{209,204},{219,207},{229,212},{239,215},{248,219}}, "far_light")
for _, post in ipairs({{211,205},{222,209},{233,213},{244,218}}) do
  far_pixels:fill(post[1],post[2],1,5,"far_dark")
end

-- Koi glazing and trim follow its curve at native resolution.
far_pixels:path({{252,165},{260,159},{270,157},{291,157},{302,162}}, "far_light")
far_pixels:path({{257,174},{270,177},{294,176},{302,171}}, "ochre")
far_pixels:path({{267,173},{274,173},{278,174},{288,174}}, "mana_edge")

-- Deck trim and pipe fittings pick up light from above and left.
near_pixels:path({{320,26},{367,26},{376,28},{423,28},{434,26},{485,26},
  {495,28},{550,28},{559,26},{639,26}}, "glass")
near_pixels:path({{526,69},{540,69},{554,79},{588,79},{608,65}}, "stone_light")
for _, x in ipairs({333,365,393,453,486,541,572,618}) do
  near_pixels:fill(x,32,2,2,"shadow")
end
near_pixels:path({{427,39},{427,90},{435,100},{528,100},{536,110},{536,166}}, "glass")
near_pixels:path({{431,43},{431,89},{438,99},{514,99}}, "mana_edge")
for _, fitting in ipairs({{418,56,22,3},{448,94,5,4},{490,94,5,4},{530,140,20,3}}) do
  near_pixels:fill(fitting[1],fitting[2],fitting[3],fitting[4],"brass")
end

-- Windows, patched awnings and little brackets put the nearest homes in focus.
for _, row in ipairs({{404,154,32},{464,174,27},{546,172,29},{598,140,26}}) do
  local x, y, w = table.unpack(row)
  for window_x=x+8,x+2*w-10,16 do
    near_pixels:fill(window_x+3,y+26,1,7,"brass_d")
    near_pixels:fill(window_x+1,y+33,7,1,"ochre")
  end
  near_pixels:line(x+8,y+46,x+2*w-8,y+46,"roof")
  near_pixels:fill(x+5,y+47,10,1,"stone_light")
end
for _, x in ipairs({410,422,437,559,573,586}) do
  local awning_y = x < 500 and 198 or 216
  near_pixels:line(x,awning_y,x+2,awning_y+5,"leather_l")
end
near_pixels:path({{391,217},{420,217},{421,220},{454,220}}, "stone_light")
near_pixels:path({{482,235},{542,235},{545,233},{594,233},{599,236},{638,236}}, "roof")
near_pixels:fill(485,243,6,2,"stone_light")
near_pixels:fill(575,247,6,2,"stone_light")

return scene
