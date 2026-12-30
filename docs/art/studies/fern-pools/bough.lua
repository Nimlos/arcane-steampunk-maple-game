-- Right bough, (435,0). Same walnut and lichen as the shelter arch.
local palette={table.unpack((require("palette")))}
local function ramp(name,colours)
  for i,rgb in ipairs(colours) do palette[#palette+1]={name..i,"#"..rgb} end
end
ramp("bark",{"191831","28213d","352c49","4b3b51","65505a","8c655d","b58463","e8aa64","ffdb80","fff5b4"})
ramp("lichen",{"253233","394224","576520","939523","c2c728","f1ec46","fff99a"})
local s=px.sprite{w=205,h=58,palette=palette}
local c=s:cel("bough",1)
local floor,sin=math.floor,math.sin
local function hash(x,y)
  local v=(x*0x38deed13+y*0x65fe5671+0x798bb09a)&0xffffffff
  v=((v~(v>>16))*0x5bd1e995)&0xffffffff
  return ((v~(v>>14))%173)/173
end

-- Each station specifies x, the sunward edge and the underside.
local function branch(stations,moss)
  for i=2,#stations do
    local a,b=stations[i-1],stations[i]
    for x=a[1],math.min(b[1]-1,204) do
      local t=(x-a[1])/(b[1]-a[1])
      local top=floor(a[2]*(1-t)+b[2]*t+hash(x//2,13))
      local bottom=floor(a[3]*(1-t)+b[3]*t+hash(x//3,6))
      local thickness=bottom-top+1
      for y=math.max(0,top),bottom do
        local d=(y-top)/thickness
        local grain=y-top+.55*sin(.24*x+3*d)+.89*sin(.127*x+5*d)
        local split=sin(grain*1.52)+.62*sin(grain*2.7+.17*x)
        local chip=hash(x//3,y)+.5*hash(x,y)
        local tone=4.7-3*d+1.35*split+1.85*(chip-.55)
        if split>.52 and chip>1 then tone=tone+2 end
        if y==bottom then tone=1 end
        if y==top then tone=5+3*chip end
        c:px(x,y,"bark"..math.max(1,math.min(10,floor(tone+.5))))
      end
      if moss and thickness>2 then
        local patch=sin(.23*x)+.7*sin(.61*x)+hash(x//4,18)
        if patch>-.32 then
          local tip=top-floor(.88*patch+hash(x,4)*2)
          for y=math.max(0,tip),top+math.min(thickness//3,floor(patch+1)) do
            local light=6.2-(y-tip)*.98+2.7*(hash(x,y)-.5)
            c:px(x,y,"lichen"..math.max(1,math.min(7,floor(light))))
          end
        end
      end
    end
  end
end

-- Two forks emerge from the crown. A sliver of sky divides them.
branch({{96,-9,-5},{107,-1,5},{117,10,14},{132,17,20},{144,16,19}},false)
branch({{139,-6,-3},{149,1,7},{157,7,14},{165,16,21},{179,19,29},
        {186,22,32},{200,29,39},{205,30,42}},false)
branch({{21,-4,-1},{41,-2,1},{58,2,5},{79,9,12},{90,9,14},{100,11,15},
        {113,9,15},{125,13,22},{132,14,23},{144,11,20},{151,10,21},
        {164,17,27},{175,20,34},{187,22,35},{197,19,34},{205,20,37}},true)
-- Raised strip of bark crossing the grain into the second fork.
branch({{145,-8,-4},{151,-3,3},{155,3,9},{161,7,13},
        {168,16,23},{175,22,26},{185,26,27}},true)
return s
