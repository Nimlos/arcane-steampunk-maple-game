-- Old Waterline, 36 x 36. A gilt sliver in the cobalt twilight.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"pearl","#fff7d9"}, {"honey","#ffe2a5"}, {"rose","#efbeb0"},
  {"mist","#ffd1ad08"}, {"veil","#ffcfac10"}, {"glow","#ffddae1c"},
  {"light","#ffe5ae2b"}
}) do palette[#palette+1] = colour end
local s = px.sprite{w=36,h=36,palette=palette}
local c = s:cel("moon",1)

-- The glow follows the bright limb, dying out before it fills the hollow.
for _,band in ipairs({
  {7,"mist"}, {5,"veil"}, {3,"glow"}, {1,"light"}
}) do
  local r = band[1]
  for _,p in ipairs({{17,7},{20,10},{22,14},{22,17},{21,20},{19,22},{17,24},{14,25},{11,26},{8,26}}) do
    c:circle(p[1],p[2],r,band[2],true)
  end
end

-- The two horns narrow into single steps at different angles.
c:grid(5,5,{
  "...........r",
  "............hg",
  ".............gh",
  "..............gh",
  "...............gh",
  "...............rgh",
  "................gh",
  "................gh",
  "................ggh",
  "................rgh",
  "................rgh",
  "................ghh",
  "................ghh",
  "...............rggg",
  "...............ghh",
  "..............rghh",
  "..............ghh",
  ".............ghhh",
  "............ghhh",
  "..........rghhh",
  "rg......rggghh",
  "..ggggghhhh",
  "....ghhhh"
},{r="rose",g="honey",h="pearl"})
return s
