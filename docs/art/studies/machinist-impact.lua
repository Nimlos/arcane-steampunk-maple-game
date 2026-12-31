-- Snap Shut, 40 px side view. Place (20,20) on each confirmed shell.
-- Two ticks per frame. The hooks pinch inward as the hot brass flies out.
local palette = require("palette")
for _,swatch in ipairs({
  {"sun","#ffdd8a"}, {"milk","#fff1ce"}, {"deep","#4b107e"},
  {"aether","#942bff"}, {"lilac","#ac88ff"}, {"glint","#ffd2ff"},
}) do palette[#palette+1] = swatch end
local s = px.sprite{w=40,h=40,palette=palette}
s:tag("Snap",1,6)

-- One half of the aether left by the two closing jaws. At the bottom
-- it skims the floor. Keep the centre clear for the shell's reaction.
local hooks = {
  {
    ".......lggw.",
    "........lgww",
    ".........vlw",
    "..........ag",
    "..........al",
    "...........v",
    "...........v",
    "...........v",
    "...........v",
    "...........v",
    "...........v",
    "..........al",
    "..........g.",
    "........vl..",
  },
  {
    "....lgggg....",
    ".......vlgg..",
    "........alg..",
    ".........al..",
    "..........v..",
    "..........v..",
    "..........v..",
    "..........v..",
    "..........v..",
    "..........v..",
    "..........v..",
    ".........al..",
    "........ag...",
    "......vl.....",
  },
  {
    "...llggg.....",
    ".......al....",
    ".......a.....",
    "........v....",
    ".............",
    ".............",
    ".............",
    ".............",
    ".............",
    ".............",
    ".............",
    "........v....",
    ".......l.....",
    "...llg.......",
  },
}
local shades = {w="milk",g="glint",l="lilac",a="aether",v="deep"}
local glints = {
  {"...w...","...w...","..wsw..","wwwgwww","..wsw..","...w...","...w..."},
  {"..w..",".wsw.","wwwww",".wsw.","..w.."},
  {".s.","sws",".s."},
}

for f=1,6 do
  local c = s:cel("snap",f)
  s:duration(f,f%3 == 2 and 34 or 33)
  if hooks[f] then
    for row,line in ipairs(hooks[f]) do
      for i=1,#line do
        local tone = shades[line:sub(i,i)]
        if tone then
          c:px(22+i,12+row,tone)
          c:px(18-i,12+row,tone)
        end
      end
    end
  elseif f == 4 then
    c:line(15,13,17,13,"lilac")
    c:line(23,13,25,13,"lilac")
    c:px(16,26,"aether")
    c:px(24,26,"aether")
  elseif f == 5 then
    c:px(19,12,"glint")
    c:px(21,12,"glint")
  end
  if glints[f] then
    c:grid(16+f,6+f,glints[f],{w="milk",s="sun",g="glint"})
  end

  -- Each key is the bright tip and the tail of a single spark.
  local function spark(keys)
    local k = keys[f]
    if not k then return end
    local x,y,tx,ty = table.unpack(k)
    if tx then
      c:line(x,y,tx,ty,"brass_l")
      c:px(tx,ty,"brass")
    end
    c:px(x,y,f<3 and "milk" or f<5 and "sun" or "brass_l")
  end
  spark{{11,9,15,13},{8,6,12,10},{6,5,8,7},{5,5,6,6},{4,6}}
  spark{{27,8,24,12},{30,5,27,9},{32,3,30,6},{34,2,33,4},{35,2},{36,3}}
  spark{{7,12,10,13},{5,11,8,12},{3,11,5,11},{2,12}}
  spark{{31,12,28,13},{34,11,31,12},{36,11,34,11},{37,12}}
  spark{{17,6,18,8},{16,4,17,6},{15,3,15,4},{15,2},{15,3}}
  c:outline("outline")
end
return s
