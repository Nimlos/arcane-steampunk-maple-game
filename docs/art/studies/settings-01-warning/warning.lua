-- Settings 01, 246 × 122. Static landing warning over all preview lanes.
local s = px.sprite{w=246, h=122, palette={
  {"red", "#A01935BA"}, {"rim", "#FFCB81"},
  {"badge", "#9B192A"}, {"mark", "#FFF3B7"}
}}
s:tag("Static",1,1)
s:duration(1,1000)
local c = s:layer("Warning")

-- Half-widths from the equator to the poles. Keep the two-pixel amber
-- edge continuous where the long runs turn sharply into the end caps.
local function oval(spans,colour)
  for i,r in ipairs(spans) do
    c:line(131-r,109+i-1,131+r,109+i-1,colour)
    c:line(131-r,109-i+1,131+r,109-i+1,colour)
  end
end
oval({49,49,48,46,44,41,37,31,23,11},"rim")
oval({47,46,45,42,38,33,24,10},"red")

for x=99,163,16 do
  c:grid(x-3,109,{
    "...#...",
    "..###..",
    ".##.##.",
    "##...##"
  },{["#"]="mark"})
end

-- Rounded enamel badge at (123,83). Keep two rows of red above the dot.
for y=0,18 do
  local d = math.min(y,18-y)
  local inset = ({3,1,1})[d+1] or 0
  c:fill(123+inset,83+y,16-2*inset,1,"mark")
  if d>0 then
    local inner = ({3,2})[d] or 1
    c:fill(123+inner,83+y,16-2*inner,1,"badge")
  end
end
c:fill(129,86,4,4,"mark")
c:fill(130,90,2,4,"mark")
c:fill(130,96,2,3,"mark")
return s
