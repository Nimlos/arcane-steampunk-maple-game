-- Old Waterline, 1100 x 42. A long view across the lake into violet dusk.
local palette={table.unpack((require("palette")))}
local tones={
  "465e93","4d669e","566da8","6074b2","6b79b9","787ec0",
  "8684c4","948bc8","a091ca","ae97c9","be9ec9","cfa4c5"
}
for i,hex in ipairs(tones) do palette[#palette+1]={"dusk"..i,"#"..hex} end
local s=px.sprite{w=1100,h=42,palette=palette}
local c=s:cel("hills",1)
local sin, floor=math.sin, math.floor
local function dusk(v)
  return "dusk"..math.max(1,math.min(#tones,floor(v+.5)))
end

-- Individual summits, saddles and the tips of low spurs. Short steps break
-- up the slopes, and the haze collects in broad horizontal strips below.
local function ridge(p,base,texture)
  local i=1
  for x=0,1099 do
    while x>p[i+1][1] do i=i+1 end
    local a,b=p[i],p[i+1]
    local z=(x-a[1])/(b[1]-a[1])
    local tilt=(b[2]-a[2])/(b[1]-a[1])
    local h=a[2]+(b[2]-a[2])*z
    local grain=sin(x*.25+base)+.66*sin(x*.61)+.52*sin(x*1.78+base)
    local top=floor(h+texture*grain+.5)
    local sunset=math.max(0,sin((x-385)*.012))*.86
    for y=top,41 do
      local mist=math.max(0,y-18)*.15
      local streak=.23*sin(x*.09+y*1.31)+.17*sin(x*.36-y*.66)
      local light=math.max(0,tilt)*math.max(0,5-(y-top))
      c:px(x,y,dusk(base+sunset+mist+streak+light+.28*sin(x*.048)))
    end
  end
end
ridge({
  {0,16},{37,12},{60,15},{104,10},{149,18},{183,11},{201,14},
  {234,18},{286,13},{308,14},{341,10},{382,14},{428,19},{468,13},
  {492,15},{526,12},{578,19},{630,16},{691,10},{733,18},{781,12},
  {827,15},{860,11},{910,19},{965,12},{984,14},{1010,10},{1100,21}
},9.5,.32)
ridge({
  {0,23},{59,17},{88,22},{125,17},{151,15},{179,20},{213,16},
  {234,19},{277,15},{305,19},{353,26},{400,21},{435,16},{451,18},
  {508,24},{546,20},{573,16},{588,18},{623,12},{657,17},{700,23},
  {748,20},{770,16},{812,22},{857,24},{890,18},{925,14},{956,20},
  {1003,23},{1057,15},{1100,21}
},5.7,.54)

-- Stagger the overlapping copses. The trees at the shoreline are just a
-- few pixels tall, with occasional warmer crowns on their eastern edge.
local seed=652
local function pick(n)
  seed=seed*16807%2147483647
  return seed%n
end
for row=1,2 do
  local x=-5
  while x<1100 do
    local radius=2+pick(4)
    local y0=25+row*3+2*sin(x*.036+row)+sin(x*.086)-pick(3)
    local tone=5.1-row*1.65+pick(3)*.51+math.max(0,sin((x-381)*.012))
    for j=-radius,radius do
      local xx=x+j
      if xx>=0 and xx<1100 then
        local y1=floor(y0+2*(j/radius)^2+pick(2))
        for y=y1,41 do
          local tip=(j>0 and y-y1<=1) and .8 or 0
          local fog=math.max(0,math.min(1,(y-29)/6))
          local low=4+.38*sin(xx*.053)+.25*sin(y*1.6+xx*.1)
          c:px(xx,y,dusk((tone+tip+.15*(y-y1))*(1-fog)+low*fog))
        end
      end
    end
    x=x+radius+pick(2)
  end
end
return s
