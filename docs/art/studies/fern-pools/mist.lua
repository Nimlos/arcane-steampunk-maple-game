-- Fern Pools, 640 x 129 at y=105. Blue forest air and low drifts of sunlit spray.
local p={table.unpack((require("palette")))}
for i=1,20 do
  p[#p+1]={"vapour"..i,string.format("#%02x%02x%02x%02x",
    104+i*4,170+i*3,225+i,i*6)}
end
local s=px.sprite{w=640,h=129,frames=1,palette=p}
local c=s:cel("mist",1)
local sin, min, max = math.sin, math.min, math.max
local function bloom(x)
  return max(0,1-x*x)^2
end

-- Place the upper veils among the trunks, then trail smaller wisps
-- down the two open channels to the stream. Heights are in camera space.
local banks={
  {96,147,93,30,4}, {187,164,92,42,6}, {254,139,112,30,4},
  {329,156,111,42,5}, {465,147,125,39,7}, {582,140,68,31,4},
  {198,195,103,23,4}, {392,190,115,40,9}, {537,202,85,27,5},
  {171,176,32,8,2}, {206,174,42,5,4}, {226,172,19,8,3},
  {242,188,28,5,3}, {205,210,61,9,4}, {188,206,25,5,3},
  {331,136,35,6,3}, {390,142,62,7,3}, {473,153,37,8,4},
  {496,151,31,6,3}, {548,148,34,4,3},
  {411,174,59,9,3}, {439,170,25,9,3}, {369,197,36,9,3},
  {357,194,16,6,3}, {395,198,45,5,3}, {426,208,32,6,4},
  {449,205,20,7,2}, {510,213,38,5,2}, {557,207,47,5,4}
}
for x=0,639 do
  local crest=3*sin(x*.053)+1.2*sin(x*.159)+.65*sin(x*.39)
  for y=105,233 do
    local h=y+crest+2*sin(.085*y+.064*x)+.7*sin(y*.41-x*.11)
    local density=(3+3*bloom((x-324)/310))*bloom((h-180)/75)
    for _,b in ipairs(banks) do
      if math.abs(x-b[1])<b[3] then
        density=density+b[5]*bloom((x-b[1])/b[3])*bloom((h-b[2])/b[4])
      end
    end
    local fade=min(1,(y-105)/17,(233-y)/12)
    local level=min(20,math.floor(.5+fade*density))
    if level>0 then c:px(x,y-105,"vapour"..level) end
  end
end
return s
