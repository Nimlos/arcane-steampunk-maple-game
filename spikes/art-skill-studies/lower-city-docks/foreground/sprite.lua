-- Lower city docks foreground study at 640x360.
-- Route: main deck [0,410) at y=291, receiving deck [466,598) at y=257.
-- The service house opens onto the main deck. Its roof and braces are scenery.
local scene = px.sprite{w=640,h=360,palette=require("palette")}
local structures = scene:layer("structures")
local terrain = scene:layer("terrain")
local overhangs = scene:layer("overhangs")

local function brace(left, top, right, bottom)
  terrain:poly({{left,top},{left+8,top},{right+8,bottom},{right,bottom}}, "outline")
  terrain:poly({{left+1,top},{left+5,top},{right+5,bottom-1},{right+1,bottom-1}}, "iron_d")
  terrain:line(left+1,top+1,right+1,bottom-1,"iron")
end

-- Timber service house with a copper-edged roof and braced siding.
structures:fill(67,198,147,94,"outline")
structures:fill(70,200,140,90,"iron_d")
structures:fill(70,201,140,34,"coat_d")
structures:fill(72,235,135,54,"pants")
structures:poly({{59,202},{69,193},{90,180},{111,176},{174,176},{197,184},
  {220,200},{219,207},{59,207}}, "outline")
structures:poly({{63,201},{72,194},{92,182},{113,178},{173,178},{195,186},
  {216,201}}, "iron_d")
structures:path({{63,201},{72,194},{92,182},{113,178},{173,178},{195,186},{216,201}}, "leather_l")
structures:fill(63,202,153,3,"leather_d")
structures:fill(68,207,144,3,"outline")
for _, y in ipairs({219,229,240,251,264,277}) do
  structures:fill(71,y,138,1,"iron_d")
end
structures:fill(77,211,4,80,"leather_d")
structures:fill(136,210,5,81,"leather_d")
structures:fill(203,210,4,81,"leather_d")

-- A warm workshop window and a lower, narrower doorway.
structures:fill(88,222,39,30,"outline")
structures:fill(91,225,33,23,"leather_l")
structures:fill(94,227,27,19,"brass_d")
structures:fill(96,228,23,15,"brass")
structures:fill(98,229,19,8,"brass_l")
structures:fill(106,226,2,21,"leather_d")
structures:fill(94,236,27,2,"leather_d")
structures:fill(86,251,43,3,"leather_d")
structures:fill(150,288,42,3,"leather_d")
structures:poly({{151,291},{151,242},{155,235},{162,232},{180,232},{188,236},
  {191,242},{191,291}}, "outline")
structures:path({{153,290},{153,243},{157,237},{163,234},{179,234},{186,238},
  {189,243},{189,289}}, "leather_l")
structures:fill(157,243,29,44,"leather_d")
structures:fill(158,245,2,40,"brass")
structures:fill(158,286,26,2,"brass_d")
structures:fill(182,263,3,3,"brass_l")
structures:fill(193,253,5,8,"brass_d")
structures:fill(194,254,3,5,"brass_l")

-- The lift line is set against the wall, terminating at a brass valve.
structures:fill(117,172,13,6,"outline")
structures:fill(122,151,7,23,"iron_d")
structures:fill(123,152,2,19,"iron")
structures:fill(120,149,11,4,"leather_d")
structures:fill(122,149,7,1,"leather_l")
structures:fill(70,265,68,6,"outline")
structures:fill(72,266,64,3,"coat")
structures:fill(72,266,63,1,"coat_l")
for _, x in ipairs({83,114,130}) do
  structures:fill(x,263,3,10,"brass_d")
  structures:fill(x,263,2,2,"brass_l")
end
structures:circle(116,268,6,"brass_d",false)
structures:line(110,268,122,268,"brass")
structures:line(116,262,116,274,"brass")

-- A distant rail on the receiving deck stops short of the jump landing.
structures:fill(511,238,71,3,"iron")
for _, x in ipairs({512,535,558,580}) do
  structures:fill(x,238,3,19,"iron_d")
  structures:fill(x,238,1,16,"iron")
end
structures:fill(563,245,10,12,"outline")
structures:fill(564,246,7,9,"coat")

local function deck(x, y, width)
  terrain:fill(x,y,width,17,"outline")
  terrain:fill(x+1,y+1,width-2,3,"linen")
  terrain:fill(x+1,y+4,width-2,7,"leather")
  terrain:fill(x+1,y+11,width-2,4,"leather_d")
  for seam=x+26,x+width-10,27 do
    terrain:fill(seam,y+4,2,6,"leather_d")
    terrain:fill(seam+2,y+5,2,1,"leather_l")
  end
  for _, plate in ipairs({x+8,x+width-13}) do
    terrain:fill(plate,y+5,5,11,"iron_d")
    terrain:fill(plate+1,y+6,3,2,"brass")
    terrain:fill(plate+1,y+13,3,1,"iron")
  end
end

-- The angled braces hang below the playable deck edge.
brace(21,306,65,351)
brace(111,306,67,351)
brace(225,306,248,356)
brace(279,306,250,356)
brace(335,306,369,346)
brace(396,306,371,346)
brace(480,272,510,308)
brace(545,272,512,308)
brace(554,272,575,302)
brace(591,272,577,302)

deck(0,291,410)
deck(466,257,132)

-- The near cap post overlaps the passage at the far end of the receiving dock.
overhangs:fill(582,231,7,29,"outline")
overhangs:fill(583,233,4,24,"iron_d")
overhangs:fill(583,233,1,23,"iron")
overhangs:fill(580,229,11,5,"brass_d")
overhangs:fill(581,229,8,2,"brass_l")

return scene
