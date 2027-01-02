-- Two cables carry a small passenger car across Veyra's falls.
-- Visual target: veyra-v3
-- Side elevation at 40% scroll. The aqueduct deck meets local row one.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"steel","#36547c"}, {"wire","#47658b"},  {"ironwork","#6987a5"},
  {"oxide","#965b53"}, {"copper","#d98a42"}, {"gold","#ffc046"},
  {"honey","#ffe479"}, {"sun","#fff5bc"},  {"deep","#387999"},
  {"water","#71c9dd"}, {"mist","#c7eff5"}, {"light","#f2fffc"},
  {"tile","#c5624a"}, {"peach","#ffca83"},
}) do palette[#palette+1]=colour end
local s = px.sprite{w=24,h=54,palette=palette}
local key = {
  i="steel", r="wire", s="ironwork", b="oxide", c="copper", g="gold",
  h="honey", w="sun", d="deep", a="water", m="mist",
  t="tile", p="peach",
}

-- Rope drums on the face of the aqueduct. The ropes meet two lugs on
-- the roof and wind straight back through the same guides on the ascent.
local function suspension(c,y)
  for _,x in ipairs({8,15}) do
    c:line(x,3,x,y+1,"wire")
    c:grid(x-1,0,{
      ".i.",
      "ihi",
      "ici",
      ".i.",
    },key)
  end
end

local function cabin(c,y,frame)
  c:grid(6,y,{
    "..i.iiii.i..",
    ".iwiwhhgigi.",
    ".iwwhhhggci.",
    "iwhhhhgggcci",
    "igbbbbbbbcbi",
    "ihsddddddgbi",
    "iwammmaaagbi",
    "iwmmmaaaagbi",
    "igmmaaaaagbi",
    "igaaaaaaacbi",
    "iwhhhhggggci",
    ".igggcccbbi.",
    "..ibrrrrii..",
    "...iiiiii...",
  },key)
  -- A pale band of spray slides down the glass as the car rises.
  local streak=math.floor((17-y)/2)
  if streak>=0 and streak<=3 then
    c:px(9,y+6+streak,"light")
    if streak>0 then c:px(10,y+5+streak,"mist") end
  end

  -- A rider leans to the window as the cable pays out, then braces
  -- a hand on the sill just before the car comes to rest.
  local lean=frame>=32 or frame<=4
  c:grid(lean and 10 or 11,y+6,{
    ".ii",
    ".pi",
    "hti",
    "tti",
  },key)
  if frame>=42 or frame<=5 then c:px(10,y+9,"peach") end
end

local motion = require("arcane.motion")
for frame=1,48 do
  local c=s:cel("cabin",frame)
  local phase=motion.phase(frame,48)
  local y=19-math.floor(motion.pulse(phase)*12+.5)
  suspension(c,y)
  cabin(c,y,frame)
end
s:duration(100)
s:tag("Cage",1,48)
return s
