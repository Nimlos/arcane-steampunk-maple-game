-- Caelbridge at sunset. Four swifts, side-on, 112 x 48.
-- Station scrolls the whole flock right behind the arcade.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"plum", "#55365c"}, {"haze", "#805079"}, {"rose", "#b46574"},
  {"peach", "#ffba76"},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=112, h=48, frames=24, palette=palette}

-- Upper edge catches the sun. The far wing peeks past the near one
-- at full extension. On recovery the wrist rises before the tip.
-- Each pose starts at the same x, with its own offset from the breast.
local wings = {
  high = {-7,
    ".rr........",
    "..ppp..h...",
    "...ppp.hh..",
    "....ppphh..",
    ".....ppp...",
    ".....ppph..",
    ".....ppp..."},
  sweep = {-4,
    "rrr........",
    "..pppp..hh.",
    "...pppphh..",
    ".....ppp..."},
  glide = {-4,
    ".rrr.......",
    "...ppprrh..",
    "....ppph...",
    ".....ppp..."},
  bank = {-2,
    "......rhh..",
    ".....ppp...",
    "....ppp....",
    "...ppp....."},
  low = {0,
    ".....ppph..",
    ".....ppp...",
    "....ppphh..",
    "...ppp.h...",
    "..ppp......",
    ".pp........"},
  fold = {0,
    ".....ppph..",
    ".....ppph..",
    "....ppph...",
    "..ppp......"},
}
local body = {
  "..pp...rrp.",
  "....ppppppp",
  "..pp.ppps..",
}
local near = {p="plum", h="haze", r="rose", s="peach"}
local far = {p="haze", h="rose", r="rose", s="peach"}

-- Two quick beats and a longer bank, then a smaller correction.
local flight = {
  "sweep","high","bank","low","fold",
  "sweep","high","bank","low","fold",
  "sweep","glide","glide","glide","bank","bank",
  "sweep","high","bank","low","fold","sweep","glide","glide",
}
local function round(x) return math.floor(x + .5) end
for frame=0,23 do
  local c = s:cel("swifts", frame+1)
  local function swift(x,y,delay,dip,colours)
    local t = (frame+delay)%24
    local angle = t*math.pi/12
    x = x + round(2*math.cos(angle))
    y = y + round(dip*math.cos(angle+.5))
    local pose = wings[flight[t+1]]
    c:grid(x,y-1,body,colours)
    c:fill(x,y-2,2,1,colours.p)
    c:fill(x,y+2,2,1,colours.p)
    c:grid(x,y+pose[1],{table.unpack(pose,2)},colours)
  end
  swift(6,21,6,4,near)
  swift(34,33,13,5,far)
  swift(59,15,2,4,far)
  swift(95,28,21,6,near)
  s:duration(frame+1,100)
end
s:tag("Swifts",1,24)
return s
