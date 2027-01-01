-- Fog Window. A single bank with a ragged opening over the beacon.
local palette = {table.unpack((require("palette")))}
local shades = {
  "37384e","414259","494961","55536c","605d78","696682","74708c",
  "7e7996","88829f","918ba7","9a93af","a29bb7","aba3bf","b2aac5",
  "b9b1cc","c0b8d2","c7bfd8","cfc6de","d7cde2","dfd3e4","e8dbe5",
  "f3e4e6","ffefe6"
}
local names = {}
for i,hex in ipairs(shades) do
  names[i]={}
  for a=i<14 and 15 or 1,15 do
    local name="mist"..i.."_"..a
    names[i][a]=name
    palette[#palette+1]={name,"#"..hex..string.format("%02x",17*a)}
  end
end
local w,h=640,285
local s=px.sprite{w=w,h=h,palette=palette}
local c=s:layer("Fog and cypress ridges")
local floor,abs,sin,cos,min,max=math.floor,math.abs,math.sin,math.cos,math.min,math.max
local function mix(a,b,x) return a+(b-a)*x end
local function ease(x)
  x=max(0,min(1,x))
  return x*x*(3-2*x)
end

-- Periodic value noise. Each octave wraps on an exact grid boundary.
local function field(step,height,seed)
  local n=w/step
  local grid={}
  local function value(x,y)
    local k=x%n+n*y
    if not grid[k] then
      grid[k]=(sin(k*23.743+seed)*4317.17%1)*2-1
    end
    return grid[k]
  end
  return function(x,y)
    x,y=x/step,y/height
    local i,j=floor(x),floor(y)
    local t=ease(x-i)
    return mix(mix(value(i,j),value(i+1,j),t),mix(value(i,j+1),value(i+1,j+1),t),ease(y-j))
  end
end
local lift,roll,coil=field(80,48,1),field(40,20,2),field(16,10,3)
local curl,tuft,leaf=field(8,6,4),field(4,3,5),field(2,2,6)

-- Taper the crowns into points and let the next fold of cloud swallow the trunks.
local grove={}
local function tree(cx,top,base,radius,density)
  for y=max(0,top),base do
    local t=(y-top)/(base-top)
    local r=radius*(sin(2.42*t)^.83)
    local mid=cx+.8*curl(cx,y)
    for x=cx-radius-2,cx+radius+2 do
      local bough=tuft(x,y)+.65*leaf(x,y)
      local d=(x-mid)/max(.7,r)
      if abs(x-mid)<=max(.6,r+min(1,r*.4)*bough) then
        local veil=ease((1-t+.055*coil(x,y))/.36)
        local k=y*w+(x%w)
        local shade=1+.1*d-.095*bough-.1*curl(x,y)
        grove[k]=max(grove[k] or 0,veil*density*shade)
      end
    end
  end
end
for _,group in ipairs({
  {4, {197,12,30,3},{203,9,32,3},{211,4,36,4},{217,11,38,3},
      {225,9,42,4},{232,21,45,2},{244,23,51,3},{262,34,60,3},
      {267,29,60,3},{274,41,60,2},{289,35,60,3},
      {537,97,128,3},{544,88,123,3},{550,80,120,4},{558,86,118,3},
      {567,72,111,4},{289,184,212,3},{299,189,218,3},{308,180,221,4},
      {315,186,222,3},{327,198,226,2},{373,211,235,2},{380,201,235,4},{388,209,234,3}},
  {7, {45,7,90,6},{116,26,114,7},{106,79,132,3},{143,60,115,4},
      {152,38,122,7},{163,68,124,3},{173,52,135,6},{186,69,137,5},
      {201,131,164,3},{218,103,179,6},{232,124,188,5},{244,151,192,3},
      {575,81,146,6},{604,55,126,6},{637,33,99,5}},
  {11,{19,-55,97,14},{69,-38,119,12},{92,14,119,9},
      {592,28,139,10},{619,6,115,11}}
}) do
  for i=2,#group do
    local p=group[i]
    tree(p[1],p[2],p[3],p[4],group[1])
  end
end

for x=0,w-1 do
  -- Opposing slopes meet in the valley below the opening.
  local valley=cos((x-350)*math.pi*2/w)
  for y=0,h-1 do
    local v=y-46*valley
    local b=coil(x,v)
    local fine=.65*curl(x,v)+.4*tuft(x,y)+.21*leaf(x,y)
    local u=v+12*lift(x,v)+6*b+3*fine
    local fold=roll(x,u)
    local light=15+2.45*lift(x,u)+2.25*fold+.93*b+.8*fine+1.05*sin(u*.108+.97*fold)
    local trees=grove[y*w+x] or 0
    light=light-trees*(1+.07*(light-15))
    local a=15
    if x>=265 and x<=470 and y>=28 and y<=178 then
      local dx=(x-368)/104
      local dy=(y-103+22*dx)/69
      local d=math.sqrt(dx*dx+dy*dy)+.132*fold+.076*b+.052*fine
      local inset=min(x-265,470-x,y-28,178-y)
      a=floor(15*max(ease((d-.72)/.36),1-ease(inset/13))+.5)
      light=light+6.6*ease((1.24-d)/.58)*ease(inset/21)
      if a<15 then light=max(14,light) end
    end
    if a>0 then c:px(x,y,names[max(1,min(#shades,floor(light+.5)))][a]) end
  end
end
return s
