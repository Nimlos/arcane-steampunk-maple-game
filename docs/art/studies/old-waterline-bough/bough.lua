-- The Old Waterline, left foreground. Walnut fork lit from across the lake.
local palette={table.unpack((require("palette")))}
local function ramp(name,colours)
  for i,rgb in ipairs(colours) do palette[#palette+1]={name..i,"#"..rgb} end
end
ramp("bark",{"191831","28213d","352c49","4b3b51","65505a","8c655d","b58463","e8aa64","ffdb80","fff5b4"})
ramp("leaf",{"172535","20343a","304534","4f5c2e","788033","ac9f35","d7bb42","f7d564","ffef9b"})
local s=px.sprite{w=252,h=140,palette=palette}
local c=s:cel("bough",1)
local floor,sin=math.floor,math.sin
local function hash(x,y)
  local v=(x*0x38deed13+y*0x65fe5671+0x798bb09a)&0xffffffff
  v=((v~(v>>16))*0x5bd1e995)&0xffffffff
  return ((v~(v>>14))%173)/173
end

-- Each station specifies x, the sunward edge and the underside.
local function branch(stations)
  for i=2,#stations do
    local a,b=stations[i-1],stations[i]
    for x=a[1],math.min(b[1]-1,251) do
      local t=(x-a[1])/(b[1]-a[1])
      local top=floor(a[2]*(1-t)+b[2]*t+hash(x//2,13))
      local bottom=floor(a[3]*(1-t)+b[3]*t+hash(x//3,6))
      local thickness=bottom-top+1
      for y=math.max(0,top),bottom do
        local d=(y-top)/thickness
        local grain=y-top+.55*sin(.24*x+3*d)+.89*sin(.127*x+5*d)
        local split=sin(grain*1.52)+.62*sin(grain*2.7+.17*x)
        local chip=hash(x//3,y)+.5*hash(x,y)
        local tone=4.7-3*d+1.02*split+.93*(chip-.55)
        if split>.52 and chip>1 then tone=tone+1 end
        if y==bottom then tone=1 end
        if d>.76 and y<bottom then tone=3+3*chip end
        c:px(x,y,"bark"..math.max(1,math.min(10,floor(tone+.5))))
      end
    end
  end
end

-- Whorls of folded leaves. Evening sun catches the outer half of each fan.
local function fan(x,y,r,light)
  for i=1,10 do
    local h=hash(x+i,y)
    local a=i*0.628+h*.49
    local u,v=math.cos(a),sin(a)
    local n=floor(r*(.55+.48*hash(y,i+x)))
    local tone=light+1.25*u-.48*v+1.8*h-.47
    for j=0,n do
      local t=j/n
      local w=floor(n*.23*sin(t*2.9)+.58)
      for k=-w,w do
        local shade=tone+t*1.65+(v*k>0 and .48 or -.31)
        c:px(x+j*u-v*k,y+j*v+u*k+t*t,"leaf"..math.min(9,math.max(1,floor(shade))))
      end
    end
  end
end
local function grove(list)
  for _,p in ipairs(list) do fan(table.unpack(p)) end
end
grove{{0,22,12,2},{10,8,15,2},{31,2,14,2},{39,31,14,2},{49,20,13,1},
      {65,20,14,2},{83,3,14,2},{104,7,17,2},{118,0,18,3},{129,19,12,2},
      {117,25,11,2},{150,25,16,3},{184,2,12,2},{198,0,13,2},{201,-4,12,3},{218,0,16,4}}
branch{{0,31,84},{6,20,67},{12,18,51},{19,15,33},{26,14,26},
       {45,6,19},{56,0,13},{66,-7,7},{80,-10,-1}}
branch{{5,-3,6},{10,9,24},{14,22,30},{17,24,28}}
branch{{51,7,13},{68,15,20},{78,15,20},{89,14,17},{98,16,20},
       {116,25,27},{128,26,29},{141,29,30},{161,24,25}}
branch{{72,16,19},{81,28,30},{97,34,35},{100,40,41}}
branch{{127,26,28},{134,39,42},{138,49,51}}
branch{{91,15,17},{105,10,13},{137,5,8},{155,-5,-2}}
branch{{189,-4,-1},{204,5,8},{212,6,9},{215,19,20}}
branch{{0,96,100},{11,95,96}}
c:path({{0,99},{4,107},{2,119},{1,133}},"bark3")
grove{{6,2,16,2},{20,3,16,4},{40,35,12,3},{93,35,10,2},{99,41,9,2},
      {104,10,12,3},{117,3,15,4},{127,9,13,6},{136,48,13,2},{142,50,7,3},
      {143,27,13,3},{153,34,12,3},{158,22,16,5},{162,34,14,6},{211,13,11,3},
      {220,0,13,5},{235,3,14,7},{2,57,13,3},{11,57,9,4},{8,70,10,3},{10,67,9,5},
      {7,96,11,3},{10,95,7,4},{1,108,8,2},{3,121,11,3}}
return s
