-- Snow Line, fixed 640 x 194 sky. Long scraps of cloud catch the morning sun.
local palette={table.unpack((require("palette")))}
local function ramp(name,colors)
  for i,v in ipairs(colors) do palette[#palette+1]={name..i,"#"..v} end
end
ramp("rose",{
  "d996ca","dd99ca","e29bca","e69ecb","eaa0cb","eda2ca","f0a4ca",
  "f3a5c9","f5a6c8","f7a8c6","f9abc5","fbadc4","fdb0c3","feb3c1",
  "ffb6bf","ffbabc","ffbebb","ffc2ba","ffc6ba","ffcbba","ffd0ba",
  "ffd5bb","ffdbbd","ffe0bf","ffe6c1","ffebc5"})
ramp("silk",{"d891bb","e297ba","eb9fb9","f7a8b7","ffb5ad",
  "ffc1a8","ffcca8","ffd9a8","ffe4b1","ffedc5"})
local s=px.sprite{w=640,h=194,palette=palette}
local c=s:layer("sky")
local floor,sin=math.floor,math.sin
local function round(v) return floor(v+.5) end
for y=0,193 do
  local h=math.min(1,y/132)
  for x=0,639 do
    local u=floor((x+y*1.6)/7)
    local v=floor(y/3)
    local grain=sin(u*37+v*13)*.38+sin(7*floor((x+y)/16)+floor(y/6))*.52
    local glow=math.exp(-((x-314)/205)^2)
    local tone=3+9*h+8*h^4+(3+3*h^3)*glow+grain+.42*sin(x*.05+y*.16)
    c:px(x,y,"rose"..math.min(26,round(tone)))
  end
end

-- Upper and lower contours of each streamer, with a thin scalloped gold edge.
local function silk(base,edge,points)
  for i=2,#points do
    local a,b=points[i-1],points[i]
    for x=a[1],b[1]-1 do
      local t=(x-a[1])/(b[1]-a[1])
      local top=a[2]+t*(b[2]-a[2])
      local depth=a[3]+t*(b[3]-a[3])
      local wave=.6*sin(x*.46+top)+.4*sin(x*1.22)
      local y0=round(top+wave)
      local y1=round(top+depth+.6*sin(x*.37))
      for y=y0,y1 do
        local light=sin(x*.24+y*.77)*.65+sin(x*.88+y*.39)*.3
        local rim=math.max(0,1-(y-y0)/(1.6+depth*.21+light))
        local value=base+(edge-base)*rim+light+.55*sin(x*.08-y*.34)
        c:px(x,y,"silk"..math.max(1,math.min(10,round(value))))
      end
    end
  end
end
silk(2,7,{{0,29,39},{12,26,38},{25,35,32},{38,34,34},{58,31,37},{74,38,33},
  {89,36,32},{97,41,27},{109,46,22},{120,56,12},{135,55,14},{151,61,9},{193,68,0}})
silk(3,6,{{0,52,15},{16,49,15},{29,54,10},{47,53,14},{59,60,8},{85,66,2}})
silk(5,8,{{0,67,3},{15,68,3},{35,63,8},{56,66,5},{80,71,3},{111,74,0}})
silk(4,8,{{71,54,0},{88,53,7},{106,55,4},{119,59,1},{129,60,0}})
silk(5,9,{{140,66,0},{164,62,7},{178,59,5},{197,64,1},{211,66,0}})
silk(3,7,{{465,42,0},{504,41,5},{522,38,10},{538,40,9},{553,36,9},{576,27,17},
  {590,30,11},{610,26,12},{624,28,5},{640,23,4}})
silk(5,8,{{485,46,0},{510,41,4},{530,45,2},{545,44,4},{571,39,5},{605,34,0}})
silk(4,7,{{476,94,0},{512,89,6},{526,89,4},{549,83,9},{573,79,10},{594,82,4},
  {619,76,8},{632,68,14},{640,67,15}})
local function glint(x,y,w,h)
  silk(6,9,{{x,y,0},{x+round(w*.38),y-h,h},{x+round(w*.59),y-1,h},{x+w,y,0}})
end
for _,p in ipairs({
  {70,77,43,1},{95,77,64,3},{196,67,40,1},{213,93,47,2},{244,98,63,2},
  {288,98,41,1},{224,105,66,1},{280,106,65,2},{314,115,82,2},{246,123,80,1},
  {471,93,52,2},{511,84,24,1},{516,92,68,2},{532,47,66,2}
}) do glint(table.unpack(p)) end
return s
